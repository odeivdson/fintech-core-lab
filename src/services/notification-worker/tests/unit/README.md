# Unit Tests — `notification-worker`

Co-located **xUnit** unit tests for `notification-worker` event filtering, template rendering, idempotent deduplication, and PII redaction (mocked `auth-api` and LocalStack adapters).

## Scope
- Deduplicating repeated `eventId` deliveries per notification channel (`INV-04`).
- Ensuring templates never log or emit raw PII/secrets (`INV-10`).
- Handling `UNKNOWN_PENDING_RECONCILIATION` messaging clearly without declaring false failure (`INV-07`).
