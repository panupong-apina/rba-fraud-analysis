# rba-fraud-analysis
Account takeover detection on 31.2M login records using SQL (PostgreSQL): detection rules, rule evaluation, and query optimization.


## Overview

Account takeover happens when someone other than the owner logs in to an
account, usually with stolen or guessed credentials. This project looks for
those logins in the RBA dataset, a synthesized record of more than 31.2 million
login attempts by 4.3 million unique users of a single sign-on service.

The work is done in SQL on PostgreSQL. It covers loading and cleaning the
data, writing detection rules, measuring how well each rule separates
account takeovers from normal logins, and tuning the slower queries. Selected
alerts are written up as case investigations.


## Dataset

The [Login Data Set for Risk-Based Authentication](https://zenodo.org/records/6782156)
(Wiefling et al., 2022) was synthesized from logins to a Norwegian single
sign-on service between February 2020 and February 2021. It is published
under CC BY 4.0.

Each row is one login attempt, with the user ID, timestamp, IP address,
location, device and browser details, and whether the login succeeded. Two
flags mark the rows of interest: `is_attack_ip` for IP addresses found in a
known attacker dataset, and `is_account_takeover` for logins that the
service's incident response team identified as account takeovers.

The data is not stored in this repository. See [data/README.md](data/README.md)
for download steps, the full data dictionary, and known limitations.

## Key findings (in progress)

- **Extreme class imbalance:** Only **141** rows (138 unique users) out of
  31.27 million logins are labelled as account takeovers (~4.5 per million).
- **High failure volume:** Only **40.1%** of login attempts succeed, and
  **9.9%** of all attempts come from flagged attack IPs.
- **IP blocklists alone are not enough:** Filtering on successful logins from
  attack IPs captures **76 of 141** takeovers (53.9% recall) but generates
  **804,415 false positives**, while **64 takeovers (45.4%)** occur from
  non-attack IPs. See [analysis/01_data_overview.md](analysis/01_data_overview.md)
  for details.
- **Query optimization impact:** Adding targeted indexes (`sql/03_create_indexes.sql`,
  built in 2m 46s) reduced `MIN/MAX(login_ts)` from **17.7 s to 1.08 ms** and
  `COUNT(DISTINCT user_id)` from **27.9 s to 7.78 s** by replacing full-table
  scans and a 367 MB disk sort with Index Only Scans. See
  [analysis/03_optimization_notes.md](analysis/03_optimization_notes.md).
- **Behavioral rule outperforms IP blocklist:** Successful logins from a new
  country (`R01`) capture **67 of 141** takeovers (47.5% recall) with
  **63,303 false positives** (0.1057% precision, ~945 FP/TP) — delivering
  **~11x higher precision and F1 score** than the attack-IP baseline (`R03`)
  while cutting alert volume by **12.7x**. See
  [analysis/02_rule_performance.md](analysis/02_rule_performance.md).

![R01 vs. R03 comparison](figures/r01_vs_r03_comparison.png)

## Project status

| Part | Location | Status |
|---|---|---|
| Data loading and cleaning | `sql/00` to `sql/02` | Done |
| Data overview | `sql/04_exploration/`, `analysis/01_data_overview.md` | Done |
| Detection rules | `sql/05_detection_rules/` | In progress |
| Rule evaluation | `sql/06_evaluation.sql` | Planned |
| Query optimization | `sql/03_create_indexes.sql`, `sql/07_optimization/` | In progress |
| Case investigations | `cases/` | Planned |
| Dashboard | `dashboard/` | Planned |

## Repository structure

```
rba-fraud-analysis/
├── data/          # Download steps and data dictionary (no data files)
├── sql/           # Numbered scripts, in the order they are run
├── analysis/      # Written findings
├── cases/         # Case investigation write-ups
├── scripts/       # Python scripts that generate the charts
├── figures/       # Charts used in the README and analysis notes
└── dashboard/     # Power BI report
```

## How to reproduce

Requires PostgreSQL 18.

1. Download the dataset by following [data/README.md](data/README.md).
2. Run `sql/00_create_database.sql` while connected to the default `postgres` database.
3. Connect to `rba_fraud` and run `sql/01_create_tables.sql`.
4. Set the CSV path in `sql/02_load_logins.sql`, then run it. Loading took about 13 minutes on my machine.
5. Run the remaining scripts in numeric order.
