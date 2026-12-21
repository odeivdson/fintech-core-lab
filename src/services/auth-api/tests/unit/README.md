# Unit Tests — `auth-api`

Co-located **xUnit** unit tests for `auth-api` mutable profile isolation, PII redaction (`INV-10`), and identity lifecycle audit events (mocked stores). Token issuance/lifecycle belongs to **Keycloak**.

## Scope
- Profile CRUD validation and opaque ID mapping (`principalId` ↔ profile record).
- Identity audit event formatting ensuring zero raw PII or secrets (`INV-10`).
