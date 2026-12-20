# `infra/mock-provider`

Placeholder for the **Simulated External Settlement Provider** referenced in `c4-context.mmd`, `c4-container.mmd`, and `sequence-timeout-retry.mmd`.

## Planned Capabilities (Phase 2)

- Accepts settlement submissions (`POST /settlements`) keyed by `Idempotency-Key`.
- Exposes status/statement queries (`GET /settlements/{id}`) for `reconciliation-worker`.
- Supports deterministic fault injection flags (variable latency, read timeout after settling, HTTP 5xx, and controlled drift).

> Options: WireMock stub container or a lightweight .NET 10 minimal API wired into `infra/docker-compose.yml`.
