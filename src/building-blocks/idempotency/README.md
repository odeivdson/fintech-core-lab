# `building-blocks/idempotency`

**Role in Hexagonal Architecture:** Reusable ports and adapters enforcing `INV-04` (unique logical operation per `idempotencyKey`).

## Planned Responsibilities

- Idempotency store port abstraction (check/reserve/complete with payload hash comparison).
- Fast Redis cache adapter paired with durable persistence guard.
- Conflict detection when the same `idempotencyKey` is reused with a divergent payload.

> Status: Skeleton only (Milestone 0). No business code implemented yet.
