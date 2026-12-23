#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs INSIDE a Debian 13 container (see `make deb`). Repo mounted at /work.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq; apt-get install -y -qq build-essential xz-utils lintian >/dev/null
V=$(cat /work/VERSION); D=$(mktemp -d); cd "$D"
tar -xf "/work/dist/pt-term-$V.tar.xz"; cd "pt-term-$V"
cp -r packaging/debian debian; chmod +x debian/rules
apt-get build-dep -y -qq ./ >/dev/null
dpkg-buildpackage -b -us -uc
lintian ../phosphor-terminal_*.deb || true
cp "../phosphor-terminal_$V-1_amd64.deb" /work/dist/
