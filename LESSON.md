<!-- SPDX-FileCopyrightText: 2026 Alexander Willner -->
<!-- SPDX-License-Identifier: MIT -->

# Static and dynamic program analysis

Teaching demonstration at THB on 15 December 2026: 25 minutes, fifth-semester
bachelor students. The presentation follows one method named `average()` and
one test file, `AverageTest.java`. No corrected counterpart or alternate
test suite is introduced.

## Four phases and timing

| Time | Focus | Student reasoning |
|---|---|---|
| 0:00-4:40 | Compiler: reveal syntax and type errors already present in the same code | Which property is established before execution? |
| 4:40-10:40 | Test scope, three passing tests, a concrete mutant, then coverage and mutation score | What do the green checks actually establish? |
| 10:40-18:00 | Find and treat empty input, overflow and integer division; discuss proof assumptions | What does each correction establish and leave open? |
| 18:00-25:00 | AI patch, feedback loop, visual retrieval question and closing | Which property justifies a change? |

The authoritative deck is now
`../folien/ausgabe/Willner_THB_Programmanalyse_Lehrprobe.pptx`, based on the
lecturer's saved edits to the 28-slide presentation. The edited title slide,
separate AI question/answer slides and three mutation-example assertions are
preserved. Four additional correction states produce 29 main slides plus
three hidden reserve slides. PowerPoint fields supply automatic numbering;
the bare opening has no visible footer. Slides 3 and 4 contain the motivation
question and answer. The spoken introduction retains the lecturer's Göttingen
connection from winter semester 2004/05. Tests complement requirements and
static analysis; they are not an independently sufficient definition of AI
engineering. The first section follows at 0:55, syntax at 1:05, type checking
at 1:45 and the compilable correction at 2:10. From 2:25 onward the existing
time slots stay unchanged. The whole lesson still takes 25 minutes.
The first transition
precedes the first code example. The final retrieval slide uses the single
visual prompt **Green. For what?** instead of a list of sentence stems.

The editing sequence is chronological: syntax and type errors are present
together initially, on different lines: the return statement lacks its
semicolon in line 4; line 2 assigns a string to int. Fixing the semicolon reveals the existing type
error; no fresh defect is inserted. Tests and mutation results are examined
before any runtime repairs. The mutation concept and a concrete changed
return value appear before its score. No retrospective report interrupts
the later repair sequence.

## One method with a verified editing sequence

### Optional paper execution activity

The German learner worksheet and instructor guide are under
`../folien/ausgabe/Willner_THB_Codeanalyse_Arbeitsblatt*` (PDF and editable DOCX).
Use the activity within slides 17 and 18, from 11:05 to 12:20 including
debriefing, after the initial open counterexample question at 10:50.
It replaces the existing reasoning phase rather than extending the lesson.
Reveal the worksheet only then because its empty-input task gives away the
counterexample. Prepare the detachable 2 and 4 cards before class; covering
the printed values is an equivalent fallback requiring no handling of cards.

Pairs predict and trace the same original method, first with both cards,
then with no cards. They compare two loop-body executions with zero and
explain why covering both loop exits does not require the empty case.
The instructor guide contains the solution, contract, pacing and limitations.
Remaining written questions are for later reflection, not extra timed tasks.
No Java method or test file is added. Physical execution is a manual
simulation, not a machine-checked proof or an executed automated test.

The slides show a chronological editing sequence, not additional public Java
methods. The repository retains the intentionally faulty baseline so its
existing tests and failure demonstration remain reproducible.

| Step | Property investigated | Locally observed |
|---|---|---|
| Missing semicolon and string assigned to int | Syntax first | Compilation fails before type checking succeeds |
| String assigned to int | Static type compatibility | Compilation fails |
| Valid original method | Compilability versus behavior | Empty input throws ArithmeticException |
| Added validation | Defined rejection of invalid input | Empty input throws IllegalArgumentException |
| Long accumulator | Sum representability | Two maximum ints produce their expected mean |
| Cast before division | Integer versus floating-point division | The mean of 1 and 2 becomes 1.5 |

Private scratch builds and outputs are in
`../folien/.build/zen-assets/verified-stages.json`.
These are compilation fixtures, not additional test files. No full formal
proof or integration/UI/E2E implementation is claimed.

## Reproducible baseline commands

Run sequentially because Maven shares `target/`:

```sh
just test
just mutation
just lesson-reveal
```

The three active tests check `{2,4}`, `{1992}` and `{-2,-4}`.
The additional empty-input test is in the same file and initially inactive.
`just lesson-reveal` activates it and intentionally fails: the requirement
expects `IllegalArgumentException`, but the original method throws
`ArithmeticException` at integer division `0/0`.

The baseline covers 3/3 lines and 2/2 branches of `average()` and kills all
three generated mutants. These numbers explicitly refer to the baseline
**before** the illustrated validation, long-accumulator and cast edits.
They are not a measured report for the final illustrated editing step.
They appear before the later edits, while that baseline is still the current
program state in the story.

The SpotBugs finding `ICAST_IDIV_CAST_TO_DOUBLE` is suppressed in
`Average.java` via `@SuppressFBWarnings` with a justification, so
`just static-analysis` runs green by design. To show the finding live instead
of only reading the annotation, remove the suppression temporarily and rerun
`just static-analysis`: the build then fails on exactly that finding. Restore
the suppression afterwards; the repository baseline stays green.

## Technical distinctions

The language slide uses an editable adaptation of GitHub's Octoverse 2025
ranking graphic: the leading four languages at February 2023, August 2024
and August 2025. The original image is retained in the private slide assets.
The chart shows GitHub usage rankings, not market shares, language quality
or evidence that static typing caused a ranking change. The 2026 report is
referenced in the notes as context, not plotted as a fabricated extra point.

The static/dynamic overview defines dynamic tests before the first test
result: execute a program and compare observations with expectations.
Scope, access surface and quality objective now precede the slide showing
all three existing passing assertions. A mutation is shown as a Git-style
minus/plus diff with equal font sizes and explicit line numbers.

### TDD and test-driven bug fixing

Slides 18 and 19 make the development order explicit within the existing time.
Specify the empty-input contract first, activate its existing test in
AverageTest.java, and observe the expected failure reason: ArithmeticException
instead of IllegalArgumentException. Add the guard only after this red result,
then rerun all tests including the activated case. This is test-driven bug
fixing, not evidence that the existing project was developed using TDD.

Explain Red, Green, Refactor. Refactoring preserves observable behavior while
improving structure with passing tests; no extra refactoring is needed for the
small guard and none is claimed as demonstrated. The subsequent overflow and
division corrections change behavior and must not be labelled refactoring.
TDD is a development workflow, not another analysis technique. It cannot
guarantee adequate test cases or correct expectations. Mutation analysis asks
the complementary question of whether selected code changes are detected.
Reference: <https://agilealliance.org/glossary/tdd/>

A compiler includes static checks; compilability does not establish intended
behavior. Python and JavaScript still perform syntax checking. Their usual
dynamic typing differs from TypeScript's added static type checks. Rust
adds compile-time ownership/borrow constraints within its language model.

Test scope distinguishes components/units, component integration, systems,
system integration and acceptance. E2E describes a complete journey rather
than an extra formal level. UI describes an access
surface and can occur in an isolated test or an E2E journey. The diagram's
API/database system is illustrative; this repository implements only unit tests.

The proof discussion concerns explicit assumptions for a nonzero divisor.
A manual argument is not a machine-checked proof. Overflow, rounding and
functional correctness are separate obligations.

### What a machine-checked proof would take

`average()` divides by `values.length`, so the divisor is zero exactly for the
empty array. Three levels of claim exist, and the current code only supports
the first one as a proven statement:

- Partial correctness under a precondition: for `values != null && values.length > 0`
  the method returns `sum / length` and never divides by zero.
- Specified exception: for every array it either returns a value or throws
  `ArithmeticException` exactly when `length == 0`.
- Total correctness after a guard: empty input throws `IllegalArgumentException`,
  and the division is then provably safe.

A JML contract states the first obligation in the source. These are the three
clause forms, each with a different job:

```java
//@ requires values != null && values.length > 0;   // assumption about the caller
//@ ensures \result == (double)(sum / values.length); // claim about the result
//@ assert values.length > 0;                       // check at this program point
```

`requires` is an assumption, `ensures` a claim about the result, `assert` a claim
at one program point. Only a claim asks the prover to work; an assumption is
granted for free, and a wrong one makes the proof vacuous. That is why the demo
source carries none of them: `Average.java` stays unspecified, and
`just prove` therefore reports what is unproven.

Two mechanical details decide whether JML survives the toolchain: write specs as
block comments `/*@ ...; @*/` above the method declaration, because
google-java-format rewrites `//@` into `// @` under `src/`, and put a spec above
the method's annotations. Inside a body only `//@ assert` statements are allowed.

`openjml --esc` discharges such obligations mechanically, and this repository
runs it once, on the demo method itself:

- Without a spec, `PossiblyDivideByZero` at the division plus
  `ArithmeticOperationRange` overflow and underflow in the `int` sum. That is the
  machine-checked counterpart of the two defects the lesson finds with tests.
- With `requires values.length > 0` OpenJML assumes the divisor away: the same
  body then yields only the two range obligations. Measured, not asserted.

`Average.java` is parsed by OpenJML with its own JDK 21 toolchain, so `main`
lives in `AverageDemo.java` and the SpotBugs annotation is supplied through a
Maven classpath. What stays open is functional correctness: OpenJML 21 does not
accept the `\sum` invariant a postcondition about the mean would need, and the
range obligations remain separate.

A proof shows partial correctness relative to a stated precondition.
The empty-array requirement stays a specification decision, and no claim is made
that the summation is overflow-free.

## Moderation and transfer

The invitation specifies **Verfahren der statischen und dynamischen
Programmanalyse** and asks for a format that makes the teaching concept
visible. The goal on slide 4 is observable: choose a suitable method and
justify its actual evidential scope. Slide 10 places static and dynamic
analysis within that program-analysis scope; dynamic testing is one concrete
method, not the whole subject.

Predict individually, explain to a partner, examine actual evidence, then
revise the claim. Slide 14 asks which tests detect the mutant; all three do.
Slide 17 explicitly sets up the paper activity, with roles for executing
and observing. Slide 28 checks the original objective: name one method,
one established property and one remaining question. The instructor uses
the justification to identify and correct misconceptions. These activities
occupy the existing time slots and add no slides. They make the teaching
approach visible through student reasoning rather than a lecture about
pedagogical terminology.

Open with “It compiles. Ship it!” and investigate why this is insufficient.
Ask for a prediction before showing a result. Preserve short individual and
pair-thinking phases for a missing input, a mutant and an AI repair proposal.
Acknowledge early correct findings and deepen the explanation instead of
pretending to reveal a surprise.

After the error handling has been corrected, an AI agent proposes replacing
the specified rejection with `if (values.length == 0) return 0.0;` as a
simplification. This is a potential regression to assess, not a return to the
earlier debugging state and not an additional implementation. The same
empty-input test would detect the changed contract. The proposal is rejected;
the corrected state remains intact.

End with one established property and one open question without looking back,
then the lasting message
that AI Engineering needs verifiable feedback and a justified acceptance
criterion. No “thank you” or generic questions slide.

## Sources and access

Technical sources are in the relevant slide notes. Mermaid sources are in
`../folien/diagramme/`. The QR code targets
`https://github.com/AlexanderWillner/thb-lehrprobe`.
The repository was verified PRIVATE on 2026-10-29. Arrange student access
before teaching; no visibility change was made.

- [TypeScript handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
- [Python syntax errors and exceptions](https://docs.python.org/3/tutorial/errors.html)
- [Rust borrowing](https://doc.rust-lang.org/book/ch04-02-references-and-borrowing.html)
- [PIT concepts](https://pitest.org/quickstart/basic_concepts/)
- [JaCoCo counters](https://www.jacoco.org/jacoco/trunk/doc/counters.html)
- [OpenJML arithmetic](https://www.openjml.org/tutorial/ArithmeticModes)
- [Active learning](https://doi.org/10.1073/pnas.1319030111)
- [Retrieval practice](https://doi.org/10.1111/j.1467-9280.2006.01693.x)

These educational studies motivate the activities; a timed rehearsal remains
necessary to evaluate the actual lesson.
