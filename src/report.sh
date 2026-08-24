#!/bin/bash
# report.sh
# Usage: bash report.sh clean_log.csv
# Prints a summary table of targeted ports from failed login attempts

if [ $# -ne 1 ]; then
    echo "Usage: bash report.sh <log_file>"
    exit 1
fi

LOG_FILE="$1"

if [ ! -f "$LOG_FILE" ]; then
    echo "Error: File '$LOG_FILE' not found."
    exit 1
fi

echo "Target Port Analysis"
echo "--------------------"

awk -F',' '/Failed password/ {
    for (i=1; i<=NF; i++) {
        gsub(/ /, "", $i)        # Remove all spaces from this field
        if ($i ~ /^port=/) {
            split($i, a, "=")
            count[a[2]]++
        }
    }
}
END {
    for (port in count) {
        print "Port " port " : " count[port] " attempts"
    }
}' "$LOG_FILE" | sort -t' ' -k2 -n