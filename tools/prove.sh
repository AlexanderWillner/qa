#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# OpenJML extended static checking on the demo source itself.
# Average.average carries no JML specification on purpose, so OpenJML must report
# what it cannot establish: possibly divide by zero, overflow and underflow in the
# int sum. A //@ requires precondition would hide the first obligation instead of
# discharging it, and the recipe fails when a finding disappears.
# The release archive is downloaded once per checkout into target/openjml; set
# OPENJML_HOME to an unpacked release to skip the download.
set -eu

VERSION=21.0.29
SOURCE=src/main/java/ws/willner/quality/Average.java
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
CP_FILE=$OUT/class-path-$(cksum "$ROOT/pom.xml" | cut -d' ' -f1).txt
if [ ! -s "$CP_FILE" ]; then
    ./mvnw -q dependency:build-classpath -Dmdep.outputFile="$CP_FILE" >/dev/null
fi

LOG=$OUT/esc.log
"$OJ/openjml" --esc --class-path "$(cat "$CP_FILE")" "$SOURCE" >"$LOG" 2>&1 || true

# A parse or type error is not a proof result.
if grep -q ": error:" "$LOG"; then
    cat "$LOG"
    echo "OpenJML could not process $SOURCE."
    echo "Method specs belong above the method declaration and before its annotations,"
    echo "in block form /*@ ...; @*/; google-java-format rewrites //@ into // @."
    exit 1
fi

MISSING=
for FINDING in "PossiblyDivideByZero" "overflow in int sum" "underflow in int sum"; do
    grep -q "$FINDING" "$LOG" || MISSING="$MISSING $FINDING"
done
if [ -n "$MISSING" ]; then
    cat "$LOG"
    echo "OpenJML no longer reports:${MISSING}"
    echo "$SOURCE must keep all three obligations. A //@ requires or a guard would"
    echo "take them away, and the demo would stop showing what is unproven."
    exit 1
fi

echo "$SOURCE, no JML specification:"
grep -E "PossiblyDivideByZero|ArithmeticOperationRange" "$LOG" | sed 's|^.*/||' > "$OUT/summary.txt"
sed 's/^/  /' "$OUT/summary.txt"
echo "  not verified, and that is the point. Full log: target/openjml/esc.log"
