<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Maven JVM options

Documentation for `jvm.config`. The Maven launcher passes every token in
that file to Java; inline comments would prevent Maven from starting.

## Compiler package exports

The six `--add-exports` options expose the JDK compiler packages `api`,
`file`, `parser`, `tree`, `util` and `code` to classpath libraries.
Google Java Format needs these compiler internals. Explicit exports avoid
Spotless opening the packages through deprecated `sun.misc.Unsafe` calls
on Java 25. They apply to the Maven JVM, not to the demo's runtime JVM.

## CycloneDX schema logging

`-Dorg.slf4j.simpleLogger.log.com.networknt.schema.UnknownKeywordFactory=error`
filters warnings from this specific logger. CycloneDX 2.9.3's bundled
validator reports the schema annotations `meta:enum` and `deprecated` as
unknown keywords even when BOM validation succeeds.

This is a logging workaround, not an upstream fix. It hides all warnings
from `UnknownKeywordFactory`, including warnings about other unknown
keywords. JSON/XML BOM generation and validation remain enabled; other
validation loggers are unchanged. Recheck whether this setting is still
needed when updating CycloneDX or its schema validator.
