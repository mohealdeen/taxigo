# TaxiGo

TaxiGo is a bilingual ride-hailing development workspace with distinct passenger,
driver and operations experiences. Phase 1 establishes the product foundation.
Every location, ride, fare, KPI and account in the demo is simulated.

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

The dashboard is an unauthenticated, local development surface. Use sample
credentials in the mobile forms. Phase 2 introduces real authentication and
authorization. Never expose the development environment to untrusted users.
