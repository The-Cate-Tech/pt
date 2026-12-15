# ADR 0005: how Pt is rebranded (Phase 1)

Date: 2026-12-14. Status: accepted.

**Source layout.** Pt's source is three pieces put together by `ci/prepare-source.sh`:
1. the upstream Ptyxis 47.13 tarball, checked against a pinned SHA-256;
2. `overlay/`: new files only (icons, palettes), copied in as-is;
3. `patches/`: five small patches, one concern each, applied in `patches/series` order.

Binary files (PNGs) stay in `overlay/`, because text patches can't carry them.

**Patches.**
- 0001: app ID, settings path, name "Pt", version 0.1.0.
- 0002: the binary, agent, man page and translation domain get renamed so Pt installs
  next to Ptyxis without file conflicts.
- 0003: About dialog and metainfo. Christian Hergert stays credited as the upstream author.
- 0004: Pt's icon set, including fixed-size PNGs; Ptyxis's artwork is removed.
- 0005: the Phosphor palettes are built in, with Phosphor Modern as the default.

**Left alone on purpose:** internal resource paths (`/org/gnome/Ptyxis/...`), C symbol
names and source file names. Users never see them, and renaming them would make every
upstream rebase conflict.

**Icon.** A green-phosphor CRT reading "Pt >_" in the suite's style, available at every
size for every install. At 16 and 24 px the screen shows ">_" only, because four glyphs
can't be read in about 12 pixels. The symbolic icon is a screen outline with ">_".

**Default palette: Phosphor Modern**, matching the suite's default look. CRT and
Synthwave are one click away. All three meet WCAG AA; CRT's bright black was lifted to
make that true.

**Placeholder to confirm:** the URLs point at `https://github.com/The-Cate-Tech/pt`.
Change patch 0003 (and the man page in 0002) if the repo gets a different name.
