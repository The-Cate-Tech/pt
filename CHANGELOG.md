# Changelog

## 0.1.0 — 2026-12-14 (Phase 1)

First build of Pt. It behaves exactly like Ptyxis 47.13, with Pt's own
identity, so it installs next to Ptyxis without conflicts.

- Built from Ptyxis 47.13 (pinned by SHA-256) plus five patches (ADR 0005):
  app ID `io.github.the_cate_tech.Pt` and its own settings path; binary
  `pt-term`, agent, man page and translation domain renamed; About dialog and
  metainfo credit Christian Hergert as upstream author; Pt icon set at every
  size; Phosphor palettes built in.
- Palettes: Phosphor Modern (default), Phosphor CRT and Phosphor Synthwave,
  all meeting WCAG AA contrast.
- Builds on Rocky 10, Fedora, Arch and Debian 13 (`ci/build-matrix.sh`).
- Docs: how Pt differs from Ptyxis (`docs/DIFFERENCES.md`), the mission line
  and the gap each planned feature fills, the D-Bus activation note after the
  first install.

## Phase 0 — 2026-12-13

Recon only, no product code: what each target distro ships
(`docs/BASELINE.md`), what builds where, and decision records ADR 0001–0004
(`docs/PHASE0-REPORT.md`).
