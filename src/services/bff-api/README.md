# `bff-api`

**Stack:** **NestJS (TypeScript / Node.js)** authenticated against **Keycloak (OAuth2 / OIDC)**.

**Role in Hexagonal Architecture:** Backend-for-Frontend (edge aggregation layer) shielding internal .NET services from UI clients and shaping responses for `client-app` and `backoffice-web`.

## Planned Responsibilities

- **Edge Security (Keycloak):** Validates customer/operator JWTs issued by Keycloak via locally cached **JWKS** (`customer` / `operator` roles), acquires M2M `service` tokens via Client Credentials cached in **local memory** with short proactive refresh cycles (single-flight refresh before expiry), propagates `correlationId` / `causationId`, and forwards `Idempotency-Key` headers end to end.
- **Aggregation & Shaping:** Composes calls to `payment-orchestrator`, `ledger-api`, `config-api`, `auth-api` (profiles), and `reconciliation-worker` (Read API) into UI-friendly contracts matching [`contracts/openapi/bff-api.yaml`](../../../contracts/openapi/bff-api.yaml).
- **Resilience:** Bounded timeouts, rate limiting, and RFC 9457 (`Problem Details`) error mapping including `UNKNOWN_PENDING_RECONCILIATION` (`202 Accepted` + `Retry-After`).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
