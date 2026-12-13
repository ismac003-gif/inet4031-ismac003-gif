#!/usr/bin/env python3
"""Turn the incident dataset into the three analysis CSVs, three charts, a
statistical check, and the staffing numbers used in report.md.

Usage: python analyze.py [--data data/generated.csv] [--out output]

Writes:
  output/weekly_volume.csv          incidents per full week (Mon-Sun)
  output/resolution_by_category.csv median and 90th percentile hours per category
  output/category_ranking.csv       incident count per category, highest first
  output/chart_weekly_volume.png
  output/chart_resolution_distribution.png
  output/chart_busiest_categories.png
  output/stats.txt                  trend regression and Mann-Whitney test, in plain English
  output/staffing.csv               staffing arithmetic (today and +20% volume)
  output/summary.json               every headline number, for the report and the evidence script
"""
import argparse
import json
import math
import os

import matplotlib
matplotlib.use("Agg")            # the VM has no display
import matplotlib.pyplot as plt  # noqa: E402
import pandas as pd              # noqa: E402
from scipy import stats          # noqa: E402

# Staffing assumptions (stated in report.md). Hands-on agent minutes per incident,
# which is NOT the same as how long the incident stays open.
HANDLING_MIN = {
    "scanners and handhelds": 20,
    "dispatch app": 30,
    "printers and labels": 15,
    "logins and access": 10,
    "network": 40,
}
UTILIZATION = 0.75   # share of an agent's hour spent on incidents (breaks, meetings, follow-ups take the rest)
GROWTH = 1.20        # the +20% case Dana asked about
RECENT_WEEKS = 4     # staffing is based on the most recent four full weeks, because volume is growing

INK, MUTED, GRID = "#1f2937", "#6b7280", "#e5e7eb"
BLUE = "#2563eb"


def style(ax, title, xlabel, ylabel):
    ax.set_title(title, loc="left", fontsize=13, color=INK, pad=12)
    ax.set_xlabel(xlabel, color=MUTED)
    ax.set_ylabel(ylabel, color=MUTED)
    ax.tick_params(colors=MUTED)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    for s in ("left", "bottom"):
        ax.spines[s].set_color(GRID)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", default="data/generated.csv")
    ap.add_argument("--out", default="output")
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)
    out = lambda name: os.path.join(args.out, name)  # noqa: E731

    df = pd.read_csv(args.data, parse_dates=["created_at", "resolved_at"])
    closed = df[df["status"] == "closed"].copy()

    # 1. Weekly volume, full Monday-to-Sunday weeks only (a partial week would look like a drop).
    week_start = df["created_at"].dt.normalize() - pd.to_timedelta(df["created_at"].dt.weekday, unit="D")
    weekly = df.groupby(week_start).size().rename("incidents").reset_index()
    weekly.columns = ["week_start", "incidents"]
    first_full = df["created_at"].min().normalize()
    last_full = df["created_at"].max().normalize() - pd.Timedelta(days=6)
    weekly = weekly[(weekly["week_start"] >= first_full) & (weekly["week_start"] <= last_full)].reset_index(drop=True)
    weekly["week_start"] = weekly["week_start"].dt.date
    weekly.to_csv(out("weekly_volume.csv"), index=False)

    # 2. Time to resolve per category (median and 90th percentile; the data is skewed, so no means).
    res = (closed.groupby("category")["resolution_hours"]
           .agg(closed_incidents="count",
                median_hours="median",
                p90_hours=lambda s: s.quantile(0.9))
           .round(2).sort_values("median_hours").reset_index())
    res.to_csv(out("resolution_by_category.csv"), index=False)

    # 3. Incident count per category, highest first.
    rank = df["category"].value_counts().rename_axis("category").reset_index(name="incidents")
    rank["share_percent"] = (rank["incidents"] / len(df) * 100).round(1)
    rank.to_csv(out("category_ranking.csv"), index=False)

    # Chart 1: weekly volume with the fitted trend line.
    x = list(range(len(weekly)))
    reg = stats.linregress(x, weekly["incidents"])
    fig, ax = plt.subplots(figsize=(9, 4.8), dpi=150)
    ax.bar([str(w) for w in weekly["week_start"]], weekly["incidents"], color=BLUE, width=0.7)
    ax.plot(x, [reg.intercept + reg.slope * i for i in x], color=INK, linewidth=1.5,
            label=f"Trend: +{reg.slope:.1f} incidents per week")
    ax.yaxis.grid(True, color=GRID)
    ax.set_axisbelow(True)
    ax.tick_params(axis="x", rotation=60, labelsize=8)
    ax.legend(frameon=False, loc="upper left")
    style(ax, "Weekly incident volume is growing", "Week starting (Monday)", "Incidents per week (count)")
    fig.tight_layout()
    fig.savefig(out("chart_weekly_volume.png"))
    plt.close(fig)

    # Chart 2: distribution of resolution time per category (log scale, because of the long tail).
    order = res["category"].tolist()
    fig, ax = plt.subplots(figsize=(9, 4.8), dpi=150)
    major, minor = (int(v) for v in matplotlib.__version__.split(".")[:2])
    horizontal = {"orientation": "horizontal"} if (major, minor) >= (3, 10) else {"vert": False}
    ax.boxplot([closed.loc[closed["category"] == c, "resolution_hours"] for c in order],
               **horizontal, widths=0.55, showfliers=False, patch_artist=True,
               boxprops=dict(facecolor="#dbeafe", edgecolor=BLUE),
               medianprops=dict(color=INK, linewidth=2),
               whiskerprops=dict(color=MUTED), capprops=dict(color=MUTED))
    ax.set_yticks(range(1, len(order) + 1), order)
    ax.set_xscale("log")
    ticks = [0.25, 0.5, 1, 2, 4, 8, 24, 48]
    ax.set_xticks(ticks, [f"{t:g}" for t in ticks])
    ax.minorticks_off()
    ax.xaxis.grid(True, color=GRID)
    ax.set_axisbelow(True)
    style(ax, "Time to resolve by category (box = middle 50%, line = median)",
          "Hours from filed to closed (log scale)", "Category")
    fig.tight_layout()
    fig.savefig(out("chart_resolution_distribution.png"))
    plt.close(fig)

    # Chart 3: busiest categories.
    r = rank.iloc[::-1]
    fig, ax = plt.subplots(figsize=(9, 4.2), dpi=150)
    bars = ax.barh(r["category"], r["incidents"], color=BLUE, height=0.6)
    for b, v, p in zip(bars, r["incidents"], r["share_percent"]):
        ax.text(b.get_width() + 30, b.get_y() + b.get_height() / 2, f"{v:,} ({p}%)", va="center", color=INK, fontsize=9)
    ax.set_xlim(0, r["incidents"].max() * 1.2)
    ax.xaxis.grid(True, color=GRID)
    ax.set_axisbelow(True)
    style(ax, "Busiest categories over the 120 days", "Incidents (count)", "Category")
    fig.tight_layout()
    fig.savefig(out("chart_busiest_categories.png"))
    plt.close(fig)

    # Statistical checks.
    fast = closed.loc[closed["category"] == res.iloc[0]["category"], "resolution_hours"]
    slow = closed.loc[closed["category"] == res.iloc[-1]["category"], "resolution_hours"]
    mw = stats.mannwhitneyu(fast, slow, alternative="two-sided")
    def p_text(p):
        return "< 0.0001" if p < 1e-4 else f"{p:.4f}"

    growth_pct = reg.slope / weekly["incidents"].mean() * 100
    with open(out("stats.txt"), "w") as f:
        f.write("Trend test: linear regression of weekly incident count on week number\n")
        f.write(f"  weeks: {len(weekly)}, slope: {reg.slope:.2f} incidents/week, "
                f"r^2: {reg.rvalue ** 2:.3f}, p-value: {p_text(reg.pvalue)}\n")
        f.write(f"  In plain English: incidents grew by about {reg.slope:.0f} per week (about {growth_pct:.1f}% of an "
                f"average week), and a p-value this small means the growth is very unlikely to be chance.\n\n")
        f.write(f"Comparison: Mann-Whitney U test, '{res.iloc[0]['category']}' vs '{res.iloc[-1]['category']}' resolution hours\n")
        f.write(f"  medians: {fast.median():.2f} h vs {slow.median():.2f} h, U = {mw.statistic:.0f}, p-value: {p_text(mw.pvalue)}\n")
        f.write(f"  In plain English: {res.iloc[-1]['category']} incidents really do stay open far longer than "
                f"{res.iloc[0]['category']} incidents; the gap is not an accident of the sample.\n")

    # Staffing arithmetic: peak weekday hour over the most recent full weeks.
    recent_start = pd.Timestamp(weekly["week_start"].iloc[-RECENT_WEEKS])
    recent_end = pd.Timestamp(weekly["week_start"].iloc[-1]) + pd.Timedelta(days=7)
    recent = df[(df["created_at"] >= recent_start) & (df["created_at"] < recent_end)].copy()
    weekdays = recent[recent["created_at"].dt.weekday < 5]
    n_weekdays = weekdays["created_at"].dt.normalize().nunique()
    by_hour = weekdays.groupby(weekdays["created_at"].dt.hour).size() / n_weekdays
    peak_hour = int(by_hour.idxmax())
    mix = recent["category"].value_counts(normalize=True)
    avg_handle_min = sum(mix[c] * HANDLING_MIN[c] for c in mix.index)

    def agents(per_hour):
        return per_hour * (avg_handle_min / 60) / UTILIZATION

    business = by_hour.loc[7:16]  # 07:00-16:59, the working day
    rows = []
    for label, factor in (("today", 1.0), ("plus_20_percent", GROWTH)):
        peak = by_hour.max() * factor
        avg_bus = business.mean() * factor
        rows.append({
            "case": label,
            "peak_hour": f"{peak_hour:02d}:00",
            "incidents_in_peak_hour": round(peak, 1),
            "avg_incidents_per_hour_07_17": round(avg_bus, 1),
            "avg_handling_minutes": round(avg_handle_min, 1),
            "utilization": UTILIZATION,
            "agents_needed_peak_hour": round(agents(peak), 2),
            "agents_needed_peak_rounded_up": math.ceil(agents(peak)),
            "agents_needed_avg_business_hour": round(agents(avg_bus), 2),
        })
    staffing = pd.DataFrame(rows)
    staffing.to_csv(out("staffing.csv"), index=False)

    summary = {
        "rows": int(len(df)),
        "full_weeks": int(len(weekly)),
        "first_week_incidents": int(weekly["incidents"].iloc[0]),
        "last_week_incidents": int(weekly["incidents"].iloc[-1]),
        "trend_slope_per_week": round(reg.slope, 2),
        "trend_growth_percent_per_week": round(growth_pct, 2),
        "trend_p_value": p_text(reg.pvalue),
        "mannwhitney_p_value": p_text(mw.pvalue),
        "busiest_category": rank.iloc[0]["category"],
        "busiest_share_percent": float(rank.iloc[0]["share_percent"]),
        "slowest_category": res.iloc[-1]["category"],
        "slowest_median_hours": float(res.iloc[-1]["median_hours"]),
        "slowest_p90_hours": float(res.iloc[-1]["p90_hours"]),
        "staffing": rows,
    }
    with open(out("summary.json"), "w") as f:
        json.dump(summary, f, indent=2)

    print(weekly.tail(3).to_string(index=False))
    print(res.to_string(index=False))
    print(rank.to_string(index=False))
    print(open(out("stats.txt")).read())
    print(staffing.to_string(index=False))
    print(f"\nWrote 3 CSVs, 3 PNGs, stats.txt, staffing.csv and summary.json to {args.out}/")


if __name__ == "__main__":
    main()
