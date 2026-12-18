#!/bin/bash
# setup.sh: install GoldenGate (with extras) into the scratch home used by render.sh and splash.sh.
set -e
TOOLS="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "${TOOLS}/../.." && pwd)"
"${TOOLS}/env.sh" bash -c "export QT_QPA_PLATFORM=offscreen; cd '${REPO}' && ./install.sh --extras"
echo "Scratch home: ${GG_SCRATCH:-${TMPDIR:-/tmp}/goldengate-preview}/home"
