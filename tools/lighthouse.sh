#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Lighthouse on the report hub. Lighthouse cannot audit file:// URLs, so the
# reports are served on loopback for the run.
set -eu

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

command -v python3 >/dev/null 2>&1 || {
    echo "missing: python3 (serves the report on loopback)"
    exit 1
}
command -v lighthouse >/dev/null 2>&1 || {
    echo "missing: lighthouse (npm install -g lighthouse)"
    exit 1
}

OUT=target/lighthouse
LOG=$OUT/serve.log
rm -rf "$OUT"
mkdir -p "$OUT"

python3 -u -m http.server 0 --bind 127.0.0.1 --directory target >"$LOG" 2>&1 &
SRV=$!
trap 'kill "$SRV" 2>/dev/null || true' EXIT

# http.server prints "Serving HTTP on 127.0.0.1 port 41234 ..." once it is bound.
PORT=
i=0
while [ -z "$PORT" ] && [ "$i" -lt 50 ]; do
    PORT=$(sed -n 's/.* port \([0-9][0-9]*\).*/\1/p' "$LOG" 2>/dev/null || true)
    i=$((i + 1))
    [ -n "$PORT" ] || sleep 0.1
done
if [ -z "$PORT" ]; then
    cat "$LOG"
    echo "the local report server did not start"
    exit 1
fi

lighthouse --quiet \
    --chrome-flags="--headless=new" \
    --only-categories=performance,accessibility,best-practices,seo \
    --output=html --output=json \
    --output-path="$OUT/report" \
    "http://127.0.0.1:$PORT/reports.html"

# Accessibility, best practices and SEO are deterministic; performance is local
# timing and only reported.
python3 -c '
import json, sys
scores = {k: round(v["score"] * 100)
          for k, v in json.load(open(sys.argv[1]))["categories"].items()}
for name, score in scores.items():
    print(f"{name:15}{score:4}")
weak = [k for k in ("accessibility", "best-practices", "seo") if scores[k] < 100]
if weak:
    print("below 100: " + ", ".join(weak))
sys.exit(1 if weak else 0)
' "$OUT/report.report.json"

echo "Lighthouse report: $OUT/report.report.html"
