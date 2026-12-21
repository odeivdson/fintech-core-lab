# ADR-0003: Logical Database-per-Service Isolation and Edge/M2M Auth Model

- **Status:** `Accepted`
- **Date:** 2026-12-20
- **Authors / Owners:** `fintech-core-lab` Architecture

## Context

`fintech-core-lab` hosts multiple backend services (`ledger-api`, `payment-orchestrator`, `reconciliation-worker`, `auth-api`, `config-api`, `client-bff`, `backoffice-bff`) plus two frontend apps (`client-app`, `backoffice-web`).

Sharing a single database schema/namespace across services creates the *shared database anti-pattern* and weakens service boundaries. Likewise, exposing internal services directly to UI apps couples clients to internal schemas and auth policies.

## Decision

1. **Logical Database-per-Service (polyglot per `ADR-0005`):** Each stateful service owns an exclusive logical database (PostgreSQL 17 for financial core; MongoDB 8.0 for flexible documents):
   - `ledger-api` → `ledger_db`
   - `payment-orchestrator` → `payments_db`
   - `reconciliation-worker` → `reconciliation_db`
   - `config-api` → `config_db`
   - `auth-api` → `auth_db`
   - `notification-worker` → `notifications_db`
   Cross-service reads/writes directly against another service's database are **prohibited**. All cross-service access goes through HTTP APIs or Kafka events.
2. **Edge BFF + Centralized Keycloak OAuth2/OIDC Auth with Local Token Caching:**
   - **Keycloak** (realm `fintech-core-lab`, `infra/keycloak/realm-export.json`) is the single authentication source for both human accounts (`customer` / `operator` via Authorization Code + PKCE) and M2M `service` accounts (Client Credentials flow).
   - **API Gateway (Kong DB-less) → Split Edge BFFs:** All external traffic from `client-app` and `backoffice-web` must pass through **Kong 3.9** (`infra/api-gateway/kong.yml`), which enforces **Redis-backed rate limiting** (`429 Too Many Requests` + `Retry-After`), request-size limits, and `X-Correlation-Id` propagation before routing to:
     - `client-bff` (**NestJS**, `customer` role only) for `client-app`;
     - `backoffice-bff` (**NestJS**, `operator` role only) for `backoffice-web`.
     Each BFF validates JWTs via locally cached **JWKS** and holds **only** the least-privilege M2M scopes for its audience — eliminating confused-deputy risk between customer and operator APIs.
   - **Service → Service (M2M — dedicated per-service auth):** Every service owns a **dedicated** Keycloak `service_account` client (`clientId` + credentials — **no shared service accounts**) with least-privilege scopes/audiences for the specific downstream APIs it calls (e.g., `ledger:write`, `ledger:read`, `config:read`, `payments:write`, `reconciliation:read`). Calling services must never reuse or forward an unrelated client's credentials.
   - **In-memory token caching & short refresh cycle:** Each service caches its own M2M access token in **local memory** (never calling Keycloak per request), uses a single-flight guard against concurrent refresh stampedes, and proactively refreshes before expiry on a short lifetime cycle (e.g., refresh at ~80% of `expires_in` or when remaining TTL is low). On `401`, it performs one forced refresh before failing.
   - **Trade-off accepted:** Keeping M2M tokens short-lived and in-memory eliminates per-call Keycloak latency and Redis dependency; revocation propagation takes up to the token's short TTL.
   - `auth-api` acts strictly as the **profile & identity-audit adapter** isolating mutable PII in `auth_db` (`INV-10` / `ADR-0004`) — it does **not** reimplement custom password or JWT signing.
3. **`reconciliation-worker` Read API:** `reconciliation-worker` exposes lightweight read-only HTTP endpoints for reconciliation runs and drift views consumed by `backoffice-bff` (never sharing `reconciliation_db`).

## Alternatives Considered

| Alternative | Pros | Cons | Reason Rejected |
| :--- | :--- | :--- | :--- |
| Dedicated DB container per service | Strict physical isolation. | Heavy local RAM/CPU overhead (6+ DB instances on a laptop). | Overkill for local lab hardware; logical DBs preserve boundaries cheaply. |
| Single shared database | Simplest connection string. | Cross-service coupling; violates Hexagonal and DDD boundaries. | Shared database anti-pattern. |
| Logical DB-per-service + BFF/M2M auth | Clear ownership with light local footprint; realistic edge security. | Discipline needed to enforce no cross-DB queries. | **Chosen option.** |

## Consequences

### Positive
- Clean service ownership and straightforward future migration to separate physical clusters.
- UIs stay decoupled from internal APIs and service-to-service tokens.

### Negative / Costs
- Requires separate connection/database configuration per service and HTTP/event contracts for read views.

### Risks and Mitigations
- **Risk:** Developer accidentally queries another service's DB on a shared local DB container. **Mitigation:** Enforce per-DB configuration in code review and integration tests (`TD-002` covers adding per-DB credentials outside local dev).

## Review Trigger

Revisit when moving to a shared/staging environment (separate DB users/roles per DB or managed cluster isolation) or hardening Keycloak beyond `start-dev` mode (`TD-002`).
