# `client-app`

**Role in the Lab:** Simple, friendly customer-facing dashboard to submit simulated transfers, view balances/statements, and track transfer states clearly.

## Planned Responsibilities

- Authenticate via `auth-api` (user/client account) and communicate exclusively through `bff-api`.
- Submit transfers with client-generated `Idempotency-Key` and safe retry UX.
- Display clear states (`INITIATED`, `RESERVED`, `SETTLED`, `FAILED`, `REVERSED`, and pending reconciliation notices when `UNKNOWN_PENDING_RECONCILIATION`).

> Status: Skeleton only (Milestone 0). Framework/tooling choice deferred to an ADR before implementation.
