#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Extended static checking with OpenJML (bundled JDK 21 and z3).
#   1. prove/Divisor.java must verify: the guard makes the length positive
#   2. Average.average carries the precondition from the lecture, so OpenJML
#      assumes the divisor away: only the int-sum range obligations stay open
#   3. prove/AverageUnannotated.java is the same body without that assumption:
#      the division-by-zero obligation stays open next to the range ones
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

# esc <logfile> <args...>: run OpenJML and refuse to continue on parse errors.
esc() {
    LOG=$1
    shift
    if ! "$OJ/openjml" --esc "$@" >"$LOG" 2>&1; then
        : # verification failures are expected below; parse errors are checked
    fi
    if grep -q ": error:" "$LOG"; then
        cat "$LOG"
        echo "OpenJML could not process the sources above."
        echo "Method specs (/*@ requires ...; @*/) belong above the method declaration"
        echo "and before its annotations, in block form. Inside a body only //@ assert"
        echo "statements are allowed."
        exit 1
    fi
}

# expect <logfile> <finding>...: every finding must appear in the log.
expect() {
    LOG=$1
    shift
    MISSING=
    for FINDING in "$@"; do
        grep -q "$FINDING" "$LOG" || MISSING="$MISSING $FINDING"
    done
    if [ -n "$MISSING" ]; then
        cat "$LOG"
        echo "Expected findings missing:${MISSING}"
        exit 1
    fi
}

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

# 2. The lecture file: the precondition is there, so the divisor is assumed.
if ! grep -q '/\*@' src/main/java/ws/willner/thb/Average.java; then
    echo "Average.java has no JML precondition in block form."
    echo "The lecture file states the assumption; prove/AverageUnannotated.java is the"
    echo "copy without it. Keep the spec as /*@ ... @*/ above the method declaration,"
    echo "because google-java-format rewrites //@ into // @ under src/."
    exit 1
fi
CP_FILE=$OUT/class-path.txt
if [ ! -s "$CP_FILE" ]; then
    ./mvnw -q dependency:build-classpath -Dmdep.outputFile="$CP_FILE" >/dev/null
fi
BUG_LOG=$OUT/esc-average.log
esc "$BUG_LOG" --class-path "$(cat "$CP_FILE")" src/main/java/ws/willner/thb/Average.java
if grep -q "PossiblyDivideByZero" "$BUG_LOG"; then
    cat "$BUG_LOG"
    echo "The precondition no longer takes the division-by-zero obligation away."
    exit 1
fi
expect "$BUG_LOG" "overflow in int sum" "underflow in int sum"
echo "src/main/java/ws/willner/thb/Average.java (with the precondition):"
echo "  division by zero assumed away, int-sum range obligations remain"

# 3. The same body without the assumption keeps the divisor obligation.
PLAIN_LOG=$OUT/esc-unannotated.log
esc "$PLAIN_LOG" prove/AverageUnannotated.java
expect "$PLAIN_LOG" "PossiblyDivideByZero" "overflow in int sum" "underflow in int sum"
echo "prove/AverageUnannotated.java (without the precondition):"
grep -E "PossiblyDivideByZero|ArithmeticOperationRange" "$PLAIN_LOG" | sed 's/^/  /'
echo "Full logs: target/openjml/esc-divisor.log, esc-average.log, esc-unannotated.log"
