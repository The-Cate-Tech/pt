#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs INSIDE an Arch container (see `make arch`). Repo mounted at /work.
set -euo pipefail
V=$(cat /work/VERSION)
pacman -Syu --noconfirm --needed base-devel namcap >/dev/null
id build >/dev/null 2>&1 || useradd -m build
echo 'build ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/build
D=$(mktemp -d); cp /work/packaging/arch/PKGBUILD "/work/dist/pt-term-$V.tar.xz" "$D"; chown -R build "$D"; cd "$D"
runuser -u build -- env PKGEXT=.pkg.tar.zst makepkg -s --noconfirm
namcap PKGBUILD "phosphor-terminal-$V-1-x86_64.pkg.tar.zst" || true
cp "phosphor-terminal-$V-1-x86_64.pkg.tar.zst" /work/dist/
