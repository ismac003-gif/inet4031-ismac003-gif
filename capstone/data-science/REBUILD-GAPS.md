# Rebuild Gap Log: Applied Data Science Track

Method: clone the repository into a fresh folder, follow only the README "How to run this" section and RUNBOOK.md, and record every step that failed or was missing.

| # | Date | Step | What went wrong | Fix | Fixed in |
| --- | --- | --- | --- | --- | --- |
| 1 | 2026-11-21 | Create venv and install packages | `pip install` timed out reaching PyPI | Documented the apt fallback with `--system-site-packages` in RUNBOOK step 1 | RUNBOOK.md |
| 2 | 2026-11-21 | Commit kickoff work | Re-running the setup block switched back to master, so the commit landed on local master and no PR was opened | Setup block in the README no longer runs `git checkout`; moved the commit to its branch | README section |
| 3 | 2026-12-13 | Fresh clone | The venv lives in the home folder and is not in git | README step 1 creates it before anything else | README section |

