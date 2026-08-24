#!/usr/bin/env bash
# Runs the full IDS pipeline end-to-end on the synthetic sample log:
#   sanitize -> report -> timeline -> detect
#
# Usage:
#   python3 data/generate_sample_log.py
#   bash eval/run_pipeline.sh

set -e

cd "$(dirname "$0")/.."

echo "=== 1. Sanitize ==="
bash src/sanitize.sh data/auth.log
mv clean_log.csv data/clean_log.csv

echo
echo "=== 2. Report (targeted ports) ==="
bash src/report.sh data/clean_log.csv

echo
echo "=== 3. Timeline (failed attempts per hour) ==="
bash src/timeline.sh data/clean_log.csv

echo
echo "=== 4. Detect brute-force IPs + generate firewall rules ==="
bash src/detect.sh data/clean_log.csv data/whitelist.txt data/firewall_rules.sh

echo
echo "=== firewall_rules.sh (first 5 lines) ==="
head -5 data/firewall_rules.sh
