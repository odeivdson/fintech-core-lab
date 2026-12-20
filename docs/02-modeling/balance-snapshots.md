# Balance Snapshots & Accounting Cutoff Design

Addresses **`TD-001`** (avoiding full-history scans when computing account balances) while preserving ledger immutability (`INV-02`) and rebuildability (`INV-08`).

## Snapshot Model (`account_balance_snapshots` in `ledger_db`)

| Field | Type | Description |
| :--- | :--- | :--- |
| `accountId` | `string` | Opaque account identifier (`INV-10`) |
| `currency` | `string` | `ISO 4217` currency code |
| `balanceMinorUnits` | `int64` | Computed net balance up to the watermark |
| `watermarkSequence` | `int64` | Monotonic sequence / cursor of the last included `Journal Entry` |
| `cutoffAtUtc` | `datetime` | UTC timestamp of the snapshot |
| `snapshotVersion` | `int32` | Schema/calculation version |

## Incremental Read Algorithm

1. Load latest snapshot `(balanceMinorUnits, watermarkSequence)` for `accountId`.
2. Sum only confirmed postings with `sequence > watermarkSequence`.
3. Return `snapshot.balanceMinorUnits + delta`.
4. If no snapshot exists (or snapshot is invalidated), rebuild from `sequence = 0` (`INV-08`).

## Guarantees
- **No double-counting or missed entries:** Strict `>` on an immutable monotonic `watermarkSequence` ensures every posting is counted exactly once.
- **Auditability:** Periodic cutoff snapshots (e.g., daily in production, configurable in lab) let auditors verify balance evolution without mutating history.
