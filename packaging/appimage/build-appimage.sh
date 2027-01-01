#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Build Pt's AppImage on Rocky Linux 10, which has the oldest glibc of Pt's
# targets, so the result runs on Rocky/RHEL 10, Fedora, Arch, Debian 13,
# Ubuntu 24.04 and newer.
#
# On a Rocky 10 machine:   make appimage      (build-aux/setup-build-deps.sh first)
# Anywhere with podman, in a clean container that installs what it needs:
#   podman run --rm -v "$PWD:/work:Z" docker.io/rockylinux/rockylinux:10 \
#       bash /work/packaging/appimage/build-appimage.sh
#
# Output: dist/Pt-<version>-x86_64.AppImage (+ .zsync and .sha256)
set -euo pipefail

W=$(cd "$(dirname "$0")/../.." && pwd)
PKG="$W/packaging/appimage"
APP_ID=io.github.the_cate_tech.Pt
TOOLS="$W/.cache/appimage-tools"
TMP=$(mktemp -d)
trap 'rm -rf "${TMP:?}"' EXIT
APPDIR=$TMP/Pt.AppDir
mkdir -p "$TOOLS" "$W/dist"

echo "== build dependencies"
[ "$(rpm -E '%{?rhel}')" = 10 ] || { echo "Build this on Rocky/RHEL 10, or in the container shown at the top of this file"; exit 1; }
if [ "$(id -u)" = 0 ]; then
  dnf -y -q --enablerepo=crb install \
    gcc meson ninja-build gettext desktop-file-utils appstream libappstream-glib patch xz file findutils \
    gtk4-devel libadwaita-devel json-glib-devel vte291-gtk4-devel libportal-gtk4-devel \
    gdk-pixbuf2 librsvg2 dconf ibus-gtk4 >/dev/null
else
  bash "$W/build-aux/setup-build-deps.sh"
fi

echo "== pinned tools"
# Kept without the .AppImage ending: phosphor-release collects every *.AppImage
# it finds and would put the build tools in the release.
grep -v '^#' "$PKG/tools.sha256" | while read -r sum name url; do
  [ -z "$sum" ] && continue
  [ -f "$TOOLS/$name" ] || curl -fsSL -o "$TOOLS/$name" "$url"
  echo "$sum  $TOOLS/$name" | sha256sum -c --quiet - || { echo "checksum mismatch: $name"; exit 1; }
  chmod +x "$TOOLS/$name"
done
export APPIMAGE_EXTRACT_AND_RUN=1

echo "== source and build"
SRC=$("$W/ci/prepare-source.sh")
VERSION=$(cat "$W/VERSION")
# Every bundled program finds the bundled libraries through RUNPATH. Set it at
# link time: linuxdeploy does not always patch the agent in libexec/.
LDFLAGS='-Wl,-rpath,$ORIGIN/../lib' meson setup $TMP/b "$SRC" --prefix=/usr --buildtype=release >/dev/null
ninja -C $TMP/b >/dev/null
DESTDIR="$APPDIR" meson install -C $TMP/b >/dev/null

echo "== desktop integration"
# No D-Bus activation from an AppImage: there is no installed service file.
sed -i '/^DBusActivatable=/d' "$APPDIR/usr/share/applications/$APP_ID.desktop"
rm -rf "$APPDIR/usr/share/dbus-1"
# GTK's own settings schemas next to Pt's, compiled into the bundle.
cp /usr/share/glib-2.0/schemas/org.gtk.gtk4.*.xml "$APPDIR/usr/share/glib-2.0/schemas/"
glib-compile-schemas --strict "$APPDIR/usr/share/glib-2.0/schemas"

echo "== GTK runtime modules"
mkdir -p "$APPDIR/usr/lib/gio/modules" "$APPDIR/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders" \
         "$APPDIR/usr/lib/gtk-4.0/4.0.0/immodules"
cp /usr/lib64/gio/modules/libdconfsettings.so "$APPDIR/usr/lib/gio/modules/"
gio-querymodules-64 "$APPDIR/usr/lib/gio/modules" 2>/dev/null || gio-querymodules "$APPDIR/usr/lib/gio/modules"
cp /usr/lib64/gdk-pixbuf-2.0/2.10.0/loaders/libpixbufloader-svg.so "$APPDIR/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders/"
GDK_PIXBUF_MODULEDIR="$APPDIR/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders" gdk-pixbuf-query-loaders-64 \
  | sed "s|$APPDIR|@APPDIR@|g" > "$APPDIR/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache.in"
cp /usr/lib64/gtk-4.0/4.0.0/immodules/libim-ibus.so "$APPDIR/usr/lib/gtk-4.0/4.0.0/immodules/"
gio-querymodules-64 "$APPDIR/usr/lib/gtk-4.0/4.0.0/immodules" 2>/dev/null || true

echo "== libraries (linuxdeploy) and launcher"
# Host contract: the AppImage takes from the host only glibc (2.39+), the graphics
# drivers (GL/EGL/Vulkan), the display client libraries (X11, xcb, wayland-client)
# and the font stack (fontconfig, freetype, harfbuzz), so Pt uses your drivers and
# your fonts. Everything else is bundled. linuxdeploy's default exclude list also
# skips fribidi and com_err, which a desktop can't be assumed to have: bundle them.
install -m 755 "$PKG/AppRun" "$APPDIR/AppRun"
# linuxdeploy's own strip is too old for Rocky 10's libraries (.relr.dyn), which come
# stripped anyway. Pt's two programs are stripped here, with Rocky's.
strip "$APPDIR/usr/bin/pt-term" "$APPDIR/usr/libexec/pt-term-agent"
NO_STRIP=1 "$TOOLS/linuxdeploy" --appdir "$APPDIR" \
  -e "$APPDIR/usr/bin/pt-term" -e "$APPDIR/usr/libexec/pt-term-agent" \
  --library /usr/lib64/libfribidi.so.0 --library /usr/lib64/libcom_err.so.2 \
  --deploy-deps-only "$APPDIR/usr/lib/gio/modules" \
  --deploy-deps-only "$APPDIR/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders" \
  --deploy-deps-only "$APPDIR/usr/lib/gtk-4.0/4.0.0/immodules" \
  -d "$APPDIR/usr/share/applications/$APP_ID.desktop" \
  -i "$APPDIR/usr/share/icons/hicolor/256x256/apps/$APP_ID.png" >$TMP/linuxdeploy.log 2>&1 \
  || { tail -30 $TMP/linuxdeploy.log; exit 1; }

for exe in "$APPDIR/usr/bin/pt-term" "$APPDIR/usr/libexec/pt-term-agent"; do
  readelf -d "$exe" | grep -q 'R.*PATH.*\$ORIGIN/../lib' \
    || { echo "missing \$ORIGIN/../lib runpath: $exe"; exit 1; }
done

# The icon, baked in three ways: .DirIcon (read by Gear Lever / AppImageLauncher
# and file managers), the top-level icon named after the desktop file's Icon=,
# and the full hicolor set inside usr/share for the running window.
rm -f "$APPDIR/.DirIcon" "$APPDIR/$APP_ID.png"
cp "$APPDIR/usr/share/icons/hicolor/256x256/apps/$APP_ID.png" "$APPDIR/$APP_ID.png"
cp "$APPDIR/usr/share/icons/hicolor/256x256/apps/$APP_ID.png" "$APPDIR/.DirIcon"
cp "$W/LICENSE" "$APPDIR/LICENSE" 2>/dev/null || cp "$SRC/COPYING" "$APPDIR/COPYING"

echo "== AppImage"
OUT="$W/dist/Pt-$VERSION-x86_64.AppImage"
rm -f "$OUT" "$OUT.zsync"
( cd "$W/dist" && ARCH=x86_64 "$TOOLS/appimagetool" --no-appstream \
    --runtime-file "$TOOLS/runtime-x86_64" \
    -u "gh-releases-zsync|The-Cate-Tech|pt|latest|Pt-*-x86_64.AppImage.zsync" \
    "$APPDIR" "$OUT" ) >$TMP/appimagetool.log 2>&1 || { tail -30 $TMP/appimagetool.log; exit 1; }
( cd "$W/dist" && sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256" )
ls -la "$W/dist"
