# Unit Tests — `building-blocks/idempotency`

Co-located **xUnit** unit tests for idempotency key hashing, state checks, and conflict detection (mocked store ports).

## Scope
- Same `idempotencyKey` + same payload returns original response (`INV-04`).
- Same `idempotencyKey` + divergent payload raises conflict error.
- Key scoping rules and TTL/expiration handling.
