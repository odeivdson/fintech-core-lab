# `building-blocks/contracts`

**Role in Hexagonal Architecture:** Shared, dependency-free contract definitions across services and event consumers.

## Planned Responsibilities

- Versioned event envelope (`eventId`, `eventType`, `schemaVersion`, `occurredAtUtc`, `correlationId`, `causationId`, `idempotencyKey`, `source`, `payload`).
- Shared monetary representation rules (integer minor units + `ISO 4217` currency).
- Serialization and contract-compatibility helpers aligned with [`docs/02-modeling/data-contracts.md`](../../../docs/02-modeling/data-contracts.md).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
