# `tests/e2e`

End-to-end (E2E) UI integration tests powered by **Cypress** covering `client-app` (via `client-bff`) and `backoffice-web` (via `backoffice-bff`).

## Planned Coverage

- **Authentication flows (Keycloak PKCE):** customer login (`client-app` → `client-bff`) and operator login (`backoffice-web` → `backoffice-bff`), session expiry, and unauthorized-route guards.
- **Customer transfer UX (`client-app`):** submitting transfers with `Idempotency-Key`, safe retries, and clear rendering of `UNKNOWN_PENDING_RECONCILIATION` after simulated network timeouts (`cy.intercept`).
- **Operator workflows (`backoffice-web`):** updating versioned business parameters via `config-api`, inspecting audit trails, and monitoring drift/DLQ views.
- **Edge contract checks:** verifying `client-bff` / `backoffice-bff` error mapping and correlation headers surfaced in UI states.

> Status: Skeleton only (Milestone 0). Cypress project setup will accompany the first frontend app implementation.
