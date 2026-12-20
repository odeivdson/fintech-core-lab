# ADR-0001: Adopt immutable append-only double-entry ledger

- **Status:** `Accepted`
- **Date:** 2026-12-20
- **Authors / Owners:** `fintech-core-lab` Architecture

## Context

In distributed financial systems, maintaining balances solely through destructive `UPDATE` statements on a numeric column (e.g., `balance = balance - amount`) destroys the history of how the balance was derived, makes reconciliation with external providers harder, and amplifies the blast radius of concurrent failures or duplicate retries.

For **`fintech-core-lab`**, the core accounting service (`ledger-api`) must guarantee:

- Complete traceability of every financial movement (who, when, why, which `correlationId`, and which `idempotencyKey`).
- A mathematically verifiable accounting invariant at any point in time.
- The ability to correct errors and reverse operations without erasing or mutating historical records.

## Decision

We adopt an **immutable, append-only ledger based on double-entry bookkeeping**:

1. Every financial movement is persisted as an immutable **`Journal Entry`** containing two or more **`Postings`** (`DEBIT` / `CREDIT`).
2. For every `Journal Entry`, the sum of **debit** amounts must strictly equal the sum of **credit** amounts in the same currency (`sum(debits) == sum(credits)`).
3. Destructive value `UPDATE` or `DELETE` operations on confirmed `Journal Entries` or `Postings` are **prohibited**.
4. Any **reversal or correction** is performed exclusively via a **new compensating entry** (inverse postings) explicitly referencing the original `journalEntryId`.
5. Current balance projections (snapshots/read models) may exist for read optimization, but they are **derived data** — never the source of truth.

## Alternatives Considered

| Alternative | Pros | Cons | Reason Rejected |
| :--- | :--- | :--- | :--- |
| Direct balance update (`UPDATE balance`) | Simple schema; fast single-row read. | Loses accounting history; hinders audit and drift detection; fragile for partial reversals. | Fails the lab's auditability and financial safety principles. |
| Single-entry transaction log | Simpler than double-entry; keeps basic history. | Does not enforce balance between source and destination; easy to accidentally create or destroy value. | Lacks algebraic zero-sum verification across legs. |
| Append-only double-entry ledger | Complete audit trail; verifiable balance; safe compensating reversals. | Higher write volume; requires read-projection/snapshot care and explicit technical accounts. | **Chosen option.** |

## Consequences

### Positive
- Immutable, deterministic audit trail for every minor unit moved.
- Reversals and adjustments preserve the original mistake, enabling root-cause analysis and compliance reviews.
- Simplified reconciliation by comparing immutable entries and events.

### Negative / Costs
- Higher storage growth (every movement creates at least 2 postings, and each reversal creates a new `Journal Entry`).
- Computing balances by scanning full history degrades over time; requires materialized projections or *snapshots* as volume grows.
- Higher modeling discipline (requires explicit clearing, transit, and fee accounts).

### Risks and Mitigations
- **Risk:** Balance projection drifts or lags behind the ledger. **Mitigation:** Treat projections as rebuildable derived data and verify via periodic reconciliation tests.
- **Risk:** Partial persistence of a `Journal Entry` (writing debit without credit). **Mitigation:** Persist each `Journal Entry` and its postings atomically in `ledger-api` and validate zero-sum balance prior to persistence.

## Review Trigger

This decision is foundational to the laboratory and should only be revisited if a formal requirement mandates a different accounting model or a follow-up ADR introduces a specific *snapshotting* / partitioning strategy to satisfy read/write SLOs.
