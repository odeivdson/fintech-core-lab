# `ledger-api`

**Role in Hexagonal Architecture:** Core accounting service and guardian of the immutable append-only double-entry ledger ([ADR-0001](../../../docs/01-adrs/ADR-0001-double-entry-ledger.md)).

## Planned Responsibilities (Phase 1)

- **Domain (Hexagon Core):** `JournalEntry`, `Posting`, currency/minor-unit value objects, and zero-sum balance validation (`INV-01`, `INV-03`, `INV-06`).
- **Inbound Ports / Adapters:** HTTP API endpoints to append journal entries, execute compensating reversals, and query entries/balances.
- **Outbound Ports / Adapters:** Append-only MongoDB repository (`INV-02`) and Kafka event publisher (`ledger.journal_entry.posted`).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
