# QA Report: Applied Data Science Track

Author and tester: Idiris Ismacil (Local VM, individual). Test cases were drafted at kickoff (2026-11-21) before the pipeline existed, then run against the finished work. "Evidence" points to the file written by `collect-evidence.sh` or the command shown.

| ID | Test | Expected result | Result | Evidence |
| --- | --- | --- | --- | --- |
| TC-01 | Run `generate.py` twice with seed 4031 and compare sha256 | Hashes identical | Pass | evidence/latest/C-01-dataset-reproducible.txt |
| TC-02 | Run `data_quality.py` | 10000+ rows, 90+ days, 4+ categories, 0 closed rows missing resolution, exit 0 | Pass | evidence/latest/C-02-data-quality.txt |
| TC-03 | Search the dataset for emails and phone numbers | 0 matches | Pass | evidence/latest/C-03-no-personal-data.txt |
| TC-04 | Run `run_pipeline.sh` from a clean `output/` folder | 3 analysis CSVs, 3 PNGs, stats.txt, staffing.csv, summary.json created | Pass | `ls capstone/data-science/output` |
| TC-05 | Open each PNG | Each has a title, labeled axes and units | Pass | evidence/latest/C-05-charts-labeled.txt |
| TC-06 | Weekly volume regression | Positive slope, p < 0.05 | Pass (+13.0/week, p < 0.0001) | evidence/latest/C-06-statistical-check.txt |
| TC-07 | Median resolution per category vs DATA.md | Logins fastest, network slowest, same order as planted | Pass (1.49 h ... 12.27 h) | output/resolution_by_category.csv |
| TC-08 | report.md length and ending | Two pages or less; ends with a number of agents and the hours/categories to cover | Pass (about 650 words; 7 agents, 07:00-11:00) | evidence/latest/C-07-report-for-dana.txt |
| TC-09 | Fresh clone, follow only README and RUNBOOK | Pipeline runs and the dataset hash matches | Pass | REBUILD-GAPS.md (fresh-clone test) |
| TC-10 | Run `collect-evidence.sh` and time it | New timestamped folder, all controls PASS or ACCEPTED, under 300 seconds | Pass | evidence/latest/summary.txt |
| TC-11 | Pipeline is read-only against the live database | No kubectl, psql or write SQL in the scripts; ticket count unchanged | Pass | evidence/latest/C-08-analysis-read-only.txt |
| TC-12 | Change control | PR for this work passes the three required gate checks before merging | Pass | `gh pr checks week11-kickoff` |

Signed: Idiris Ismacil, author and tester.
