# Technical Debt Ledger

Conscious shortcuts and discovered debt tracked throughout the evolution of **`fintech-core-lab`**.
Use [`../templates/tech-debt-entry-template.md`](../templates/tech-debt-entry-template.md) to detail new entries.

| ID | Description | Origin | Impact | Risk if Unpaid | Paydown Trigger | Paydown Strategy |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TD-001** | **Balance projection/snapshot not yet implemented:** initial reads aggregate historical postings from the ledger. | `Conscious shortcut` | `Medium` | Progressive read latency degradation as entries per account grow during load tests (`NBomber`). | When balance queries hit `p95 > 150 ms` or at the start of Phase 2 (load testing). | Build a versioned incremental *read model*/snapshot while keeping the ledger as the source of truth (`INV-08`), verified by an automated rebuild test. |
| **TD-002** | **Local infra without authentication/TLS:** `infra/docker-compose.yml` exposes MongoDB, Redis, and Kafka on a local dev network without ACLs or mTLS. | `Conscious shortcut` | `Low` (local lab) / `Critical` (if reused outside lab) | Unauthorized access risk if copied into a shared, staging, or production environment. | Any use outside a local workstation or addition of cloud deployment pipelines. | Parameterize credentials via environment variables/secrets, enable Kafka SCRAM/ACLs, and enable authentication + TLS on MongoDB and Redis. |
