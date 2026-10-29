<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Security policy

## Reporting

Please do not report vulnerabilities as public issues;
email <alex@willner.ws> instead.
A reply usually follows within 7 days.

## Scope

This teaching example has no runtime dependencies and
no network functions. Relevant are build and test
dependencies (JUnit, JaCoCo, SpotBugs); Dependabot
keeps them up to date.

No security issues are expected here: the project is a
local teaching demo with no exposed services, no
secrets, and no user input beyond method arguments.
