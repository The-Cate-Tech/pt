# Testing

## Automated

`ci/build-matrix.sh` prepares the source (Ptyxis 47.13 + overlay + patches)
and builds it in one clean container per target, reporting PASS or FAIL for
each, with logs in `logs/`:

| Target | Image |
|---|---|
| Rocky 10 (the floor) | `rockylinux/rockylinux:10`, CRB enabled for `vte291-gtk4-devel` |
| Fedora | `fedora:latest` |
| Arch | `archlinux:latest` |
| Debian 13 | `debian:trixie` |

Each run builds with meson, runs the tests, installs to an empty folder and checks what
landed there. The tests are upstream's file checks plus `pt-tests`: which text asks before
pasting, which secrets are found and which look-alikes are left alone, copies of part of a
secret, your own patterns, and the AMD readout. It also fails if Pt's programs import a
function for network connections.

`ci/test-appimage.sh` starts the AppImage on a system without GTK and checks the window,
icon and environment.

## By hand, before a release (on Petra, GNOME)

1. Install, then reload the session bus (README) and start Pt from the app grid
   and from `pt-term`. Ptyxis, if installed, still opens as itself.
2. The icon shows in the launcher, the window and the dock, at every size.
3. Preferences: Phosphor Modern is the default palette; CRT and Synthwave
   switch instantly; text stays readable in all three.
4. Containers: open a Toolbox or Distrobox tab; the container is detected like
   in Ptyxis.
5. `pt-term --new-window --working-directory=DIR` opens in DIR (Phosphor Files
   and Convert use this for "Open in Pt").
6. Copy two lines from anywhere and paste them: Pt shows them first. Copy one plain word:
   it pastes at once.
7. `echo MY_TOKEN=abcdefgh1`, then "Hide secrets" in the status bar: the value is covered.
   Select the line, copy, paste in a text editor: the value is dots.
8. GPU in Status Bar: the numbers agree with `nvidia-smi`.
9. Open three tabs in different folders, close the window, start Pt: all three are back.
10. The status bar and About show the version, "By Dennis Godowsky, a.k.a. Cate-Tech", and
    About credits Christian Hergert as upstream author.
11. No network traffic of Pt's own (watch with Phosphor Shield, or `ss -p`).

## Results so far

- Phase 0 (2026-12-13): unmodified Ptyxis 47.13 builds and passes upstream
  tests on all four targets (`docs/BASELINE.md`).
- Phase 1 (2026-12-14): Pt builds on the targets; a smoke screenshot from
  Fedora is in `docs/screenshots/phase1-smoke-fedora.png`.
- 0.2.0 (2026-12-23), in containers:

  | Check | Result |
  |---|---|
  | Build and tests on Rocky 10.3, Debian 13, Arch, Fedora | pass |
  | GNOME Shell 49.5 on Wayland, Rocky 10.3, driven by key presses and checked on screenshots: tabs, session restore, search, zoom, fullscreen, tab overview, close warning, preferences, three palettes in light and dark | pass |
  | Folder names, 11 cases | 11 of 11; stock Ptyxis 47.13: 6 of 11 |
  | Hide Secrets with wide characters, wrapped lines, tabs, accents, right-to-left text, scrolling, a full scrollback, and `less` | pass |
  | Cost of Hide Secrets on 160,000 lines of output | too small to measure |
  | The same flows with address and undefined-behavior checking | no errors |
  | System calls traced for a full session | no internet socket opened |
  | Started with networking removed | works |
  | RPM installed on Rocky 10.3 and Fedora | starts |
  | RPM and AppImage on RHEL 10.3's base image, missing desktop libraries taken from Rocky | starts |
  | .deb on Debian 13, Arch package on Arch | starts |
  | The steps of `phosphor-release`, from a fresh clone, as a normal user on Rocky 10.3: tests, tarball, AppImage, RPM | pass; the tarball has the same checksum |
  | Flatpak under GNOME: host shell, folders, paste check | pass |
  | AppImage on Debian, Arch, Fedora without GTK, and on Rocky under GNOME | pass |

- 0.2.1 (2026-12-23): in a copy of the package repository with a throwaway key, on Rocky 10.3,
  `dnf upgrade` replaced `pt-term` 0.2.0 with `phosphor-terminal`; `dnf search phosphor` lists
  it with its sister apps; `dnf install pt-term` still finds it; settings are kept.
- 0.2.2 (2026-12-23), under GNOME on Rocky 10.3: renaming by double click, shortcut and both
  menus; Escape keeps the old name; an empty name or "Clear Tab Name" goes back to automatic; programs cannot
  change it; it is back after closing and starting Pt; the close button does not rename.
- **Not tested:** a real NVIDIA or AMD card, a real screen and mouse, SELinux enforcing, a
  complete RHEL desktop, KDE Plasma, Toolbox and Distrobox tabs, screen readers.
