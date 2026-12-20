# `reconciliation-worker`

**Role in Hexagonal Architecture:** Autonomous background worker making reconciliation and drift handling a first-class process.

## Planned Responsibilities (Phase 3)

- **Domain (Hexagon Core):** Reconciliation matching rules, discrepancy/drift classification, and compensation trigger decisions.
- **Inbound Ports / Adapters:** Short batch scheduler (`<= 5 min` target window) and Kafka consumer for pending/settlement events.
- **Outbound Ports / Adapters:** Simulated external provider status/statement client, `ledger-api` query/reversal client, and MongoDB reconciliation/drift store.

> Status: Skeleton only (Milestone 0). No business code implemented yet.
