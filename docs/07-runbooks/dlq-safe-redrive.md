# Runbook: Safe DLQ Redrive

- **Trigger:** Messages landing in `transfer.events.dlq`, `ledger.events.dlq`, `config.events.dlq`, or `auth.audit.events.dlq`.
- **Golden Rule:** **Never** redrive a DLQ until consumer idempotency (`INV-04`) is verified for the failing event type.

## Checklist
1. **Isolate the failure:** Inspect DLQ message headers (`eventId`, `correlationId`, `originalTopic`, `failureReason`, `failedAtUtc`) in Kafka/Kibana — never log raw PII (`INV-10`).
2. **Classify root cause:**
   - *Transient dependency outage* → fix/restore downstream dependency first.
   - *Poison pill / schema mismatch* → quarantine event, fix consumer contract, verify backward compatibility (`data-contracts.md`).
3. **Verify idempotency:** Confirm the target consumer deduplicates by `eventId` / `idempotencyKey` and will not trigger duplicate postings.
4. **Canary replay:** Replay 1 message first, verify logs/metrics (`correlationId`) and zero ledger invariant violations (`INV-01`).
5. **Full redrive & post-check:** Replay remaining eligible messages, confirm consumer lag drains, and record learnings in `docs/06-reports/bluf/` or a new tech-debt entry if needed.
