from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.ticker import StrMethodFormatter
import pandas as pd


def main() -> None:
    get_r01_vs_r03_chart()


def get_r01_vs_r03_chart() -> None:
    """
    Plot Recall (%) and False Positives per True Positive (FP/TP)
    comparing detection rules R01 vs. R03.

    Source: outputs from sql/05_detection_rules/r01_new_country_login.sql
            and sql/05_detection_rules/r03_success_from_attack_ip.sql
    """
    rule_df = pd.DataFrame(
        {
            "rule": ["R01\n(New Country)", "R03\n(Attack IP)"],
            "recall_percent": [47.52, 53.90],
            "tp_label": ["47.52%\n(67 / 141 ATOs)", "53.90%\n(76 / 141 ATOs)"],
            "fp_per_tp": [944.82, 10_584.41],
            "fp_label": ["945\n(~162 alerts/day)", "10,584\n(~2,058 alerts/day)"],
        }
    )

    colors = ["#1f77b4", "#a6a6a6"]
    fig, axes = plt.subplots(nrows=1, ncols=2, figsize=(10.5, 4.8))

    # 1. Recall Plot
    rule_df.plot.bar(
        x="rule",
        y="recall_percent",
        rot=0,
        legend=False,
        color=colors,
        width=0.5,
        ax=axes[0],
    )
    axes[0].bar_label(axes[0].containers[0], labels=rule_df["tp_label"], padding=4, fontsize=9.5)
    axes[0].set_ylim(0, 68)
    axes[0].set_xlabel("")
    axes[0].set_ylabel("Recall (%)")
    axes[0].set_title("Effectiveness: ATO Recall", fontweight="bold", pad=10)

    # 2. False Positive per True Positive Plot
    rule_df.plot.bar(
        x="rule",
        y="fp_per_tp",
        rot=0,
        legend=False,
        color=colors,
        width=0.5,
        ax=axes[1],
    )
    axes[1].bar_label(axes[1].containers[0], labels=rule_df["fp_label"], padding=4, fontsize=9.5)
    axes[1].set_ylim(0, 13_000)
    axes[1].yaxis.set_major_formatter(StrMethodFormatter("{x:,.0f}"))
    axes[1].set_xlabel("")
    axes[1].set_ylabel("False Positives per True Positive")
    axes[1].set_title("Operational Cost: Alert Fatigue (Lower is Better)", fontweight="bold", pad=10)

    # Clean styling for both subplots
    for ax in axes:
        ax.spines["top"].set_visible(False)
        ax.spines["right"].set_visible(False)
        ax.yaxis.grid(True, linestyle="--", alpha=0.4)
        ax.set_axisbelow(True)

    fig.suptitle(
        "R01 catches nearly as many ATOs as R03 with ~11x fewer false alerts",
        fontsize=12.5,
        fontweight="bold",
        y=0.98,
    )

    plt.tight_layout(rect=[0, 0, 1, 0.93])

    # Save to rba-fraud-analysis/figures/r01_vs_r03_comparison.png
    output_path = Path(__file__).resolve().parent.parent / "figures" / "r01_vs_r03_comparison.png"
    output_path.parent.mkdir(parents=True, exist_ok=True)
    plt.savefig(output_path, dpi=300, bbox_inches="tight")
    plt.show()


if __name__ == "__main__":
    main()