# Unit Tests — `reconciliation-worker`

Co-located **xUnit** unit tests for `reconciliation-worker` matching rules and drift classification (mocked outbound ports).

## Scope
- Matching internal ledger entries against simulated external provider statuses/statements.
- Drift detection, classification, and idempotent compensation decision rules.
- Handling pending/timeout cases and malformed event payloads.
