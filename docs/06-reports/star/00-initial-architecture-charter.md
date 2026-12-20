# STAR — Milestone 0: Architectural Foundation of `fintech-core-lab`

- **Date / Milestone:** 2026-12-20 · Milestone 0 (Bootstrap)
- **Role:** Principal Software Architect / Staff Engineer (portfolio lab)
- **Tags:** `docs-as-code` · `ledger` · `hexagonal-architecture` · `ddd` · `adr`

## Situation

In distributed financial systems, the most expensive bugs are rarely syntax errors — they are design flaws: `timeout + retry` causing double debits, in-place balance mutations erasing audit history, and silent drift between internal services and external providers.

When starting a public financial architecture lab (`fintech-core-lab`), there was a clear risk of jumping straight into business code and postponing invariants, trade-offs, and review criteria.

## Task

Structure a clean, auditable monorepo ready for 4 incremental phases, establishing prior to coding:
- clear **Hexagonal Architecture** module boundaries,
- ubiquitous language and non-negotiable domain invariants,
- initial ADR (`ADR-0001`), C4/sequence diagrams, and trade-off matrix,
- reusable templates and automated documentation validation scripts.

## Action

- **Docs-as-code governance:** organized `docs/` in progressive layers (`00-intent` → `06-reports`) with standardized templates for ADRs, trade-offs, tech debt, BLUF, and STAR reports.
- **Foundational decision (`ADR-0001`):** formally adopted an immutable append-only double-entry ledger, forbidding destructive `UPDATE` statements and restricting corrections to compensating entries.
- **Failure-oriented modeling:** defined 8 invariants (`INV-01` to `INV-08`), a state machine featuring `UNKNOWN_PENDING_RECONCILIATION`, and a sequence diagram contrasting `timeout + retry` with and without an `Idempotency Key`.
- **Explicit trade-offs and debt:** recorded 3 initial trade-offs (`TO-001`–`TO-003`) and 2 conscious lab debts (`TD-001`, `TD-002`).
- **Deterministic automation:** added `init-lab` and `validate-docs` scripts (PowerShell and Bash) and `infra/docker-compose.yml` (MongoDB, Redis, and Kafka KRaft with healthchecks).

## Result

- **Observed metrics:** Automated documentation validation passes (`scripts/validate-docs.ps1`), with 100% of ADRs containing required sections and all `.mmd` diagrams populated. Latency and throughput numbers remain **lab targets** (`vision.md`) to be measured in Phases 1 and 2.
- **Key takeaway:** Making ambiguous states (`UNKNOWN_PENDING_RECONCILIATION`) and invariants explicit before writing the first line of code cuts rework and makes architecture reviews objective.
- **Relevance for real-world systems (Staff / FDE):** Demonstrates living documentation discipline, explicit trade-off/debt management, and executive communication (BLUF/STAR) directly transferable to high-criticality financial environments.
