#!/bin/bash
# detect.sh
# Usage: bash detect.sh clean_log.csv whitelist.txt firewall_rules.sh
# Detects brute-force IPs and generates iptables block rules

if [ $# -ne 3 ]; then
    echo "Usage: bash detect.sh <log_file> <whitelist> <output_file>"
    exit 1
fi

LOG_FILE="$1"
WHITELIST="$2"
OUTPUT_FILE="$3"

# Clear/create output file
> "$OUTPUT_FILE"

# Extract IPs from Failed password lines, trim spaces, count, filter > 10
awk -F',' '/Failed password/ {
    for (i=1; i<=NF; i++) {
        gsub(/ /, "", $i)
        if ($i ~ /^ip=/) {
            split($i, a, "=")
            print a[2]
        }
    }
}' "$LOG_FILE" | sort | uniq -c | awk '$1 > 10 {print $1, $2}' | \

while read COUNT IP; do
    IS_WHITELISTED=0

    # Loop through whitelist manually, strip \r for Windows compatibility
    while IFS= read -r TRUSTED_IP || [ -n "$TRUSTED_IP" ]; do
        TRUSTED_IP=$(echo "$TRUSTED_IP" | tr -d '\r')   # <-- THE FIX
        if [ "$IP" = "$TRUSTED_IP" ]; then
            IS_WHITELISTED=1
            break
        fi
    done < "$WHITELIST"

    if [ "$IS_WHITELISTED" -eq 0 ]; then
        echo "iptables -A INPUT -s $IP -j DROP # Blocked after $COUNT failed attempts" >> "$OUTPUT_FILE"
        echo "Blocked: $IP ($COUNT attempts)"
    else
        echo "Skipped (whitelisted): $IP"
    fi
done

echo "Firewall rules saved to $OUTPUT_FILE"