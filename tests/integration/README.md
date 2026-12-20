# `tests/integration`

End-to-end and component integration tests using **xUnit** against real local dependencies (`infra/docker-compose.yml` or ephemeral containers).

## Planned Coverage

- Atomic persistence and immutability of double-entry records (`INV-01`, `INV-02`, `INV-03`).
- Idempotency uniqueness under concurrent duplicate requests (`INV-04`).
- Kafka event envelope contract verification and DLQ routing (`INV-05`).
- Balance projection rebuild against the append-only ledger (`INV-08`).

> Status: Skeleton only (Milestone 0).
