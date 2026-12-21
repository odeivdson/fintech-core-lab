# `notification-worker`

**Stack:** **.NET 10 Worker (C#)**.

**Role in Hexagonal Architecture:** Autonomous outbound notification service consuming domain events from Kafka and dispatching customer/operator notifications through **AWS LocalStack (`SNS/SQS`)** ([ADR-0002](../../../docs/01-adrs/ADR-0002-transactional-outbox-and-messaging-boundary.md)).

## Planned Responsibilities

- **Event Consumption (Kafka):** Consumes `transfer.events` (`SETTLED`, `FAILED`, `REVERSED`, `UNKNOWN_PENDING_RECONCILIATION`) and optional operator alerts.
- **PII-Safe Resolution (`INV-10`):** Events contain only opaque IDs (`principalId`, `accountId`, `transferId`). When needed for delivery, contact destination is resolved at dispatch time from `auth-api` using its dedicated `notification-worker` M2M token (`profiles:read`).
- **Idempotent Delivery:** Deduplicates by `(eventId, channel)` in `notifications_db` (logical DB-per-service per [ADR-0003](../../../docs/01-adrs/ADR-0003-logical-db-isolation-and-edge-auth.md)) so Kafka replays never spam customers.
- **Outbound Adapters:** Publishes simulated notifications to **LocalStack `SNS/SQS`** (`fintech-lab-notifications`) with bounded retries and DLQ fallback.

> Status: Skeleton only (Milestone 0). No business code implemented yet.
