#!/bin/bash
# Builds widgets-test and plasma-slider into the scratch folder. Needs the Qt 6 Widgets and Quick development
# files and pkg-config.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${GG_SCRATCH:-${TMPDIR:-/tmp}/goldengate-preview}/bin"
mkdir -p "${OUT}"
g++ -std=c++17 -fPIC "${HERE}/main.cpp" -o "${OUT}/widgets-test" $(pkg-config --cflags --libs Qt6Widgets) & A=$!
g++ -std=c++17 -fPIC "${HERE}/plasma-slider.cpp" -o "${OUT}/plasma-slider" $(pkg-config --cflags --libs Qt6Quick) & B=$!
wait $A; wait $B
echo "${OUT}/widgets-test"; echo "${OUT}/plasma-slider"
