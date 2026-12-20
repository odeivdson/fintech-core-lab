# Unit Tests — `building-blocks/observability`

Co-located **xUnit** unit tests for structured log enrichment, redaction, and telemetry helpers.

## Scope
- Mandatory enrichment fields (`correlationId`, `causationId`, `idempotencyKey`, `service`).
- Redaction checks ensuring zero PII or secrets leak into structured log payloads.
