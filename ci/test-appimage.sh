#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs INSIDE a distro container: launch Pt's AppImage under a virtual X display
# on a host with NO GTK installed, and check that it really works.
#   usage: ci/test-appimage.sh <fedora|debian|arch|rocky>   (repo at /work, AppImage in /work/dist)
set -uo pipefail
t=$1; out=/work/logs; mkdir -p "$out"
case $t in fedora) dpy=11;; debian) dpy=12;; arch) dpy=13;; *) dpy=14;; esac
# 1. On the bare image: which libraries would the AppImage take from the host?
#    Only the host contract (display, fonts) may be missing here; glibc is always present.
allowed='libX11.so.6 libxcb.so.1 libwayland-client.so.0 libfontconfig.so.1 libfreetype.so.6 libharfbuzz.so.0'
( mkdir -p /tmp/x && cd /tmp/x && APPIMAGE_EXTRACT_AND_RUN=1 /work/dist/Pt-*-x86_64.AppImage --appimage-extract >/dev/null 2>&1 )
missing=$(cd /tmp/x/squashfs-root/usr && for f in bin/* libexec/* lib/*.so* lib/*/modules/*.so lib/gdk-pixbuf-2.0/2.10.0/loaders/*.so lib/gtk-4.0/4.0.0/immodules/*.so; do ldd "$f" 2>/dev/null | awk '/not found/{print $1}'; done | sort -u)
extra=""; for m in $missing; do case " $allowed " in *" $m "*) ;; *) extra="$extra $m";; esac; done
rm -rf /tmp/x

case $t in
  fedora|rocky) dnf -y -q install xorg-x11-server-Xvfb ImageMagick dbus-daemon xprop xwininfo dejavu-sans-mono-fonts fontconfig >/dev/null 2>&1 \
               || dnf -y -q --enablerepo=crb install xorg-x11-server-Xvfb ImageMagick dbus-daemon xorg-x11-utils dejavu-sans-mono-fonts fontconfig >/dev/null 2>&1 ;;
  debian) apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq xvfb imagemagick dbus x11-utils fonts-dejavu-core fontconfig >/dev/null 2>&1 ;;
  arch)   pacman -Syu --noconfirm --needed xorg-server-xvfb imagemagick dbus xorg-xprop xorg-xwininfo ttf-dejavu fontconfig >/dev/null 2>&1 ;;
esac
echo "== $t: glibc $(ldd --version | head -1 | grep -o '[0-9.]*$'); host GTK 4 installed: $(ls /usr/lib*/libgtk-4.so.1 /usr/lib/x86_64-linux-gnu/libgtk-4.so.1 2>/dev/null | head -1 || true)"

useradd -m tester 2>/dev/null
cp /work/dist/Pt-*-x86_64.AppImage /home/tester/Pt.AppImage && chown tester /home/tester/Pt.AppImage
cat > /home/tester/demo.sh <<'D'
env | sort > /tmp/childenv
clear; echo "Pt AppImage on $(. /etc/os-release; echo $PRETTY_NAME)"; echo
for i in 1 2 3 4 5 6; do printf "\e[3${i}m color$i \e[9${i}m bright$i\e[0m  "; done; echo; echo
grep -E '^(GIO_MODULE_DIR|GTK_PATH|GTK_EXE_PREFIX|GDK_PIXBUF_MODULE_FILE|APPDIR|APPIMAGE|PT_APPIMAGE[A-Z_]*)=' /tmp/childenv || echo "shell environment: clean (no AppImage launcher variables)"; grep '^XDG_DATA_DIRS' /tmp/childenv || echo 'XDG_DATA_DIRS: (unset, host default)'
exec bash
D
chmod +x /home/tester/demo.sh
su tester -c "DPY=$dpy"'
export APPIMAGE_EXTRACT_AND_RUN=1 GSK_RENDERER=cairo GDK_BACKEND=x11 NO_AT_BRIDGE=1 XDG_RUNTIME_DIR=/tmp/rt
mkdir -p /tmp/rt && chmod 700 /tmp/rt
Xvfb :$DPY -screen 0 1100x700x24 >/dev/null 2>&1 & sleep 2; export DISPLAY=:$DPY
dbus-run-session -- bash -c "cd /home/tester && ./Pt.AppImage -- /home/tester/demo.sh >/tmp/pt.log 2>&1 & sleep 15; import -window root /tmp/shot.png;
  w=\$(xwininfo -root -tree | grep -i -E \"tester@|Pt\" | head -1 | awk \"{print \\\$1}\");
  echo WIN=\$w > /tmp/win.txt; [ -n \"\$w\" ] && xprop -id \$w WM_CLASS _NET_WM_ICON 2>/dev/null | head -2 | cut -c1-120 >> /tmp/win.txt"'
cp /tmp/shot.png "$out/appimage-$t.png"
fail=0
if [ -z "$extra" ]; then echo "  ok   bare image needs only display + font libraries from the host"; else echo "  FAIL bare image is missing bundled-worthy libraries:$extra"; fail=1; fi
if [ -s /tmp/childenv ]; then echo "  ok   a tab started a shell"; else echo "  FAIL no shell started"; fail=1; fi
cp /tmp/childenv "$out/appimage-$t-shell-env.txt" 2>/dev/null; cp /tmp/pt.log "$out/appimage-$t-app.log" 2>/dev/null
if grep -q -E '^(GIO_MODULE_DIR|GTK_PATH|GTK_EXE_PREFIX|GDK_PIXBUF_MODULE_FILE|APPDIR|APPIMAGE|PT_APPIMAGE[A-Z_]*)=' /tmp/childenv; then
  echo "  FAIL bundle variables leaked into the shell"; fail=1
else echo "  ok   shell environment has no AppImage variables"; fi
if grep -q '\.mount_\|/tmp/appimage_extracted' <(grep ^XDG_DATA_DIRS /tmp/childenv); then echo "  FAIL XDG_DATA_DIRS still points into the bundle"; fail=1; else echo "  ok   XDG_DATA_DIRS is the host's"; fi
grep -q "_NET_WM_ICON(CARDINAL)" /tmp/win.txt && echo "  ok   window carries an icon (_NET_WM_ICON set)" || { echo "  FAIL no window icon"; fail=1; }
grep -q 'WM_CLASS.*io.github.the_cate_tech.Pt' /tmp/win.txt && echo "  ok   window class is Pt's app ID" || { echo "  FAIL window class is not Pt's app ID"; fail=1; }
grep WM_CLASS /tmp/win.txt | sed 's/^/       /'
echo "  app log, excluding the container's missing dconf/a11y/GPU services:"; grep -i -E 'critical|error|warning' /tmp/pt.log | grep -v -E 'ca.desrt.dconf|org.a11y.Bus|DRI3|MESA' | head -5 | sed 's/^/       /'
[ $fail = 0 ] && echo "  PASS $t" || echo "  FAILED $t"
