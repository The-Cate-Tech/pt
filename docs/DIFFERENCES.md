# How Pt differs from Ptyxis

**Mission: the reliability and security of Ptyxis, plus features that fill a real gap.**
Every Pt feature must name the gap it fills. If it can't, it goes to `IDEAS.md`, not the code.

Pt is a fork of [Ptyxis](https://gitlab.gnome.org/chergert/ptyxis) by Christian Hergert,
and it says so plainly. This page is the honest list: what's different today, what's
planned, and what deliberately stays the same. Keep it current. Every release updates the
"Today" table.

## Today (Pt 0.2.2)

0.1.0 behaved exactly like Ptyxis 47.13. 0.2.0 is the first version with features and
fixes of its own.

| Feature | The gap it fills | Where |
|---|---|---|
| Ask Before Pasting | pasted text can run before you have seen it, or hold characters that do not show | patch 0011, `src/pt-paste.c`, `src/pt-checks.c` |
| Rename Tab | many projects open and every tab reads user@host; "Set Title" was only a prefix and was forgotten on closing | patch 0014, `src/pt-rename.c` |
| Hide Secrets | keys and passwords in a terminal end up in screen shares, recordings and copies | patch 0011, `src/pt-secrets.c`, `src/pt-checks.c` |
| GPU in Status Bar | a second window with `nvidia-smi` during local AI work | patch 0011, `src/pt-gpu.c` |
| Folder names with `%`, `#`, `?` or `:` | Phosphor Files and Convert open Pt in any folder; Ptyxis 47.13 opens some of them elsewhere | patch 0009 |
| Tabs without a systemd user session | in containers and small setups no tab started | patch 0009 |
| Clean window titles | a program can fake or disguise a title | patch 0009 |
| Private session file and folders | they hold the titles and folders of your tabs | patches 0009, 0010 |
| Readable buttons in every palette | white-ish text on light blue was about 2:1 | patch 0010 |

The status bar with the version and author fills no gap. It is Pt's signature, small, and
can be turned off.

And who Pt is:

| Area | Ptyxis | Pt | Where |
|---|---|---|---|
| Name and app ID | Ptyxis, `org.gnome.Ptyxis` | Phosphor Terminal, Pt for short, `io.github.the_cate_tech.Pt` | patches 0001, 0013 |
| Command | `ptyxis` | `pt-term` | patch 0002 |
| Settings and state | under `org.gnome.Ptyxis` | separate, under Pt's app ID | patch 0001 |
| Installs next to the other | n/a | yes: no shared file names (binary, agent, man page, translations) | patch 0002 |
| Icon | GNOME terminal artwork | original "Pt >_" green-phosphor CRT, with small-size art for 16–24 px | patch 0004, `art/` |
| Palettes | GNOME default | Phosphor CRT, Modern, Synthwave built in; **Phosphor Modern is the default** | patch 0005 |
| Accessibility of the default palettes | not checked here | all Phosphor colors measured at WCAG AA or better | `art/make_palettes.py` |
| Runs from an AppImage | no official AppImage | yes: agent found next to the binary, host environment restored for every shell | patch 0006 |
| X11 window class | `ptyxis` | Pt's app ID, so X11 desktops match Pt's own icon and menu entry | patch 0007 |
| Upstream base | latest line (50.x on Fedora/Arch) | pinned to **47.13** on every distro | ADR 0001 |
| Credits and links | GNOME / Christian Hergert | Pt / Dennis Godowsky, with Ptyxis and its author credited | patch 0003 |

**An honest downside:** on Fedora and Arch, Pt's base is older than the Ptyxis those
distros ship (47.13 against 50.1). Features Ptyxis added in 48–50 aren't in Pt; its bug fixes that apply are (patch 0008, listed there). That's the
price of one codebase that builds on Rocky 10 and Debian 13 (ADR 0001).

**Not a difference:** privacy. Ptyxis doesn't phone home either. Pt's difference is that
every build checks it: `ci/build-in-container.sh` fails if Pt's two programs import a
function for network connections. (libcurl is loaded by a library of a library, for
AppStream; Pt does not call it. ADR 0006.)

## Planned (decided, not built yet)

Each item is optional, sits behind a setting, and hides cleanly where it can't work.

| Feature | The gap it fills | Status |
|---|---|---|
| Local-only helper: explain an error or suggest a command, never runs anything | other terminals' AI helpers send your output to a cloud service | waits for a decision on which local model it talks to (ADR 0008) |
| SBOM, releases signed with a hardware key | lets anyone check what they installed | decided |
| Command blocks: exit badges, copy last output, jump list | finding where a command's output begins | parked (`IDEAS.md`) |
| Copr, AUR, Flathub | installing without a download page | decided (ADR 0004) |

**Taken off the list:** an OSC 52 clipboard policy. OSC 52 lets a program read or write
your clipboard. The terminal engine (VTE) ignores it completely, in Ptyxis and in Pt, so
there is nothing to restrict. The other side of that: copying from `tmux` or `vim` on a
remote machine to your clipboard does not work either.

## Deliberately the same

- **The terminal engine.** Pt uses the distro's VTE unchanged. No custom escape-sequence
  parsing (see the Phase 0 report).
- **Container support, profiles, tabs, shortcuts, the inspector, per-tab cgroups.** These
  are Ptyxis's strengths, and Pt keeps them as they are.
- **Internal code names** (`ptyxis_*` functions, `/org/gnome/Ptyxis/` resource paths).
  Users never see them, and keeping them makes each upstream update a small rebase
  instead of a rewrite.
- **License:** GPL-3.0-or-later, same as Ptyxis, with upstream copyright notices kept.

## Ground rules for staying an honest fork

1. Credit Ptyxis and Christian Hergert in the About dialog, the man page, the metainfo
   and the README.
2. Never use the Ptyxis name, app ID or artwork for Pt.
3. Every Pt change lives in a named patch (`patches/`) or a new file (`overlay/`), so
   anyone can see exactly what Pt changed.
4. A fix that is useful to everyone is offered upstream to Ptyxis first, not kept as a
   Pt exclusive.
