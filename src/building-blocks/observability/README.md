# `building-blocks/observability`

**Role in Hexagonal Architecture:** Cross-cutting instrumentation adapters keeping domain code free from telemetry frameworks.

## Planned Responsibilities

- Structured logging with `correlationId`, `causationId`, and `idempotencyKey` enrichment (zero PII).
- OpenTelemetry tracing/metrics hooks for HTTP handlers, Kafka consumers/producers, and external provider calls.

> Status: Skeleton only (Milestone 0). No business code implemented yet.
