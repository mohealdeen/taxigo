BEGIN;
SET LOCAL search_path TO taxigo, public;

DO $$
DECLARE
  passenger uuid;
  request uuid := gen_random_uuid();
  point geography := ST_SetSRID(ST_MakePoint(55.2, 25.2), 4326)::geography;
  ride_id uuid;
BEGIN
  INSERT INTO users (display_name, email) VALUES ('Schema Test', 'schema@example.invalid')
    RETURNING id INTO passenger;
  INSERT INTO passengers (user_id) VALUES (passenger);
  INSERT INTO rides (passenger_id, request_key, pickup, destination, currency)
    VALUES (passenger, request, point, point, 'AED') RETURNING id INTO ride_id;

  BEGIN
    INSERT INTO rides (passenger_id, request_key, pickup, destination, currency)
      VALUES (passenger, gen_random_uuid(), point, point, 'AED');
    RAISE EXCEPTION 'Duplicate active ride was accepted';
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  UPDATE rides SET status = 'cancelled' WHERE id = ride_id;
  BEGIN
    INSERT INTO rides (passenger_id, request_key, pickup, destination, currency)
      VALUES (passenger, request, point, point, 'AED');
    RAISE EXCEPTION 'Duplicate ride request key was accepted';
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  IF NOT ST_DWithin(point, point, 1) THEN
    RAISE EXCEPTION 'PostGIS distance lookup failed';
  END IF;
END $$;

ROLLBACK;
