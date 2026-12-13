# Pt baseline: what each target ships

Measured 2026-12-13 inside the official container images, using each distro's own package
tool (`dnf repoquery`, `apt-cache policy`, `pacman -Si`). No web pages were used.

| Target | Image (release) | Ptyxis | VTE (gtk4) | GTK 4 | libadwaita | GLib |
|---|---|---|---|---|---|---|
| Rocky 10 | `rockylinux/rockylinux:10` (10.3) | 47.13 | 0.78.6 | 4.16.7 | 1.6.10 | 2.80.4 |
| Debian 13 | `debian:trixie` (13.8) | 48.5 (`~deb13u1`) | 0.80.1 | 4.18.6 | 1.7.6 | 2.84.4 |
| Fedora 45 | `fedora:latest` | 50.1 | 0.84.1 | 4.24.2 | 1.10.0 | 2.90.2 |
| Arch | `archlinux:latest` | 50.1 | 0.84.3 | 4.24.2 | 1.10.0 | 2.90.2 |

Rocky's `vte291-gtk4-devel` is in **CRB**, so CRB must be enabled to build there.

## The floor

**Rocky 10 is the floor for every library:** GLib 2.80, GTK 4.16, libadwaita 1.6, VTE 0.78.

## What builds where (unmodified upstream source tarballs)

| Source | Rocky 10 | Debian 13 | Fedora 45 | Arch |
|---|---|---|---|---|
| Ptyxis 47.13 | builds, tests pass | builds, tests pass | builds, tests pass | builds, tests pass |
| Ptyxis 50.1 | **fails**: needs libadwaita ≥ 1.8 | **fails**: needs libadwaita ≥ 1.8 | configures | configures |

Ptyxis 50.1 also needs VTE ≥ 0.79 (Rocky has 0.78). Upstream's own test suite is small
(2 tests: desktop file and schema validation), so a passing build says little about
runtime behaviour. A runtime launch was **not** tested; the recon host has no display.

## Not covered yet

- Rocky 10.2 specifically (the image is 10.3; 0.78.6 arrived as a 10.2 errata, so 10.2 with updates should match).
- AlmaLinux 10, Ubuntu LTS, the AUR.
- Running the app under GNOME and KDE, Wayland and X11.

Reproduce with `ci/phase0-build.sh` (see its header).
