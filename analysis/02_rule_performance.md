# Rule performance

Evaluation of the detection rules in `sql/05_detection_rules/`:
- **R03 (Baseline):** `r03_success_from_attack_ip.sql` — Successful logins from flagged attack IPs.
- **R01 (Behavioral):** `r01_new_country_login.sql` — Successful logins from a country the user has not used before (excluding the user's first login).
- **R01 Supporting Analysis:** `r01_flag_breakdown.sql` — Breakdown of new-country logins by `login_successful` and `is_account_takeover`.

---

## 1. Why R01 filters on successful logins only

Before comparing rules, `r01_flag_breakdown.sql` checks whether R01 should flag all new-country login attempts or only successful ones (`login_successful = true`):

| `login_successful` | `is_account_takeover` | Logins | % of new-country alerts |
|---|---|---:|---:|
| `false` | `false` | 21,969 | 25.7429% |
| `false` | `true` | 1 | 0.0012% |
| `true` | `false` | 63,303 | 74.1774% |
| `true` | `true` | 67 | 0.0785% |

- **High cost for minimal gain:** Failed logins make up **25.74%** (21,970 rows) of all new-country alerts, yet contain only **1** labelled account takeover (the same `login_successful = false` edge case noted in `01_data_overview.md`). Including failed attempts increases alert volume by **+34.67%** (`21,970 / 63,370`) to gain just **+0.71 percentage points** in recall (`1 / 141`).
- **Security context:** Failed attempts are already blocked at authentication and do not carry the same immediate risk as successful logins.

### Illustrative business impact (ROSI & Marginal Analysis)

Because the dataset does not include monetary values, the following uses **illustrative assumptions** to show cost sensitivity: loss per ATO = **10,000**, cost per alert = **2**, total ATOs = **141** (baseline loss without rules = **1,410,000**).

- **R01 (Successful logins only):**
  - Risk mitigation: `67 × 10,000` = **670,000** (47.52% recall)
  - Alert cost: `63,370 × 2` = **126,740**
  - Net benefit: **+543,260** | **ROSI = +428.64%**
- **R01 (All logins — including failed):**
  - Risk mitigation: `68 × 10,000` = **680,000** (48.23% recall)
  - Alert cost: `85,340 × 2` = **170,680**
  - Net benefit: **+509,320** | **ROSI = +298.41%**
- **Marginal analysis (adding failed logins):** Capturing 1 extra ATO adds **+10,000** in benefit but **+43,940** in alert cost (`21,970 × 2`), resulting in a **-33,940** marginal net loss. Including failed logins only breaks even if the loss per ATO exceeds the cost per alert by more than **21,970x**.

*(Note: Real-world decisions also weigh non-monetary factors such as customer friction, brand reputation, and switching costs. Under these trade-offs, R01 is scoped to `login_successful = true`.)*

---

## 2. Rule comparison: R01 vs. R03

| Metric | R01: New Country (Success) | R03: Attack IP (Success) | Difference (R03 vs. R01) |
|---|---:|---:|---|
| True Positives (TP) | 67 | 76 | +9 cases |
| False Positives (FP) | 63,303 | 804,415 | +741,112 cases |
| Total Alerts | 63,370 | 804,491 | +741,121 (~12.7x) |
| Precision | **0.1057%** | 0.0094% | R01 is ~11.2x higher |
| Recall (of 141 ATOs) | 47.52% | **53.90%** | +6.38 percentage points |
| F1 Score | **0.0021** | 0.0002 | R01 is ~11.2x higher |
| FP per TP | **944.82** | 10,584.41 | R03 is ~11.2x worse |

![R01 vs. R03 comparison](../figures/r01_vs_r03_comparison.png)

### Precision–recall trade-off and F1 score

Comparing rules by raw true positives alone is misleading under extreme class imbalance (141 ATOs in 31.27M logins). Although R03 catches 9 more takeovers than R01 (+6.38 percentage points in recall), R01 achieves **~11.2x higher precision** while generating **12.7x fewer alerts**.

Using the **F1 score** (the harmonic mean of precision and recall, which penalizes the lower metric more heavily):
- **R01:** `2 × (0.001057 × 0.4752) / (0.001057 + 0.4752)` ≈ **0.0021**
- **R03:** `2 × (0.000094 × 0.5390) / (0.000094 + 0.5390)` ≈ **0.0002**

On overall statistical balance, **R01 outperforms R03 by roughly 11x**.

### Business impact (ROSI & Marginal Analysis)

Applying the same illustrative assumptions (loss per ATO = **10,000**, cost per alert = **2**):

- **R01 (New Country):** Risk mitigation **670,000** vs. alert cost **126,740** → Net benefit **+543,260** (**ROSI = +428.64%**).
- **R03 (Attack IP):** Risk mitigation **760,000** vs. alert cost **1,608,982** → Net benefit **-848,982** (**ROSI = -52.77%**), meaning alert costs exceed the prevented loss.
- **Marginal analysis (switching from R01 to R03):** Catching 9 additional ATOs yields **+90,000** in marginal benefit, but requires **741,121** extra alerts (**+1,482,242** marginal cost) — a marginal net loss of **-1,392,242**. Switching to R03 only breaks even if loss per ATO is more than **82,347x** the cost per alert (`741,121 / 9`), making R03 viable only for near-zero-cost automated actions.

### Operational feasibility and next steps

- **Alert fatigue:** R03 generates **10,584.41 false alerts per true case** (~2,058 alerts/day), which is unmanageable for manual review. R01 cuts this burden by ~11x to **944.82 FP per TP** (~162 alerts/day).
- **Conclusion:** As a standalone rule, **R01 is clearly stronger and more cost-effective than R03**. However, at ~945 false alerts per true case, R01 is still better suited for **step-up authentication (e.g., OTP/MFA)** rather than manual investigation.
- **Next step (`sql/06_evaluation.sql`):** Evaluate rule combinations (**`R01 AND R03`** for high-precision alerts, and **`R01 OR R03`** for combined recall) alongside daily alert volume (`alerts_per_day`).