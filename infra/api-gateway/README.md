# `infra/api-gateway` (Kong Gateway — DB-less)

Edge **Kong Gateway (DB-less declarative mode)** sitting in front of `client-bff` and `backoffice-bff`. No custom gateway application code is required; routes and plugins are declared in [`kong.yml`](kong.yml).

## Configured Plugins & Routes

- **Routes:**
  - `/api/client/*` → `client-bff` (`http://host.docker.internal:3100`, `60 req/min` Redis-backed rate limit, `1 MB` payload cap)
  - `/api/backoffice/*` → `backoffice-bff` (`http://host.docker.internal:3200`, `120 req/min` Redis-backed rate limit, `2 MB` payload cap)
- **Global plugin:** `correlation-id` (`X-Correlation-Id` injected and echoed downstream).
- **Rate limiting:** Uses `policy: redis` backed by the `redis` container in `infra/docker-compose.yml` (`429 Too Many Requests` + `Retry-After` / rate-limit headers).
- **Defense in depth:** Kong complements (does not replace) Keycloak JWT/JWKS validation and role guards inside each NestJS BFF.
