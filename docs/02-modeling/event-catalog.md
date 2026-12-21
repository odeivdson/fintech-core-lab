# Event & Topic Catalog

All asynchronous domain events flow through **Apache Kafka (KRaft)** using the versioned envelope defined in [`data-contracts.md`](data-contracts.md).

## Kafka Topics (Domain Events & DLQ)

| Topic | Partition Key | Producer | Consumers | DLQ Topic | Schema | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `transfer.events` | `transferId` | `payment-orchestrator` (via Outbox) | `reconciliation-worker`, `notification-worker` | `transfer.events.dlq` | `1.0` | `transfer.initiated`, `transfer.reserved`, `transfer.submitted`, `transfer.settled`, `transfer.failed`, `transfer.reversed`, `transfer.unknown_pending_reconciliation` |
| `ledger.events` | `accountId` / `journalEntryId` | `ledger-api` (via Outbox) | `reconciliation-worker` | `ledger.events.dlq` | `1.0` | `ledger.journal_entry.posted`, `ledger.journal_entry.reversed` |
| `config.events` | `parameterKey` | `config-api` (via Outbox) | `payment-orchestrator`, `reconciliation-worker` | `config.events.dlq` | `1.0` | `config.parameter.updated` |
| `auth.audit.events` | `principalId` | `auth-api` | Observability / audit sink (future) | `auth.audit.events.dlq` | `1.0` | `auth.token.issued`, `auth.token.revoked` (never contains raw tokens or secrets) |

## DLQ Convention

- Every consumer group routes non-recoverable errors (*poison pills*) and messages exceeding retry budget to `<topic>.dlq`.
- DLQ headers preserve `eventId`, `correlationId`, `causationId`, `idempotencyKey`, `originalTopic`, `failureReason`, and `failedAtUtc`.
- Replay from DLQ is blocked until consumer idempotency is verified (`INV-04`).

## Messaging Boundary: Kafka vs. AWS LocalStack (SQS/SNS)

To avoid overlapping message brokers ([ADR-0002](../01-adrs/ADR-0002-transactional-outbox-and-messaging-boundary.md)):

- **Apache Kafka** is the **sole backbone** for internal domain events, event replay, and DLQ handling.
- **LocalStack (`SNS` / `SQS`)** is strictly for **outbound edge notifications and simulated AWS integrations** (e.g., customer status webhooks, reconciliation summary alerts).
- **LocalStack (`S3`)** archives reconciliation reports and audit exports.
- **LocalStack (`Secrets Manager`)** provides local-dev secret retrieval patterns.
