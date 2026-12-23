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

## AppImage (2026-12-17)

**What changed:** patch 0006, plus `packaging/appimage/` and a release workflow. A version
tag now builds an AppImage on GitHub and publishes it.

**Why the patch was needed:** an AppImage is a whole folder of Pt and its libraries,
mounted somewhere new each time it runs. Two things in Ptyxis assumed a fixed install:
- the agent's path was baked in at build time (`/usr/libexec/...`), so the patch now finds
  it next to the running binary;
- whatever environment Pt runs in, its shells inherit. The AppImage launcher must point
  GTK at the bundle, but your shell must see your real system. The launcher records
  what it changed, and the agent puts the host values back for every program it starts.

**What to read:** `packaging/appimage/AppRun` (about 60 lines, each variable explained), then
`agent/pt-appimage.c` in patch 0006, which undoes exactly what AppRun did.

**Ideas worth being able to explain in an interview:**
- *Why build on the oldest distro:* glibc is backward compatible only. A binary built
  against glibc 2.39 runs on 2.39 and newer, never older.
- *Environment hygiene:* a terminal is a launcher for everything else, so any variable it
  leaks becomes everyone's problem.
- *Supply chain:* the AppImage tools publish rolling builds only, so the build pins them
  by checksum and refuses a changed tool until it is reviewed.

**What could go wrong:**
- A host without a dconf service (minimal KDE setups) won't save settings.
- GNOME Wayland shows a generic dock icon for an AppImage that hasn't been integrated
  (README has the fix).
- Built and tested 2026-12-17 (approved by the owner). The tests caught three real bugs
  before any user did:
  1. linuxdeploy didn't set the agent's library path, so tabs failed to open. Fix: set
     `$ORIGIN/../lib` at link time, and have the build refuse a binary without it.
  2. `libfribidi` wasn't bundled (it's on linuxdeploy's exclude list). The first tests
     missed it because ImageMagick, installed to take screenshots, pulled it in. Fix:
     bundle it, and test on *bare* images against an explicit list of host libraries.
  3. The X11 window class was "ptyxis", so Pt was grouped with Ptyxis (patch 0007).
- Lesson: a test environment that installs extra packages can hide missing dependencies.
  Test against what users are guaranteed to have, not what the test happened to install.

## 0.2.0: features, fixes and packages

**What changed:** three features and about twenty fixes, in patches 0008 to 0012.

**What to read, in this order:**
1. `src/pt-checks.c`: no windows, no GTK, only text in and an answer out. That is why it can
   be tested in milliseconds (`src/pt-tests.c`). Keep decisions apart from drawing.
2. `src/pt-paste.c`: asks a question and waits for the answer without freezing the window.
3. `src/pt-secrets.c`: the hard one. The comments say what VTE does not tell us.

**Bugs worth understanding:**
- *A path is not a web address.* `50% done` pasted into `file:///…` means something else,
  because `%` starts a code there. Text that moves into another format has to be escaped.
- *A test can be right by luck.* The first version of Hide Secrets passed on a fresh window
  and failed after `clear`, because it assumed VTE counts rows from the top of the view. It
  was found by trying to break it: wide characters, tabs, a full scrollback.
- *Release builds are not test builds.* The tests refused to run in the RPM, because release
  builds turn off the check function they are made of.

**Fail safe:** when Pt cannot tell where a secret is, it covers everything. When a guard is
unsure, it should do the safe thing, not the convenient one.
