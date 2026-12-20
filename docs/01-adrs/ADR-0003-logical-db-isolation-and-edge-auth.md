# ADR-0003: Logical Database-per-Service Isolation and Edge/M2M Auth Model

- **Status:** `Accepted`
- **Date:** 2026-12-20
- **Authors / Owners:** `fintech-core-lab` Architecture

## Context

`fintech-core-lab` hosts multiple backend services (`ledger-api`, `payment-orchestrator`, `reconciliation-worker`, `auth-api`, `config-api`, `bff-api`) plus two frontend apps (`client-app`, `backoffice-web`).

Sharing a single MongoDB database/collection namespace across services creates the *shared database anti-pattern* and weakens service boundaries. Likewise, exposing internal services directly to UI apps couples clients to internal schemas and auth policies.

## Decision

1. **Logical Database-per-Service (on shared local MongoDB container):** Each stateful service owns an exclusive logical MongoDB database:
   - `ledger-api` → `ledger_db`
   - `payment-orchestrator` → `payments_db`
   - `reconciliation-worker` → `reconciliation_db`
   - `config-api` → `config_db`
   - `auth-api` → `auth_db`
   Cross-service reads/writes directly against another service's database are **prohibited**. All cross-service access goes through HTTP APIs or Kafka events.
2. **Edge BFF + Centralized Human/M2M Auth:**
   - `client-app` and `backoffice-web` authenticate against `auth-api` (`USER` / `OPERATOR` principals) and talk **exclusively** to `bff-api`.
   - Internal service-to-service calls use `SERVICE_ACCOUNT` tokens issued by `auth-api` (lab-grade simulation tracked under `TD-003`).
3. **`reconciliation-worker` Read API:** `reconciliation-worker` exposes lightweight read-only HTTP endpoints for reconciliation runs and drift views consumed by `bff-api` (never sharing `reconciliation_db`).

## Alternatives Considered

| Alternative | Pros | Cons | Reason Rejected |
| :--- | :--- | :--- | :--- |
| Dedicated MongoDB container per service | Strict physical isolation. | Heavy local RAM/CPU overhead (5 Mongo instances on a laptop). | Overkill for local lab hardware; logical DBs preserve boundaries cheaply. |
| Single shared MongoDB database | Simplest connection string. | Cross-service coupling; violates Hexagonal and DDD boundaries. | Shared database anti-pattern. |
| Logical DB-per-service + BFF/M2M auth | Clear ownership with light local footprint; realistic edge security. | Discipline needed to enforce no cross-DB queries. | **Chosen option.** |

## Consequences

### Positive
- Clean service ownership and straightforward future migration to separate physical clusters.
- UIs stay decoupled from internal APIs and service-to-service tokens.

### Negative / Costs
- Requires separate connection/database configuration per service and HTTP/event contracts for read views.

### Risks and Mitigations
- **Risk:** Developer accidentally queries another service's DB on the shared MongoDB instance. **Mitigation:** Enforce per-DB configuration in code review and integration tests (`TD-002` covers adding per-DB credentials outside local dev).

## Review Trigger

Revisit when moving to a shared/staging environment (separate MongoDB users/roles per DB or managed cluster isolation) or replacing lab `auth-api` with a production IdP (`TD-003`).
