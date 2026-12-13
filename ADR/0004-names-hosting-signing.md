# ADR 0004: names, hosting, signing

Date: 2026-12-13. Status: accepted (owner, Gates 2, 6 and 7). The suite name is still open.

- **Binary:** `pt-term`.
- **App ID:** `io.github.the_cate_tech.Pt` (GitHub org The-Cate-Tech; Flathub turns
  hyphens into underscores).
- **Suite name:** undecided. Code and docs keep the placeholder `<SUITE>`.
- **License:** GPL-3.0-or-later, inherited from Ptyxis (verified in `COPYING` and the SPDX
  headers). Upstream copyright lines stay. Owner-held names follow the suite's
  `TRADEMARKS.md` model.
- **Hosting:** Copr (Rocky and Fedora), AUR, Flathub, and Git (GitHub releases). Debian
  `.deb`s go out as release assets until a Debian repo is chosen.
- **Signing:** a hardware token. The key never touches disk, and rotation gets documented.
