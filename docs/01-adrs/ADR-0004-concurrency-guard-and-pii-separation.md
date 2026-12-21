# ADR-0004: Concurrency Guard (Double-Spend) and PII Separation in Immutable Stores

- **Status:** `Accepted`
- **Date:** 2026-12-20
- **Authors / Owners:** `fintech-core-lab` Architecture

## Context

Two subtle risks remain even with an immutable double-entry ledger (`ADR-0001`) and `idempotencyKey` deduplication (`INV-04`):

1. **Double-spend across distinct keys:** Two concurrent transfers with **different** keys (`K1` and `K2`) debiting the same `LIABILITY` account with balance `100` can both read `100` and commit `-100`, leaving the account at `-100` (violating balance integrity).
2. **Privacy vs. immutability conflict:** Append-only ledgers, Kafka topics, and Elasticsearch logs cannot easily execute row-level `DELETE` requests for privacy erasure (*Right to Erasure* / LGPD / GDPR) without breaking auditability or replay.

## Decision

1. **Optimistic Concurrency Guard (`INV-09`):**
   - Each restricted account (`LIABILITY`, `FEE`) maintains a lightweight mutable **balance guard / version document** (`account_guards` in `ledger_db`) storing `availableMinorUnits` and `version`.
   - Every debit against a restricted account executes inside an atomic **PostgreSQL 17** transaction (`ledger_db`, per `ADR-0005`) alongside the append-only `Journal Entry` insertion, using a conditional update (`version = expected_version AND available_minor_units >= debit_amount`).
   - On version mismatch, the caller retries within a bounded budget; on insufficient funds, the command is rejected without mutating the ledger.
   - Note: `account_guards` is **never** the accounting source of truth — it is a concurrency serialization lock that can always be rebuilt from the append-only ledger (`INV-08`).
2. **Zero Raw PII in Immutable Stores (`INV-10`):**
   - `ledger_db`, Kafka events, DLQ payloads, and Elasticsearch/Kibana logs store **only opaque identifiers** (`accountId`, `principalId`, `transferId`, `correlationId`).
   - Any mutable personal profile data lives exclusively in an isolated, deletable store (`auth_db` profile records) — enabling erasure by removing/anonymizing the mapping while keeping financial history intact and auditable.

## Alternatives Considered

| Alternative | Pros | Cons | Reason Rejected |
| :--- | :--- | :--- | :--- |
| Rely only on `idempotencyKey` | Simpler writes. | Fails to stop concurrent distinct keys (`K1`, `K2`) from overdrawing an account. | Leaves a classic double-spend bug open. |
| Global distributed lock in Redis | Fast coordination. | Redis failover or TTL expiry can break mutual exclusion. | Not strong enough as the sole financial correctness guard. |
| Store customer names/emails in ledger/events | Easier debugging in logs. | Violates privacy erasure requirements and leaks PII into immutable logs/DLQ. | High compliance and security risk. |
| Atomic DB `account_guards` + opaque IDs | Strong double-spend protection; clean privacy separation. | Small contention on hot accounts; requires profile lookup when displaying names in UI. | **Chosen option.** |

## Consequences

### Positive
- Prevents negative balances on restricted accounts even under parallel bursts with distinct keys.
- Preserves strict immutability and replayability while remaining compatible with privacy erasure concepts.

### Negative / Costs
- Hot-account contention under extreme single-account throughput (requires bounded retry with jitter).
- Operators investigating logs correlate via opaque IDs instead of customer emails/names.

### Risks and Mitigations
- **Risk:** `account_guards` drifts from ledger sum after a bug or manual intervention. **Mitigation:** Reconcile guard balance against ledger sum and rebuild via `INV-08` verification tests.

## Review Trigger

Revisit if single hot-account contention exceeds `p99` SLOs (evaluate sharded sub-accounts or serialized command queues) or if real personal data processing is ever introduced.
