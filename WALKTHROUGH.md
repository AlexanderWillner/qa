<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Walkthrough: static and dynamic program analysis

One deliberately buggy method, `Average.average()`, and one evolving test file,
`AverageTest.java`. The build around them carries every check a normal Java
project can reasonably have: compiler warnings, a coverage gate, static
analysis, mutation testing, generated inputs, a formal prover, an SBOM and a
license inventory. Walk the steps in order to see what each measure establishes
and where its limits are. Nothing else in this repository is corrected: the
method keeps its bug on purpose, so every step stays reproducible.

## Commands

Run sequentially: Maven shares `target/`.

```sh
just test     # three passing tests, coverage, SpotBugs: green
just mutation # do those tests detect a changed average()?
just reveal   # the empty-input contract test: red, as documented
just fuzz     # generated inputs against a reference mean: red
just prove    # OpenJML: what a machine can prove without a specification
just run      # the three defects in the demo output
```

### `just test`

Three active tests check `{2, 4}`, `{42}` and `{-2, -4}`. All three have a whole
number as their mean, so all three pass despite the integer division. Four
further tests are disabled on purpose and appear as skipped: each one states a
known defect (truncated mean, `int` overflow for `MAX_VALUE` and for `MIN_VALUE`,
empty input rejected with the wrong exception), and the test report lists the
actual behaviour next to it. JaCoCo
reports full line and branch coverage of `average()`, and SpotBugs reports zero
open findings because `ICAST_IDIV_CAST_TO_DOUBLE` is suppressed with
`@SuppressFBWarnings` and a justification. Green here means "the tested inputs
produce the tested values", nothing more.

To see the suppressed finding instead of reading the annotation, delete the
suppression in `Average.java` and rerun `just verify`: the build fails on
exactly that finding. Restore it afterwards.

### `just mutation`

Mutation testing asks whether selected tests detect selected code changes. The
three tests kill all three generated mutants of the baseline. That score counts
detected changes of the code, not detected defects: equivalent mutants,
ungenerated faults and missing boundary inputs stay out of the number. A 100 %
score is not evidence that `average()` is correct. The recipe changes nothing in
the sources; it only compiles once more with PITest.

### `just reveal`

The additional test `emptyInputRequiresDefinedRejection` is inactive by default
and states a contract the code does not meet: empty input must be rejected with
`IllegalArgumentException`. The current code throws `ArithmeticException` at the
integer division `0/0`. The recipe activates it and fails, so the untested
requirement becomes visible. The same failure is what CI expects: a green run
here would be treated as a defect in the demo.

This is test-driven bug fixing: write the test, watch it fail for the expected
reason, then add the guard and rerun all tests. It is not evidence that the
existing code was developed with TDD, and for the small guard no refactoring
step is claimed.

### `just fuzz`

A fixed seed generates up to 1,000 non-empty arrays and compares each result
with a reference mean calculated from a `long` sum and floating-point division.
The first mismatch appears in the failure message. The selected value range
demonstrates fractional means, not overflow; empty and `null` inputs need
separate contract tests. This is a generated-input demonstration, without
coverage guidance, automatic input minimisation or a dedicated fuzzing engine.

### `just prove`

OpenJML runs extended static checking on `Average.java`. The source carries no
JML specification on purpose, so the prover reports what it cannot establish:

- `PossiblyDivideByZero` at the division, because `values.length` may be zero.
- `ArithmeticOperationRange` overflow and underflow in the `int` sum.

Those are the machine-checked counterparts of two defects that the tests above
find only with the right input. The recipe fails when a finding disappears, so a
guard or a `//@ requires` cannot silently reduce the demo to a green run. One run
stores the obligations, and the report hub lists them as a wide card.

## Stages of the same method

The repository keeps the faulty baseline. Each stage below is a way to look at
one property of the same method, not an additional file or public API.

| Change | Property investigated | What happens |
|---|---|---|
| Missing semicolon and a string assigned to `int` | Syntax first | Compilation fails before type checking succeeds |
| String assigned to `int` | Static type compatibility | Compilation fails |
| Original method | Compilability versus behavior | Empty input throws `ArithmeticException` |
| Validation of empty input | Defined rejection of invalid input | Empty input throws `IllegalArgumentException` |
| `long` accumulator | Sum representability | Two maximum `int` values produce their expected mean |
| Cast before division | Integer versus floating-point division | The mean of 1 and 2 becomes 1.5 |

## What each check can and cannot show

- **Compiler:** shows syntax and static type compatibility. Compilability says
  nothing about intended behavior.
- **Tests:** compare observed behavior with stated expectations. They can only
  find what they were written for; missing requirements stay invisible.
- **Coverage:** shows which lines and branches were executed, not whether the
  assertions are meaningful.
- **Static analysis:** finds known bad patterns without running the code, and
  misses anything outside its rule set.
- **Javadoc with doclint:** checks every public and package-private type and
  method for a doc comment, broken references and invalid HTML, and fails the
  build on any warning. It cannot judge whether the description is true.
- **Mutation testing:** shows whether the selected tests react to changed code,
  not whether the specification is right.
- **Generated inputs:** widen the input space cheaply, but without a reference
  oracle they prove nothing; a generated case is only as good as the expected
  value it is compared against.
- **Formal verification:** proves a property relative to stated assumptions. An
  assumption is granted for free, and a wrong one makes the proof vacuous.
- **SBOM and license inventory:** show what the build depends on, not whether a
  dependency is safe or a license fits your use.

## Test scope and terminology

Test scope distinguishes components or units, component integration, systems,
system integration and acceptance. E2E describes a complete journey rather than
an extra formal level. UI describes an access surface and can occur in an
isolated test or an E2E journey. This repository implements unit tests only;
the other levels are named, not demonstrated.

A compiler includes static checks. Python and JavaScript still perform syntax
checking, their usual dynamic typing differs from TypeScript's added static type
checks, and Rust adds compile-time ownership and borrowing constraints within
its language model. "Statically checked" therefore covers very different
guarantees per language.

## What a machine-checked proof would take

`average()` divides by `values.length`, so the divisor is zero exactly for the
empty array. Three levels of claim exist, and the current code supports only the
first one as a proven statement:

- Partial correctness under a precondition: for
  `values != null && values.length > 0` the method returns `sum / length` and
  never divides by zero.
- Specified exception: for every array it either returns a value or throws
  `ArithmeticException` exactly when `length == 0`.
- Total correctness after a guard: empty input throws `IllegalArgumentException`,
  and the division is then provably safe.

A JML contract states the first obligation in the source. The three clause forms
have different jobs:

```java
//@ requires values != null && values.length > 0;   // assumption about the caller
//@ ensures \result == (double)(sum / values.length); // claim about the result
//@ assert values.length > 0;                       // check at this program point
```

`requires` is an assumption, `ensures` a claim about the result, `assert` a claim
at one program point. Only a claim asks the prover to work; an assumption is
granted for free, and a wrong one makes the proof vacuous. That is why the demo
source carries none of them: `Average.java` stays unspecified, and `just prove`
therefore reports what is unproven.

Two mechanical details decide whether JML survives the toolchain: write specs as
block comments `/*@ ...; @*/` above the method declaration, because
google-java-format rewrites `//@` into `// @` under `src/`, and put a spec above
the method's annotations. Inside a body only `//@ assert` statements are allowed.

Measured behaviour of `openjml --esc` on this method:

- Without a spec, `PossiblyDivideByZero` at the division plus
  `ArithmeticOperationRange` overflow and underflow in the `int` sum.
- With `requires values.length > 0` OpenJML assumes the divisor away: the same
  body then yields only the two range obligations.

`Average.java` is parsed by OpenJML with its own JDK 21 toolchain, so `main` lives
in `AverageDemo.java` and the SpotBugs annotation is supplied through a Maven
classpath. What stays open is functional correctness: OpenJML 21 does not accept
the `\sum` invariant a postcondition about the mean would need, and the range
obligations remain separate.

A proof shows partial correctness relative to a stated precondition. The
empty-array requirement stays a specification decision, and no claim is made that
the summation is overflow-free.

## Sources

- [TypeScript handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
- [Python syntax errors and exceptions](https://docs.python.org/3/tutorial/errors.html)
- [Rust borrowing](https://doc.rust-lang.org/book/ch04-02-references-and-borrowing.html)
- [PIT concepts](https://pitest.org/quickstart/basic_concepts/)
- [JaCoCo counters](https://www.jacoco.org/jacoco/trunk/doc/counters.html)
- [OpenJML arithmetic](https://www.openjml.org/tutorial/ArithmeticModes)
- [Test-driven development](https://agilealliance.org/glossary/tdd/)
