#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Slow opt-in mutation testing with PITest, then apply the report stylesheet.
set -e

ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

./mvnw -Pmutation test-compile org.pitest:pitest-maven:mutationCoverage
cp tools/pit-style.css target/pit-reports/style.css
echo "Mutation report: target/pit-reports/index.html"
