#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Verify prerequisites and print install hints.
# Usage: check.sh [java|docker|lint]
#   java    default: build, test and report locally (JDK 25, Unix tools)
#   docker  containerized runs (Docker, no local JDK needed)
#   lint    shared lint/hook toolchain (JDK 25, git, pre-commit, python3, uv, node)
set -u

mode=${1:-java}
fail=0

# hint <text>: collect missing pieces, printed together at the end.
hint() {
    echo "missing: $1"
    fail=1
}

for tool in awk grep sed rm cp head cut; do
    command -v "$tool" >/dev/null 2>&1 ||
        hint "$tool (Unix tools - macOS/Linux: preinstalled, Windows: use Git Bash)"
done

if [ ! -x ./mvnw ]; then
    hint "./mvnw (Maven wrapper, part of this repo; on Windows: sh ./mvnw)"
fi

# The container image brings its own JDK; only Docker has to be present.
if [ "$mode" = "docker" ]; then
    if ! docker info >/dev/null 2>&1; then
        hint "running Docker (https://www.docker.com/get-started)"
    fi
fi

if [ "$mode" != "docker" ]; then
    if command -v java >/dev/null 2>&1; then
        VER=$(java -version 2>&1 | head -1)
        MAJOR=$(echo "$VER" | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p')
        if [ "$MAJOR" != "25" ]; then
            echo "wrong Java: $VER - this project needs JDK 25 (JAVA_HOME currently: ${JAVA_HOME:-unset})"
            fail=1
        fi
    else
        hint "java (JDK 25 required)"
    fi
fi

if [ "$mode" = "lighthouse" ]; then
    command -v python3 >/dev/null 2>&1 ||
        hint "python3 (serves the report on loopback)"
    command -v lighthouse >/dev/null 2>&1 ||
        hint "lighthouse (npm install -g lighthouse)"
fi

if [ "$mode" = "lint" ]; then
    command -v git >/dev/null 2>&1 ||
        hint "git (the lint run needs a Git repository: git init)"
    command -v pre-commit >/dev/null 2>&1 ||
        hint "pre-commit 4.6+ (pipx install pre-commit==4.6.0)"
    command -v python3 >/dev/null 2>&1 ||
        hint "python3 (license report and hook tests)"
    command -v uv >/dev/null 2>&1 ||
        hint "uv (Citation File Format validation: https://docs.astral.sh/uv)"
    command -v node >/dev/null 2>&1 ||
        hint "node (Node.js 22+, markdownlint hook: https://nodejs.org)"
fi

if [ "$fail" -ne 0 ]; then
    echo ""
    echo "Install the missing pieces, e.g.:"
    echo "  JDK 25:     macOS: brew install openjdk@25"
    echo "              Linux: sdk install java 25-tem  (https://sdkman.io)"
    echo "              Windows: winget install EclipseAdoptium.Temurin.25.JDK"
    echo "              Any OS: https://adoptium.net (Temurin 25)"
    echo "              Then point JAVA_HOME at the JDK root directory."
    echo "  pre-commit: pipx install pre-commit==4.6.0"
    echo "  node:       macOS: brew install node   Linux: nvm or your package manager"
    echo "  uv:         macOS: brew install uv   Any OS: https://docs.astral.sh/uv"
    echo "  lighthouse: npm install -g lighthouse  (needs Chrome or Chromium)"
    echo "  docker:     https://www.docker.com/get-started"
    echo "Maven needs no install: this repo ships the ./mvnw wrapper."
    exit 1
fi

case "$mode" in
    docker) echo "prerequisites ok (docker, no local JDK needed)" ;;
    lint) echo "prerequisites ok (java 25, git, pre-commit, python3, uv, node)" ;;
    lighthouse) echo "prerequisites ok (java 25, python3, lighthouse)" ;;
    *) echo "prerequisites ok (java 25)" ;;
esac
