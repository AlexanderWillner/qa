#!/bin/sh
# SPDX-FileCopyrightText: 2026 Alexander Willner
# SPDX-License-Identifier: MIT
# Prove the JML assertions in prove/Divisor.java with OpenJML (bundled JDK and z3).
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

LOG=$ROOT/target/openjml/esc.log
mkdir -p "$ROOT/target/openjml"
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
grep -E "Method assertions are validated|Valid:|Invalid:|Error:" "$LOG"
echo "Full log: ${LOG#"$ROOT"/}"
