# Database foundation

[001_foundation.sql](../infra/database/001_foundation.sql) initializes the
`taxigo` schema in a fresh PostgreSQL 17/PostGIS development volume. Docker runs
the script only on the first initialization of a new volume. Apply future schema
changes as ordered migrations. Do not initialize a populated database blindly.

The schema covers identity, passenger and driver profiles, vehicles and
documents, geographic service zones and driver positions, rides and status
history, payments and wallets, ratings and notifications, promo codes,
support tickets and admin roles and audit logs. Money uses currency plus integer
minor units. Positions and boundaries use SRID 4326 geography.

Unique request keys and partial indexes prevent duplicate active rides, and
payment and wallet idempotency keys protect against repeated writes. The schema
defines the ride states and relationship constraints. Phase 3 will enforce allowed
transition edges and write state history within the application transaction.
Location authorization, retention and deletion policies are design work for
later modules, before any real data is collected.

`infra/database/verify.sql` exercises PostGIS and duplicate ride protections
inside a rolled-back transaction. Run it with the command in [SETUP](../SETUP.md).
