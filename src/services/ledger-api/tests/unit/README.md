# Unit Tests — `ledger-api`

Co-located **xUnit** unit tests for `ledger-api` domain and application layers (no external DB or broker required).

## Scope
- `JournalEntry` / `Posting` creation and zero-sum balance invariant (`INV-01`).
- Exact monetary arithmetic and `ISO 4217` currency enforcement (`INV-06`).
- Compensating reversal rules (`INV-03`) and handler orchestration with mocked outbound ports.
