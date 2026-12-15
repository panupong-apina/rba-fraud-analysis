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

## Query log

| Query | State | Execution time | Scan | Notes |
|---|---|---|---|---|
| q01 min and max of `login_ts` | No index on `login_ts` | 17.7 s | Parallel Seq Scan, 2 workers | Read 1,091,289 pages (about 8.3 GB), almost none from shared buffers |
| q01 min and max of `login_ts` | Index on `login_ts` | Planned | | |

Full plans are in `sql/07_optimization/`.

## Observations

- Any query that scans the whole table costs about 17 seconds, because the
  table is far larger than the default `shared_buffers` and has to be read
  again each time.
- q01 only needs the smallest and largest `login_ts`. With an index on that
  column, PostgreSQL can read the two ends of the index instead of the table.