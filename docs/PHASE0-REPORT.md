# Pt Phase 0 recon report

2026-12-13. Read-only recon. No product code was written. Every claim below comes from
something run or read today: container package queries, real builds, and the upstream
source of Ptyxis 47.13 / 50.1 and VTE 0.78.6 / 0.80.1. Versions are in `BASELINE.md`.

## 1. Verdicts

| Question | Answer |
|---|---|
| Lowest common baseline | Rocky 10: GLib 2.80, GTK 4.16, libadwaita 1.6, VTE 0.78 |
| Does unmodified Ptyxis build everywhere? | **47.13: yes**, all four targets, upstream tests pass |
| Does the newest Ptyxis (50.1) build everywhere? | **No.** It needs libadwaita ≥ 1.8 and VTE ≥ 0.79. It fails on Rocky 10 and Debian 13 |
| Is Option A (patch set on Ptyxis) workable? | **Yes**, with one change to the handoff's plan (section 2) |
| Can command blocks (7.3) use OSC 133 marks from VTE? | **Partly.** Jump-to-prompt, exit badges and "copy last output" can work on all four targets. Collapsible blocks can't (section 3) |
| Do the suite's theme tokens exist? | **Yes**: four complete looks, with full 16-color palettes (section 4) |
| License conflict? | **None.** Ptyxis is GPL-3.0-or-later, and so is the suite |

## 2. Architecture: Option A, built on one pinned base (this changes the handoff)

The handoff says to base Pt on the EL10 line and then have CI check that the patch series
also applies to the newer Ptyxis lines on Fedora, Arch and Debian. **Don't do that part.**
Pt ships its own source. It doesn't need to match whatever Ptyxis each distro carries. The
measurement shows that 47.13 builds as-is on all four targets, so:

- **Pin Pt to one upstream base, Ptyxis 47.13, and build that same tree everywhere.** You
  maintain one patch series, not three or four.
- Rebase onto a newer upstream line only when the floor (Rocky's libadwaita and VTE)
  rises far enough to build it. Today that means libadwaita 1.8 and VTE 0.79 in EL10.
- **Cost:** Fedora and Arch users get a Ptyxis base that's a few major versions behind
  what their distro ships (they're on 50.1). They miss features upstream added in 48–50.
  Read the upstream NEWS for those releases before Gate A so this is a known trade.
- **Risk:** the 47 branch is in maintenance. Its fixes now mostly come from Red Hat
  backports for RHEL 10. Pt depends on that continuing, or on doing its own backports.

A correction to the handoff's §3: Ptyxis's meson only enforces **minimum** library
versions. The "max" part is the `GLIB/GDK_VERSION_MAX_ALLOWED` macros in `src/meson.build`.
They're a compile-time ceiling on which **APIs the code may call** (pinned to the
minimums), not a cap on installed library versions. For Pt this means any new code that
calls a GTK, libadwaita or GLib API newer than the floor won't compile until it's wrapped
in a version check. That works in Pt's favour: it enforces the baseline-first rule for you.

The RHEL-66121 missing-symbol bug doesn't affect 47.13. It reads the container runtime
through VTE's termprop API (`VTE_PROPERTY_ID_CONTAINER_RUNTIME`), not the function that was
missing.

## 3. Command blocks (7.3): feasibility

What VTE does with OSC 133 (read in the 0.78.6 and 0.80.1 sources; 0.84's headers show
the same public API, but its source wasn't read):

- VTE **parses** OSC 133 `A`/`B`/`C` and tags each cell as prompt, command or output.
  `D` (exit status) is parsed and **ignored**.
- VTE's only use of those tags is a built-in **Ctrl+Shift+Left/Right jump to the
  previous/next prompt**. Pt gets this for free on every target once the shell emits
  the marks, and Debian/Fedora's `vte.sh` already emits them for bash.
- **No public API exposes the prompt positions or exit codes.** An app can't ask VTE
  "where are the prompts?"

What the app **can** see, on all four targets (all present since VTE 0.78):

- `termprop-changed` signals for `vte.shell.precmd` / `preexec` / `postexec`, sent by the
  shell over VTE's own OSC 666. Ptyxis 47.13 already listens to precmd and preexec.
- `vte_install_termprop()`, which registers custom properties named `vte.ext.*`.

So a sanctioned design, with no custom escape parser, is:

1. Pt's opt-in shell snippet emits OSC 666 `vte.ext.pt.status=<exit code>` alongside precmd.
2. On each precmd/preexec signal, Pt records the cursor row. That gives the boundaries of
   each command and its output, plus its exit code.
3. On top of that: exit-status badges, "copy last output", and a jump list.

**Not feasible:** collapsing blocks. VTE has no way to hide rows, and building that would
mean patching VTE itself. Drop collapse from v1.

**Risk to prototype first:** recorded rows can drift when scrollback overflows, on `clear`,
and when VTE rewraps the text on resize. Prototype this before committing to the feature.

## 4. Theme: what the suite actually has

From `phosphor-repo/phosphor/ui/theme.py`, there are four complete looks: **CRT**
(green phosphor), **MODERN** (the suite default since 0.15), **GLASS** (translucent) and
**SYNTHWAVE**. Each has `DEFAULT_FG`/`DEFAULT_BG` and all 16 ANSI colors, so they map
straight onto Ptyxis `.palette` data files. Glow is a CSS/QPainter effect flag
(`bloom`, `scanlines`, `vignette`), not a color. The fonts are bundled OFL files:
JetBrains Mono, IBM Plex Mono, VT323, Share Tech Mono, Inter.

Contrast check (WCAG AA wants 4.5:1 against the background):

- MODERN and SYNTHWAVE: every color passes.
- CRT: `brightblack` `#5c6b61` is **3.5:1**. That's the color most shells use for
  comments, hints and autosuggestions. Pt's CRT palette needs it lifted to about `#748a7d`
  or brighter. **This is a proposed fix, not a suite decision.**
- GLASS is translucent, so its contrast depends on what's behind the window. Treat it as
  not AA-safe and keep it out of the high-contrast story.

## 5. GPU strip (7.1): reuse the suite's design

`phosphor/vram.py` already does what the handoff asks: NVML loaded through `ctypes` with no
install-time dependency, a fallback to `nvidia-smi`, and AMD/Intel totals from sysfs. Pt's
C version should mirror it with `dlopen("libnvidia-ml.so.1")` and the same order of
sources, so both tools report the same numbers. The suite already has a `docs/LINK-API.md`.
Read it before designing the status-provider interface instead of inventing a new one.

## 6. Naming

- No `/usr/bin/pt` exists in the official repos of Fedora 45, Debian 13 or Arch (checked
  with `dnf repoquery --whatprovides`, `pacman -F`, `apt-cache`). The AUR wasn't checked.
  The known collision is The Platinum Searcher, a Go tool that installs to `~/go/bin/pt`.
  Bare `pt` is still a bad idea: it's two letters and PATH order decides which one runs.
  Stick with `<suite>-pt` or `pt-term`.
- The suite's `TRADEMARKS.md` model (GPL code, owner-held names) carries straight over to Pt.

## 7. Licensing, checked in the source tree

Ptyxis 47.13's `COPYING` is GPLv3. The SPDX headers break down as 98 files
GPL-3.0-or-later and 3 LGPL-3.0-or-later (`ptyxis-theme-selector.{c,h}` and
`ptyxis-action-group.h`, both GPL-compatible). The Gentoo ebuild's "LGPL-3+" field is
explained by those three files; the program as a whole is GPL-3.0-or-later. The suite is
GPL-3.0-or-later too (`docs/LICENSING.md`), so Gate 6 comes down to the signing key.

## 8. Not done in Phase 0 (honest gaps)

- No runtime launch, so no GNOME/KDE, Wayland/X11, IME or Orca checks. They need a display; do them on your machine.
- AlmaLinux 10, Ubuntu LTS and the AUR weren't checked.
- VTE 0.84 source wasn't read (headers only).
- The suite's icon (`data/phosphor.svg`) and `LINK-API.md` were staged but not reviewed in depth.
