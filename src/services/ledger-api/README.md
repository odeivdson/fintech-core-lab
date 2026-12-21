# `ledger-api`

**Role in Hexagonal Architecture:** Core accounting service and guardian of the immutable append-only double-entry ledger ([ADR-0001](../../../docs/01-adrs/ADR-0001-double-entry-ledger.md)).

## Planned Responsibilities (Phase 1)

- **Domain (Hexagon Core):** `JournalEntry`, `Posting`, currency/minor-unit value objects, and zero-sum balance validation (`INV-01`, `INV-03`, `INV-06`).
- **Inbound Ports / Adapters:** HTTP API endpoints to append journal entries, execute compensating reversals, and query entries/balances.
- **Outbound Ports / Adapters:** Append-only **PostgreSQL 17** repository (`ledger_db`, `INV-02`, DB-enforced ACID + `account_guards` + `outbox_messages` — [ADR-0005](../../../docs/01-adrs/ADR-0005-polyglot-persistence-postgres-and-mongodb.md)) and Kafka event publisher (`ledger.events`).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
