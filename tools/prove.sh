#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Extended static checking with OpenJML (bundled JDK 21 and z3).
#   1. prove/Divisor.java must verify: the guard makes the length positive
#   2. Average.average must keep its open obligations: division by zero and
#      overflow of the int sum. A green run there means the demo lost its bugs.
#   3. prove/AverageAssumed.java shows what a precondition does: it assumes the
#      divisor away instead of proving it, so only the range obligations remain.
# The release archive is downloaded once per checkout into target/openjml; set
# OPENJML_HOME to an unpacked release to skip the download.
set -eu

VERSION=21.0.29
ROOT=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) ASSET=openjml-macos-arm64-$VERSION.zip ;;
    Darwin-x86_64) ASSET=openjml-macos-x86_64-$VERSION.zip ;;
    Linux-x86_64) ASSET=openjml-ubuntu-24.04-$VERSION.zip ;;
    Linux-aarch64) ASSET=openjml-ubuntu-arm64-$VERSION.zip ;;
    *)
        echo "unsupported platform for the OpenJML release: $(uname -s) $(uname -m)"
        exit 1
        ;;
esac

OJ=${OPENJML_HOME:-$ROOT/target/openjml/$VERSION}
if [ ! -x "$OJ/openjml" ]; then
    command -v curl >/dev/null 2>&1 || {
        echo "missing: curl (downloads the OpenJML release)"
        exit 1
    }
    command -v unzip >/dev/null 2>&1 || {
        echo "missing: unzip (unpacks the OpenJML release)"
        exit 1
    }
    ARCHIVE=$ROOT/target/openjml/$ASSET
    URL=https://github.com/OpenJML/OpenJML/releases/download/$VERSION/$ASSET
    mkdir -p "$ROOT/target/openjml"
    echo "Downloading $ASSET once (about 220 MB for macOS, 490 MB for Linux) ..."
    curl -fsSL --retry 2 -o "$ARCHIVE" "$URL"
    unzip -q -o "$ARCHIVE" -d "$OJ"
    rm -f "$ARCHIVE"
fi

OUT=$ROOT/target/openjml
mkdir -p "$OUT"

# 1. The guarded excerpt verifies.
LOG=$OUT/esc-divisor.log
if ! "$OJ/openjml" --esc --progress --method=checkedLength prove/Divisor.java >"$LOG" 2>&1; then
    cat "$LOG"
    echo "OpenJML could not prove prove/Divisor.java (see above)"
    exit 1
fi
grep -q "Method assertions are validated" "$LOG" || {
    cat "$LOG"
    echo "OpenJML ran without the expected validation message"
    exit 1
}
echo "prove/Divisor.java:"
grep -E "Method assertions are validated|Valid:|Invalid:|Error:" "$LOG" | sed 's/^/  /'

# 2. The demo method keeps the obligations the lesson talks about.
CP_FILE=$OUT/class-path.txt
if [ ! -s "$CP_FILE" ]; then
    ./mvnw -q dependency:build-classpath -Dmdep.outputFile="$CP_FILE" >/dev/null
fi
# A spec in the demo method would discharge the obligations the lesson needs.
if grep -qE '//@|/\*@' src/main/java/ws/willner/thb/Average.java; then
    grep -nE '//@|/\*@' src/main/java/ws/willner/thb/Average.java
    echo "Average.java must stay free of JML specifications."
    echo "The demo proves by failing: a precondition or a guard would discharge the"
    echo "division-by-zero obligation. Keep the proofs in prove/."
    exit 1
fi

BUG_LOG=$OUT/esc-average.log
"$OJ/openjml" --esc --class-path "$(cat "$CP_FILE")" \
    src/main/java/ws/willner/thb/Average.java >"$BUG_LOG" 2>&1 || true

# A parse or type error is not a proof result; say so instead of "no findings".
if grep -q ": error:" "$BUG_LOG"; then
    cat "$BUG_LOG"
    echo "OpenJML could not process src/main/java/ws/willner/thb/Average.java."
    echo "Method specs (//@ requires, //@ ensures) belong above the method declaration"
    echo "and before its annotations. Inside a method body only statements such as"
    echo "//@ assert are allowed, and they need a refining statement."
    exit 1
fi

MISSING=
for FINDING in "PossiblyDivideByZero" "overflow in int sum" "underflow in int sum"; do
    grep -q "$FINDING" "$BUG_LOG" || MISSING="$MISSING $FINDING"
done
if [ -n "$MISSING" ]; then
    cat "$BUG_LOG"
    echo "OpenJML no longer reports:${MISSING}"
    echo "Average.average must keep the division-by-zero and int-sum range obligations open."
    echo "A precondition or a guard in the demo method discharges them; the demo keeps it"
    echo "unannotated and unguarded on purpose, so a missing finding means the lesson lost a bug."
    exit 1
fi
echo "Average.average keeps its open obligations:"
grep -E "PossiblyDivideByZero|ArithmeticOperationRange" "$BUG_LOG" | sed 's/^/  /'

# 3. Same body with one precondition: an assumption, not a proof.
ASSUMED_LOG=$OUT/esc-assumed.log
"$OJ/openjml" --esc prove/AverageAssumed.java >"$ASSUMED_LOG" 2>&1 || true
if grep -q ": error:" "$ASSUMED_LOG"; then
    cat "$ASSUMED_LOG"
    echo "OpenJML could not process prove/AverageAssumed.java."
    exit 1
fi
if grep -q "PossiblyDivideByZero" "$ASSUMED_LOG"; then
    cat "$ASSUMED_LOG"
    echo "The precondition no longer takes the division-by-zero obligation away."
    exit 1
fi
for FINDING in "overflow in int sum" "underflow in int sum"; do
    grep -q "$FINDING" "$ASSUMED_LOG" || {
        cat "$ASSUMED_LOG"
        echo "Expected finding missing in prove/AverageAssumed.java: $FINDING"
        exit 1
    }
done
echo "prove/AverageAssumed.java (with //@ requires values.length > 0):"
echo "  division by zero assumed away, int-sum range obligations remain"
echo "Full logs: target/openjml/esc-divisor.log, esc-average.log, esc-assumed.log"
