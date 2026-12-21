# `client-bff`

**Stack:** **NestJS (TypeScript / Node.js)** authenticated against **Keycloak (OAuth2 / OIDC)**.

**Role in Hexagonal Architecture:** Customer-facing Backend-for-Frontend serving **exclusively** `client-app` (`customer` role only — eliminates confused-deputy risk with operator APIs).

## Planned Responsibilities

- **Edge Security (Keycloak):** Validates `customer` JWTs via locally cached **JWKS**; uses its **dedicated** M2M `client-bff` service account (`payments:write`, `ledger:read`, `profiles:read`) cached in **local memory** with short proactive refresh cycles.
- **No Operator Access:** Never holds `config:write` or `reconciliation:read` scopes.
- **Header Propagation & Error Contract:** Forwards `Idempotency-Key`, `correlationId`, and `causationId`; shapes responses per [`contracts/openapi/client-bff.yaml`](../../../contracts/openapi/client-bff.yaml) and RFC 9457 (`Problem Details`).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
