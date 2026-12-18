#!/bin/bash
# Builds widgets-test into the scratch folder. Needs the Qt 6 Widgets development files and pkg-config.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${GG_SCRATCH:-${TMPDIR:-/tmp}/goldengate-preview}/bin"
mkdir -p "${OUT}"
g++ -std=c++17 -fPIC "${HERE}/main.cpp" -o "${OUT}/widgets-test" $(pkg-config --cflags --libs Qt6Widgets)
echo "${OUT}/widgets-test"
