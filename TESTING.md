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

Each run builds with meson/ninja and runs upstream's test suite. That suite is
small (desktop file and settings schema validation, `docs/BASELINE.md`), so a
pass means "builds and installs cleanly", not "every feature works".

## By hand, before a release (on Petra)

1. Install, then reload the session bus (README) and start Pt from the app grid
   and from `pt-term`. Ptyxis, if installed, still opens as itself.
2. The icon shows in the launcher, the window and the dock, at every size.
3. Preferences: Phosphor Modern is the default palette; CRT and Synthwave
   switch instantly; text stays readable in all three.
4. Containers: open a Toolbox or Distrobox tab; the container is detected like
   in Ptyxis.
5. `pt-term --new-window --working-directory=DIR` opens in DIR (Phosphor Files
   and Convert use this for "Open in Pt").
6. About: Pt's name, version and credits, with Christian Hergert as upstream
   author.
7. No network traffic of Pt's own (watch with Phosphor Shield, or `ss -p`).

## Results so far

- Phase 0 (2026-12-13): unmodified Ptyxis 47.13 builds and passes upstream
  tests on all four targets (`docs/BASELINE.md`).
- Phase 1 (2026-12-14): Pt builds on the targets; a smoke screenshot from
  Fedora is in `docs/screenshots/phase1-smoke-fedora.png`.
- Not yet recorded: a full by-hand pass on Petra (Rocky 10.3, KDE).
