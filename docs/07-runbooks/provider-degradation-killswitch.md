# Runbook: External Provider Degradation & Kill-Switch

- **Trigger:** Spike in `UNKNOWN_PENDING_RECONCILIATION`, external provider timeout/5xx errors, or Circuit Breaker opening in `payment-orchestrator`.

## Steps
1. **Confirm degradation:** Filter structured logs in Kibana by `service:payment-orchestrator` and `errorCode:DEPENDENCY_UNAVAILABLE` or timeout events.
2. **Activate kill-switch via `backoffice-web` (`config-api`):** Toggle the external submission feature flag off (recording an explicit `reason` in the audit trail) to shed new outbound calls while keeping `ledger-api` healthy.
3. **Protect in-flight transfers:** Ensure ambiguous submissions stay in `UNKNOWN_PENDING_RECONCILIATION` (`INV-07`) — do **not** bulk-mark them `FAILED`.
4. **Gradual recovery:** Once `mock-provider` stabilizes, re-enable outbound submissions via `config-api`, let `reconciliation-worker` drain pending transfers, and monitor DLQ counts.
