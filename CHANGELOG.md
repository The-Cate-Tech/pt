# Changelog

## 0.2.2 — 2026-12-23

**Rename Tab:** give tabs names, to tell your projects apart.

- Double-click a tab, press Ctrl+Shift+R, or use the right-click menu of the tab or the
  terminal. The shortcut can be changed in Preferences, Shortcuts.
- The name takes the place of the automatic title. Programs cannot change it, and it comes
  back with your tabs after closing Pt. "Clear Tab Name" in the
  right-click menu, or an empty name, brings the automatic title back.
- It replaces "Set Title", which only put text in front of the automatic title and forgot
  it when the window closed.
- A double click on a tab used to maximize the window. It still does on the title bar.

## 0.2.1 — 2026-12-23

Pt is now listed as **Phosphor Terminal**, so a search for "phosphor" shows it next to the
other apps of the suite: in Software, in the app grid and with `dnf search phosphor`.

- The RPM is called `phosphor-terminal`. It replaces `pt-term` by itself with the next
  `sudo dnf upgrade`, and `sudo dnf install pt-term` still finds it.
- Unchanged: the command `pt-term`, the app ID, your settings, and the name Pt in the window.
- The store listing has pictures and a shorter summary.

## 0.2.0 — 2026-12-23

Pt's first features of its own, and a long list of fixes from testing it under GNOME.

### New

- **Ask Before Pasting.** Risky text is shown before it is pasted: several lines, a line
  ending, control characters (written out as ⟦Esc⟧) or characters that do not show. Covers
  Ctrl+Shift+V, Ctrl+Shift+Insert, the menu and text dropped on the window.
- **Hide Secrets.** Covers private keys, common tokens, passwords in web addresses and
  values of names like `API_KEY=`, and leaves them out when you copy. Off by default. If Pt
  cannot tell where on the screen a secret is, it covers the whole view.
- **GPU in Status Bar** for NVIDIA and AMD. Off by default.
- **Status bar** with the version and author. It can be turned off.
- RPM and Flatpak next to the AppImage, all built from one source tarball.

### Fixed in Pt

- A folder named `50% done`, `C# notes`, `what?`, `a%20b` or `notes:2026` now opens where it
  should. Ptyxis 47.13 fails five of our eleven folder tests; Pt passes all eleven.
- `--working-directory` works without `--new-window`.
- Tabs start on systems without a systemd user session. Every tab used to fail there.
- Window titles set by programs lose control, reversing and invisible characters, and are
  capped at 256 characters.
- The saved session, and Pt's folders in your home, are readable only by you.
- The text on coloured buttons is readable in every palette.
- No more warning about a window of 0 columns on the first start.
- `--help` and `--version` name Pt.

### Fixed upstream after 47.13, brought back

- Closing a window no longer overwrites the saved session, and restored tabs that you did
  not visit keep their folder and title.
- Crash fixes, a wrong zoom step, custom palette loading, a transparent fullscreen window,
  dropped files from sandboxed apps, and `-x` together with `-s`.

### Good to know

- Pt opens no network connection. Checked by tracing it, by running it with no network at
  all, and on every build by checking that its programs import no function for it.
- Pasting with the middle mouse button is handled inside the terminal engine (VTE). It is
  not checked before pasting, and secrets are not taken out of it.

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
