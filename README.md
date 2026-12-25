# TaxiGo

TaxiGo is a bilingual ride-hailing development workspace with distinct passenger,
driver and operations experiences. Phase 1 establishes the product foundation.
The Flutter passenger prototype lets someone select a pickup, search for a destination,
compare vehicles and follow a simulated trip. It supports Arabic and English.
Every location, ride, fare, KPI and account in the demo is simulated.

**Status:** Phase 1 development prototype, not a launched taxi service. See
[pull request #1](https://github.com/mohealdeen/taxigo/pull/1) for the integration and validation history.

## Passenger preview

Original Chromium test captures from [revision `63c9344`](https://github.com/mohealdeen/taxigo/commit/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64). All displayed rides, fares and driver details are simulated.

<p align="center">
  <img src="https://raw.githubusercontent.com/mohealdeen/taxigo/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/04-01-home.webp" alt="Arabic passenger home" width="205">
  <img src="https://raw.githubusercontent.com/mohealdeen/taxigo/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/09-05-route-vehicles.webp" alt="Vehicle selection" width="205">
  <img src="https://raw.githubusercontent.com/mohealdeen/taxigo/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/16-13-in-progress.webp" alt="Simulated trip progress" width="205">
</p>

[Full screenshot gallery](https://github.com/mohealdeen/taxigo/blob/63c93445bf09f5ed7ce9948ec1c955e9d06b8a64/docs/passenger-preview/README.md)

| Project | Location | Development |
| --- | --- | --- |
| Passenger | [taxigo](taxigo) | Flutter map and booking demo, port 3001 |
| Driver | [apps/driver](apps/driver) | Flutter shift and request demo, port 3002 |
| Operations | [apps/admin](apps/admin) | Next.js read-only dashboard, port 3000 |
| API | [apps/api](apps/api) | NestJS health and simulation API, port 4000 |
| Shared Flutter UI | [packages/taxigo_ui](packages/taxigo_ui) | Brand, typography, maps, localization and access screens |
| Development data | [packages/demo-data](packages/demo-data) | Synthetic operations feed shared by the API and dashboard |
| Data infrastructure | [infra/database](infra/database) | Initial PostgreSQL/PostGIS schema and verification |

- [Local setup and run commands](SETUP.md)
- [Architecture](ARCHITECTURE.md)
- [Development status](DEVELOPMENT_STATUS.md)
- [Roadmap](ROADMAP.md)
- [API](docs/API.md) and [database](docs/DATABASE.md)
- [Changelog](CHANGELOG.md)

## Run the passenger app

Install Git, Flutter 3.41.9 and Chrome. From an empty working directory:

```powershell
git clone https://github.com/mohealdeen/taxigo.git
cd taxigo/taxigo
flutter pub get --enforce-lockfile
flutter run -d chrome --web-port 7350
```

If reviewing the original Phase 1 development branch before integration, clone with
`--branch feat/phase-1-foundation --single-branch`. The app uses local demo assets
and simulation, so it does not require a live dispatch backend.
See the [passenger app instructions](taxigo/README.md) for configuration and map limitations.

## Technologies and checks

Flutter, Dart, Riverpod, Flutter Map and GoRouter. The Phase 1 workspace also
contains a driver prototype, shared UI and an operations dashboard/API foundation.

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub --no-web-resources-cdn
```

The [Phase 1 PR](https://github.com/mohealdeen/taxigo/pull/1) records analysis,
unit/widget tests, web builds and browser checks, including Arabic mobile layouts
and the booking lifecycle. Check [GitHub Actions](https://github.com/mohealdeen/taxigo/actions)
for results on the relevant revision.

## Limits

Matching, tracking, fares, payments, driver identity and accounts are simulated.
Real dispatch, production authentication and payments are separate work.
There is no live AI integration in this prototype. The dashboard is an unauthenticated,
local development surface. Use sample credentials in the mobile forms. Phase 2
introduces real authentication and authorization. Never expose the development
environment to untrusted users.

Developed by Mohe Aldeen Abo Harb.
