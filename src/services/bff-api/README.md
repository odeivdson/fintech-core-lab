# `bff-api`

**Role in Hexagonal Architecture:** Backend-for-Frontend (edge aggregation layer) shielding internal services from UI clients and shaping responses for `client-app` and `backoffice-web`.

## Planned Responsibilities

- **Edge Security:** Validates bearer tokens issued by `auth-api`, propagates `correlationId` / `causationId`, and forwards `Idempotency-Key` headers end to end.
- **Aggregation & Shaping:** Composes calls to `payment-orchestrator`, `ledger-api`, `config-api`, and `reconciliation-worker` into UI-friendly contracts without leaking internal schemas.
- **Resilience:** Bounded timeouts, rate limiting, and explicit error mapping (including `UNKNOWN_PENDING_RECONCILIATION` status surfacing).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
