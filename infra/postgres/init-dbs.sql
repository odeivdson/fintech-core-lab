-- Deterministic logical databases for the financial core (ADR-0005).
-- Local lab only (TD-002). Each service owns an exclusive logical database.
CREATE DATABASE ledger_db;
CREATE DATABASE payments_db;
