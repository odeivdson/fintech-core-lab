# Unit Tests — `bff-api`

Co-located **xUnit** unit tests for `bff-api` aggregation logic, header propagation, and error mapping (mocked downstream clients).

## Scope
- Forwarding `Idempotency-Key`, `correlationId`, and `causationId`.
- Mapping downstream errors and `UNKNOWN_PENDING_RECONCILIATION` into UI-friendly response models.
- Scope/authorization guards per client vs. operator endpoint.
