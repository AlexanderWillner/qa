<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Teaching demo: static and dynamic testing in Java

<!-- Badge erscheint, sobald das Repository oeffentlich ist; die URL ist bereits korrekt. -->
[![CI](https://github.com/AlexanderWillner/thb-lehrprobe/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/AlexanderWillner/thb-lehrprobe/actions/workflows/ci.yml)

A teaching example for the difference between static and dynamic testing,
using an averaging function with an intentional integer-division bug.
The test data refers to THB: founded 1992, renamed 2016, three faculties.

## The idea

`average()` divides two `int` values and truncates the fraction
(`{1, 2}` yields `1.0` instead of `1.5`). The years are kept as the
constants `THB_FOUNDED` and `THB_RENAMED`, shared by the demo and the tests.

- **Static test** (no execution): SpotBugs reports
  `ICAST_IDIV_CAST_TO_DOUBLE`. The finding is intentional and documented
  via `@SuppressFBWarnings` on `Average.average`.
- **Dynamic test** (with execution): 7 JUnit 6 tests check the corrected
  variant `averageFixed()` and pin down the bug of the original method.
  JaCoCo measures the coverage.

```mermaid
%%{init: {"theme":"base","fontFamily":"Arial, sans-serif","htmlLabels":false,"themeVariables":{"fontFamily":"Arial, sans-serif","fontSize":"16px","primaryColor":"#ffffff","primaryBorderColor":"#e3e6ea","primaryTextColor":"#1a1a1a","lineColor":"#5b6470","edgeLabelBackground":"#ffffff","background":"transparent"},"flowchart":{"curve":"basis","nodeSpacing":40,"rankSpacing":48,"padding":20,"diagramPadding":24}}}%%
flowchart TB
    accTitle: Static and dynamic analysis of Average.java
    accDescr: SpotBugs detects integer division without execution. JUnit executes seven tests, and JaCoCo measures line coverage.
    src("Average.java<br/>average() divides int values")
    sb("SpotBugs<br/>+ FindSecBugs")
    ju("JUnit 6<br/>+ JaCoCo")
    find("ICAST_IDIV_<br/>CAST_TO_DOUBLE")
    pass("7 tests green<br/>40 %+ lines")

    src -.->|"Static · no execution"| sb
    src -->|"Dynamic · with execution"| ju
    sb --> find
    ju --> pass

    classDef plain fill:#f3f4f6,stroke:#e3e6ea,color:#1a1a1a,rx:12,ry:12
    classDef source fill:#c8102e,stroke:#c8102e,color:#ffffff,rx:12,ry:12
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
- Python 3 for the styled dependency license report
- Optional: Docker, to run everything without a local JDK
- For linting/hooks: `pre-commit` 4.6+ (`pipx install pre-commit==4.6.0`)
  and Node.js 22+. Linter versions are pinned in `.pre-commit-config.yaml`.

## Quickstart

```sh
just lint    # Java, Markdown, shell, Actions, Dockerfiles, report tests
just format  # format Java sources
just hooks   # explicitly install fast commit hooks (requires Git)
just ci-local  # lint + full Maven verification
just licenses  # dependency license inventory in THB design
just check   # verify prerequisites (JDK 25, tools) with install hints
just test    # JUnit tests + ASCII summary
just verify  # tests + JaCoCo coverage + SpotBugs
just run     # demo: shows the integer-division bug
just report  # HTML report in THB design: target/report.html
just site    # full Maven site (JaCoCo, SpotBugs, Javadoc): target/site/index.html
             # plus report hub linking everything: target/reports.html
just pages     # complete static report site: target/pages/index.html
just mutation  # opt-in mutation testing (PITest, adds about 5 s)
just docker    # same demo, fully containerized (no local JDK needed)
just docker-docs  # every artifact and report, fully containerized
just clean     # remove all build artifacts
just docs      # everything in one go locally (takes a few minutes)
just open      # open the report hub in the browser
```

Without `just`, `./mvnw test`, `./mvnw verify`, and
`java -cp target/classes ws.willner.thb.Average` (after `./mvnw compile`) work too.

## Optional development container

Open this repository with a Dev Container-compatible client. The container
provides JDK 25, Git, Python, Node.js, `just` and `pre-commit`, without
prescribing IDE extensions. Run `just lint` once to populate the linter cache.
Hooks remain opt-in with `just hooks`. Docker-in-Docker is not included.

## Quality gates and licenses

`just lint` checks tracked and untracked, non-ignored project files. Commit
hooks check staged files: they fix trailing whitespace and final newlines,
and they verify Java formatting, shell, Markdown, Actions, Dockerfiles, SPDX
headers and the report tests. Java formatting is never applied by a hook, use
`just format`. The optional mutation run is `just mutation`.

`just verify` also generates `target/generated-sources/license/THIRD-PARTY.txt`.
`just licenses` or `just report` renders it as `target/licenses.html`, linked
from `target/reports.html`. The inventory includes transitive, test and
provided dependencies, not Maven plugins or container packages. Unknown
licenses remain visible and need manual review; this is not legal clearance.

## Tested on

- macOS (Apple Silicon): JDK 25.0.5 (Homebrew), Maven wrapper, Docker Desktop
- Linux: Ubuntu (CI, `ubuntu-latest`), Temurin JDK 25
- Windows: not verified on real hardware yet; CI runs `windows-latest`
  with Temurin JDK 25. Windows needs Git Bash (ships with Git for Windows)
  because the helper scripts are POSIX shell; `mvnw.cmd` works as a
  fallback without just.

## Project structure

```text
src/main/java/ws/willner/thb/Average.java      method under test (bug) + fix + THB constants
src/test/java/ws/willner/thb/AverageTest.java  7 JUnit 6 tests with THB references
tools/                          scripts: report, hub, check, mutation, SPDX check, license report,
                                templates and stylesheets
.devcontainer/                  optional toolchain without IDE extensions
.pre-commit-config.yaml         one hook set for local commits and CI
Dockerfile                      containerized build and demo (JDK 25)
.github/workflows/ci.yml        CI pipeline (Linux and Windows, lint plus verify)
```

## Tools

| Purpose             | Tool                   |
|---------------------|------------------------|
| Dynamic tests       | JUnit 6 (Jupiter)      |
| Coverage (gate 40 %, ~62 % real) | JaCoCo |
| Static analysis     | SpotBugs + FindSecBugs |
| Build               | Maven                  |

## Report website and releases

`just pages` builds the existing THB-styled report hub, all six reports and
an offline-ready site in `target/pages/`. Preview it over HTTP:

```sh
python3 -m http.server 8765 --bind 127.0.0.1 --directory target/pages
```

Open <http://127.0.0.1:8765/>. The site uses local assets and supports light
and dark mode. It publishes reports, not the source tree or raw test logs.

**Pages is not deployed:** this repository is private and its current GitHub
plan does not support Pages. The prepared workflow deliberately skips until
Pages is enabled. On a supporting plan, select **GitHub Actions** under
**Settings > Pages**, then run the **Pages** workflow. Later pushes to `main`
update it automatically. Keep the repository private unless explicitly agreed.

Releases follow [Semantic Versioning](https://semver.org/). After reviewing
and updating the version in `pom.xml`, an explicitly approved matching tag
such as `v1.0.0` triggers the release workflow. It runs lint, tests, coverage,
static analysis and mutation tests before publishing the demo JAR, both SBOM
formats, license inventory, project license, offline reports and checksums.
No version tag or release is created by a normal push. Packages are not published.

A downloaded JAR runs with JDK 25 using its classpath entry point:

```sh
java -cp average-1.0.0.jar ws.willner.thb.Average
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT, see [LICENSE.md](LICENSE.md).
