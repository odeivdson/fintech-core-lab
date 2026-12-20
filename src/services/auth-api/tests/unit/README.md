# Unit Tests — `auth-api`

Co-located **xUnit** unit tests for `auth-api` identity domain, claims policies, and token lifecycle rules (mocked stores).

## Scope
- Principal types (`USER`, `OPERATOR`, `SERVICE_ACCOUNT`) and scope/role validation.
- Token expiry, refresh, revocation rules, and ensuring zero raw secrets in logs.
