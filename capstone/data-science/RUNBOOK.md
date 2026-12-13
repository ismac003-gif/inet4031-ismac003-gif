# RUNBOOK: Applied Data Science Track

Everything runs on the VM as your normal user, from the repository root (`~/inet4031-ismac003-gif`). Nothing here changes the cluster or the database.

## 1. One-time setup on a VM
```bash
sudo apt-get install -y python3-venv jq
python3 -m venv ~/data-science-venv
~/data-science-venv/bin/pip install --timeout 120 --retries 10 -r capstone/data-science/requirements.txt
```
If PyPI times out (it did during kickoff), use Ubuntu's packages instead:
```bash
sudo apt-get install -y python3-pandas python3-matplotlib python3-scipy csvkit
rm -rf ~/data-science-venv && python3 -m venv --system-site-packages ~/data-science-venv
```
Check: `~/data-science-venv/bin/python -c "import pandas, matplotlib, scipy"` prints nothing.

## 2. Regenerate every output (one command, about 10 seconds)
```bash
./capstone/data-science/run_pipeline.sh
```
Expected: `wrote 11649 rows`, sha256 `972ce56d...`, `All data quality checks passed.`, then the list of files in `output/`. `git status` should show no changes to the CSVs, because the run is reproducible.

| Output | What it is |
| --- | --- |
| `output/data_quality.csv` | Row count, date range, nulls (criterion 1) |
| `output/weekly_volume.csv` | Incidents per full week |
| `output/resolution_by_category.csv` | Median and 90th percentile hours per category |
| `output/category_ranking.csv` | Incidents per category, highest first |
| `output/chart_*.png` | The three charts |
| `output/stats.txt` | Trend regression and Mann-Whitney test, in plain English |
| `output/staffing.csv`, `output/summary.json` | Staffing arithmetic and headline numbers used in report.md |

## 3. Collect evidence for the control matrix (under 5 minutes)
```bash
./capstone/data-science/collect-evidence.sh
```
It writes `capstone/data-science/evidence/<YYYY-MM-DD-HHMM>/` with one file per control, `results.csv` and `summary.txt`, and copies the run to `evidence/latest/` (the path `controls.csv` points to). Expected: 19 PASS, 1 ACCEPTED (C-20), 0 FAIL. Commit the new folder through a pull request.

## 4. Change an assumption (for example handling time)
Edit `HANDLING_MIN` or `UTILIZATION` at the top of `analyze.py`, run step 2, update the numbers in `report.md`, and open a pull request.

## 5. Recover from problems
| Symptom | Fix |
| --- | --- |
| `ModuleNotFoundError: pandas` | The venv is missing or empty: redo step 1 |
| `data_quality.py` fails | Someone edited `data/generated.csv` by hand: rerun step 2, which rewrites it from the seed |
| C-04 FAIL (CSVs differ) | Outputs were not regenerated after a code change: run step 2 and commit the outputs |
| C-13 FAIL | `gh auth status`; if logged in, check the protect-master ruleset still lists the three gate checks |
| C-15 to C-18 FAIL | The cluster is unhealthy: `kubectl get pods`, `tail ~/deploy.log`, then the Week 7-9 runbooks |
| Evidence script slower than 5 minutes | Check `kubectl` is not hanging on a stopped k3s: `sudo systemctl status k3s` |
