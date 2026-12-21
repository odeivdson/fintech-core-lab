# `infra/api-gateway`

Edge **API Gateway** sitting in front of `client-bff` and `backoffice-bff`. **No client traffic reaches BFFs or internal services directly.**

## Planned Responsibilities

- **Rate Limiting (backed by Redis):** Enforces per-client / per-IP / per-route quotas (returning `429 Too Many Requests` with `Retry-After` and RFC 9457 `RATE_LIMIT_EXCEEDED`).
- **Routing:**
  - `/api/client/*` → `client-bff` (`customer` edge)
  - `/api/backoffice/*` → `backoffice-bff` (`operator` edge)
- **Edge Hardening:** Request-size limits, CORS, bounded upstream timeouts, TLS termination (in non-local environments), and `X-Correlation-Id` injection/propagation.
- **Defense in Depth:** Complements (does not replace) JWT/JWKS validation and role guards inside each NestJS BFF.

> Status: Skeleton only (Milestone 0). Technology choice (e.g., YARP, Kong, Envoy, or NGINX) will be wired into `infra/docker-compose.yml` during Phase 2.
