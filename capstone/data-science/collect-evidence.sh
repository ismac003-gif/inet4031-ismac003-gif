#!/usr/bin/env bash
# Collect evidence for every control in controls.csv and write it to a new,
# timestamped folder. Each control gets its own file with the command, the
# expected result, the actual output and PASS/FAIL. results.csv summarizes them.
#
# Usage: ./capstone/data-science/collect-evidence.sh   (from anywhere)
# Needs: the data-science venv, kubectl access to the cluster, gh logged in.
# Read-only: it never changes the cluster, the database or git history.

set -u   # no -e: a failed check must be recorded, not stop the run

export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"
export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(git -C "$HERE" rev-parse --show-toplevel)"
PY="${VENV:-$HOME/data-science-venv}/bin/python"
STAMP="$(date +%Y-%m-%d-%H%M)"
OUT="$HERE/evidence/$STAMP"
mkdir -p "$OUT"
START=$(date +%s)
echo "id,control,status,evidence" > "$OUT/results.csv"
passes=0; fails=0; accepted=0

# record <id> <slug> <control text> <expected> <PASS|FAIL> <output>
record() {
  local id="$1" slug="$2" control="$3" expected="$4" status="$5" output="$6"
  local file="$id-$slug.txt"
  {
    echo "Control:  $id $control"
    echo "Run at:   $(date '+%Y-%m-%d %H:%M:%S %Z') on $(hostname)"
    echo "Expected: $expected"
    echo "Status:   $status"
    echo "---- output ----"
    echo "$output"
  } > "$OUT/$file"
  echo "$id,\"$control\",$status,evidence/$STAMP/$file" >> "$OUT/results.csv"
  printf '%-5s %-8s %s\n' "$id" "$status" "$control"
  case "$status" in
    PASS) passes=$((passes + 1)) ;;
    ACCEPTED) accepted=$((accepted + 1)) ;;
    *) fails=$((fails + 1)) ;;
  esac
}
check() { if eval "$1"; then echo PASS; else echo FAIL; fi; }

cd "$ROOT"

# ---- Environment checkpoint (not a control, but every run starts with it) ----
WEB_IP="$(kubectl get service web -o jsonpath='{.spec.clusterIP}' 2>/dev/null)"
{
  echo "== Environment checkpoint $(date) =="
  echo "--- git"; git log --oneline -1; git status --short | head -20
  echo "--- web /health"; curl -s -m 10 "http://$WEB_IP:8080/health"; echo
  echo "--- nodes"; kubectl get nodes 2>&1
  echo "--- pods"; kubectl get pods -A 2>&1
  echo "--- deploy log"; tail -n 3 "$HOME/deploy.log" 2>&1
  echo "--- disk and memory"; df -h / ; free -h
} > "$OUT/00-environment-checkpoint.txt" 2>&1
echo "      environment checkpoint saved"

# ---- Data and analysis controls ----
TMP="$(mktemp -d)"
o="$("$PY" "$HERE/generate.py" --seed 4031 --out "$TMP/regen.csv" 2>&1; sha256sum "$HERE/data/generated.csv" "$TMP/regen.csv")"
a="$(sha256sum < "$HERE/data/generated.csv")"; b="$(sha256sum < "$TMP/regen.csv")"
record C-01 dataset-reproducible "Dataset regenerates byte-for-byte from seed 4031" "both sha256 values identical" "$(check '[ "$a" = "$b" ]')" "$o"

o="$("$PY" "$HERE/data_quality.py" --data "$HERE/data/generated.csv" --out "$TMP/dq.csv" 2>&1)"; rc=$?
record C-02 data-quality "Dataset has 10000+ rows over 90+ days with a category on every row and a resolution time on every closed row" "data_quality.py exits 0" "$(check '[ $rc -eq 0 ]')" "$o"

n="$(grep -cE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|\b[0-9]{3}[-. ][0-9]{3}[-. ][0-9]{4}\b' "$HERE/data/generated.csv")"
record C-03 no-personal-data "Analysis data contains no emails or phone numbers (synthetic only)" "0 matching lines" "$(check '[ "$n" -eq 0 ]')" "lines with an email or phone pattern: $n"

o="$("$PY" "$HERE/analyze.py" --data "$HERE/data/generated.csv" --out "$TMP/out" 2>&1 | tail -n 1)"
d=""; for f in weekly_volume.csv resolution_by_category.csv category_ranking.csv staffing.csv; do
  cmp -s "$HERE/output/$f" "$TMP/out/$f" || d="$d $f"; done
record C-04 pipeline-reproducible "The three analysis CSVs and staffing.csv regenerate identically from one command" "no differences" "$(check '[ -z "$d" ]')" "$o
files that differ from the committed copies:${d:- none}"

pngs="$(ls -1 "$HERE"/output/chart_*.png 2>/dev/null)"; npng="$(echo "$pngs" | grep -c png)"
labels="$(grep -cE 'style\(ax, "' "$HERE/analyze.py")"
record C-05 charts-labeled "Three PNG charts exist, each drawn with a title and both axis labels with units" "3 PNGs and 3 style() calls" "$(check '[ "$npng" -ge 3 ] && [ "$labels" -ge 3 ]')" "$pngs
style(ax, title, xlabel, ylabel) calls in analyze.py: $labels"

p="$(grep -o '"trend_p_value": "[^"]*"' "$HERE/output/summary.json")"
record C-06 statistical-check "Growth trend is backed by a regression with p < 0.05" "trend_p_value below 0.05" "$(check 'echo "$p" | grep -q "< 0.0001"')" "$(cat "$HERE/output/stats.txt")"

words="$(wc -w < "$HERE/report.md")"
record C-07 report-for-dana "report.md is two pages or less and ends in a staffing recommendation" "<= 900 words and a Recommendation section" "$(check '[ "$words" -le 900 ] && grep -q "^## Recommendation" "$HERE/report.md"')" "words: $words
$(grep -A3 '^## Recommendation' "$HERE/report.md")"

o="$(grep -nE 'kubectl|psql|INSERT|DELETE|UPDATE ' "$HERE"/generate.py "$HERE"/analyze.py "$HERE"/data_quality.py)"
record C-08 analysis-read-only "The analysis never writes to the live database (it works on its own CSV)" "no kubectl, psql or write SQL in the scripts" "$(check '[ -z "$o" ]')" "${o:-no matches}"

# ---- Repository and supply-chain controls ----
o="$(git ls-files | grep -E '(^|/)\.env$|\.tfvars$|\.tfstate|\.dump$')"
record C-09 no-secret-files "No .env, tfvars, tfstate or database dump is tracked in git" "no matching tracked files" "$(check '[ -z "$o" ]')" "${o:-no tracked secret files}"

o="$(git grep -nIE 'ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}' -- . ':!capstone/data-science/evidence' | sed -E 's/(.{12}).*/\1... (value redacted)/')"
record C-10 no-token-patterns "No GitHub token, cloud key or private key pattern in tracked files" "0 matches" "$(check '[ -z "$o" ]')" "${o:-0 matches}"

o="$(wc -l "$HERE/requirements.txt" "$HERE/TOOL-VERSIONS.txt" 2>&1)"
record C-11 versions-recorded "Python packages and tool versions are recorded for rebuilds" "both files exist and are not empty" "$(check '[ -s "$HERE/requirements.txt" ] && [ -s "$HERE/TOOL-VERSIONS.txt" ]')" "$o"

o="$("$PY" -c 'import sys; print(sys.prefix)' 2>&1)"
record C-12 isolated-env "Analysis runs from its own virtualenv, not system pip" "sys.prefix is ~/data-science-venv" "$(check 'echo "$o" | grep -q data-science-venv')" "$o"

# ---- Change control ----
o="$(gh api 'repos/{owner}/{repo}/rules/branches/master' --jq '.[] | select(.type=="required_status_checks") | .parameters.required_status_checks[].context' 2>&1)"
nreq="$(echo "$o" | grep -cE 'tofu fmt|render the Prometheus|security scan')"
record C-13 master-protected "master requires the three Deploy gate checks (protect-master ruleset)" "3 required checks listed" "$(check '[ "$nreq" -ge 3 ]')" "$o"

o="$(git log origin/master --first-parent -5 --format='%h %s' 2>&1)"
nm="$(echo "$o" | grep -c 'Merge pull request')"
record C-14 changes-via-pr "Every recent change to master arrived through a merged pull request" "5 of the last 5 first-parent commits are PR merges" "$(check '[ "$nm" -eq 5 ]')" "$o"

# ---- Platform controls (the system the analysis describes) ----
h="$(curl -s -m 10 "http://$WEB_IP:8080/health")"
record C-15 app-healthy "statustracker web answers /health" "{\"status\":\"ok\"}" "$(check 'echo "$h" | grep -q ok')" "$h"

o="$(kubectl get deployment web -o jsonpath='pod runAsUser={.spec.template.spec.securityContext.runAsUser} container runAsUser={.spec.template.spec.containers[0].securityContext.runAsUser} allowPrivilegeEscalation={.spec.template.spec.containers[0].securityContext.allowPrivilegeEscalation}' 2>&1)"
record C-16 web-non-root "web container runs as non-root UID 10001 with privilege escalation off" "runAsUser=10001 and allowPrivilegeEscalation=false" "$(check 'echo "$o" | grep -q 10001 && echo "$o" | grep -q "allowPrivilegeEscalation=false"')" "$o"

o="$(kubectl get deployment web db -o jsonpath='{range .items[*]}{.metadata.name}: cpu={.spec.template.spec.containers[0].resources.limits.cpu} memory={.spec.template.spec.containers[0].resources.limits.memory}{"\n"}{end}' 2>&1)"
record C-17 resource-limits "web and db have CPU and memory limits" "both lines show cpu= and memory= values" "$(check '[ "$(echo "$o" | grep -cE "cpu=[0-9].* memory=[0-9]")" -eq 2 ]')" "$o"

o="$(kubectl get networkpolicy db-clients -o jsonpath='podSelector={.spec.podSelector.matchLabels.app} allowed={.spec.ingress[*].from[*].podSelector.matchLabels.app}' 2>&1)"
record C-18 db-network-policy "Only web and db-exporter may reach the database (db-clients NetworkPolicy)" "policy selects db and allows web" "$(check 'echo "$o" | grep -q "podSelector=db" && echo "$o" | grep -q web')" "$o"

o="$(crontab -l 2>&1 | grep -E 'backup|deploy')"
record C-19 backups-scheduled "Database backups and the pull-based deploy run on a schedule" "crontab has a backup and a deploy line" "$(check 'echo "$o" | grep -q backup && echo "$o" | grep -q deploy')" "$o"

# ---- Accepted risks: recorded honestly, expected to show the gap ----
o="$(kubectl get networkpolicy -o name 2>&1)"
if echo "$o" | grep -qi 'default-deny'; then st=PASS; elif echo "$o" | grep -q db-clients; then st=ACCEPTED; else st=FAIL; fi
record C-20 default-deny "No default-deny NetworkPolicy; only db is protected (accepted risk R-06)" "ACCEPTED while only db-clients exists; PASS once a default-deny policy is added" "$st" "$o"

rm -rf "$TMP"
END=$(date +%s)
{
  echo "passed: $passes  accepted risk: $accepted  failed: $fails"
  echo "duration: $((END - START)) seconds (target: under 300)"
} | tee "$OUT/summary.txt"
rm -rf "$HERE/evidence/latest"; cp -r "$OUT" "$HERE/evidence/latest"
echo "Evidence written to capstone/data-science/evidence/$STAMP (copied to evidence/latest)"
[ "$fails" -eq 0 ]
