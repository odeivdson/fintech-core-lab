# `building-blocks/observability`

**Role in Hexagonal Architecture:** Cross-cutting instrumentation adapters keeping domain code free from telemetry frameworks.

## Planned Responsibilities

- Structured JSON logging with `correlationId`, `causationId`, `idempotencyKey`, `service`, and trace context enrichment (zero PII or secrets).
- Log shipping pipeline compatible with **Elasticsearch + Kibana** (configured in `infra/docker-compose.yml` under the `observability` profile).
- OpenTelemetry tracing/metrics hooks for HTTP handlers, Kafka consumers/producers, AWS LocalStack adapters, and external provider calls.

> Status: Skeleton only (Milestone 0). No business code implemented yet.
