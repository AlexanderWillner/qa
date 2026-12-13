<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Software quality demo - Average

Java 25 demo for static and dynamic testing: one method with an intentional
integer-division bug, one test file, and every quality gate a normal project can
carry. [WALKTHROUGH.md](WALKTHROUGH.md) explains what each gate establishes.

## Build and tests

```sh
just check   # prerequisites with install hints (runs before every target)
just lint    # shared local/CI/pre-commit lint checks
just format  # apply Google Java Format via Spotless
just ci-local  # lint + Maven verify
just licenses  # styled dependency license inventory
just test    # JUnit tests + ASCII summary
just verify  # tests, JaCoCo coverage gate, SpotBugs, SBOM
just build   # compile only, no tests
just run     # demo run: the three defects
just report  # styled HTML report + hub (target/report.html, target/reports.html)
just lighthouse  # Lighthouse on the report hub (accessibility, best practices, SEO)
just site    # + full Maven site (JaCoCo, SpotBugs, Javadoc)
just pages   # complete report site in target/pages/ (no publishing)
just mutation      # opt-in PITest mutation testing (score gate 80 %, main excluded)
just reveal        # activate the empty-input contract test: intentionally red
just fuzz          # fixed-seed generated inputs: intentionally red
just prove         # OpenJML: reports average()'s three open obligations
just docker        # demo in Docker, no local JDK needed
just docker-test   # full test suite in Docker, reports via volume
just docker-docs   # everything above, fully containerized
just docs          # everything in one go locally (clean, mutation, verify, site, licenses)
just open          # build the full site, then open the hub
just clean         # remove all build artifacts
```

`just test` prints the ASCII summary also when tests fail. Linting: pre-commit
4.6+, Node.js 22+ (markdownlint hook), uv (Citation File Format) and Python 3
(license report, citation version, hook tests); `just lint` verifies these
prerequisites first. `just hooks` installs the `pre-commit`, `commit-msg` and
`pre-push` hooks (Conventional Commits, verify before a push). `.devcontainer/`
provides the toolchain without IDE extensions.

Prerequisite: JDK 25 active (JAVA_HOME set). `./mvnw` also works
without an installed Maven. Windows needs Git Bash.

## Maven JVM options

`.mvn/jvm.config` exports the compiler packages needed by Google Java Format
so Spotless does not open them through deprecated Unsafe calls.
CycloneDX schema warnings (`meta:enum`, `deprecated`) remain visible;
no logger filter is applied. SBOM validation remains enabled.

## Tools

- Dynamic: JUnit 6 (Jupiter), JaCoCo (100 % line gate for `average`, not `main`)
- Static: SpotBugs + FindSecBugs (bytecode), suppression via `@SuppressFBWarnings`
- Compile: `-Xlint:all -Werror` via `maven-compiler-plugin`, so any javac warning fails the build
- Format: Spotless with Google Java Format, checked by `just lint` and CI, applied by `just format`
- Docs: Javadoc with doclint `all` (incl. missing comments) and `failOnWarnings`, bound to `verify`
- Mutation (opt-in): PITest with an 80 % score gate, `main` excluded (real 100 %)
- Supply chain: CycloneDX SBOM, third-party license inventory, Dependabot, CodeQL
- Lint: pre-commit hooks for Java, Markdown, shell, Actions, Dockerfiles, SPDX headers, report tests

## Files

- `src/main/java/ws/willner/quality/Average.java` - method under test
  (intentional bug), no `main`, no JML specification on purpose so `just prove`
  keeps reporting the open obligations
- `src/main/java/ws/willner/quality/AverageDemo.java` - the `main` method and the demo output
- `src/test/java/ws/willner/quality/AverageTest.java` - the only test file;
  three passing examples, three disabled tests for the known defects, and the
  opt-in contract and fuzz tests
- Keep the demo on `average()` and this single evolving test file. Do not add
  corrected method variants or separate weak/strong suites.
- `WALKTHROUGH.md` - command order, what each gate can and cannot show, JML details
- `tools/` - report/hub/lighthouse/check/mutation/prove scripts, SPDX and license-report tools, templates
  and stylesheets (`reports.css`, `jacoco-style.css`, `pit-style.css`, `javadoc-style.css`)
- `Dockerfile`, `.dockerignore` - containerized build (JDK 25) and demo, runtime runs as non-root
- `.pre-commit-config.yaml`, `.markdownlint.json` - the hook set shared by `just lint` and CI
- `.editorconfig`, `.gitattributes` - editor and line-ending rules (Java uses 2 spaces, like Spotless)
- `.github/` - CI (lint, Linux build with every report, Docker, Windows hard-fail),
  CodeQL, Pages/release workflows, CODEOWNERS, Dependabot, issue templates
- `.devcontainer/` - optional toolchain (JDK 25, Node, Python, just, pre-commit), non-root user

## Versioning and Git

- Use [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.
  Breaking changes to public Java methods, package names or documented build
  commands require a major version; backward-compatible features a minor
  version; fixes and documentation-only releases a patch version. Preserve the
  intentional demo bug.
- Use [Conventional Commits](https://www.conventionalcommits.org/):
  `type(scope): imperative summary`, at most 50 characters in the header.
  Use `feat`, `fix`, `docs`, `test`, `build`, `ci`, `refactor` or `chore`;
  scope is optional. Mark breaking changes with `!` and explain them in a
  `BREAKING CHANGE:` footer. The commit-message hook checks the basic format;
  review the length and semantics separately.
- Keep changes focused and leave other agents' uncommitted work untouched.
  Run `just ci-local` before committing; run `just pages` when changing reports
  or publishing workflows. Inspect the staged diff before each commit.
- Do not automatically bump versions, tag, release, push, publish packages,
  change repository visibility or enable Pages without explicit approval.

## Releases and Pages

- The Maven project version in `pom.xml` is the release version. Stable release
  tags use `vMAJOR.MINOR.PATCH` and must match it exactly; do not move existing tags.
- The release workflow tests and packages the demo JAR, JSON/XML SBOMs, license
  inventory, project license, offline report site and SHA-256 checksums.
  No Maven Central or container registry publishing is configured.
- Pages reuses the generated report hub as `target/pages/index.html`.
  Package only the curated reports, never the whole repository or `target/`.
  No remote fonts, analytics or third-party frontend dependencies are needed.
- The repository is public and its Pages site is live at
  <https://alexanderwillner.github.io/qa/>. The workflow publishes the
  curated reports after every push to `main`.
- Keep GitHub description, topics and repository links accurate. Do not claim
  a live homepage until a deployment has actually succeeded.

## Conventions

- Every versioned file carries SPDX tags (`SPDX-FileCopyrightText`, `SPDX-License-Identifier`).
  Generated wrapper files (`mvnw`, `mvnw.cmd`, `.mvn/`), `LICENSE.md` and comment-free JSON
  configs are exempt; `just lint` enforces the rest.
- Everything in English (code, comments, docs, test names).
- No local or OS specific paths in the project code.
- Test data stays domain-neutral: no institution names or facts that need an
  external source to stay correct.
