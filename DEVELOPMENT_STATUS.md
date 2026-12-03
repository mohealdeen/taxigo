# Development status

## Phase 1 — Foundation

| Area | Implemented | Boundary |
| --- | --- | --- |
| Passenger | Navigation, onboarding, access forms, destination search, vehicle selection, demo quote and trip history | Session-local only, with an illustrative route and fare |
| Driver | Navigation, onboarding, access forms, availability, accept/decline, trip completion and earnings | Session-local fixture requests and earnings |
| Admin | Responsive KPIs, chart, service-zone map, searchable and filterable rides, detail dialog, API refresh | Read-only synthetic data with a labeled offline fallback |
| API | NestJS, liveness, dependency readiness, simulation overview and OpenAPI | No real authentication or ride writes |
| Data | PostGIS and Redis in Compose, initial SQL schema, integrity checks | No production migrations or persistence of demo actions |
| QA | Flutter unit/widget tests, Nest HTTP tests, SQL checks, GitHub Actions | Native mobile builds require appropriate toolchains |

The work uses English and Arabic interfaces with LTR/RTL, locally bundled fonts
and theme switching. The sample access forms do not store passwords. Demo
history and preferences reset when the app is restarted or the page is reloaded.

Phase 2 begins only after explicit approval.
