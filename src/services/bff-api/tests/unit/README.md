# Unit Tests — `bff-api`

Co-located **NestJS / Jest** unit tests for `bff-api` aggregation logic, Keycloak guard/scope checks, header propagation, and error mapping (mocked downstream clients).

## Scope
- Forwarding `Idempotency-Key`, `correlationId`, and `causationId`.
- Mapping downstream errors and `UNKNOWN_PENDING_RECONCILIATION` into UI-friendly response models.
- Scope/authorization guards per client vs. operator endpoint.
