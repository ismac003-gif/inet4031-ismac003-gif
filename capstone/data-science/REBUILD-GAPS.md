# Rebuild Gap Log: Applied Data Science Track

Method: clone the repository into a fresh folder, follow only the README "How to run this" section and RUNBOOK.md, and record every step that failed or was missing.

| # | Date | Step | What went wrong | Fix | Fixed in |
| --- | --- | --- | --- | --- | --- |
| 1 | 2026-11-21 | Create venv and install packages | `pip install` timed out reaching PyPI | Documented the apt fallback with `--system-site-packages` in RUNBOOK step 1 | RUNBOOK.md |
| 2 | 2026-11-21 | Commit kickoff work | Re-running the setup block switched back to master, so the commit landed on local master and no PR was opened | Setup block in the README no longer runs `git checkout`; moved the commit to its branch | README section |
| 3 | 2026-12-13 | Fresh clone | The venv lives in the home folder and is not in git | README step 1 creates it before anything else | README section |


## Fresh-clone test (2026-12-13)
```
== 1/3 generate (seed 4031)
wrote 11649 rows to data/generated.csv (seed 4031)
972ce56dcb3ca961485aef846a48ae38a8df83315cc994d6c185f6ba2bce34d6  data/generated.csv
== 2/3 data quality
All data quality checks passed.
== 3/3 analysis
/tmp/fresh/capstone/data-science/analyze.py:69: Pandas4Warning: Series.dt.weekday is deprecated and will be removed in a future version. Use Series.dt.day_of_week instead.
  week_start = df["created_at"].dt.normalize() - pd.to_timedelta(df["created_at"].dt.weekday, unit="D")
/tmp/fresh/capstone/data-science/analyze.py:167: Pandas4Warning: Series.dt.weekday is deprecated and will be removed in a future version. Use Series.dt.day_of_week instead.
  weekdays = recent[recent["created_at"].dt.weekday < 5]
Wrote 3 CSVs, 3 PNGs, stats.txt, staffing.csv and summary.json to output/
category_ranking.csv
chart_busiest_categories.png
chart_resolution_distribution.png
chart_weekly_volume.png
data_quality.csv
resolution_by_category.csv
staffing.csv
stats.txt
summary.json
weekly_volume.csv
```
