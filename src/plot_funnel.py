"""Draw the funnel chart from the CSV exported from query 02.

Usage:
    python src/plot_funnel.py data/funnel.csv images/funnel.png

Brand colours: ink #1B2A41 for bars, coral #E4572E only for the step with the biggest drop.
"""
import sys

import matplotlib.pyplot as plt
import pandas as pd

INK, CORAL, GREY = "#1B2A41", "#E4572E", "#5B6575"


def main(csv_path: str, out_path: str) -> None:
    df = pd.read_csv(csv_path).sort_values("step")
    worst = df["pct_of_previous_step"].iloc[1:].idxmin()  # weakest step-to-step conversion
    colors = [CORAL if i == worst else INK for i in df.index]

    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.barh(df["step_name"], df["sessions"], color=colors)
    ax.invert_yaxis()
    for y, (n, pct) in enumerate(zip(df["sessions"], df["pct_of_previous_step"])):
        label = f"{n:,.0f}" if pd.isna(pct) else f"{n:,.0f}  ({pct:.0f} % of previous)"
        ax.text(n, y, "  " + label, va="center", color=GREY, fontsize=9)
    ax.set_xlabel("Sessions")
    ax.set_title("Where sessions drop out of the funnel", loc="left", color=INK, fontweight="bold")
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    fig.tight_layout()
    fig.savefig(out_path, dpi=200)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
