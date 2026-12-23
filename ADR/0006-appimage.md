# ADR 0006: ship an AppImage on GitHub releases

Date: 2026-12-17. Status: accepted (owner request). Adds to ADR 0004's hosting list.

**Why:** one download that runs on every target without a repository, published on
GitHub where the project lives.

**How:**
- Built in Rocky Linux 10, the oldest glibc (2.39) of Pt's targets, so it runs on Rocky/RHEL
  10, Fedora, Arch, Debian 13, Ubuntu 24.04 and newer (`packaging/appimage/build-appimage.sh`).
- Pt's own launcher (`packaging/appimage/AppRun`), not the generic GTK one: no forced X11,
  no theme override, no `LD_LIBRARY_PATH`. The host's data dirs come first and the
  bundle's last, so host settings and icons win.
- Patch 0006 makes it work. Pt finds its agent next to its own binary, and every
  shell and tool it starts gets the host's original environment back. Nothing from the
  bundle leaks into your session.
- Bundled: GTK 4, libadwaita, VTE and their dependencies, dconf's GIO module (settings
  are saved), the SVG image loader, IBus input for GTK 4, and `fribidi` and `com_err`
  (linuxdeploy's exclude list skips them, but a desktop can't be assumed to have them).
- **Host contract:** the AppImage takes only these from the host: glibc 2.39+, the
  graphics drivers (GL, EGL, Vulkan), the display client libraries (X11, xcb,
  wayland-client), and the font stack (fontconfig, freetype, harfbuzz). Pt uses your
  drivers and your fonts. `ci/test-appimage.sh` checks this on bare images.
- **Network code, stated precisely:** GIO's TLS and proxy modules (glib-networking,
  libproxy) are not shipped. `libcurl` *is* in the bundle, because `libadwaita` links
  `libappstream`, which links `libcurl`. That's true of every distro's `libadwaita`, so
  native Ptyxis and Pt load it too. `libgnutls` is there because VTE encrypts the
  scrollback it writes to disk. A library being present isn't the same as a connection
  being made. The Phase 3 egress test is the proof that Pt never connects.
- The icon is baked in three ways: `.DirIcon`, the top-level icon named after the
  desktop file's `Icon=`, and the full hicolor set inside the bundle.
- Build tools (linuxdeploy, appimagetool, AppImage runtime) are pinned by SHA-256
  (`packaging/appimage/tools.sha256`). A changed upstream tool stops the build until
  it is reviewed.
- Releases: pushing a `v*` tag runs `.github/workflows/release-appimage.yml`, which builds
  in Rocky 10 and publishes the AppImage, `.zsync` and `.sha256`.

**Update info:** the AppImage embeds `gh-releases-zsync` information. Pt itself never
uses it and makes no update checks. Tools you run yourself (AppImageUpdate, Gear Lever)
can read it to fetch a newer release from GitHub.

**Patch 0007 (found by the AppImage tests):** Pt's X11 window class was "ptyxis", so X11
desktops grouped Pt windows with Ptyxis. It is now the app ID, which matches Pt's desktop file.

**Tested (2026-12-17):** built in Rocky 10. On Fedora 45, Debian 13 and Arch, with no GTK
installed on the host: the bare-image library check passes, a tab starts a shell, the shell
has no launcher variables and the host's `XDG_DATA_DIRS`, the window class is the app ID,
and the window carries Pt's icon at every size from 16 to 128 px
(`docs/screenshots/appimage-window-icon.png`).

**Known limits:**
- On GNOME Wayland, a running AppImage that hasn't been integrated shows a generic
  icon in the dash. The shell matches windows to *installed* desktop files. Integrating
  it (Gear Lever, AppImageLauncher, or the steps in the README) installs Pt's desktop
  file and icon, and the real icon shows.
- x86_64 only. Signing with the hardware key comes with the Phase 5 release work.
