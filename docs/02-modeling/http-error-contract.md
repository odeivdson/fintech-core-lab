# HTTP Error & Idempotency Response Contract

All HTTP APIs (`client-bff`, `backoffice-bff`, `payment-orchestrator`, `ledger-api`, `config-api`, `auth-api`) standardize error responses on **RFC 9457 (`application/problem+json`)**.

## Problem Details Schema

```json
{
  "type": "https://fintech-core-lab.local/errors/idempotency-payload-mismatch",
  "title": "Idempotency key reused with a different payload",
  "status": 422,
  "detail": "The supplied Idempotency-Key was already used for a different transfer request.",
  "instance": "/api/v1/transfers",
  "correlationId": "corr-01948d2a-0001",
  "errorCode": "IDEMPOTENCY_PAYLOAD_MISMATCH"
}
```

## Canonical Status Codes

| Scenario | HTTP Status | `errorCode` | Contract Notes |
| :--- | :--- | :--- | :--- |
| Transfer accepted / in progress | `202 Accepted` | — | Includes `Location: /api/v1/transfers/{id}` and current `status` |
| Duplicate key + same payload (still pending/unknown) | `202 Accepted` | — | Returns original transfer state without creating a new debit (`INV-04`) |
| Duplicate key + same payload (already finalized) | `200 OK` | — | Returns original finalized transfer response |
| Transfer state `UNKNOWN_PENDING_RECONCILIATION` | `202 Accepted` | — | Includes `Retry-After` header and clear pending status for UI (`client-app`) |
| Same `Idempotency-Key` + divergent payload | `422 Unprocessable Entity` | `IDEMPOTENCY_PAYLOAD_MISMATCH` | Caller must generate a new key for a new intent |
| Concurrent in-flight request with same `Idempotency-Key` | `409 Conflict` | `IDEMPOTENCY_REQUEST_IN_PROGRESS` | Safe for caller to retry after short backoff |
| Insufficient funds (`INV-09`) | `422 Unprocessable Entity` | `INSUFFICIENT_FUNDS` | No ledger mutation occurs |
| Concurrency version conflict (exhausted retries) | `409 Conflict` | `CONCURRENCY_CONFLICT` | Caller may retry with the **same** `Idempotency-Key` |
| Missing/invalid token or scope | `401` / `403` | `UNAUTHORIZED` / `FORBIDDEN` | Issued/validated via Keycloak & BFF guards |
| Rate limit exceeded (API Gateway) | `429 Too Many Requests` | `RATE_LIMIT_EXCEEDED` | Includes `Retry-After` header; enforced at `api-gateway` backed by Redis |
| Upstream timeout / circuit breaker open | `503 Service Unavailable` | `DEPENDENCY_UNAVAILABLE` | Never reports `FAILED` if submission was ambiguous (`INV-07`) |

## Idempotency Key TTL Policy

- **Minimum retention:** `72 hours` in durable store (`payments_db` / `ledger_db`) — covers weekend retries and reconciliation windows.
- **Fast cache (Redis):** short read-through TTL (e.g., `15–60 min`); cache misses always fall back to the durable store.
- **Key scoping:** scoped by `(principalId, operationType, idempotencyKey)` to prevent cross-tenant collisions.
