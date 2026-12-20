# Living Architectural Trade-off Matrix

Use [`../templates/tradeoff-entry-template.md`](../templates/tradeoff-entry-template.md) to record new significant decisions.

| ID | Decision | Chosen Option | Discarded Options | Accepted Trade-off | Reversal Cost | Metric / Reassessment Trigger |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TO-001** | Accounting persistence model | **Immutable append-only ledger** with double-entry bookkeeping ([ADR-0001](../01-adrs/ADR-0001-double-entry-ledger.md)) | Direct `UPDATE` on balance column; single-entry log | Higher write volume and future need for read *snapshots* in exchange for complete auditability and verifiable balance | `High` | Balance query `p99` latency exceeding defined SLO or collection growth exceeding local lab budget |
| **TO-002** | Initial reconciliation strategy | **Short asynchronous batch** (`<= 5 min` window via `reconciliation-worker`) | Synchronous reconciliation in HTTP path; real-time streaming join | Drift detection is not instant (minutes window), reducing operational complexity and coupling to external provider | `Low` | Requirement demanding `< 30 s` detection SLA or sustained growth in `UNKNOWN_PENDING_RECONCILIATION` backlog |
| **TO-003** | Cross-service consistency | **Eventual consistency** (Kafka events + idempotency + reconciliation) | Distributed transactions (2PC / XA) across services and external provider | Transient divergence window across reserve/submit/settle in exchange for resilience, decoupling, and no global locks | `Medium` | Business invariant requiring strict atomicity across multiple external providers (infeasible over HTTP) |
