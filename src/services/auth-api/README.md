# `auth-api`

**Role in Hexagonal Architecture:** Centralized identity and access service issuing tokens for both **human accounts (clients and operators)** and **service accounts (machine-to-machine)**.

## Planned Responsibilities

- **Domain (Hexagon Core):** Principal types (`USER`, `OPERATOR`, `SERVICE_ACCOUNT`), scopes/roles, token claims policy, and credential lifecycle rules.
- **Inbound Ports / Adapters:** Token issuance, refresh, revocation, and JWKS/introspection HTTP endpoints (OAuth2/OIDC conceptual model).
- **Outbound Ports / Adapters:** MongoDB credential/client store, Redis revocation/session cache, and audit event publisher to Kafka (zero raw secrets or tokens in logs).

> Status: Skeleton only (Milestone 0). Intended for lab-grade simulated authentication — not a production IAM replacement.
