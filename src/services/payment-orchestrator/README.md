# `payment-orchestrator`

**Role in Hexagonal Architecture:** Application orchestrator for transfer workflows, end-to-end idempotency, resilience policies, and ambiguous-state handling.

## Planned Responsibilities (Phase 2)

- **Domain (Hexagon Core):** Transfer aggregate and explicit state machine (`INITIATED` → `RESERVED` → `SUBMITTED` → `SETTLED` / `FAILED` / `REVERSED` / `UNKNOWN_PENDING_RECONCILIATION`).
- **Inbound Ports / Adapters:** HTTP API accepting transfers with required `Idempotency-Key` header.
- **Outbound Ports / Adapters:** Fast Redis lookup + durable **PostgreSQL 17** state (`payments_db` — [ADR-0005](../../../docs/01-adrs/ADR-0005-polyglot-persistence-postgres-and-mongodb.md)), `ledger-api` client, simulated external provider client (bounded timeout, retry, Circuit Breaker), and Kafka producer (via Outbox, including DLQ routing).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
