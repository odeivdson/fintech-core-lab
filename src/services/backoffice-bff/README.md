# `backoffice-bff`

**Stack:** **NestJS (TypeScript / Node.js)** authenticated against **Keycloak (OAuth2 / OIDC)**.

**Role in Hexagonal Architecture:** Operator-facing Backend-for-Frontend serving **exclusively** `backoffice-web` (`operator` role only — isolated from customer transfer submission endpoints).

## Planned Responsibilities

- **Edge Security (Keycloak):** Validates `operator` JWTs via locally cached **JWKS**; uses its **dedicated** M2M `backoffice-bff` service account (`config:read`, `config:write`, `reconciliation:read`, `ledger:read`, `profiles:read`) cached in **local memory** with short proactive refresh cycles.
- **No Customer Transfer Execution:** Never holds `payments:write` scope.
- **Aggregation & Audit:** Composes operator views for parameters (`config-api`), reconciliation/drift (`reconciliation-worker` Read API), and ledger queries (`ledger-api`), propagating `correlationId` / `causationId`.

> Status: Skeleton only (Milestone 0). No business code implemented yet.
