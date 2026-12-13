<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Software quality: static and dynamic testing in Java

<!-- Badges: the CI image only renders once the repository is public, the static
     shields badges render now. A live coverage badge needs Codecov, Coveralls or
     a public report site; none of that is configured here. The two gate badges
     state the thresholds that CI enforces, not a measured screenshot. -->
[![CI](https://github.com/AlexanderWillner/qa/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/AlexanderWillner/qa/actions/workflows/ci.yml)
[![coverage gate average](https://img.shields.io/badge/coverage%20gate%20average-100%25-brightgreen)](#quality-gates-and-licenses)
[![mutation gate](https://img.shields.io/badge/mutation%20gate-80%25-green)](#quality-gates-and-licenses)
[![Java](https://img.shields.io/badge/Java-25-orange?logo=openjdk&logoColor=white)](#prerequisites)
[![JUnit](https://img.shields.io/badge/JUnit-6-25A162?logo=junit5&logoColor=white)](#tools)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE.md)

A small Java project that shows what each quality measure establishes and where
its limits are, using an averaging function with an intentional
integer-division bug. One method, one test file, and a build that runs every
check a normal project can reasonably carry.

## Deliberately oversized setup

Four lines of production code, carried by linting, a coverage gate, static
analysis, mutation testing, an SBOM, a container build and release automation.
For this demo that is overkill, and it is meant to be read that way. The
repository shows which measures are generally reasonable and where the usual
traps sit, not the minimum a four-line method needs.

What generalises: reproducible builds through the wrapper, a dependency and
license inventory, static analysis wired into the build, a coverage gate scoped
to the code it can really measure, mutation testing as an opt-in check of test
strength, CI on every push, and a container build for machines without a JDK.
What does not: the chosen thresholds, the number of reports, and the upkeep
every extra tool costs. Pick per project, do not copy the whole list.

## The idea

`average()` divides two `int` values and truncates the fraction
(`{1, 2}` yields `1.0` instead of `1.5`). Nothing else in the sources is
corrected, so every check stays reproducible.

- **Static analysis** (no execution): SpotBugs recognizes the pattern
  `ICAST_IDIV_CAST_TO_DOUBLE`. In this project the intentional finding is
  suppressed via `@SuppressFBWarnings` on `Average.average`, so the normal
  build does not show it as an open finding.
- **Dynamic tests** (with execution): the walkthrough compares assertions for
  the same unchanged `average()` method. JaCoCo measures its coverage. The three
  initial examples omit fractional, null and empty inputs.

The demo prints the three defects (`just run`), and the test report shows the
same block as a **Known defects** card:

```text
integer division: average({1, 2}) = 1.0 (expected 1.5)
int overflow:     average({2147483647, 2147483647}) = -1.0 (expected 2.147483647E9)
empty input:      ArithmeticException (expected IllegalArgumentException)
```

## Walkthrough

See [the walkthrough](WALKTHROUGH.md) for the command order and what each gate
can and cannot show. Use only `average()` and
`src/test/java/ws/willner/quality/AverageTest.java`. The same file grows during
the walkthrough; no parallel test suites or corrected methods are introduced.

```sh
just test     # three passing examples, empty-input test inactive
just mutation # mutate average and run those same tests
just reveal   # activate the additional test in the same file: RED
just fuzz     # fixed-seed generated inputs expose the original bug: RED
just prove    # OpenJML: reports what stays unproven
```

The additional method is enabled by `demo.reveal=true`. It expects explicit
`IllegalArgumentException` for empty input, but the current code throws
`ArithmeticException` at integer division `0/0`. This intentionally red stage
exposes the untested requirement. Run commands sequentially.

Mutation testing asks whether selected tests detect selected code changes.
It does not certify the specification or prove correctness. Equivalent
mutants, ungenerated faults and missing boundary inputs remain relevant even
with a 100 % score. SpotBugs findings in `average()` are suppressed deliberately;
the normal zero-open-findings report is not evidence that this method is correct.

### Generated inputs and fuzzing

`just fuzz` enables an additional test in the same `AverageTest.java`. It
generates up to 1,000 non-empty arrays from a fixed seed and compares each
result with a reference mean calculated using a `long` sum and floating-point
division. The input that exposes a mismatch appears in the test failure.
The intentionally faulty starting method makes this command fail. The fixed
seed makes the run repeatable; the selected small value range demonstrates
fractional means, not overflow. Empty and `null` inputs need separate contract
tests. This is a small generated-input demonstration of fuzzing, without
coverage guidance, automatic input minimisation or a dedicated fuzzing engine.

```mermaid
%%{init: {"theme":"base","fontFamily":"Arial, sans-serif","htmlLabels":false,"themeVariables":{"fontFamily":"Arial, sans-serif","fontSize":"16px","primaryColor":"#ffffff","primaryBorderColor":"#e3e6ea","primaryTextColor":"#1a1a1a","lineColor":"#5b6470","edgeLabelBackground":"#ffffff","background":"transparent"},"flowchart":{"curve":"basis","nodeSpacing":40,"rankSpacing":48,"padding":20,"diagramPadding":24}}}%%
flowchart TB
    accTitle: Static and dynamic analysis of Average.java
    accDescr: SpotBugs recognizes integer division without execution; its known finding is suppressed. JUnit executes tests, and JaCoCo measures coverage.
    src("Average.java<br/>average() divides int values")
    sb("SpotBugs<br/>+ FindSecBugs")
    ju("JUnit 6<br/>+ JaCoCo")
    find("Known finding<br/>suppressed in build")
    pass("Tests pass<br/>coverage measured")

    src -.->|"Static · no execution"| sb
    src -->|"Dynamic · with execution"| ju
    sb --> find
    ju --> pass

    classDef plain fill:#f3f4f6,stroke:#e3e6ea,color:#1a1a1a,rx:12,ry:12
    classDef source fill:#0d5c63,stroke:#0d5c63,color:#ffffff,rx:12,ry:12
    classDef warn fill:#fdecea,stroke:#c8102e,color:#a30c24,rx:12,ry:12
    classDef good fill:#e7f2e8,stroke:#2e7d32,color:#2e7d32,rx:12,ry:12
    class src source
    class sb,ju plain
    class find warn
    class pass good
```

## Prerequisites

- JDK 25 (`JAVA_HOME` set, check with `java -version`)
- Maven 3.9+ (or just use the included Maven wrapper `./mvnw`, no install needed)
- Optional: [just](https://just.systems) as task runner
- Python 3 for the license report and the citation check
- Optional: Docker, to run everything without a local JDK
- For linting/hooks: `pre-commit` 4.6+ (`pipx install pre-commit==4.6.0`),
  `uv` for the Citation File Format check and Node.js 22+. Linter versions
  are pinned in `.pre-commit-config.yaml`.
- For `just prove`: `curl` and `unzip` for the one-time OpenJML download. The
  release archive brings its own JDK 21 and z3, no extra install.

## Quickstart

```sh
just lint    # Java, Markdown, shell, Actions, Dockerfiles, report tests
just format  # format Java sources
just hooks   # install the commit, commit-msg and pre-push hooks (requires Git)
just ci-local  # lint + full Maven verification
just licenses  # dependency license inventory
just check   # verify prerequisites (JDK 25, tools) with install hints
just test    # JUnit tests + ASCII summary
just verify  # tests + JaCoCo coverage + SpotBugs
just build     # compile only, no tests
just run     # demo: integer division, overflow and empty input
just report  # styled HTML report: target/report.html
just lighthouse  # Lighthouse on the report hub: target/lighthouse/report.report.html
just site    # full Maven site (JaCoCo, SpotBugs, Javadoc): target/site/index.html
             # plus report hub linking everything: target/reports.html
just pages     # complete static report site: target/pages/index.html
just mutation  # opt-in mutation testing (PITest, adds about 5 s)
just reveal    # activate the empty-input contract test: intentionally red
just prove     # OpenJML on Average.java: shows what stays unproven
just check-docker  # prerequisites for the Docker recipes, with install hints
just docker    # same demo, fully containerized (no local JDK needed)
just docker-test  # test suite in Docker, reports written to target/
just docker-docs  # every artifact and report, fully containerized
just clean     # remove all build artifacts
just docs      # everything in one go locally (takes a few minutes)
just upgrade   # bump Maven dependencies, plugins and the wrapper
just open      # build the full site, then open the hub
```

Without `just`, `./mvnw test`, `./mvnw verify`, and
`java -cp target/classes ws.willner.quality.AverageDemo` (after `./mvnw compile`)
work too.

## Maven JVM options

`.mvn/jvm.config` exports six `jdk.compiler` packages to the Maven JVM. Google
Java Format needs them; the explicit exports avoid Spotless reaching the
compiler internals through the deprecated `sun.misc.Unsafe` path on Java 25.
They apply to Maven, not to the demo's runtime JVM. Details and the deliberate
CycloneDX schema warnings: [`.mvn/jvm.config.md`](.mvn/jvm.config.md).

## Optional development container

Open this repository with a Dev Container-compatible client. The container
provides JDK 25, Git, Python, Node.js, `just` and `pre-commit`, without
prescribing IDE extensions. Run `just lint` once to populate the linter cache.
Hooks remain opt-in with `just hooks`. Docker-in-Docker is not included.

## Quality gates and licenses

`just lint` checks tracked and untracked, non-ignored project files. Commit
hooks check staged files: they fix trailing whitespace and final newlines,
and they verify Java formatting, shell, Markdown, Actions, Dockerfiles, SPDX
headers and the report tests. A push runs `./mvnw -q verify`, the same gates
as the CI build job. Java formatting is never applied by a hook, use
`just format`. `verify` also runs Javadoc with doclint, including the `missing`
group, and fails on any warning, so a type or method without a doc comment turns
the build red. The optional mutation run is `just mutation`. The enforced
thresholds are 100 % line coverage for `average()` only and a mutation score of
at least 80 % with `main` excluded. `just prove` runs OpenJML's extended static
checking on `src/main/java/ws/willner/quality/Average.java` and returns no proof:
`PossiblyDivideByZero` at the division plus `ArithmeticOperationRange` overflow
and underflow in the `int` sum. Those are the two defects the walkthrough finds
with tests, found here without any input, and the recipe fails if a finding
disappears, because a `//@ requires` or a guard would take one away. No JML
specification is claimed: the demo source stays free of annotations on purpose.
`just prove` is a separate recipe, not part of `./mvnw verify`, because OpenJML 21
is built on JDK 21 and parses the source with its own toolchain. After one run,
the report hub lists the three obligations; without a run, the card is absent.

`just verify` also generates `target/generated-sources/license/THIRD-PARTY.txt`.
`just licenses` or `just report` renders it as `target/licenses.html`, linked
from `target/reports.html`. The inventory includes transitive, test and
provided dependencies, not Maven plugins or container packages. Unknown
licenses remain visible and need manual review; this is not legal clearance.

## Supply chain and repository automation

- **SBOM:** `just verify` writes CycloneDX `target/bom.json` and `target/bom.xml`.
- **Dependabot:** `.github/dependabot.yml` opens weekly pull requests for Maven
  dependencies and GitHub Actions. Action versions are bumped there, not by
  `just upgrade`, which only updates Maven dependencies, plugins and the wrapper.
- **CodeQL:** `.github/workflows/codeql.yml` runs on push, pull request and a
  weekly schedule. Code scanning needs a public repository or GitHub Advanced
  Security, so the job is skipped while this repository is private. SpotBugs and
  FindSecBugs in `just verify` are the static check that does run here.
- **Ownership and issues:** `.github/CODEOWNERS` and the bug and feature
  templates in `.github/ISSUE_TEMPLATE/`.
- **Security reports:** see [SECURITY.md](SECURITY.md).

## Tested on

- macOS (Apple Silicon): JDK 25.0.5 (Homebrew), Maven wrapper, Docker Desktop
- Linux: Ubuntu (CI, `ubuntu-latest`), Temurin JDK 25
- Windows: not verified on real hardware yet; CI runs `windows-latest`
  with Temurin JDK 25 and fails hard, so a Windows regression turns the
  pipeline red. Windows needs Git Bash (ships with Git for Windows)
  because the helper scripts are POSIX shell; `mvnw.cmd` works as a
  fallback without just.

## Project structure

```text
src/main/java/ws/willner/quality/Average.java      method under test (intentional bugs)
src/main/java/ws/willner/quality/AverageDemo.java  the main method, demo output only
src/test/java/ws/willner/quality/AverageTest.java  the only test file, extended in the walkthrough
WALKTHROUGH.md                  command order, gate limits, JML details
tools/                          scripts: report, hub, check, mutation, prove, SPDX check,
                                license report, templates and stylesheets
.devcontainer/                  optional toolchain without IDE extensions
.pre-commit-config.yaml         one hook set for local commits and CI
.editorconfig, .gitattributes   editor and line-ending rules
Dockerfile                      containerized build and demo (JDK 25)
.github/workflows/              ci, codeql, pages and release pipelines
.github/dependabot.yml          weekly Maven and Actions updates
.github/CODEOWNERS              review ownership
.github/ISSUE_TEMPLATE/         bug and feature report templates
```

## Tools

| Purpose             | Tool                   |
|---------------------|------------------------|
| Dynamic tests       | JUnit 6 (Jupiter)      |
| Coverage (average method line gate 100 %) | JaCoCo |
| Static analysis     | SpotBugs + FindSecBugs |
| Compiler warnings   | `-Xlint:all -Werror`   |
| Build               | Maven                  |

## Report website and releases

`just pages` builds the report hub, all six reports and an offline-ready site in
`target/pages/`. Preview it over HTTP:

```sh
python3 -m http.server 8765 --bind 127.0.0.1 --directory target/pages
```

Open <http://127.0.0.1:8765/>. The site uses local assets and supports light
and dark mode. It publishes reports, not the source tree or raw test logs.

**Pages is live:** <https://alexanderwillner.github.io/qa/>. Every push to `main`
reports the hub, runs the checks and publishes the curated report site through
the **Pages** workflow. The site publishes reports, not the source tree or raw
test logs.

Releases follow [Semantic Versioning](https://semver.org/). After reviewing
and updating the version in `pom.xml`, an explicitly approved matching tag
such as `v2.0.0` triggers the release workflow. It runs lint, tests, coverage,
static analysis and mutation tests before publishing the demo JAR, both SBOM
formats, license inventory, project license, offline reports and checksums.
No version tag or release is created by a normal push. Packages are not published.

A downloaded JAR runs with JDK 25 using its classpath entry point:

```sh
java -cp average-2.0.0.jar ws.willner.quality.AverageDemo
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the workflow and
[AGENTS.md](AGENTS.md) for the conventions that AI coding agents follow in this
repository.

## Citation

Metadata lives in [CITATION.cff](CITATION.cff); GitHub offers it as
"Cite this repository".

## License

MIT, see [LICENSE.md](LICENSE.md).
