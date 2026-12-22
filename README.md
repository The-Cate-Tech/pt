# Pt

**The reliability and security of Ptyxis, plus features that fill a real gap.**
Every Pt feature must name the gap it fills. If it can't, it goes to `docs/IDEAS.md`,
not into the code.

Pt is a container-aware terminal for Linux with the Phosphor look. It is based on
[Ptyxis](https://gitlab.gnome.org/chergert/ptyxis) by Christian Hergert, and it runs on
Rocky/RHEL 10, Fedora, Arch and Debian 13.

- **No network activity of its own.** No telemetry, no update checks, no downloads.
- **Installs next to Ptyxis.** The binary is `pt-term`, the app ID is
  `io.github.the_cate_tech.Pt`, and its settings are kept separately.
- **Phosphor palettes built in:** CRT, Modern (the default) and Synthwave. All three meet
  WCAG AA contrast.

**How Pt differs from Ptyxis:** see [docs/DIFFERENCES.md](docs/DIFFERENCES.md), the
honest list of what's different today, what's planned, and what stays the same on purpose.

Status: 0.1.0, Phase 1. It behaves exactly like Ptyxis 47.13, with Pt's name, icon and
palettes. Pt-specific features (GPU strip, secret masking, local helper) come in later phases.

## Build

```
ci/prepare-source.sh
meson setup _build build/pt-term-0.1.0 --prefix=/usr
ninja -C _build
sudo meson install -C _build
```

After the first install, reload the session bus, or log out and in. Until then, the app
icon won't launch Pt; typing `pt-term` still works. Pt is D-Bus activated, and the bus
only reads new service files when it starts or reloads:

```
busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig
```

Check every target distro in containers (needs podman):

```
ci/build-matrix.sh
```

## How the source is put together

Pt is a patch series on a pinned upstream release, not a copy of the whole codebase.
`ci/prepare-source.sh` downloads Ptyxis 47.13, checks its SHA-256, adds `overlay/` (new
files) and applies `patches/` in order. See `ADR/` for why, and `LEARNING.md` for a
plain-language walkthrough.

## License

GPL-3.0-or-later, inherited from Ptyxis. Upstream copyright notices are kept.
Full text in [LICENSE](LICENSE); what's covered and how in [LICENSING.md](LICENSING.md);
name and icon rules in [TRADEMARKS.md](TRADEMARKS.md). History: [CHANGELOG.md](CHANGELOG.md).
Test plan: [TESTING.md](TESTING.md).

## AI assistance

Pt is built with help from Claude (Anthropic). Commits carry an `Assisted-by:` trailer.
Every decision is recorded in `ADR/` and reviewed by the maintainer, Dennis Godowsky.
