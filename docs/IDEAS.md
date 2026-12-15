# Ideas parked outside v1

- **Command blocks (7.3), without collapse.** Feasible on every target with VTE ≥ 0.78:
  the shell snippet emits OSC 666 `vte.ext.pt.status=<code>` next to `vte.shell.precmd`,
  and Pt records the cursor row on each precmd/preexec signal. That's enough for exit
  badges, "copy last output" and a jump list. Prototype first: rows drift on scrollback
  overflow, on `clear`, and when text rewraps on resize. Collapsing needs a VTE patch.
- **Free today:** VTE's built-in Ctrl+Shift+Left/Right jump to prompt works wherever the
  shell emits OSC 133 (`vte.sh` does this for bash). Document it in v1 at no cost.
- **Phase 3 hardening candidate:** upstream's systemd detection only looks for the
  `systemd-run` binary. When the binary exists but no user manager answers (containers,
  minimal or WSL systems), tabs fail with "Failed to start transient scope unit" instead
  of falling back to a plain spawn. A small patch could check that the user manager
  responds first.
