# Local development

Install Git, Node.js 24 and npm, Flutter 3.41.9 with Dart 3.11.5, and a Chromium
browser. Docker with Compose is required only for the data services. Android
and iOS require their standard Flutter toolchains.

From the repository root:

```sh
npm ci
npm run dev -w @taxigo/api
```

Open another terminal for the operations dashboard:

```sh
npm run dev -w @taxigo/admin
```

The development dashboard is at `http://localhost:3000`. The API listens at
`http://127.0.0.1:4000`. Set `TAXIGO_API_BASE_URL` using
`apps/admin/.env.example` if you run the API at a different address.

Use a separate terminal for each Flutter project:

```sh
cd taxigo
flutter pub get --enforce-lockfile
flutter run -d web-server --no-web-resources-cdn --web-port 3001
```

```sh
cd apps/driver
flutter pub get --enforce-lockfile
flutter run -d web-server --no-web-resources-cdn --web-port 3002
```

The mobile apps can run without the API. Open Account to choose onboarding,
login or signup. Use a sample email such as `rider@example.com` and any example
password of at least eight characters. These forms only validate input and open
an in-memory demo session. There are no provisioned accounts or credentials.
Use language and theme controls in the application header.

## Run PostgreSQL and Redis

Copy `.env.example` to `.env` and fill in `POSTGRES_PASSWORD` with a generated
local value. To enable API infrastructure readiness checks, also fill in
`DATABASE_URL` and `REDIS_URL`. URL-encode the database password when used in
the URL. Start or restart the API after changing the file.

```sh
docker compose up -d --wait
docker compose exec -T postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < infra/database/verify.sql
docker compose exec -T redis redis-cli ping
curl -fsS http://127.0.0.1:4000/v1/ready
```

## Validation

```sh
npm run typecheck
npm test
npm run build
```

In each of `taxigo`, `apps/driver` and `packages/taxigo_ui`:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
```

Run `flutter pub get` in the shared Flutter package before its checks. Build a
web release from either app using
`flutter build web --no-pub --no-web-resources-cdn`. In a cloud sandbox with a
read-only home directory, export `CI=true` and point
`ANALYZER_STATE_LOCATION_OVERRIDE`, `PUB_CACHE` and `XDG_CONFIG_HOME` at writable
workspace directories.

For Android, run the **TaxiGo validation** GitHub Actions workflow manually
with **Build debuggable development APKs** enabled. When both Android jobs
succeed, the run's **Artifacts** section provides a passenger and a driver APK.
The workflow does not produce a signed production release.

## Portable Windows web demo

The **TaxiGo Windows web demo** GitHub Actions workflow compiles all three web
applications, builds the loopback-only portable server for Windows x64 and
ARM64, and verifies the extracted archive on Windows before uploading
`TaxiGo-Web-Demo.zip`. Extract the ZIP and open `START-TAXIGO.bat`. The archive
includes Arabic instructions, sample sign-in details, and the simulated admin
feed. Chrome is the only application needed on the laptop.
