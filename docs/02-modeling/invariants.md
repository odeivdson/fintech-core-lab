# Domain Invariants

Structural rules that **must never be violated** in **`fintech-core-lab`**. Every new implementation, refactoring, or chaos test must explicitly preserve these invariants.

| ID | Invariant | Where Enforced | How It Will Be Tested |
| :--- | :--- | :--- | :--- |
| **INV-01** | **Double-entry balance:** In every `Journal Entry`, `sum(debits) == sum(credits)` for the same currency, with at least 2 *postings*. | `ledger-api` domain + pre-persistence guard | Boundary and property-based unit tests (xUnit) |
| **INV-02** | **Ledger immutability:** No confirmed `Journal Entry` or `Posting` ever undergoes value/account/direction `UPDATE` or `DELETE`. | `ledger-api` MongoDB repository/adapter | Integration tests and repository contract review |
| **INV-03** | **Reversal only via compensation:** Canceling or correcting an entry requires creating a new inverse `Journal Entry` referencing the original `journalEntryId`. | `ledger-api` reversal use case | Integration tests verifying original entry remains intact |
| **INV-04** | **Idempotency uniqueness:** A single `idempotencyKey` (within the logical operation scope) never produces more than one financial effect. Same payload returns original result; divergent payload with the same key is rejected. | `building-blocks/idempotency` + persisted unique index | Concurrency, `timeout + retry`, and load tests (xUnit + NBomber) |
| **INV-05** | **No mutation without trace:** Every relevant state change or configuration/auth mutation emits a corresponding record/event carrying `eventId`, `correlationId`, `causationId`, and `occurredAtUtc`. | `payment-orchestrator`, `ledger-api`, `config-api`, and `auth-api` | Contract tests and end-to-end tracing assertions |
| **INV-06** | **Exact monetary amounts:** Financial amounts never use binary floating-point types (`float`/`double`). Use integer minor units (e.g., cents) or `decimal` with explicit rounding rules and `ISO 4217` currency. | Contracts and domain entities | Unit tests and serialization validation |
| **INV-07** | **Ambiguous states are explicit:** A network timeout against an external provider is never treated automatically as `FAILED`; it transitions to `UNKNOWN_PENDING_RECONCILIATION` until confirmed or reconciled. | `payment-orchestrator` state machine | Chaos / timeout-injection tests |
| **INV-08** | **Projections are derived:** Any cached (Redis) or materialized balance can be discarded and rebuilt completely from the ledger. | Read architecture and `reconciliation-worker` | Balance rebuild test compared against ledger sum |
