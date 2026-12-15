# LEARNING.md

## Phase 0: recon

**What changed:** no product code. Three files: `docs/BASELINE.md`,
`docs/PHASE0-REPORT.md` and `ci/phase0-build.sh`.

**Why:** before patching anything, find out what each distro actually ships and whether
upstream builds there. Guessing is what caused RHEL-66121, the Ptyxis bug where the
program expected a VTE function that RHEL's build didn't have.

**What to read to understand it:**
- `ci/phase0-build.sh`: one container per distro. It installs build deps with that
  distro's package manager, then runs `meson setup` (configure: checks every dependency
  and its version), `ninja` (compile) and `meson test`.
- In the Ptyxis source, `meson.build` lines 47–57 hold the version floors (`*_req_version`),
  and `src/meson.build` around line 94 has the `*_VERSION_MAX_ALLOWED` defines that stop the
  code from calling APIs newer than those floors.
- In VTE, `src/vteseq.cc` has `set_current_shell_integration_mode` (what OSC 133 does) and
  `src/vte/vteglobals.h` has `vte_install_termprop` (how Pt can add its own signals).

**Ideas worth being able to explain in an interview:**
- *Baseline-first:* the oldest distro decides which library APIs you may use.
- *Feature detection versus version guessing:* compile-time checks
  (`dependency()`, `*_MAX_ALLOWED`) and runtime checks (`dlopen`, symbol lookup).
- *Why one pinned upstream base beats tracking every distro's Ptyxis:* there's one patch
  series to maintain, and every user runs the same code.

**What could go wrong:** the 47 branch could stop receiving fixes. A distro could drop
CRB or rename `-devel` packages. A build that passes says nothing about runtime, because
upstream has only 2 tests.

## Phase 1: rebrand and theme

**What changed:** Pt now builds as its own app. It has its own name, icon and palettes,
and it behaves exactly like Ptyxis 47.13. It builds and passes validation on all four
distros, and it launched under a virtual display (`docs/screenshots/phase1-smoke-fedora.png`).

**Why it's built this way:** Pt keeps upstream's code untouched and stores only its
*differences* (`patches/`) plus brand-new files (`overlay/`). To move to a newer Ptyxis
later, you re-apply five small patches instead of merging thousands of lines. This is
how Fedora, Debian and Arch maintain their own changes to upstream software.

**What to read to understand it:**
- `ci/prepare-source.sh`: the whole recipe in about 30 lines (download, verify checksum,
  extract, overlay, patch).
- `patches/0002-*.patch`: a good first patch to read. Each change is a single line,
  and the commit message explains why Pt must not install files with Ptyxis's names.
- `ci/build-in-container.sh`: what "it works" means here. It runs a build, tests,
  `desktop-file-validate`, `appstreamcli validate`, a schema check and file checks.

**Ideas worth being able to explain in an interview:**
- *Patch series versus fork:* why a small diff on a pinned base is cheaper to maintain.
- *App ID as identity:* the reverse-DNS ID names the desktop file, icon, settings
  schema, D-Bus name and config folder, which is why changing it later is painful.
- *Icon theme lookup:* desktops pick an exact-size PNG before the scalable SVG, which
  lets Pt show simpler art at 16 and 24 px.

**What could go wrong:**
- Upstream decides systemd is available just by finding the `systemd-run` binary. On a
  system that has the binary but no systemd user session (containers, some minimal or
  WSL setups), new tabs fail with "Failed to start transient scope unit" instead of
  falling back to a plain spawn. The smoke test hit this. It's noted for Phase 3.
- The repo URLs assume `github.com/The-Cate-Tech/pt`.

### Found on the first real desktop (2026-12-14)

The Pt icon did nothing after a home-folder install, while `pt-term` typed in a terminal
worked. Cause: the desktop file says `DBusActivatable=true`, so GNOME asks the session
bus to start Pt instead of running the binary. The bus (dbus-broker on Rocky) only reads
`~/.local/share/dbus-1/services/` when it starts or reloads, so it didn't know Pt yet.
Fix: `busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig`,
or log out and in. Lesson: test the launch path the user takes (the icon), not just the
binary. Phase 2's smoke test will launch through D-Bus.
