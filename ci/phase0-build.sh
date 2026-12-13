#!/usr/bin/env bash
# Phase 0 recon: build UNMODIFIED upstream Ptyxis in a container per target distro.
#
# Usage:   ci/phase0-build.sh [rocky|fedora|arch|debian ...]   (default: all four)
# Needs:   podman (or docker), ~3 GB free for images.
# Output:  logs/<target>-*.log and a one-line summary per target.
#
# It downloads the Ptyxis 47.13 and 50.1 tarballs from download.gnome.org once,
# mounts them read-only into each container, installs build deps with the distro's
# own package manager, and runs meson setup / ninja / meson test.
set -euo pipefail

ENGINE=$(command -v podman || command -v docker) || { echo "need podman or docker"; exit 1; }
HERE=$(cd "$(dirname "$0")/.." && pwd)
WORK="$HERE/.phase0"; mkdir -p "$WORK/src" "$HERE/logs"

declare -A IMAGE=(
  [rocky]=docker.io/rockylinux/rockylinux:10
  [fedora]=registry.fedoraproject.org/fedora:latest
  [arch]=docker.io/library/archlinux:latest
  [debian]=docker.io/library/debian:trixie
)
declare -A DEPS=(
  [rocky]="dnf -y -q --enablerepo=crb install gcc meson ninja-build gettext desktop-file-utils libappstream-glib gtk4-devel libadwaita-devel json-glib-devel vte291-gtk4-devel libportal-gtk4-devel pkgconf-pkg-config"
  [fedora]="dnf -y -q install gcc meson ninja-build gettext desktop-file-utils libappstream-glib gtk4-devel libadwaita-devel json-glib-devel vte291-gtk4-devel libportal-gtk4-devel pkgconf-pkg-config"
  [arch]="pacman -Syu --noconfirm --needed base-devel meson gettext desktop-file-utils appstream-glib glib2-devel gtk4 libadwaita json-glib vte4 libportal-gtk4"
  [debian]="apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq gcc meson ninja-build gettext desktop-file-utils appstream-util libgtk-4-dev libadwaita-1-dev libjson-glib-dev libvte-2.91-gtk4-dev libportal-gtk4-dev pkgconf"
)
# Note: Arch puts gdbus-codegen in glib2-devel; without it meson stops in agent/.

for v in 47/ptyxis-47.13 50/ptyxis-50.1; do
  f="$WORK/$(basename $v).tar.xz"
  [ -f "$f" ] || curl -fL -o "$f" "https://download.gnome.org/sources/ptyxis/$v.tar.xz"
  [ -d "$WORK/src/$(basename $v)" ] || tar -xf "$f" -C "$WORK/src"
done

targets=("$@"); [ ${#targets[@]} -eq 0 ] && targets=(rocky fedora arch debian)

for t in "${targets[@]}"; do
  echo "== $t"
  "$ENGINE" run --rm -v "$WORK/src:/src:ro,Z" -v "$HERE/logs:/logs:Z" "${IMAGE[$t]}" bash -c "
    ${DEPS[$t]} > /logs/$t-deps.log 2>&1 || { echo 'deps FAILED'; exit 1; }
    echo \"libs: vte \$(pkg-config --modversion vte-2.91-gtk4) gtk \$(pkg-config --modversion gtk4) adw \$(pkg-config --modversion libadwaita-1) glib \$(pkg-config --modversion glib-2.0)\"
    meson setup /tmp/b /src/ptyxis-47.13 > /logs/$t-setup.log 2>&1 &&
      ninja -C /tmp/b > /logs/$t-build.log 2>&1 &&
      meson test -C /tmp/b > /logs/$t-test.log 2>&1 &&
      echo '47.13: build + tests OK' || echo '47.13: FAILED (see logs)'
    meson setup /tmp/c /src/ptyxis-50.1 > /logs/$t-setup50.log 2>&1 &&
      echo '50.1: configures' || echo \"50.1: \$(grep -m1 -E '^Dependency .* found: NO' /logs/$t-setup50.log)\"
  "
done
