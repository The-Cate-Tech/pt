#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Make dist/pt-term-<version>.tar.xz: the complete source, with upstream, overlay
# and patches already put together. It builds with no network, and
# `rpmbuild -ta` finds the spec inside. Two runs give the same file.
set -euo pipefail
cd "$(dirname "$0")/.."
V=$(cat VERSION); N=pt-term-$V
mkdir -p dist build
T=$(mktemp -d build/tarball.XXXXXX)
trap 'rm -rf "${T:?}"' EXIT
ci/prepare-source.sh "$PWD/$T/$N" >/dev/null
mv "$T/$N/README.md" "$T/$N/README.ptyxis.md"
cp README.md CHANGELOG.md LICENSE LICENSING.md TRADEMARKS.md TESTING.md VERSION "$T/$N/"
mkdir "$T/$N/docs"; cp docs/*.md "$T/$N/docs/"
cp -r ADR packaging "$T/$N/"
tar -C "$T" --sort=name --owner=0 --group=0 --numeric-owner --mode=u+rw,go+rX,go-w \
    --mtime="@${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct 2>/dev/null || date +%s)}" \
    -cf - "$N" | xz -9 -T1 > "dist/$N.tar.xz"
echo "dist/$N.tar.xz"
