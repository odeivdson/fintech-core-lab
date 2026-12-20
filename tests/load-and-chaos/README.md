# `tests/load-and-chaos`

Load, concurrency, and fault-injection suites powered by **NBomber** and simulated provider failures.

## Planned Coverage

- Latency benchmarks against target SLOs (`p95`/`p99`) in [`docs/00-intent/vision.md`](../../docs/00-intent/vision.md).
- `timeout + retry` chaos scenarios validating zero double debits and proper `UNKNOWN_PENDING_RECONCILIATION` transitions (`INV-07`).
- Reconciliation drift detection under injected provider discrepancies.

> Status: Skeleton only (Milestone 0).
