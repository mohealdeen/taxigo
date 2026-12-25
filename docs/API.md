# API foundation

Run the NestJS service from the repository root with `npm run dev -w @taxigo/api`.
The default base is `http://127.0.0.1:4000`.

| Method and path | Result |
| --- | --- |
| GET `/v1/health` | HTTP 200 process liveness |
| GET `/v1/ready` | HTTP 200 for available or unconfigured dependencies. HTTP 503 when a configured dependency fails |
| GET `/v1/demo/overview` | Labeled synthetic KPIs, activity, rides and zones |
| GET `/docs`, `/docs-json` | Interactive and machine-readable OpenAPI |

Simulation and OpenAPI are disabled when `TAXIGO_DEMO_ENABLED=false`, and
unconditionally disabled when `NODE_ENV=production`. Admin uses a server-side
same-origin proxy at `/api/overview`. It shows a local synthetic dataset with
an explicit warning when the API is unavailable. The phase exposes no rider
identity, writes, credentials or sensitive locations.
