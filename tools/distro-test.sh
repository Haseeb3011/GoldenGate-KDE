#!/usr/bin/env bash
# tools/distro-test.sh <arch|debian|ubuntu|fedora|opensuse|alpine|void> [core|extras|only-extras] [install options]
#
# Runs tools/roundtrip.sh with the working tree inside a container of that distribution, as an unprivileged
# user. The container (gg-test-<distro>) is made on the first run and kept, so that later runs are quick;
# remove it with "docker rm -f gg-test-<distro>". It holds only the packages the installer itself needs,
# not a whole desktop. Needs docker.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
distro="${1:-}" mode="${2:-extras}"
shift $(( $# < 2 ? $# : 2 ))

apt='export DEBIAN_FRONTEND=noninteractive; apt-get update && apt-get install -y --no-install-recommends plasma-workspace libkf6config-bin qt6-style-kvantum sassc python3 qml6-module-org-kde-desktop qml6-module-qtquick-controls qml6-module-qtquick-templates qml-qt6 dbus'
case "${distro}" in
  arch) image=archlinux:latest packages='pacman -Syu --noconfirm --needed plasma-workspace kvantum sassc python qqc2-desktop-style qt6-declarative' ;;
  debian) image=debian:trixie packages="${apt}" ;;
  ubuntu) image=ubuntu:latest packages="${apt}" ;;
  fedora) image=fedora:latest packages='dnf install -y --setopt=install_weak_deps=False kf6-kconfig kvantum sassc python3 kf6-qqc2-desktop-style dbus-daemon diffutils findutils' ;;
  opensuse) image=opensuse/tumbleweed:latest packages='zypper --non-interactive --gpg-auto-import-keys refresh && zypper --non-interactive install --no-recommends kf6-kconfig kvantum-qt6 sassc python3 kf6-qqc2-desktop-style qt6-declarative-tools dbus-1 dbus-1-daemon gawk findutils' ;;
  alpine) image=alpine:edge packages='apk update && apk add bash kconfig kvantum sassc python3 qqc2-desktop-style dbus' ;;
  void) image=ghcr.io/void-linux/void-glibc-full:latest packages='xbps-install -Syu -y xbps; xbps-install -S -y bash kf6-kconfig kvantum sassc python3 kf6-qqc2-desktop-style dbus' ;;
  *) sed -n '2,7p' "$0"; exit 2 ;;
esac

name="gg-test-${distro}"
if ! docker inspect "${name}" >/dev/null 2>&1; then
  docker run -d --name "${name}" "${image}" sleep infinity >/dev/null
fi
docker start "${name}" >/dev/null
if ! docker exec "${name}" test -e /tmp/gg-ready; then
  echo "Installing packages in ${name} (only the first time)..."
  docker exec "${name}" sh -c "(${packages}) > /tmp/gg-packages.log 2>&1 && touch /tmp/gg-ready" \
    || { docker exec "${name}" tail -n 20 /tmp/gg-packages.log; exit 1; }
fi

# the unprivileged user "nobody" has another number on some distributions
uid="$(docker exec "${name}" id -u nobody)"
tar -C "${repo}" --exclude=.git -cf - . \
  | docker exec -i "${name}" sh -c 'rm -rf /tmp/repo /tmp/rt && mkdir -p /tmp/repo /tmp/rt/home /tmp/rt/run && tar -xf - -C /tmp/repo && chmod -R a+rX /tmp/repo'
docker exec "${name}" sh -c "chown -R ${uid} /tmp/rt && chmod 700 /tmp/rt/run"
docker exec -u "${uid}" "${name}" env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin HOME=/tmp/rt/home \
  XDG_RUNTIME_DIR=/tmp/rt/run LANG=C.UTF-8 XDG_CURRENT_DESKTOP=KDE \
  dbus-run-session -- bash /tmp/repo/tools/roundtrip.sh "${mode}" "$@" 2>/dev/null
