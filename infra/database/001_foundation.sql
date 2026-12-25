BEGIN;

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE SCHEMA taxigo;
SET LOCAL search_path TO taxigo, public;

CREATE TYPE ride_status AS ENUM (
  'requested', 'matching', 'accepted', 'driver_arriving', 'arrived',
  'in_progress', 'completed', 'cancelled', 'failed'
);

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text,
  phone text,
  display_name text NOT NULL CHECK (length(btrim(display_name)) BETWEEN 1 AND 120),
  password_hash text,
  created_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CHECK (email IS NOT NULL OR phone IS NOT NULL OR deleted_at IS NOT NULL)
);
CREATE UNIQUE INDEX users_active_email ON users (lower(email)) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX users_active_phone ON users (phone) WHERE deleted_at IS NULL;

CREATE TABLE passengers (
  user_id uuid PRIMARY KEY REFERENCES users ON DELETE RESTRICT
);

CREATE TABLE drivers (
  user_id uuid PRIMARY KEY REFERENCES users ON DELETE RESTRICT,
  verification_status text NOT NULL DEFAULT 'pending'
    CHECK (verification_status IN ('pending', 'approved', 'rejected', 'suspended'))
);

CREATE TABLE vehicles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id uuid NOT NULL REFERENCES drivers ON DELETE RESTRICT,
  registration_number text NOT NULL,
  registration_region text NOT NULL,
  model text NOT NULL,
  seats smallint NOT NULL CHECK (seats BETWEEN 1 AND 16),
  UNIQUE (registration_region, registration_number),
  UNIQUE (id, driver_id)
);

CREATE TABLE driver_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id uuid NOT NULL REFERENCES drivers ON DELETE RESTRICT,
  kind text NOT NULL,
  object_key text NOT NULL UNIQUE,
  review_status text NOT NULL DEFAULT 'pending'
    CHECK (review_status IN ('pending', 'approved', 'rejected')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE service_zones (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  boundary geography(MultiPolygon, 4326) NOT NULL,
  enabled boolean NOT NULL DEFAULT false
);
CREATE INDEX service_zones_boundary ON service_zones USING gist (boundary);

CREATE TABLE rides (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  passenger_id uuid NOT NULL REFERENCES passengers ON DELETE RESTRICT,
  driver_id uuid REFERENCES drivers ON DELETE RESTRICT,
  vehicle_id uuid,
  service_zone_id uuid REFERENCES service_zones ON DELETE RESTRICT,
  request_key uuid NOT NULL,
  status ride_status NOT NULL DEFAULT 'requested',
  pickup geography(Point, 4326) NOT NULL,
  destination geography(Point, 4326) NOT NULL,
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  quoted_minor bigint CHECK (quoted_minor >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (passenger_id, request_key),
  FOREIGN KEY (vehicle_id, driver_id) REFERENCES vehicles (id, driver_id) ON DELETE RESTRICT,
  CHECK (vehicle_id IS NULL OR driver_id IS NOT NULL),
  CHECK (status IN ('requested', 'matching', 'cancelled', 'failed') OR driver_id IS NOT NULL)
);
CREATE UNIQUE INDEX rides_one_active_per_passenger ON rides (passenger_id)
  WHERE status NOT IN ('completed', 'cancelled', 'failed');
CREATE UNIQUE INDEX rides_one_active_per_driver ON rides (driver_id)
  WHERE driver_id IS NOT NULL AND status NOT IN ('completed', 'cancelled', 'failed');

CREATE TABLE ride_status_history (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ride_id uuid NOT NULL REFERENCES rides ON DELETE RESTRICT,
  actor_id uuid REFERENCES users ON DELETE RESTRICT,
  status ride_status NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ride_status_history_by_ride ON ride_status_history (ride_id, id);

CREATE TABLE driver_locations (
  driver_id uuid PRIMARY KEY REFERENCES drivers ON DELETE CASCADE,
  position geography(Point, 4326) NOT NULL,
  recorded_at timestamptz NOT NULL
);
CREATE INDEX driver_locations_position ON driver_locations USING gist (position);

CREATE TABLE payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ride_id uuid NOT NULL REFERENCES rides ON DELETE RESTRICT,
  provider text NOT NULL,
  provider_reference text,
  idempotency_key uuid NOT NULL UNIQUE,
  amount_minor bigint NOT NULL CHECK (amount_minor >= 0),
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  status text NOT NULL CHECK (status IN ('pending', 'authorized', 'captured', 'failed', 'refunded')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (provider, provider_reference)
);

CREATE TABLE wallets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users ON DELETE RESTRICT,
  currency char(3) NOT NULL CHECK (currency ~ '^[A-Z]{3}$'),
  UNIQUE (user_id, currency)
);

CREATE TABLE wallet_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  wallet_id uuid NOT NULL REFERENCES wallets ON DELETE RESTRICT,
  payment_id uuid REFERENCES payments ON DELETE RESTRICT,
  idempotency_key uuid NOT NULL UNIQUE,
  amount_minor bigint NOT NULL CHECK (amount_minor <> 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ratings (
  ride_id uuid NOT NULL REFERENCES rides ON DELETE RESTRICT,
  author_id uuid NOT NULL REFERENCES users ON DELETE RESTRICT,
  recipient_id uuid NOT NULL REFERENCES users ON DELETE RESTRICT,
  score smallint NOT NULL CHECK (score BETWEEN 1 AND 5),
  PRIMARY KEY (ride_id, author_id),
  CHECK (author_id <> recipient_id)
);

CREATE TABLE notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users ON DELETE CASCADE,
  kind text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  read_at timestamptz
);

CREATE TABLE promo_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL,
  discount_percent smallint NOT NULL CHECK (discount_percent BETWEEN 1 AND 100),
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL CHECK (ends_at > starts_at),
  enabled boolean NOT NULL DEFAULT false
);
CREATE UNIQUE INDEX promo_codes_normalized ON promo_codes (upper(code));

CREATE TABLE support_tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users ON DELETE RESTRICT,
  ride_id uuid REFERENCES rides ON DELETE RESTRICT,
  subject text NOT NULL CHECK (length(subject) BETWEEN 1 AND 200),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_review', 'closed')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE
);

CREATE TABLE admin_role_members (
  user_id uuid NOT NULL REFERENCES users ON DELETE RESTRICT,
  role_id uuid NOT NULL REFERENCES admin_roles ON DELETE RESTRICT,
  PRIMARY KEY (user_id, role_id)
);

CREATE TABLE audit_logs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  actor_id uuid REFERENCES users ON DELETE RESTRICT,
  action text NOT NULL,
  target_type text NOT NULL,
  target_id uuid,
  recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX audit_logs_by_time ON audit_logs (recorded_at DESC);

COMMIT;
