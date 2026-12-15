#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build and validate Pt on Rocky 10, Fedora, Arch and Debian 13, one container each.
#
# Usage:   ci/build-matrix.sh [rocky|fedora|arch|debian ...]   (default: all four)
# Needs:   podman (or docker). Prepares the source first with ci/prepare-source.sh.
# Output:  one PASS/FAIL block per target; details in logs/.
set -euo pipefail
ENGINE=$(command -v podman || command -v docker) || { echo "need podman or docker"; exit 1; }
HERE=$(cd "$(dirname "$0")/.." && pwd)
"$HERE/ci/prepare-source.sh" >/dev/null

declare -A IMAGE=(
  [rocky]=docker.io/rockylinux/rockylinux:10
  [fedora]=registry.fedoraproject.org/fedora:latest
  [arch]=docker.io/library/archlinux:latest
  [debian]=docker.io/library/debian:trixie
)
targets=("$@"); [ ${#targets[@]} -eq 0 ] && targets=(rocky fedora arch debian)
rc=0
for t in "${targets[@]}"; do
  "$ENGINE" run --rm -v "$HERE:/work:Z" "${IMAGE[$t]}" bash /work/ci/build-in-container.sh "$t" || rc=1
done
exit $rc
