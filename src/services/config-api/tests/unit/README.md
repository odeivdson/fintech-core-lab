# Unit Tests — `config-api`

Co-located **xUnit** unit tests for `config-api` parameter validation, versioning, and audit metadata rules (mocked stores).

## Scope
- Limit, fee, retry-budget, and feature-flag schema/boundary validation.
- Version increments and mandatory audit fields (`who`, `when`, `previousValue`, `newValue`, `reason`).
