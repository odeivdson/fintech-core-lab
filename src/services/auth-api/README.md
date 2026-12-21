# `auth-api`

**Role in Hexagonal Architecture:** Identity & profile adapter backed by **Keycloak (OAuth2 / OIDC)** (`infra/keycloak/realm-export.json`).

- **Token Issuance (Human & M2M):** Delegated to **Keycloak** (`fintech-core-lab` realm):
  - `client-app` & `backoffice-web`: Authorization Code + PKCE (`customer` / `operator` roles).
  - Internal services (`client-bff`, `backoffice-bff`, `payment-orchestrator`, `reconciliation-worker`): Client Credentials flow (`service` role, dedicated client per service).
- **`auth-api` Responsibilities:**
  - Isolates mutable personal profile data in `auth_db` (supporting PII separation and erasure per `INV-10` and [ADR-0004](../../../docs/01-adrs/ADR-0004-concurrency-guard-and-pii-separation.md)).
  - Publishes non-PII identity lifecycle audit events (`auth.audit.events`) to Kafka.
  - Exposes policy/profile lookup ports without reimplementing custom password or JWT signing logic.

> Status: Skeleton only (Milestone 0). Token issuance is fully delegated to Keycloak.
