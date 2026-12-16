# Data overview

Summary of the `logins` table from `sql/04_exploration/01_data_overview.sql`
and `sql/04_exploration/02_flag_breakdown.sql`.

## Time range

The data covers 3 February 2020 to 28 February 2021, which matches the
period given in the dataset documentation.

## Row and user counts

- **Total logins:** 31,269,264 rows (about 31.27 million). The dataset
  documentation describes more than 33 million login attempts.
- **Unique users:** 4,304,857 users (about 4.3 million). The documentation
  describes more than 3.3 million users.
- **Average logins per user:** 7.2637.


## Login success rate

The overall login success rate is **40.11%** (40.1079%), which is relatively
low and shows that most attempts fail. This makes it worth checking whether
failed logins are concentrated in specific users or IP addresses.

## Account takeovers

There are **141** labelled account takeover rows across **138** unique users
(about 4.5 rows per million logins). Because positive cases are rare, each
case shifts recall by about 0.7 percentage points; rule evaluations should
report raw case counts alongside percentages.

## Logins from attack IPs

There are **3,096,977** logins from flagged attack IPs, or about **9.9%** of
all login attempts.

## Flag breakdown

Distribution of logins across `login_successful`, `is_attack_ip`, and
`is_account_takeover`:

| `login_successful` | `is_attack_ip` | `is_account_takeover` | Logins | % of total |
|---|---|---|---:|---:|
| `false` | `false` | `false` | 16,435,336 | 52.5607% |
| `false` | `true` | `false` | 2,292,485 | 7.3314% |
| `false` | `true` | `true` | 1 | 0.0000% |
| `true` | `false` | `false` | 11,736,887 | 37.5349% |
| `true` | `false` | `true` | 64 | 0.0002% |
| `true` | `true` | `false` | 804,415 | 2.5725% |
| `true` | `true` | `true` | 76 | 0.0002% |

### Key takeaways for rule design

- **Edge case in labels:** 1 account takeover row is marked
  `login_successful = false` (from an attack IP).
- **Attack IP alone is too noisy (R03 baseline):** Successful logins from
  attack IPs total 804,491 rows. They capture **76 of 141** account takeovers
  (53.9% recall), but with **804,415 false positives** (about 0.0094% precision,
  or roughly 10,584 false alerts per true case).
- **Behavioral rules are necessary:** **64 of 141** account takeovers (45.4%)
  succeed from IPs *not* flagged as attack IPs, accounting for nearly all of
  R03's 65 false negatives. Relying on an IP blocklist alone misses almost half
  of all takeovers, which motivates behavioral rules such as new-country login
  detection (`R01`).