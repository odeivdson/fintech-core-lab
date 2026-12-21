# Domain Modeling & Contracts (`docs/02-modeling/`)

> **Maintenance rule:** Update this `README.md` whenever a new modeling, invariant, contract, or snapshot document is added here.

| Document | Description |
| :--- | :--- |
| [invariants.md](invariants.md) | Non-negotiable domain invariants (`INV-01` through `INV-10`) |
| [state-machines.md](state-machines.md) | Transfer lifecycle state machine (including `UNKNOWN_PENDING_RECONCILIATION`) |
| [data-contracts.md](data-contracts.md) | Standard versioned Kafka event envelope and schema evolution rules |
| [event-catalog.md](event-catalog.md) | Kafka topics, partition keys, DLQ rules, and Kafka vs. LocalStack boundary |
| [chart-of-accounts.md](chart-of-accounts.md) | Account types (`LIABILITY`, `ASSET`, `CLEARING`, `FEE`, `SUSPENSE`) and posting examples |
| [http-error-contract.md](http-error-contract.md) | RFC 9457 `Problem Details`, idempotency conflict codes, and TTL policy |
| [balance-snapshots.md](balance-snapshots.md) | Incremental cutoff/watermark snapshot design (`TD-001` / `INV-08`) |
