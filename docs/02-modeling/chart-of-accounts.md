# Chart of Accounts (`ledger-api`)

Minimal logical account taxonomy backing the immutable double-entry ledger ([ADR-0001](../01-adrs/ADR-0001-double-entry-ledger.md)).

## Account Types

| Account Type | Prefix / Example | Purpose | Normal Balance | Overdraft Allowed? |
| :--- | :--- | :--- | :--- | :--- |
| **`LIABILITY`** | `acct:customer:{id}` | Customer wallet/deposit balance owed by the platform to the customer. | `CREDIT` | **No** (`INV-09`) |
| **`ASSET`** | `acct:settlement:external` | Funds held with or owed by the simulated external settlement provider. | `DEBIT` | **Yes** (tracked via reconciliation) |
| **`CLEARING`** | `acct:clearing:transfers` | Temporary transit account while a transfer is `RESERVED` / `SUBMITTED` / `UNKNOWN_PENDING_RECONCILIATION`. | `CREDIT` / `ZERO` after settlement | **Yes** (transit only; target net zero) |
| **`FEE`** | `acct:revenue:transfer-fees` | Platform fee revenue collected on settled transfers. | `CREDIT` | **No** |
| **`SUSPENSE`** | `acct:suspense:drift` | Holds unexplained amounts flagged during reconciliation until investigation or compensating entry. | Neutral (investigated to zero) | **Yes** (exception tracking only) |

## Canonical Posting Examples (Minor Units, `USD`)

### 1. Transfer Reservation (`$100.00`)
- **DEBIT** `acct:customer:origin-01` — `10000` (`USD`)
- **CREDIT** `acct:clearing:transfers` — `10000` (`USD`)

### 2. External Settlement Confirmation (`$100.00`, `$1.00` fee)
- **DEBIT** `acct:clearing:transfers` — `10000` (`USD`)
- **CREDIT** `acct:settlement:external` — `9900` (`USD`)
- **CREDIT** `acct:revenue:transfer-fees` — `100` (`USD`)

### 3. Compensating Reversal (Original Reservation Failed)
- **DEBIT** `acct:clearing:transfers` — `10000` (`USD`)
- **CREDIT** `acct:customer:origin-01` — `10000` (`USD`)
- `reversesJournalEntryId`: references step 1 entry ID (original entry remains untouched, `INV-02` & `INV-03`).
