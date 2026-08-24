#!/bin/bash
# timeline.sh
# Usage: bash timeline.sh clean_log.csv
# Shows how many failed login attempts occurred in each hour of the day

if [ $# -ne 1 ]; then
    echo "Usage: bash timeline.sh <log_file>"
    exit 1
fi

LOG_FILE="$1"

if [ ! -f "$LOG_FILE" ]; then
    echo "Error: File '$LOG_FILE' not found."
    exit 1
fi

# awk filters Failed password lines, extracts HH from "YYYY-MM-DD HH:MM:SS"
awk -F',' '/Failed password/ {
    split($1, dt, " ")
    split(dt[2], t, ":")
    hour = t[1]
    count[hour]++
}
END {
    for (h in count) {
        print h, count[h]
    }
}' "$LOG_FILE" | sort -k1,1n | awk '{printf "Hour %s: %d failed attempts\n", $1, $2}'