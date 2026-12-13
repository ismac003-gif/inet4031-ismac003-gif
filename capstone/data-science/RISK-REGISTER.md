# Risk Register: Applied Data Science Track

Scores are likelihood (1-5) x impact (1-5), so 1 to 25. **Before** is the risk at Week 11 kickoff; **After** is the risk once the mitigation was built. Owners come from the Harborlight cast.

| ID | Risk | L | I | Before | Mitigation (what I built) | L | I | After | Owner | Control |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R-01 | Dana staffs the desk from numbers that cannot be reproduced, so nobody can check them | 4 | 5 | 20 | Seeded generator, one-command pipeline, committed outputs, reproducibility checks in the evidence script | 1 | 5 | 5 | Sam Whitfield | C-01, C-04 |
| R-02 | Synthetic data is mistaken for real Harborlight data and the recommendation is trusted too far | 3 | 5 | 15 | DATA.md lists what was planted; report.md states "synthetic" in the first lines and in Assumptions | 2 | 4 | 8 | Dana Okafor | C-07 |
| R-03 | Real personal data ends up in a shared dataset | 2 | 5 | 10 | Generator uses only invented titles and "Depot 1-8"; evidence script scans for emails and phone numbers | 1 | 5 | 5 | Elena Brandt | C-03 |
| R-04 | The staffing number is wrong because handling time is a guess | 4 | 4 | 16 | Handling minutes and utilization are stated inputs in analyze.py and the report; the +20% case is shown | 3 | 3 | 9 | Priya Nair | C-07 |
| R-05 | A secret (database password, GitHub token) is committed to the public repo | 3 | 5 | 15 | .env, tfvars, tfstate and dumps git-ignored; evidence script checks tracked files and token patterns | 1 | 5 | 5 | Elena Brandt | C-09, C-10 |
| R-06 | Any pod in the cluster can reach web (no default-deny NetworkPolicy) | 3 | 3 | 9 | Accepted for this sprint: only db is protected by db-clients; adding default-deny needs allows for web, exporter and Prometheus first | 3 | 3 | 9 | Sam Whitfield | C-18, C-20 |
| R-07 | The analysis scripts change the live database by mistake | 2 | 4 | 8 | Pipeline works only on its own CSV; evidence script proves no kubectl/psql/write SQL in the scripts | 1 | 4 | 4 | Sam Whitfield | C-08 |
| R-08 | A rebuild on a new VM fails because packages cannot be installed (PyPI timed out during kickoff) | 4 | 3 | 12 | requirements.txt and TOOL-VERSIONS.txt committed; RUNBOOK gives the apt fallback with --system-site-packages | 2 | 3 | 6 | Idiris Ismacil | C-11, C-12 |
| R-09 | An unreviewed change reaches master and breaks the pipeline or the app | 3 | 4 | 12 | protect-master ruleset requires the three Deploy gate checks; all work merged by pull request | 1 | 4 | 4 | Marcus Reyes | C-13, C-14 |
| R-10 | Database backups live on the same VM, so a lost VM loses the backups too | 3 | 5 | 15 | Accepted for this sprint: backups run every 5 minutes, but an off-VM copy is future work | 3 | 5 | 15 | Marcus Reyes | C-19 |

## Summary
- Total score before: 132. Total after: 70 (a 47% reduction).
- Largest remaining risks: R-10 (15, backups on the same VM), then R-04 and R-06 (9 each).
- Accepted risks (R-06, R-10) appear in controls.csv as Accepted Risk or with a note, so an auditor sees them instead of discovering them.
