#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs INSIDE a distro container (see ci/build-matrix.sh). Repo mounted at /work.
# Builds the prepared Pt tree, runs tests, installs to a staging dir and validates it.
set -uo pipefail
t=$1; v=$(cat /work/VERSION); src=/work/build/pt-term-$v; log=/work/logs; mkdir -p "$log"
fail=0; check() { if "$@" >>"$log/$t-validate.log" 2>&1; then echo "  ok   $*"; else echo "  FAIL $*"; fail=1; fi; }

case $t in
  rocky)  dnf -y -q --enablerepo=crb install gcc meson ninja-build gettext desktop-file-utils appstream libappstream-glib gtk4-devel libadwaita-devel json-glib-devel vte291-gtk4-devel libportal-gtk4-devel pkgconf-pkg-config ;;
  fedora) dnf -y -q install gcc meson ninja-build gettext desktop-file-utils appstream libappstream-glib gtk4-devel libadwaita-devel json-glib-devel vte291-gtk4-devel libportal-gtk4-devel pkgconf-pkg-config ;;
  arch)   pacman -Syu --noconfirm --needed base-devel meson gettext desktop-file-utils appstream glib2-devel gtk4 libadwaita json-glib vte4 libportal-gtk4 ;;
  debian) apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq gcc meson ninja-build gettext desktop-file-utils appstream libgtk-4-dev libadwaita-1-dev libjson-glib-dev libvte-2.91-gtk4-dev libportal-gtk4-dev pkgconf ;;
esac >"$log/$t-deps.log" 2>&1 || { echo "deps FAILED"; exit 1; }

echo "== $t (vte $(pkg-config --modversion vte-2.91-gtk4), gtk $(pkg-config --modversion gtk4), adw $(pkg-config --modversion libadwaita-1))"
rm -rf /tmp/b /tmp/stage
meson setup /tmp/b "$src" --prefix=/usr >"$log/$t-setup.log" 2>&1 \
  && ninja -C /tmp/b >"$log/$t-build.log" 2>&1 \
  || { echo "  FAIL build (see logs/$t-*.log)"; exit 1; }
echo "  ok   build"
check meson test -C /tmp/b --print-errorlogs
DESTDIR=/tmp/stage meson install -C /tmp/b >"$log/$t-install.log" 2>&1 || { echo "  FAIL install"; exit 1; }

d=/tmp/stage/usr/share; id=io.github.the_cate_tech.Pt
check desktop-file-validate "$d/applications/$id.desktop"
check appstreamcli validate --no-net --explain "$d/metainfo/$id.metainfo.xml"
check glib-compile-schemas --strict --dry-run "$d/glib-2.0/schemas"
check test -x /tmp/stage/usr/bin/pt-term
check test -x /tmp/stage/usr/libexec/pt-term-agent
check test -f "$d/man/man1/pt-term.1"
check test -f "$d/icons/hicolor/scalable/apps/$id.svg"
check test -f "$d/icons/hicolor/symbolic/apps/$id-symbolic.svg"
for s in 16 24 32 48 64 128 256 512; do check test -f "$d/icons/hicolor/${s}x${s}/apps/$id.png"; done
check sh -c "! find /tmp/stage -name '*ptyxis*' | grep -q ."
check sh -c "gresource list /tmp/stage/usr/bin/pt-term | grep -q palettes/phosphor-modern.palette"
check sh -c "grep -q \"'phosphor-modern'\" $d/glib-2.0/schemas/$id.gschema.xml"
check sh -c "/tmp/stage/usr/bin/pt-term --version | grep -qF $v"
check sh -c "/tmp/stage/usr/bin/pt-term --version | grep -q Godowsky"
# Pt has no network code: the two programs may not even import a function for it.
check sh -c "! nm -D --undefined-only /tmp/stage/usr/bin/pt-term /tmp/stage/usr/libexec/pt-term-agent | grep -E ' (connect|getaddrinfo|gethostbyname|g_socket_client_|soup_|curl_)'"
( cd /tmp/stage && find . -type f | grep -v /locale/ | sort ) > "$log/$t-files.txt"
[ $fail = 0 ] && echo "  PASS $t" || echo "  FAILED $t (see logs/$t-validate.log)"
exit $fail
