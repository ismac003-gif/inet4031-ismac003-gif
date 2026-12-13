#!/usr/bin/env bash
# One command for the whole analysis: generate the data, check its quality, and
# write every CSV, chart, statistic and staffing number.
# Usage: ./capstone/data-science/run_pipeline.sh   (from anywhere)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PY="${VENV:-$HOME/data-science-venv}/bin/python"
cd "$HERE"
mkdir -p data output

echo "== 1/3 generate (seed 4031)"
"$PY" generate.py --seed 4031 --out data/generated.csv
sha256sum data/generated.csv

echo "== 2/3 data quality"
"$PY" data_quality.py --data data/generated.csv --out output/data_quality.csv | tail -n 1

echo "== 3/3 analysis"
"$PY" analyze.py --data data/generated.csv --out output | tail -n 1
ls -1 output
