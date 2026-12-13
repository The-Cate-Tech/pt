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
