#!/bin/bash
# sanitize.sh
# Usage: bash sanitize.sh auth.log
# Cleans the raw auth log using sed transformations

# Check if argument is provided
if [ $# -ne 1 ]; then
    echo "Usage: bash sanitize.sh <log_file>"
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="clean_log.csv"

# Check if the input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: File '$INPUT_FILE' not found."
    exit 1
fi

sed \
    -e '/\[CORRUPT-DATA\]/d' \
    -e 's/user=root/user=SYS_ADMIN/g' \
    -e 's/user=admin/user=SYS_ADMIN/g' \
    -e 's/|/,/g' \
    "$INPUT_FILE" > "$OUTPUT_FILE"

echo "Done! Cleaned log saved to $OUTPUT_FILE"