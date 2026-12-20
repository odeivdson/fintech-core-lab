# Runbook: Balance Drift Investigation

- **Trigger:** `reconciliation-worker` detects mismatch between `ledger-api` entries and simulated external provider status/statement, or non-zero balance in `acct:suspense:drift`.
- **Golden Rule:** **Never** patch balances with a destructive `UPDATE` (`INV-02`). Resolution happens strictly via trace + compensating `Journal Entry` (`INV-03`).

## Steps
1. **Scope the discrepancy:** Pull the affected `transferId`, `correlationId`, and `idempotencyKey` from `backoffice-web` reconciliation view (or `reconciliation-worker` Read API).
2. **Compare timelines:** Correlate `ledger-api` entries, `payment-orchestrator` state transitions, and external provider status query (`mock-provider`).
3. **Classify drift:**
   - *Timing lag* (in-flight settlement) → wait one reconciliation cycle (`<= 5 min` target).
   - *Provider settled, internal stuck in `UNKNOWN_PENDING_RECONCILIATION`* → finalize state to `SETTLED` (no duplicate debit).
   - *Provider confirmed NOT executed, internal reserved* → append compensating reversal referencing the original `journalEntryId` and transition `FAILED -> REVERSED`.
   - *Unexplained amount difference* → park difference in `acct:suspense:drift` pending manual resolution.
4. **Verify invariants:** Confirm `sum(debits) == sum(credits)` (`INV-01`) and `account_guards` matches ledger sum (`INV-08`, `INV-09`).
