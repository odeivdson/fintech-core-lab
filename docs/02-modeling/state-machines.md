# State Machines

## Financial Transfer (`payment-orchestrator`)

Represents the explicit lifecycle of a simulated transfer. Notice that a **`TIMEOUT`** with the external provider does **not** transition directly to `FAILED`: the transfer enters `UNKNOWN_PENDING_RECONCILIATION` to prevent double debits or premature balance release.

```mermaid
stateDiagram-v2
    [*] --> INITIATED : Command received (valid idempotencyKey)
    INITIATED --> RESERVED : Pending reservation / entry in ledger-api
    INITIATED --> FAILED : Business validation failure or insufficient funds

    RESERVED --> SUBMITTED : Submitted to external provider
    SUBMITTED --> SETTLED : Explicit settlement confirmation
    SUBMITTED --> FAILED : Definitive rejection from external provider
    SUBMITTED --> UNKNOWN_PENDING_RECONCILIATION : Timeout or ambiguous network error

    UNKNOWN_PENDING_RECONCILIATION --> SETTLED : Reconciliation confirms settlement
    UNKNOWN_PENDING_RECONCILIATION --> FAILED : Reconciliation confirms non-execution

    FAILED --> REVERSED : Reservation compensation/reversal completed
    SETTLED --> REVERSED : Reversal requested and compensated via new Journal Entry

    SETTLED --> [*]
    REVERSED --> [*]
```

## Transition Rules

- **`INITIATED → RESERVED`:** Occurs only after validating the `idempotencyKey` and atomically recording the intent.
- **`SUBMITTED → UNKNOWN_PENDING_RECONCILIATION`:** Mandatory for any error without proof of non-execution (read timeout, dropped connection after send, ambiguous HTTP 5xx).
- **`FAILED → REVERSED` and `SETTLED → REVERSED`:** Require creating a compensating entry in `ledger-api` (see `ADR-0001`).
- **Terminal states:** `SETTLED` (unless reversed later) and `REVERSED`.
