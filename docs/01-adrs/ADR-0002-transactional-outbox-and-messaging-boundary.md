# ADR-0002: Transactional Outbox Pattern and Messaging Boundary (Kafka vs. LocalStack)

- **Status:** `Accepted`
- **Date:** 2026-12-20
- **Authors / Owners:** `fintech-core-lab` Architecture

## Context

Two architectural risks emerged during the Milestone 0 audit:

1. **Dual-write risk:** Services (`payment-orchestrator`, `ledger-api`, `config-api`) must persist state in their primary database (PostgreSQL 17 or MongoDB 8.0 per `ADR-0005`) **and** publish domain events to Kafka. Writing to both separately allows silent event loss if the process crashes between the database commit and the Kafka publish.
2. **Messaging overlap:** `infra/docker-compose.yml` provisions both **Apache Kafka** and **AWS LocalStack (SNS/SQS)**, creating ambiguity over which broker carries internal domain events.

## Decision

1. **Transactional Outbox Pattern:** State mutations and their corresponding outgoing domain event records are written atomically inside the service's own database (`outbox_messages` table in PostgreSQL for `ledger-api`/`payment-orchestrator`; `outbox_messages` collection in MongoDB for `config-api` per `ADR-0005`). A lightweight Outbox relay publishes pending records to Kafka (`INV-05`) and marks them dispatched, guaranteeing at-least-once delivery. Consumers must remain idempotent (`INV-04`).
2. **Strict Messaging Boundary:**
   - **Apache Kafka (KRaft)** is the **sole internal domain event backbone** and DLQ mechanism (see [`event-catalog.md`](../02-modeling/event-catalog.md)).
   - **LocalStack (`SNS`/`SQS`)** is restricted to **outbound edge notifications and simulated AWS integrations**.
   - **LocalStack (`S3` / `Secrets Manager`)** is used for report archiving and centralized **startup configuration & secret retrieval**. Every internal service loads its JSON config from `fintech-lab/<service-name>/config` **once at startup** (fail-fast if missing or malformed) and never logs secret values (`INV-10`).

## Alternatives Considered

| Alternative | Pros | Cons | Reason Rejected |
| :--- | :--- | :--- | :--- |
| Direct DB write + Kafka publish | Fewer moving parts initially. | Classic dual-write bug; silent event loss on crash or broker hiccup. | Violates financial reliability and `INV-05`. |
| Use SQS/SNS for domain events too | Fewer Docker containers if Kafka were removed. | Loses Kafka replay, partition ordering, and consumer-group lab scenarios. | Core lab goals explicitly cover Kafka DLQ and replay. |
| Transactional Outbox + explicit Kafka vs. SNS/SQS boundary | Atomic commit with domain state; zero ambiguity between brokers. | Extra `outbox_messages` table/collection and relay loop. | **Chosen option.** |

## Consequences

### Positive
- Eliminates silent event loss between database commits and Kafka publication.
- Keeps Kafka and LocalStack responsibilities crisp and auditable.

### Negative / Costs
- Requires idempotent Kafka consumers (at-least-once delivery may emit duplicates on relay retry).
- Slight additional latency between commit and Kafka publish (relay polling/change-stream interval).

### Risks and Mitigations
- **Risk:** Outbox backlog stalls under Kafka outage. **Mitigation:** Monitor pending count/age metrics in Kibana and apply bounded backoff in the relay.

## Review Trigger

Revisit when moving beyond a single-node lab cluster (e.g., evaluating Debezium / CDC instead of polling relay).
