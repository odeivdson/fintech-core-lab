# ADR-0005: Polyglot Persistence — PostgreSQL 17 for Financial Core, MongoDB 8.0 for Flexible Documents

- **Status:** `Accepted`
- **Date:** 2026-12-21
- **Authors / Owners:** `fintech-core-lab` Architecture

## Context

Initially (`ADR-0003`), all stateful services used logical databases inside a single **MongoDB 8.0** instance. During Milestone 0 review, we identified critical friction between MongoDB standalone semantics and the strict invariants of the financial core:

1. **Multi-record ACID transactions:** Posting a `Journal Entry`, updating `account_guards` (`INV-09`), and inserting an `outbox_messages` row (`ADR-0002`) must happen atomically. Standalone MongoDB does **not** support multi-document transactions without configuring a replica set.
2. **Database-enforced immutability (`INV-02`):** PostgreSQL supports `REVOKE UPDATE, DELETE`, append-only triggers, `CHECK (amount_minor_units > 0)`, `UNIQUE (idempotency_key)`, and foreign keys (`reverses_journal_entry_id`) directly at the storage layer.
3. **Audit & reconciliation queries:** Exact integer/decimal math, `SUM`/`GROUP BY`, window functions, and monotonic `watermarkSequence` scans (`balance-snapshots.md`) are simpler and less error-prone in SQL.

Meanwhile, document-oriented workloads (`config_db`, `reconciliation_db`, `notifications_db`, `auth_db`) genuinely benefit from flexible JSON schemas.

## Decision

We adopt **polyglot persistence** with strict ownership boundaries:

| Engine | Logical Databases | Services | Rationale |
| :--- | :--- | :--- | :--- |
| **PostgreSQL 17** | `ledger_db`, `payments_db` | `ledger-api`, `payment-orchestrator` | Strict ACID transactions, DB-level append-only immutability, FKs, `CHECK`/`UNIQUE` constraints, and SQL auditing. |
| **MongoDB 8.0** | `config_db`, `reconciliation_db`, `notifications_db`, `auth_db` | `config-api`, `reconciliation-worker`, `notification-worker`, `auth-api` | Flexible versioned documents, heterogeneous provider payloads, delivery logs, and isolated profile records. |
| **Redis 7.4** | — | Kong, `payment-orchestrator`, `config-api`, `auth-api` | Ephemeral rate limits, fast idempotency cache, config cache, and revocation cache. |

Logical database-per-service isolation (`ADR-0003`) remains strictly enforced on **both** PostgreSQL and MongoDB — zero cross-service DB queries.

## Alternatives Considered

| Alternative | Pros | Cons | Reason Rejected |
| :--- | :--- | :--- | :--- |
| Keep MongoDB for everything (with `--replSet`) | Single primary DB engine. | Extra replica-set complexity locally; weaker DB-enforced immutability and no FKs for double-entry accounting. | Higher risk of subtle accounting integrity gaps. |
| Move everything to PostgreSQL | Single primary DB engine with strong ACID. | Less natural fit for heterogeneous provider drift payloads (though `jsonb` works). | Polyglot split cleanly demonstrates storage-engine selection trade-offs for ARB. |
| PostgreSQL 17 (core) + MongoDB 8.0 (flexible docs) | Right tool per workload; strong DB guardrails where money moves. | Two database engines to run and operate locally. | **Chosen option.** |

## Consequences

### Positive
- Native multi-row ACID transactions for `JournalEntry` + `account_guards` + `outbox_messages` without replica-set gymnastics.
- Hard storage-level enforcement of `INV-01`, `INV-02`, `INV-03`, `INV-04`, and `INV-09`.

### Negative / Costs
- Adds one more container (`postgres:17-alpine`) and two DB drivers/migration toolchains to maintain in the repo.

### Risks and Mitigations
- **Risk:** Schema drift or operational overhead from running two DB engines. **Mitigation:** Keep PostgreSQL migrations strictly versioned per service (`ledger_db`, `payments_db`) and document clear ownership boundaries (`ADR-0003`).

## Review Trigger

Revisit if operating two database engines becomes disproportionate for the workload (evaluate consolidating onto PostgreSQL with `jsonb` for the remaining services).
