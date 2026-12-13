
## How to run this: Capstone, Applied Data Science track
Everything below runs on the VM as your normal user, from the repository root. Details and troubleshooting are in `capstone/data-science/RUNBOOK.md`.

1. Create the Python environment (once per VM):
   ```bash
   sudo apt-get install -y python3-venv jq
   python3 -m venv ~/data-science-venv
   ~/data-science-venv/bin/pip install --timeout 120 --retries 10 -r capstone/data-science/requirements.txt
   ```
   If PyPI times out, use the apt fallback in RUNBOOK step 1.
2. Regenerate the dataset, charts, statistics and staffing numbers with one command:
   ```bash
   ./capstone/data-science/run_pipeline.sh
   ```
3. Collect evidence for the 20 controls in `capstone/data-science/controls.csv` (needs `kubectl` and `gh auth login`):
   ```bash
   ./capstone/data-science/collect-evidence.sh
   ```
4. Read the result: `capstone/data-science/report.md` (staffing recommendation for Dana), `RISK-REGISTER.md`, `ARCHITECTURE.md`.
