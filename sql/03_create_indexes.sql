-- Indexes for the logins table.
-- Run while connected to the rba_fraud database, after 02_load_logins.sql.
-- Note: Baseline timings in 07_optimization/ were recorded before these indexes were added.
-- Build times and query speedups are recorded in analysis/03_optimization_notes.md.

-- 1. Per-user history in time order.
-- Used by detection rules comparing a login with the user's earlier logins (R01, R02).
CREATE INDEX IF NOT EXISTS idx_logins_user_ts
    ON logins (user_id, login_ts);

-- 2. Time-range lookups and min/max timestamp queries (q01).
CREATE INDEX IF NOT EXISTS idx_logins_ts
    ON logins (login_ts);

-- 3. Labelled account takeover rows (partial index).
-- Stores only the 141 rows where is_account_takeover is true, keeping it small
-- and making case investigation lookups fast.
CREATE INDEX IF NOT EXISTS idx_logins_ato
    ON logins (login_id)
    WHERE is_account_takeover;

-- Candidate, to be added only if a query needs it:
--   (ip_address)    for "one IP, many accounts" lookups

-- Refresh planner statistics after creating indexes.
ANALYZE logins;
