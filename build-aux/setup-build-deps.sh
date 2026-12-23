#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Install what Pt needs to build on Rocky/RHEL 10 and Fedora. Shows what is
# missing first; dnf then asks before it installs anything.
set -euo pipefail
need=(gcc meson ninja-build gettext desktop-file-utils appstream libappstream-glib
      patch xz file findutils curl rpm-build
      gtk4-devel libadwaita-devel json-glib-devel vte291-gtk4-devel libportal-gtk4-devel
      gdk-pixbuf2 librsvg2 dconf ibus-gtk4)
missing=(); for p in "${need[@]}"; do rpm -q --quiet "$p" || missing+=("$p"); done
[ ${#missing[@]} -eq 0 ] && { echo "Everything needed to build Pt is installed."; exit 0; }
echo "Missing: ${missing[*]}"
opts=(); [ "$(rpm -E '%{?rhel}')" ] && opts=(--enablerepo=crb)
sudo dnf install "${opts[@]}" "${missing[@]}"
