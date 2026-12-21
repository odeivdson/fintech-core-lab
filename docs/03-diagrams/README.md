# Architecture Diagrams

All diagrams are maintained as standalone Mermaid source files (`.mmd`) in this folder and embedded below for direct rendering in GitHub and Markdown previews.

- [c4-context.mmd](c4-context.mmd)
- [c4-container.mmd](c4-container.mmd)
- [sequence-timeout-retry.mmd](sequence-timeout-retry.mmd)

---

## 1. C4 System Context

```mermaid
C4Context
    title System Context — fintech-core-lab

    Person(customer, "Customer / Simulator", "Submits transfers and tracks status via client-app (or NBomber load client).")
    Person(operator, "Business Operator / Auditor", "Configures business parameters via backoffice-web and investigates drift/DLQ/logs in Kibana.")

    System(fintechCore, "fintech-core-lab", "Distributed financial lab platform featuring client-app, backoffice-web, BFF, centralized auth, config API, immutable double-entry ledger, asynchronous reconciliation, observability, and local AWS emulation.")

    System_Ext(externalProvider, "External Provider (Simulated)", "Simulates external settlement with variable latency, timeouts, 5xx errors, and drift injection.")

    Rel(customer, fintechCore, "Authenticates and submits transfers with Idempotency-Key", "HTTPS / JSON")
    Rel(operator, fintechCore, "Manages parameters, reviews drift/DLQ, and queries structured logs", "HTTPS / HTTP")
    Rel(fintechCore, externalProvider, "Submits settlement and queries status/statement", "HTTP/JSON")
```

---

## 2. C4 Container Diagram

```mermaid
C4Container
    title Container Diagram — fintech-core-lab

    Person(client, "Customer / NBomber", "Submits transfers and tracks status via client-app or load client.")
    Person(operator, "Business Operator", "Configures parameters and monitors drift/DLQ via backoffice-web.")

    System_Boundary(lab, "fintech-core-lab") {
        Container(clientApp, "client-app", "Web App (TBD)", "Simple, friendly customer dashboard for transfers and balances.")
        Container(backoffice, "backoffice-web", "Web App (TBD)", "Operator console for business parameters, reconciliation, and drift/DLQ monitoring.")

        Container(apiGateway, "api-gateway", "Kong 3.9 (DB-less)", "Enforces Redis-backed rate limiting (429), request limits, correlation-id, and routes traffic to split BFFs.")
        Container(clientBff, "client-bff", "NestJS (TypeScript)", "Customer BFF (customer role only) aggregating payments, ledger reads, and profile.")
        Container(backofficeBff, "backoffice-bff", "NestJS (TypeScript)", "Operator BFF (operator role only) aggregating config, reconciliation, and audit views.")
        Container(keycloak, "Keycloak (OAuth2 / OIDC)", "Identity Provider (v26)", "Issues JWTs for customers, operators (PKCE), and M2M service accounts (Client Credentials).")
        Container(auth, "auth-api", ".NET 10 Web API", "Identity profile & audit adapter isolating mutable PII in auth_db (INV-10 / ADR-0004).")
        Container(config, "config-api", ".NET 10 Web API", "Versioned business parameters (limits, fees, feature flags, retry budgets, reconciliation windows).")

        Container(orchestrator, "payment-orchestrator", ".NET 10 Web API / Worker", "Orchestrates transfer lifecycle, idempotency, Outbox relay, retries, and ambiguous states.")
        Container(ledger, "ledger-api", ".NET 10 Web API", "Guardian of the immutable append-only double-entry ledger and compensating reversals.")
        Container(reconciler, "reconciliation-worker", ".NET 10 Worker + Read API", "Reconciles pending transfers, detects drift, and exposes read-only reconciliation views for backoffice-bff.")
        Container(notifier, "notification-worker", ".NET 10 Worker", "Consumes domain events and dispatches idempotent outbound notifications via LocalStack SNS/SQS.")

        ContainerDb(postgres, "PostgreSQL 17 (Financial Core)", "ledger_db · payments_db", "ACID transactions, DB-enforced append-only ledger, account_guards, and Outbox (ADR-0005).")
        ContainerDb(mongo, "MongoDB 8.0 (Flexible Docs)", "auth_db · config_db · reconciliation_db · notifications_db", "Isolated logical document databases per service (ADR-0003 / ADR-0005).")
        ContainerDb(redis, "Redis", "Cache / Locks", "Fast Idempotency Key lookup, config cache, and token revocation cache.")
        ContainerQueue(kafka, "Apache Kafka (KRaft)", "Event Streaming + DLQ", "Domain event backbone and dead-letter topics (ADR-0002).")
        Container(localstack, "AWS LocalStack", "S3 · Secrets · SNS/SQS", "Report archiving (S3), startup config/secrets (Secrets Manager), and outbound edge notifications (SNS/SQS).")
        Container(kibana, "Elasticsearch + Kibana", "Observability Stack", "Centralized structured log indexing and dashboards (profile: observability).")
    }

    System_Ext(provider, "External Provider (Simulated)", "Stub/mock service supporting latency, timeout, 5xx, and drift injection.")

    Rel(client, clientApp, "Uses", "HTTPS")
    Rel(operator, backoffice, "Configures & monitors", "HTTPS")
    Rel(operator, kibana, "Queries structured logs & dashboards", "HTTP")

    Rel(clientApp, keycloak, "Authenticates (PKCE - customer role)", "OIDC / HTTPS")
    Rel(backoffice, keycloak, "Authenticates (PKCE - operator role)", "OIDC / HTTPS")
    Rel(clientApp, apiGateway, "Calls customer API (Idempotency-Key)", "HTTPS / JSON")
    Rel(backoffice, apiGateway, "Calls operator API", "HTTPS / JSON")
    Rel(apiGateway, redis, "Checks/updates rate-limit counters", "RESP")
    Rel(apiGateway, clientBff, "Routes /api/client/* (post rate-limit)", "HTTP/JSON")
    Rel(apiGateway, backofficeBff, "Routes /api/backoffice/* (post rate-limit)", "HTTP/JSON")

    Rel(clientBff, keycloak, "Caches JWKS & client-bff M2M token (short refresh)", "OIDC / Client Credentials")
    Rel(clientBff, auth, "Reads/updates mutable user profile", "HTTP/JSON")
    Rel(clientBff, orchestrator, "POST /transfers & status", "HTTP/JSON")
    Rel(clientBff, ledger, "Reads own statements & balances", "HTTP/JSON")

    Rel(backofficeBff, keycloak, "Caches JWKS & backoffice-bff M2M token (short refresh)", "OIDC / Client Credentials")
    Rel(backofficeBff, auth, "Reads profiles (operator scope)", "HTTP/JSON")
    Rel(backofficeBff, config, "Reads/updates parameters", "HTTP/JSON")
    Rel(backofficeBff, reconciler, "Reads reconciliation & drift views (Read API)", "HTTP/JSON")
    Rel(backofficeBff, ledger, "Reads audit entries & balances", "HTTP/JSON")

    Rel(orchestrator, keycloak, "Caches M2M token in memory (short refresh)", "OAuth2 Client Credentials")
    Rel(orchestrator, redis, "Checks/reserves fast key", "RESP")
    Rel(orchestrator, postgres, "Persists transfer state & Outbox (payments_db)", "Npgsql")
    Rel(orchestrator, ledger, "Posts entry / compensation", "HTTP/JSON")
    Rel(orchestrator, config, "Reads limits & retry budgets", "HTTP/JSON")
    Rel(orchestrator, provider, "Submits external settlement", "HTTP/JSON")
    Rel(orchestrator, kafka, "Publishes events via Outbox & routes failures to DLQ", "Kafka Protocol")
    Rel(orchestrator, localstack, "Reads secrets & emits edge notifications", "AWS SDK (Secrets/SNS/SQS)")

    Rel(ledger, postgres, "Appends Journal Entry & Outbox (ledger_db)", "Npgsql")
    Rel(ledger, kafka, "Publishes ledger.journal_entry.posted", "Kafka Protocol")

    Rel(reconciler, keycloak, "Caches M2M token in memory (short refresh)", "OAuth2 Client Credentials")
    Rel(reconciler, config, "Reads reconciliation window & drift thresholds", "HTTP/JSON")
    Rel(reconciler, kafka, "Consumes pending / settlement events", "Kafka Protocol")
    Rel(reconciler, provider, "Queries simulated status / statement", "HTTP/JSON")
    Rel(reconciler, ledger, "Queries entries and triggers compensation if needed", "HTTP/JSON")
    Rel(reconciler, mongo, "Records reconciliation result & drift (reconciliation_db)", "Mongo Driver")
    Rel(reconciler, localstack, "Archives reconciliation reports", "AWS SDK (S3)")

    Rel(notifier, keycloak, "Caches M2M token in memory (short refresh)", "OAuth2 Client Credentials")
    Rel(notifier, kafka, "Consumes transfer.events", "Kafka Protocol")
    Rel(notifier, auth, "Resolves contact destination at dispatch (profiles:read)", "HTTP/JSON")
    Rel(notifier, mongo, "Deduplicates deliveries (notifications_db)", "Mongo Driver")
    Rel(notifier, localstack, "Publishes edge notifications", "AWS SDK (SNS/SQS)")
    Rel(notifier, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")

    Rel(config, mongo, "Persists versioned parameters (config_db)", "Mongo Driver")
    Rel(config, redis, "Caches active config", "RESP")
    Rel(config, kafka, "Publishes config.parameter.updated", "Kafka Protocol")

    Rel(auth, mongo, "Stores principals & clients (auth_db)", "Mongo Driver")
    Rel(auth, redis, "Tracks revoked sessions/tokens", "RESP")

    Rel(orchestrator, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
    Rel(ledger, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
    Rel(reconciler, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
    Rel(apiGateway, kibana, "Ships access & 429 rate-limit logs", "HTTP / Log Shipper")
    Rel(clientBff, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
    Rel(backofficeBff, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
    Rel(config, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
    Rel(auth, kibana, "Ships structured JSON logs (no PII)", "HTTP / Log Shipper")
```

---

## 3. Sequence Diagram — `timeout + retry` & Async Reconciliation

```mermaid
sequenceDiagram
    autonumber
    actor C as Client (client-app)
    participant G as api-gateway (Rate Limit)
    participant B as client-bff
    participant O as payment-orchestrator
    participant I as Idempotency Store (Redis/PostgreSQL)
    participant L as ledger-api
    participant P as External Provider (Simulated)
    participant R as reconciliation-worker

    rect rgb(255, 235, 235)
        Note over C,P: Scenario A — WITHOUT Idempotency Key (Double Debit Risk)
        C->>G: POST /transfers (amount 100)
        G->>B: Forward (within quota)
        B->>O: POST /transfers (amount 100)
        O->>L: Debit source account (100)
        L-->>O: 201 Created (entry-1)
        O->>P: Submit settlement
        P--xO: Network timeout (but provider settled!)
        C->>G: Retry POST /transfers (amount 100)
        G->>B: Forward (within quota)
        B->>O: Retry POST /transfers (amount 100)
        O->>L: Debit source account AGAIN (100)
        L-->>O: 201 Created (entry-2 - DOUBLE DEBIT!)
    end

    rect rgb(232, 245, 233)
        Note over C,R: Scenario B — WITH Idempotency Key + Async Reconciliation (Retry-Safe)
        C->>G: POST /transfers (Idempotency-Key: K1, amount 100)
        G->>B: Forward (within quota)
        B->>O: Forward transfer + Idempotency-Key: K1
        O->>I: Reserve K1 (payload hash)
        I-->>O: OK (new operation)
        O->>L: Append Journal Entry (idempotencyKey: K1)
        L-->>O: 201 Created (entry-1)
        O->>P: Submit settlement (K1)
        P--xO: Network timeout
        O->>O: Transition state to UNKNOWN_PENDING_RECONCILIATION
        C->>G: Retry POST /transfers (Idempotency-Key: K1, amount 100)
        G->>B: Forward (within quota)
        B->>O: Forward retry + Idempotency-Key: K1
        O->>I: Lookup K1
        I-->>O: K1 already exists (same payload)
        O-->>B: 202 Accepted (existing transfer / no duplicate debit)
        B-->>G: 202 Accepted (pending reconciliation status)
        G-->>C: 202 Accepted (pending reconciliation status)

        Note over R,L: Asynchronous Resolution (reconciliation-worker)
        R->>P: Query status for transfer / K1
        alt Provider settled
            P-->>R: SETTLED
            R->>O: Mark transfer SETTLED (no duplicate debit)
        else Provider confirms NOT executed
            P-->>R: NOT_FOUND / REJECTED
            R->>L: Append compensating reversal referencing entry-1
            L-->>R: 201 Created (reversal-entry-1)
            R->>O: Mark transfer FAILED -> REVERSED
        end
    end
```
