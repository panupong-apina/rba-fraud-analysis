# Optimization notes

Status: In progress

Timings and query plans recorded while working with the `logins` table
(about 31.2 million rows, 8.3 GB on disk).

## Environment

- PostgreSQL 18.7, default configuration
- OS: Windows 11
- CPU: AMD Ryzen 7 7735HS with Radeon Graphics
- RAM: 16 GB
- Disk: SSD

## Loading

Loading the CSV through a raw table and inserting into `logins` took about
13 minutes (`sql/02_load_logins.sql`).

The first `COUNT` on the table right after loading ran for several minutes
without finishing. A later `COUNT(*)` finished in about 4 seconds. I did not
capture a query plan or check for locks at the time, so the cause is not
confirmed. `VACUUM (ANALYZE)` is now part of the load script, so the table
is ready for queries as soon as loading ends.

## Index creation

Three indexes were created in `sql/03_create_indexes.sql` (`idx_logins_user_ts`,
`idx_logins_ts`, and the partial index `idx_logins_ato`), followed by
`ANALYZE logins`. Total build time was **2 min 46 sec**.

## Query log

| Query | State | Execution time | Scan / Plan | Notes |
|---|---|---:|---|---|
| q01 min and max of `login_ts` | No index on `login_ts` | 17.7 s | Parallel Seq Scan (2 workers) | Read 1,091,289 pages (~8.3 GB), almost none from shared buffers |
| q01 min and max of `login_ts` | Index `idx_logins_ts` | **1.08 ms** | Index Only Scan (forward & backward) | ~16,300x faster; `Heap Fetches: 0`, only 10 buffers accessed (warm cache) |
| q02 unique users & avg logins | No index on `user_id` | 27.9 s | Seq Scan + External Merge Sort | No parallel workers; spilled 367 MB to disk (`work_mem` exceeded) |
| q02 unique users & avg logins | Index `idx_logins_user_ts` | **7.78 s** | Index Only Scan | ~3.6x faster; `Heap Fetches: 0`, eliminated disk sort |

Full plans are in `sql/07_optimization/`.

## Observations

- **Full-table scans are I/O-bound:** Scanning the 8.3 GB table takes ~17 seconds
  on default `shared_buffers`.
- **B-tree endpoints eliminate full scans (q01):** With `idx_logins_ts`,
  PostgreSQL reads only the first and last entries of the index instead of
  scanning 31.2M rows, dropping execution time from 17.7 s to 1.08 ms.
- **Pre-sorted indexes remove disk spills (q02):** `COUNT(DISTINCT user_id)`
  previously forced a 367 MB external disk sort. Because `idx_logins_user_ts`
  stores `user_id` in sorted order, PostgreSQL switched to an Index Only Scan
  with zero heap fetches, cutting runtime from 27.9 s to 7.78 s.