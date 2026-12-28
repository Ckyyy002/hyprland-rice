#!/bin/sh
# Fails if any QML file does not compile.
here=$(cd "$(dirname "$0")" && pwd)
SKY_FILES=$(find "$here/../qml" -name '*.qml' -not -path '*/port/shaders/*' -exec realpath {} +)
export SKY_FILES QML_IMPORT_PATH="$HOME/.config/quickshell"
out=$(timeout 7 qs -p "$here/compile" --no-color 2>&1)
echo "$out" | grep -q COMPILED || { echo "did not finish"; echo "$out" | tail -5; exit 1; }
! echo "$out" | grep -A8 BROKEN
