# Vision and Initial Intent — `fintech-core-lab`

> **Status:** Active draft (Milestone 0 — Bootstrap)
> **Last updated:** 2026-12-20

---

## 1. Business and Engineering Problem

In distributed financial flows, a transfer rarely happens inside a single database transaction. It crosses multiple network hops (orchestrator, internal ledger, message broker, and external settlement provider).

Without explicit guarantees for consistency, idempotency, and reconciliation, the system is exposed to high-impact failures:

- **Double debit:** automatic retries after a network timeout without an `Idempotency Key` execute the financial transfer twice.
- **Silent loss:** failures between a local database commit and event publication leave services in an inconsistent state.
- **Balance drift:** discrepancies between the internal balance and the external provider's statement go unnoticed until a customer reports them.
- **Operational opacity:** destructive `UPDATE` statements on balances erase accounting history and make it impossible to explain how an account reached its current value.

The goal of **`fintech-core-lab`** is to model, incrementally implement, and validate under controlled fault injection a reference financial architecture that makes these risks explicit, testable, and auditable.

---

## 2. Initial Target SLOs (Laboratory)

> **Note:** These values are design targets for simulated local scenarios (`NBomber` + `docker-compose`), not production measurements.

| Dimension | Metric / SLI | Initial Target SLO | Evaluation Window |
| :--- | :--- | :--- | :--- |
| **Latency (`ledger-api`)** | Write `Journal Entry` (`POST`) | `p95 < 150 ms` · `p99 < 300 ms` | Controlled load run |
| **Latency (`payment-orchestrator`)** | Async transfer acceptance | `p95 < 250 ms` · `p99 < 500 ms` | Controlled load run |
| **Availability (conceptual)** | Success rate on valid requests | `>= 99.9%` | Simulated 30-day window |
| **Accounting Correctness** | Violations of `sum(debits) == sum(credits)` | `0` (strict invariant) | Continuous (tests & audit) |
| **Idempotency** | Duplicate financial effects under repeated retries | `0` (strict invariant) | Chaos & concurrency tests |
| **Reconciliation Window** | Maximum time to detect simulated drift | `<= 5 min` (short batch cycle) | `reconciliation-worker` run |

---

## 3. In-Scope

- Immutable append-only ledger modeling based on double-entry bookkeeping.
- Transfer orchestration with an explicit state machine, including `UNKNOWN_PENDING_RECONCILIATION`.
- End-to-end idempotency using `Idempotency Key` and versioned event contracts.
- Resilience strategy featuring bounded `timeout`, *retry* with backoff, Circuit Breaker, and **DLQ** routing.
- Asynchronous reconciliation against a simulated external provider with drift detection.
- Centralized authentication via **Keycloak (OAuth2/OIDC)** for human accounts (`customer`/`operator` with PKCE) and M2M service accounts, paired with `auth-api` as the mutable profile/audit adapter (`INV-10`).
- Business parameterization API (`config-api`), split edge BFFs (`client-bff` & `backoffice-bff` in NestJS), simple customer dashboard (`client-app`), and operator console (`backoffice-web`).
- Structured observability with **Elasticsearch + Kibana** and local AWS emulation via **LocalStack**.
- Automated unit, integration (**xUnit**), E2E UI (**Cypress**), load, and fault-injection (**NBomber**) tests.
- Living docs-as-code artifacts (ADRs, C4/sequence diagrams, trade-offs, tech debt, BLUF and STAR reports).

---

## 4. Out-of-Scope

- Real integrations with banks, payment rails, or production settlement providers.
- Certified regulatory compliance (PCI-DSS, central bank licensing, production privacy operations) — only conceptual best practices apply.
- Corporate IAM compliance, MFA operations, KYC/AML, or production fraud engines — Keycloak runs locally in `start-dev` mode strictly for the lab (`TD-002`).
- Multi-region operation, managed cloud high availability, or production CD pipelines.
- Any real customer data, company names, or private credentials.
