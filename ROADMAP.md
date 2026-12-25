# Development roadmap

| Phase | Scope |
| --- | --- |
| 1 — Foundation | Monorepo, bilingual interfaces, simulation, database bootstrap, tests and CI |
| 2 — Authentication and users | Real sessions, role authorization, profiles, driver verification and admin access |
| 3 — Core ride-hailing | GPS/maps provider, search, estimates, matching and transactional ride lifecycle |
| 4 — Real time | Ride events, tracking, reconnecting WebSockets and notifications |
| 5 — Business operations | Payments, accounts, commissions, earnings and support tools |
| 6 — Optimization | Deterministic baselines before validated model-based optimization |
| 7 — Production readiness | Security, performance, accessibility, monitoring and release verification |

Recommended Phase 2 entry point is the identity and authorization contract, with
API integration tests for registration, sign-in, session renewal and role
boundaries before wiring the two mobile apps and admin.
