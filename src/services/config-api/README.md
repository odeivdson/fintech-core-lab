# `config-api`

**Role in Hexagonal Architecture:** Centralized business parameterization service managing versioned operational rules and feature toggles consumed by other services.

## Planned Responsibilities

- **Domain (Hexagon Core):** Versioned parameter definitions (transfer limits, fee tables, reconciliation window, retry budgets, circuit-breaker thresholds, feature flags) with audit trail (`who`, `when`, `previousValue`, `newValue`, `reason`).
- **Inbound Ports / Adapters:** Admin/operator HTTP endpoints (protected by `auth-api` operator scopes) and read endpoints for internal services.
- **Outbound Ports / Adapters:** MongoDB versioned configuration store, Redis read-through cache, and Kafka change-notification events (`config.parameter.updated`).

> Status: Skeleton only (Milestone 0). No business code implemented yet.
