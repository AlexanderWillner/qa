# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT

# Windows runs recipes with Git Bash (ships with Git for Windows).
set windows-shell := ["sh", "-cu"]

# List all targets.
default:
    @just --list

# Remove all build artifacts.
clean:
    ./mvnw -q clean

# Open the report hub in the browser (macOS/Linux/Windows).
open:
    xdg-open target/reports.html 2>/dev/null || open target/reports.html 2>/dev/null || start target/reports.html

# Verify prerequisites (JDK 25, Unix tools) with install hints.
check:
    ./tools/check.sh

# Verify prerequisites including Docker.
check-docker:
    ./tools/check.sh docker

# Run JUnit tests and print an ASCII summary, also when tests fail.
test: check
    ./mvnw test; status=$?; ./tools/test-summary.sh; exit $status

# Check all versioned and new project files using the same hooks as CI.
lint:
    ./tools/check.sh lint
    @git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "just lint needs a Git repository (git init); the hooks are pinned in .pre-commit-config.yaml"; exit 1; }
    pre-commit run --files $(git ls-files --cached --others --exclude-standard)

# Format Java sources; CI and hooks only check formatting.
format:
    ./mvnw spotless:apply

# Install commit and commit-message hooks (requires an initialized Git repository).
hooks:
    pre-commit install --install-hooks

# Run the static analysis (SpotBugs + FindSecBugs) only, fail on findings.
static-analysis: check
    ./mvnw -q compile spotbugs:check

# Full check: formatting, tests, JaCoCo coverage gate, SpotBugs, SBOM, licenses.
verify: check
    ./mvnw verify

# Upgrade Maven dependencies, plugins and the Maven wrapper to their latest releases.
# GitHub Action versions are bumped by Dependabot, not here.
upgrade: check
    ./mvnw versions:use-latest-versions
    ./mvnw versions:use-latest-releases -DprocessPlugins=true
    ./mvnw versions:update-properties
    ./mvnw wrapper:wrapper -Dmaven=3.10.0

# All CI quality gates, without the slow optional mutation run.
ci-local: lint verify

# Generate the styled dependency license inventory and refresh the hub.
licenses: check
    ./mvnw license:add-third-party
    ./tools/build-hub.sh

# Run the demo: shows the integer-division bug.
run: check
    ./mvnw -q compile
    java -cp target/classes ws.willner.thb.AverageDemo

# Opt-in mutation testing with PITest (mutation score gate, adds about 5 s).
mutation: check
    ./tools/mutation.sh

# Intentionally red teaching example: empty input violates the required rejection contract.
lesson-reveal: check
    ./mvnw -Dlesson.reveal=true -Dtest=AverageTest#emptyInputRequiresDefinedRejection test

# OpenJML on Average.java: reports the obligations the unspecified method leaves open
# (divide by zero, overflow, underflow). Downloads the tool once.
prove:
    ./tools/prove.sh

# THB-styled HTML report plus report hub.
report: check
    ./tools/report.sh

# Everything: custom reports plus full Maven site (Surefire, JaCoCo, SpotBugs, Javadoc).
site: check
    ./tools/report.sh
    ./mvnw site
    ./tools/build-hub.sh

# Package the complete report hub for Pages or an offline release archive.
pages: mutation site
    python3 tools/package_pages.py

# Build the Docker image and run the demo inside it (needs no local JDK).
docker: check-docker
    docker build -t average-demo .
    docker run --rm average-demo

# Run the full test suite in Docker and write the reports to target/ via volume.
docker-test: check-docker
    docker build --target build -t average-demo-build .
    docker run --rm -v "{{justfile_directory()}}/target:/app/target" average-demo-build ./mvnw -B verify

# Build every artifact and report inside Docker (no local JDK needed, takes a while).
docker-docs: check-docker
    docker build --target build -t average-demo-build .
    docker run --rm -v "{{justfile_directory()}}/target:/app/target" average-demo-build ./tools/mutation.sh
    docker run --rm -v "{{justfile_directory()}}/target:/app/target" average-demo-build ./tools/report.sh
    docker run --rm -v "{{justfile_directory()}}/target:/app/target" average-demo-build ./mvnw site
    docker run --rm -v "{{justfile_directory()}}/target:/app/target" average-demo-build ./tools/build-hub.sh

# Build every artifact and report once, without the duplicate report run.
docs: clean mutation verify site licenses
