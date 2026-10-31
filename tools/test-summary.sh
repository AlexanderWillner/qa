#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Print an ASCII summary of the JUnit results from the surefire reports.
set -u

DIR="target/surefire-reports"

if [ ! -d "$DIR" ]; then
    echo "No test reports found. Run 'mvn test' first."
    exit 1
fi

set -- "$DIR"/TEST-*.xml
if [ ! -e "$1" ]; then
    echo "No test reports found. Run 'mvn test' first."
    exit 1
fi

# Per-test rows: name|PASS or name|FAIL parsed from surefire XML.
ROWS=$(awk '
/<testcase / {
    line = $0
    name = line
    sub(/.* name="/, "", name)
    sub(/".*/, "", name)
    if (line ~ /\/>[[:space:]]*$/) {
        print name "|PASS"
    } else {
        current = name
        failed = 0
        skipped = 0
    }
}
/<(failure|error)[ >]/ { failed = 1 }
/<skipped[ >\/]/ { skipped = 1 }
/<\/testcase>/ {
    if (failed) { print current "|FAIL" }
    else if (skipped) { print current "|SKIP" }
    else { print current "|PASS" }
}
' "$@")

# Totals summed across all test classes.
TOTALS=$(awk -F'[:,]' '/Tests run/ { t+=$2; f+=$4; e+=$6; s+=$8 }
    END { printf "Tests run: %d, Failures: %d, Errors: %d, Skipped: %d", t, f, e, s }' "$DIR"/*.txt)

BORDER="+------------------------------------+--------+"

echo "$BORDER"
printf '| %-34s | %-6s |\n' "Test" "Result"
echo "$BORDER"
echo "$ROWS" | while IFS='|' read -r name status; do
    printf '| %-34.34s | %-6s |\n' "$name" "$status"
done
echo "$BORDER"
echo "$TOTALS"
