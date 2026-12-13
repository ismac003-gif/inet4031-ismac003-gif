# Architecture: Applied Data Science Track

```mermaid
flowchart LR
  subgraph GH[GitHub]
    PR[Pull request] --> GATE[Deploy gate: tofu fmt and validate, Prometheus chart render, Checkov]
    GATE --> M[(master, protect-master ruleset)]
  end
  subgraph VM[Ubuntu VM]
    subgraph PIPE[Analysis pipeline, ~/data-science-venv]
      G[generate.py, seed 4031] --> CSV[(data/generated.csv)]
      CSV --> Q[data_quality.py] --> DQ[output/data_quality.csv]
      CSV --> A[analyze.py] --> OUT[3 CSVs, 3 PNGs, stats.txt, staffing.csv, summary.json]
      OUT --> R[report.md for Dana]
    end
    EV[collect-evidence.sh] --> EVD[(evidence/YYYY-MM-DD-HHMM)]
    subgraph K3S[k3s cluster]
      WEB[web Deployment, UID 10001] --> DB[(db: Postgres, db-clients policy)]
      EXP[db-exporter] --> DB
      PROM[Prometheus, monitoring ns]
    end
    CRON[cron: deploy.sh every 2 min, backup.sh every 5 min] --> K3S
  end
  M -- git pull --> CRON
  M -- git clone --> PIPE
  EV -. read-only checks .-> PIPE
  EV -. kubectl get, curl /health .-> K3S
  EV -. gh api ruleset .-> M
```

## Design decisions
- **Analyze a generated CSV, not the live tickets table.** The table has no category or resolution time, and changing the schema of the running app was not needed to answer Dana's question. The pipeline never touches the database (control C-08).
- **Seeded and dated.** A fixed seed and a fixed end date make every run produce the same file, so anyone can check the numbers (C-01, C-04).
- **No new pods.** The analysis runs from a virtualenv and exits, so the cluster's memory budget is unchanged.
- **Evidence is read-only and repeatable.** `collect-evidence.sh` only reads files, `kubectl get`, `curl` and `gh api`, and writes a new timestamped folder every run.

## Request path the evidence script checks
`curl` on the VM -> web Service ClusterIP :8080 -> web pod (non-root) -> `db` Service :5432 -> db pod, allowed only from pods labeled `app: web` or `app: db-exporter` by the `db-clients` NetworkPolicy.
