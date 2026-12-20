# Unit Tests — `payment-orchestrator`

Co-located **xUnit** unit tests for `payment-orchestrator` domain state machine and orchestration logic (mocked outbound ports).

## Scope
- Allowed/forbidden state transitions (`INITIATED` → `RESERVED` → `SUBMITTED` → `SETTLED` / `FAILED` / `REVERSED`).
- Ambiguous timeout handling transitioning to `UNKNOWN_PENDING_RECONCILIATION` (`INV-07`).
- Retry budget, circuit-breaker decisions, and event envelope mapping (`INV-05`).
