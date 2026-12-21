# `backoffice-web`

**Role in the Lab:** Business operator console for managing operational parameters and monitoring transfers, reconciliation runs, balance drift, and DLQ queues.

## Planned Responsibilities

- Authenticate via **Keycloak** (`operator` role, PKCE) and communicate exclusively through `backoffice-bff`.
- Manage versioned parameters through `config-api` (limits, fees, feature flags, reconciliation window).
- Provide operator views for `UNKNOWN_PENDING_RECONCILIATION` transfers, detected drift exceptions, audit trails, and links to Kibana dashboards.

> Status: Skeleton only (Milestone 0). Framework/tooling choice deferred to an ADR before implementation.
