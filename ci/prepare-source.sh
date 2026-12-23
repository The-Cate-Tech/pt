#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build Pt's source tree: upstream Ptyxis tarball (checksum-verified) + overlay/ + patches/.
#
# Usage:   ci/prepare-source.sh [output dir]      (default: build/pt-term-<version>)
# Result:  a plain meson source tree; build it with meson setup / ninja like any GNOME app.
set -euo pipefail

HERE=$(cd "$(dirname "$0")/.." && pwd)
UPSTREAM_VERSION=47.13
UPSTREAM_SHA256=a47e5a9c64ea0ad9cc2e2599ae95c0c62f6c3110b888e6e4c3a9ab2ccb1031e2
UPSTREAM_URL="https://download.gnome.org/sources/ptyxis/47/ptyxis-${UPSTREAM_VERSION}.tar.xz"
PT_VERSION=$(cat "$HERE/VERSION")
OUT=${1:-"$HERE/build/pt-term-${PT_VERSION}"}
CACHE="$HERE/.cache"; mkdir -p "$CACHE"
TARBALL="$CACHE/ptyxis-${UPSTREAM_VERSION}.tar.xz"

[ -f "$TARBALL" ] || curl -fL -o "$TARBALL" "$UPSTREAM_URL"
echo "${UPSTREAM_SHA256}  ${TARBALL}" | sha256sum -c --quiet - \
  || { echo "checksum mismatch for $TARBALL"; exit 1; }

rm -rf "$OUT"; mkdir -p "$OUT"
tar -xf "$TARBALL" -C "$OUT" --strip-components=1
cp -r "$HERE/overlay/." "$OUT/"
while read -r p; do
  [ -z "$p" ] && continue
  patch -d "$OUT" -p1 --quiet --forward < "$HERE/patches/$p" || { echo "patch failed: $p"; exit 1; }
done < "$HERE/patches/series"
grep -q "version: '${PT_VERSION}'," "$OUT/meson.build" \
  || { echo "VERSION says $PT_VERSION but the patches give another version"; exit 1; }
echo "$OUT"
