# Data Contracts and Event Versioning

All asynchronous events published to Apache Kafka in **`fintech-core-lab`** follow a versioned standard envelope to guarantee traceability, deduplication, and safe schema evolution.

## Base Event Envelope (`JSON`)

```json
{
  "eventId": "01948d2a-8f1c-7b2e-9a40-123456789abc",
  "eventType": "transfer.initiated",
  "schemaVersion": "1.0",
  "occurredAtUtc": "2026-12-20T10:30:00.000Z",
  "correlationId": "corr-01948d2a-0001",
  "causationId": "cmd-01948d2a-0001",
  "idempotencyKey": "idem-transfer-20261220-0001",
  "source": "payment-orchestrator",
  "payload": {
    "transferId": "trf-0001",
    "sourceAccountId": "acc-origin-01",
    "destinationAccountId": "acc-dest-02",
    "amountMinorUnits": 15000,
    "currency": "USD"
  }
}
```

## Required Envelope Fields

| Field | Type | Description |
| :--- | :--- | :--- |
| `eventId` | `string` (UUID) | Unique identifier for this event instance (used for technical deduplication). |
| `eventType` | `string` | Past-tense semantic event name in dot notation (e.g., `ledger.journal_entry.posted`). |
| `schemaVersion` | `string` | Semantic contract version (`major.minor`, e.g., `1.0`). |
| `occurredAtUtc` | `string` (ISO 8601 UTC) | Timestamp when the domain fact occurred in UTC. |
| `correlationId` | `string` | Identifier linking the entire end-to-end flow across services. |
| `causationId` | `string` | Identifier of the command or event that directly triggered this event. |
| `idempotencyKey` | `string` | Logical idempotency key of the original financial operation. |
| `source` | `string` | Producer service (e.g., `payment-orchestrator`, `ledger-api`, `reconciliation-worker`). |
| `payload` | `object` | Event-specific payload, always representing money in integer minor units (`amountMinorUnits`) or exact decimal string + `ISO 4217` currency. |

## Schema Evolution Rules

1. **Additive (backward-compatible) changes:** Adding optional fields bumps only `minor` (`1.0` → `1.1`). Consumers must ignore unknown fields.
2. **Breaking (incompatible) changes:** Renaming, removing, or changing the type/semantics of a required field requires a new `major` version (`v2`) or a parallel *expand-and-contract* rollout until all consumers migrate.
3. **Zero unnecessary PII:** Do not propagate sensitive personal data in the envelope, error logs, or DLQ payloads.
