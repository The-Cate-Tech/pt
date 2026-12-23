#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build dist/Pt-<version>-x86_64.flatpak, one file that anyone can install.
# Needs flatpak, and flatpak-builder or org.flatpak.Builder. The GNOME runtime
# comes from Flathub on the first run (about 1 GB).
set -euo pipefail
cd "$(dirname "$0")/../.."
ID=io.github.the_cate_tech.Pt; V=$(cat VERSION); W=build/flatpak; mkdir -p "$W" dist
[ -f "dist/pt-term-$V.tar.xz" ] || bash build-aux/make-tarballs.sh
if command -v flatpak-builder >/dev/null; then B=(flatpak-builder); else B=(flatpak run org.flatpak.Builder); fi
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
# --disable-cache: flatpak-builder does not notice that a local tarball has
# changed, and would package the previous build again.
"${B[@]}" --user --disable-cache --install-deps-from=flathub --force-clean --disable-rofiles-fuse \
  --state-dir="$W/state" --repo="$W/repo" "$W/build" "packaging/flatpak/$ID.yml"
flatpak build-bundle "$W/repo" "dist/Pt-$V-x86_64.flatpak" "$ID" \
  --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo
ls -la "dist/Pt-$V-x86_64.flatpak"
