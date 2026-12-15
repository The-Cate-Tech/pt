# How Pt differs from Ptyxis

**Mission: the reliability and security of Ptyxis, plus features that fill a real gap.**
Every Pt feature must name the gap it fills. If it can't, it goes to `IDEAS.md`, not the code.

Pt is a fork of [Ptyxis](https://gitlab.gnome.org/chergert/ptyxis) by Christian Hergert,
and it says so plainly. This page is the honest list: what's different today, what's
planned, and what deliberately stays the same. Keep it current. Every release updates the
"Today" table.

## Today (Pt 0.1.0)

As of 0.1.0, **Pt behaves exactly like Ptyxis 47.13.** What separates them is identity,
packaging and look, not features yet.

| Area | Ptyxis | Pt | Where |
|---|---|---|---|
| Name and app ID | Ptyxis, `org.gnome.Ptyxis` | Pt, `io.github.the_cate_tech.Pt` | patch 0001 |
| Command | `ptyxis` | `pt-term` | patch 0002 |
| Settings and state | under `org.gnome.Ptyxis` | separate, under Pt's app ID | patch 0001 |
| Installs next to the other | n/a | yes: no shared file names (binary, agent, man page, translations) | patch 0002 |
| Icon | GNOME terminal artwork | original "Pt >_" green-phosphor CRT, with small-size art for 16–24 px | patch 0004, `art/` |
| Palettes | GNOME default | Phosphor CRT, Modern, Synthwave built in; **Phosphor Modern is the default** | patch 0005 |
| Accessibility of the default palettes | not checked here | all Phosphor colors measured at WCAG AA or better | `art/make_palettes.py` |
| Upstream base | latest line (50.x on Fedora/Arch) | pinned to **47.13** on every distro | ADR 0001 |
| Credits and links | GNOME / Christian Hergert | Pt / Dennis Godowsky, with Ptyxis and its author credited | patch 0003 |

**An honest downside:** on Fedora and Arch, Pt's base is older than the Ptyxis those
distros ship (47.13 against 50.1). Features Ptyxis added in 48–50 aren't in Pt. That's the
price of one codebase that builds on Rocky 10 and Debian 13 (ADR 0001).

**Not a difference:** privacy. Ptyxis doesn't phone home either. Pt's difference here will
be *proof*: a CI test that fails the build if the app ever makes a network connection
(Phase 3).

## Planned (decided, not built yet)

Each item is optional, sits behind a setting, and hides cleanly where it can't work.

| Feature | The gap it fills | Phase | Status |
|---|---|---|---|
| CI egress test that proves zero network activity | other terminals ask you to trust they don't connect anywhere; Pt's build fails if it ever does | 3 | decided |
| Paste protection (multi-line, control characters, `sudo`), with a preview | pasted text can run commands before you've seen it | 3 | decided |
| OSC 52 clipboard policy: write per profile, read off by default | stops programs, including remote ones over SSH, from reading your clipboard | 3 | decided |
| Title sanitization against UI spoofing by program output | program output can rewrite the window title to fake the UI | 3 | decided |
| Hardening flags, sanitizer builds, SBOM, signed releases (hardware key) | lets anyone verify what they installed and how it was built | 3 / 5 | decided |
| Fallback when `systemd-run` exists but no user session answers | tabs fail in containers and minimal setups instead of falling back | 3 | candidate (`IDEAS.md`) |
| GPU status strip (NVIDIA via NVML at runtime, AMD via sysfs) | no mainstream terminal shows live GPU and VRAM status, which matters for local-LLM work | 4 | in v1 (ADR 0002) |
| Secret-aware output: one-click masking, kept out of copy and saves | API keys and tokens show in plain view and get copied and saved with the rest of the output | 4 | in v1 (ADR 0002) |
| Local-only helper: explain an error or suggest a command, no cloud, never auto-runs | other terminals' AI helpers send your output to a cloud service | 4 | in v1 (ADR 0002) |
| Command blocks: exit badges, copy last output, jump list | — | — | parked (`IDEAS.md`) |
| Packages: Copr (Rocky/Fedora), AUR, Flathub, GitHub releases | — | 2 / 5 | decided (ADR 0004) |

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
