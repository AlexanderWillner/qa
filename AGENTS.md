<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Teaching demo - Average

Java 25 demo for static and dynamic testing.
Target audience: 5th-semester bachelor students, 25-minute lesson
"Methods of static and dynamic code analysis".

## Build and tests

```sh
just check   # prerequisites with install hints (runs before every target)
just lint    # shared local/CI/pre-commit lint checks
just format  # apply Google Java Format via Spotless
just ci-local  # lint + Maven verify
just licenses  # styled dependency license inventory
just test    # JUnit tests + ASCII summary
just verify  # tests, JaCoCo coverage gate, SpotBugs, SBOM
just run     # demo run, shows the integer-division bug
just report  # THB-styled HTML report + hub (target/report.html, target/reports.html)
just site    # + full Maven site (JaCoCo, SpotBugs, Javadoc)
just mutation      # opt-in PITest mutation testing (score gate 80 %, main excluded)
just docker        # demo in Docker, no local JDK needed
just docker-test   # full test suite in Docker, reports via volume
just docker-docs   # everything above, fully containerized
just docs          # everything in one go (clean, mutation, Docker, site, licenses)
just open          # open the report hub in the browser
just clean         # remove all build artifacts
```

`just test` prints the ASCII summary also when tests fail. Linting: pre-commit
4.6+, Node.js 22+ (markdownlint hook) and Python 3 (license report, hook
tests); `just lint` verifies these prerequisites first. `just hooks` installs
the `pre-commit` and `commit-msg` hooks (Conventional Commits). `.devcontainer/`
provides the toolchain without IDE extensions.

Prerequisite: JDK 25 active (JAVA_HOME set). `./mvnw` also works
without an installed Maven. Windows needs Git Bash.

## Maven JVM options

`.mvn/jvm.config` exports the compiler packages needed by Google Java Format
so Spotless does not open them through deprecated Unsafe calls.
CycloneDX schema warnings (`meta:enum`, `deprecated`) remain visible;
no logger filter is applied. SBOM validation remains enabled.

## Tools

- Dynamic: JUnit 6 (Jupiter), JaCoCo (gate 40 %, real ~62 %: `main` counts as uncovered)
- Static: SpotBugs + FindSecBugs (bytecode), suppression via `@SuppressFBWarnings`
- Format: Spotless with Google Java Format, checked by `just lint` and CI, applied by `just format`
- Mutation (opt-in): PITest with an 80 % score gate, `main` excluded (real 100 %)
- Supply chain: CycloneDX SBOM, third-party license inventory, Dependabot, CodeQL
- Lint: pre-commit hooks for Java, Markdown, shell, Actions, Dockerfiles, SPDX headers, report tests

## Files

- `src/main/java/ws/willner/thb/Average.java` - method under test
  (intentional bug) + fix + THB constants
- `src/test/java/ws/willner/thb/AverageTest.java` - 7 JUnit 6 tests with THB references
- `tools/` - report/hub/check/mutation scripts, SPDX and license-report tools, THB templates
  and stylesheets (`thb.css`, `jacoco-style.css`, `pit-style.css`, `javadoc-style.css`)
- `Dockerfile`, `.dockerignore` - containerized build (JDK 25) and demo, runtime runs as non-root
- `.pre-commit-config.yaml`, `.markdownlint.json` - the hook set shared by `just lint` and CI
- `.editorconfig`, `.gitattributes` - editor and line-ending rules (Java uses 2 spaces, like Spotless)
- `.github/` - CI (Linux + Windows), CodeQL, CODEOWNERS, Dependabot, issue templates
- `.devcontainer/` - optional toolchain (JDK 25, Node, Python, just, pre-commit), non-root user
- `.agent/skills/` - workflow for AI coding assistants (see SKILL.md)

## Conventions

- Every versioned file carries SPDX tags (`SPDX-FileCopyrightText`, `SPDX-License-Identifier`).
  Generated wrapper files (`mvnw`, `mvnw.cmd`, `.mvn/`), `LICENSE.md` and comment-free JSON
  configs are exempt; `just lint` enforces the rest.
- Everything in English (code, comments, docs, test names).
  Proper nouns (THB, faculty names) stay as they are.
- No local or OS specific paths in the project code.
- THB facts used in tests: founded 1992, renamed 2016,
  three faculties (verified against th-brandenburg.de).
