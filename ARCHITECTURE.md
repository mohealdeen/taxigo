# TaxiGo architecture

## Workspace

The repository is a monorepo. The original Flutter scaffold at `taxigo/` is the
passenger app to preserve existing platform projects, checkout history and cloud
setup. The driver Flutter app has separate Android, iOS and web targets. Both use
GoRouter, Riverpod, feature-owned typed state and a shared Flutter package. The
shared package owns the brand, themes, Arabic and English localization, map
illustration, onboarding and local access forms. Trip and shift state are local
to each app instance.

The responsive admin app uses Next.js, TypeScript, Tailwind and CSS design tokens.
A same-origin Next.js route requests the NestJS simulation overview. An explicitly
labeled local fixture supports offline exploration. Dashboard navigation,
filters, map zone selection and read-only ride details are interactive. The NestJS
service intentionally separates liveness, infrastructure readiness and synthetic
fixtures. No platform submits or persists simulated rides to the database.

## Infrastructure and boundaries

PostgreSQL 17 with PostGIS and Redis 7 are local Docker Compose services.
PostgreSQL enforces core relationships, uniqueness and geospatial column types.
NestJS uses parameter-free readiness probes with the official PostgreSQL and Redis
clients. The initial schema is versioned SQL so PostGIS types, partial indexes and
constraints remain explicit. Prisma can be reconsidered with the first persisted
domain modules. No production deployment is part of this phase.

The API listens on loopback by default. Synthetic data routes and interactive
OpenAPI are disabled in production mode. All fixtures are fictional and contain
no real personal or location data. The Next.js dashboard is a development UI,
with no privileged actions, and needs authenticated access before any deployment
that handles real data.

At Phase 2, introduce API-owned identity, role enforcement and secure session
lifecycle. At Phase 3, define provider interfaces alongside the real GPS, routing
and ride repositories, and enforce state transitions transactionally in the
backend before wiring platform clients.

## Visual assets

The TaxiGo route-arrow brand mark, fictional map drawings and illustration
layout are original to this project. The onboarding photograph is generated.
Inter and Noto Sans Arabic are bundled from Google Fonts revision
`659809eda7ec80537c26fcc286990c183a71dab0` under the SIL Open Font License.
License texts are in [the fonts directory](packages/taxigo_ui/assets/fonts).
