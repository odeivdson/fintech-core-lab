# Domain Glossary (Ubiquitous Language)

Shared definitions across architecture, code, tests, and documentation in **`fintech-core-lab`**.

| Term | Definition | Example / Rule in the Lab |
| :--- | :--- | :--- |
| **Ledger** | Digital, **immutable**, append-only accounting book that serves as the source of truth for financial movements. | No record in the ledger ever receives an in-place value `UPDATE` or `DELETE`. |
| **Journal Entry** | Atomic accounting entry that groups two or more *postings* belonging to the same logical operation. | An internal transfer produces a single `Journal Entry` containing at least 1 debit and 1 credit that balance out. |
| **Posting** | Individual leg of a `Journal Entry`, identifying account, direction (**debit** or **credit**), amount, and currency. | The sum of debit amounts must strictly equal the sum of credit amounts within the same `Journal Entry`. |
| **Idempotency Key** | Unique identifier supplied by the caller for a logical operation intent, ensuring single execution even across multiple attempts. | Two `POST` calls with the same `Idempotency Key` and identical payload return the original result without creating a new `Journal Entry`. |
| **Reconciliation** | Asynchronous process that compares the state recorded in `ledger-api` against the state reported by the simulated external provider to confirm settlement or surface discrepancies. | Executed by `reconciliation-worker` in short cycles or on demand for transfers in `UNKNOWN_PENDING_RECONCILIATION`. |
| **Reversal / Compensation** | Operation that offsets the financial effect of a prior entry by creating a **new** inverse `Journal Entry`, preserving the original history. | If account A was debited 100 and B credited 100, the reversal debits B 100 and credits A 100 while referencing the original entry ID. |
| **Drift** | Unexplained divergence between the internal ledger state/balance and the external provider's state/statement or read projection. | Must create a traceable exception record for investigation or controlled compensation — never a silent fix. |
| **DLQ (Dead Letter Queue)** | Destination queue/topic for messages that exceeded retry limits or failed due to non-recoverable errors (e.g., poison pills). | DLQ messages retain correlation metadata (`eventId`, `correlationId`, failure reason) for analysis and idempotent replay. |
