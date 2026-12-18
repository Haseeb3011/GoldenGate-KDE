#!/usr/bin/env bash
# One-line installer for GoldenGate KDE.
#
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/GoldenGate-KDE/main/get.sh | bash                  theme + extras
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/GoldenGate-KDE/main/get.sh | bash -s -- --core     theme only
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/GoldenGate-KDE/main/get.sh | bash -s -- --uninstall
#
# Unlike ./install.sh, which installs only the theme unless you ask for extras, this installs the
# extras too (accent from the wallpaper, GTK theme, switches) unless you pass --core. Any other
# options are handed to install.sh; if you pick extras yourself (--accent, --gtk, --switches), only
# those are installed. It also offers to install missing packages (it asks first) and selects the
# global theme; --no-deps and --no-apply leave that out.
#
# It downloads the repository as a tarball into a temporary folder, runs install.sh (or uninstall.sh)
# from there with the options you give it, and deletes the folder again. It changes nothing else.
# To look before you run: download this file, read it, then run it, or clone the repository.
#
# Environment:
#   GG_REF      branch, tag or commit to install (default: main). Use a release tag to pin a version.
#   GG_SHA256   expected SHA-256 of the tarball; the install stops if it does not match.
#   GG_URL      tarball URL, to use a mirror or a local file (file:///path/to/goldengate.tar.gz).

set -euo pipefail

# The repository this installs from.
GG_REPO="${GG_REPO:-Haseeb3011/GoldenGate-KDE}"
GG_REF="${GG_REF:-main}"

GG_URL="${GG_URL:-https://github.com/${GG_REPO}/archive/${GG_REF}.tar.gz}"

for tool in tar; do
  command -v "${tool}" >/dev/null 2>&1 || { echo "get.sh: '${tool}' is required." >&2; exit 1; }
done
if command -v curl >/dev/null 2>&1; then
  fetch() { curl -fsSL "$1" -o "$2"; }
elif command -v wget >/dev/null 2>&1; then
  fetch() { wget -qO "$2" "$1"; }
else
  echo "get.sh: curl or wget is required." >&2
  exit 1
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "get.sh: run this as your normal user, not as root. The theme installs into your home folder." >&2
  exit 1
fi

action=install
if [[ "${1:-}" == "--uninstall" ]]; then
  action=uninstall
  shift
fi

# the one-line install includes the extras unless they are chosen one by one or switched off
if [[ "${action}" == install ]]; then
  args=() core=false picked=false
  for a in "$@"; do
    case "${a}" in
      --core) core=true ;;
      --extras|--accent|--gtk|--switches) picked=true; args+=("${a}") ;;
      *) args+=("${a}") ;;
    esac
  done
  [[ "${core}" == false && "${picked}" == false ]] && args=(--extras ${args[@]+"${args[@]}"})
  set -- ${args[@]+"${args[@]}"}
fi

work="$(mktemp -d "${TMPDIR:-/tmp}/goldengate.XXXXXX")"
trap 'rm -rf "${work}"' EXIT

echo "Downloading GoldenGate (${GG_REF})..."
fetch "${GG_URL}" "${work}/goldengate.tar.gz"

if [[ -n "${GG_SHA256:-}" ]]; then
  actual="$(sha256sum "${work}/goldengate.tar.gz" | cut -d' ' -f1)"
  if [[ "${actual}" != "${GG_SHA256}" ]]; then
    echo "get.sh: checksum mismatch (expected ${GG_SHA256}, got ${actual}). Nothing was installed." >&2
    exit 1
  fi
fi

mkdir "${work}/src"
tar -xzf "${work}/goldengate.tar.gz" -C "${work}/src" --strip-components=1
[[ -f "${work}/src/${action}.sh" ]] || { echo "get.sh: ${action}.sh not found in the download." >&2; exit 1; }

# offer missing packages and select the theme; "--no-deps" and "--no-apply" after these win.
# Releases before 1.0.1 do not have these options.
if [[ "${action}" == install ]] && grep -q -- '--no-apply' "${work}/src/install.sh"; then
  set -- --deps --apply "$@"
fi

# no "exec": the trap above must still delete the temporary folder afterwards
bash "${work}/src/${action}.sh" "$@"
