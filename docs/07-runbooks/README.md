# Operational Runbooks (`docs/07-runbooks/`)

Concise, evidence-driven playbooks for operating and defending **`fintech-core-lab`** during chaos experiments and Architecture Review Board (ARB) simulations.

| Runbook | Trigger |
| :--- | :--- |
| [dlq-safe-redrive.md](dlq-safe-redrive.md) | Messages accumulating in `*.dlq` topics |
| [drift-investigation.md](drift-investigation.md) | `reconciliation-worker` flags discrepancy / `acct:suspense:drift` |
| [provider-degradation-killswitch.md](provider-degradation-killswitch.md) | External provider timeout/5xx spike or circuit breaker open |
