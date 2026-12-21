# Architecture Decision Records (ADRs) Index

Versioned records of significant architectural decisions in **`fintech-core-lab`**.
Use [`../templates/adr-template.md`](../templates/adr-template.md) to author new ADRs.

| ID | Title | Status | Date |
| :--- | :--- | :--- | :--- |
| [ADR-0001](ADR-0001-double-entry-ledger.md) | Adopt immutable append-only double-entry ledger | `Accepted` | 2026-12-20 |
| [ADR-0002](ADR-0002-transactional-outbox-and-messaging-boundary.md) | Transactional Outbox pattern and messaging boundary (Kafka vs. LocalStack) | `Accepted` | 2026-12-20 |
| [ADR-0003](ADR-0003-logical-db-isolation-and-edge-auth.md) | Logical database-per-service isolation and edge/M2M auth model | `Accepted` | 2026-12-20 |
| [ADR-0004](ADR-0004-concurrency-guard-and-pii-separation.md) | Concurrency guard (double-spend) and PII separation in immutable stores | `Accepted` | 2026-12-20 |
| [ADR-0005](ADR-0005-polyglot-persistence-postgres-and-mongodb.md) | Polyglot persistence: PostgreSQL 17 for financial core, MongoDB 8.0 for flexible documents | `Accepted` | 2026-12-21 |
