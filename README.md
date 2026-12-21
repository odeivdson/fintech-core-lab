# fintech-core-lab

![Status](https://img.shields.io/badge/Status-In%20Progress-blue)
![Stack](https://img.shields.io/badge/Stack-.NET%2010%20%C2%B7%20NestJS%20%C2%B7%20Kafka%20%C2%B7%20PostgreSQL%20%C2%B7%20MongoDB%20%C2%B7%20Redis%20%C2%B7%20Keycloak%20%C2%B7%20Kibana%20%C2%B7%20LocalStack-512BD4)
![Docs](https://img.shields.io/badge/Docs-Docs--as--Code-2E8B57)
![Architecture](https://img.shields.io/badge/Architecture-Hexagonal%20%C2%B7%20DDD-orange)
[![Docs & Structure CI](https://github.com/odeivdson/fintech-core-lab/actions/workflows/docs-ci.yml/badge.svg)](https://github.com/odeivdson/fintech-core-lab/actions/workflows/docs-ci.yml)
[![Secret Scanning CI](https://github.com/odeivdson/fintech-core-lab/actions/workflows/security-ci.yml/badge.svg)](https://github.com/odeivdson/fintech-core-lab/actions/workflows/security-ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A public distributed financial architecture laboratory focused on **immutable double-entry ledgers**, **end-to-end idempotency**, **fault resilience**, **asynchronous reconciliation**, and technical defense in an **Architecture Review Board (ARB)**.

---

## Initial Intent (Charter)

Distributed financial systems fail in silent and costly ways: networks partition, timeouts leave transfer state uncertain, poorly designed retries trigger double debits, and in-place balance updates erase the audit trail.

**`fintech-core-lab`** exists to design, document, and verifiably test how to prevent:

- **Double debits** during `timeout + retry` scenarios and message redeliveries.
- **Silent loss** of events or transactions stuck in indeterminate states.
- **Balance drift** between the internal ledger and external providers.
- **Lack of traceability** for accounting audits, compliance reviews, and incident diagnosis.

> All content in this repository uses 100% fictional domains, accounts, and scenarios for educational and engineering portfolio purposes.

---

## Engineering Principles

1. **Immutable Ledger (Double-Entry):** No accounting entry is overwritten or deleted. Corrections happen exclusively through compensating entries (reversals), guaranteeing a complete audit trail and `sum(debits) == sum(credits)`.
2. **End-to-End Idempotency:** Every mutating operation accepts and persists an `Idempotency Key` bound to the logical request contract, making retries and replays safe.
3. **Reconciliation as a First-Class Process:** Divergences are not silent exceptions. Ambiguous states (`UNKNOWN_PENDING_RECONCILIATION`) and drift have explicit detection and resolution workflows.
4. **Decisions Recorded Before or Alongside Code (ADRs):** No meaningful structural decision lives only in code or chat; rationale, alternatives, and trade-offs are versioned in `docs/`.

---

## 4-Phase Roadmap

- [ ] **Phase 1 — Ledger, invariants, and foundations:** Domain modeling, accounting invariants, chart of accounts, base event contracts, `building-blocks/contracts`, `ledger-api` (double-entry + Outbox), and logical MongoDB DB-per-service setup (`ADR-0001`–`ADR-0003`).
- [ ] **Phase 2 — Orchestration, idempotency, auth, config, and resilience:** `payment-orchestrator`, **Kong** API Gateway (DB-less + Redis rate limiting), **Keycloak** realm (`customer`/`operator`/`service`), `auth-api` (profile/audit adapter), `config-api`, `client-bff` & `backoffice-bff` (**NestJS** + Keycloak), persistent `Idempotency Key`, Outbox relay, retry/Circuit Breaker, Kafka DLQ, `mock-provider`, LocalStack init, Elasticsearch/Kibana logging, and **xUnit** + **NBomber** suites.
- [ ] **Phase 3 — Reconciliation, drift handling, notifications, and UIs:** `reconciliation-worker` (worker + read API), `notification-worker` (Kafka → LocalStack SNS/SQS), discrepancy/drift classification, S3 report archiving, `client-app`, `backoffice-web`, and **Cypress** E2E suites.
- [ ] **Phase 4 — Architecture Review Board (ARB) simulation, BLUF, and STAR:** Full technical architecture defense, trade-off review, paying down priority tech debt, and executive (BLUF) + impact (STAR) reports.

---

## Reference Stack

- **Backend Runtime:** .NET 10 LTS (C#) for core services · **NestJS (TypeScript / Node.js)** for `client-bff` and `backoffice-bff`
- **Storage (Polyglot — [ADR-0005](docs/01-adrs/ADR-0005-polyglot-persistence-postgres-and-mongodb.md)):** **PostgreSQL 17** (`ledger_db`, `payments_db`) · **MongoDB 8.0** (`config_db`, `reconciliation_db`, `notifications_db`, `auth_db`)
- **Cache & Locks / Fast Idempotency:** Redis
- **Messaging:** Apache Kafka (KRaft mode)
- **Edge & Rate Limiting:** Kong 3.9 Gateway (`infra/api-gateway/kong.yml`, DB-less + Redis-backed `429` rate limiting) in front of split BFFs
- **Identity & Access:** Keycloak 26 (OAuth2/OIDC — PKCE for UIs, dedicated Client Credentials for M2M)
- **Observability:** Elasticsearch + Kibana (`observability` profile in Docker Compose)
- **Cloud Emulation:** AWS LocalStack (S3, SQS, SNS, Secrets Manager)
- **Testing:** xUnit (unit/integration), Cypress (E2E UI), and NBomber (load and chaos)
- **Local Infrastructure:** Docker Compose (`infra/docker-compose.yml`)

---

## Navigation Index (`docs/`)

| Folder | Content |
| :--- | :--- |
| [`docs/00-intent/`](docs/00-intent/) | Vision, initial SLOs, scope, and ubiquitous domain glossary |
| [`docs/01-adrs/`](docs/01-adrs/) | Versioned Architecture Decision Records (ADRs) and index |
| [`docs/02-modeling/`](docs/02-modeling/) | Domain invariants, state machines, and event data contracts |
| [`docs/03-diagrams/`](docs/03-diagrams/) | C4 and sequence diagrams in Mermaid (`.mmd`) |
| [`docs/04-tradeoffs/`](docs/04-tradeoffs/) | Living matrix of architectural trade-offs and reassessment triggers |
| [`docs/05-tech-debt/`](docs/05-tech-debt/) | Conscious technical debt ledger (`TD-XXX`) |
| [`docs/06-reports/bluf/`](docs/06-reports/bluf/) | Executive reports in BLUF (*Bottom Line Up Front*) format |
| [`docs/06-reports/star/`](docs/06-reports/star/) | Engineering impact narratives in STAR format |
| [`docs/07-runbooks/`](docs/07-runbooks/) | Operational runbooks (DLQ redrive, drift investigation, kill-switch) |
| [`docs/templates/`](docs/templates/) | Reusable templates for ADRs, trade-offs, tech debt, BLUF, and STAR |
| [`contracts/`](contracts/) | Machine-readable starter contracts (`OpenAPI 3.1` & `AsyncAPI 3.0`) |

---

## Monorepo Structure

```text
fintech-core-lab/
├── docs/                  # Docs-as-code (charter, ADRs, modeling, diagrams, reports)
├── src/
│   ├── apps/              # User & operator frontends
│   │   ├── backoffice-web/
│   │   └── client-app/
│   ├── services/          # Independent backend services (Hexagonal Architecture)
│   │   ├── auth-api/
│   │   ├── backoffice-bff/
│   │   ├── client-bff/
│   │   ├── config-api/
│   │   ├── ledger-api/
│   │   ├── notification-worker/
│   │   ├── payment-orchestrator/
│   │   └── reconciliation-worker/
│   └── building-blocks/   # Shared libraries (contracts, idempotency, observability)
├── tests/                 # Cross-service integration (xUnit), E2E (Cypress), and load/chaos (NBomber)
├── infra/                 # Local Docker Compose (MongoDB, Redis, Kafka KRaft, LocalStack, Kibana)
└── scripts/               # Bootstrap and documentation validation scripts
```

> **Test placement rule:** Every module under `src/` (`apps/*`, `services/*`, `building-blocks/*`) hosts its own co-located unit tests in `<module>/tests/unit/`. Root `tests/` is reserved for cross-service integration, E2E UI, and load/chaos suites.

---

## Quick Start

### Validate documentation (docs-as-code)

```powershell
# PowerShell 7 / Windows
pwsh ./scripts/validate-docs.ps1
```

```bash
# Bash / Linux / macOS
./scripts/validate-docs.sh
```

### Verify environment and structure

```powershell
pwsh ./scripts/init-lab.ps1
```

```bash
./scripts/init-lab.sh
```

### Start local infrastructure (when working on services)

```bash
# Core stack (MongoDB, Redis, Kafka KRaft, AWS LocalStack)
docker compose -f infra/docker-compose.yml up -d

# Core + observability stack (adds Elasticsearch + Kibana on http://localhost:5601)
docker compose -f infra/docker-compose.yml --profile observability up -d
```
