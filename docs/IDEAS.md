# Ideas parked outside v1

- **Command blocks (7.3), without collapse.** Feasible on every target with VTE ≥ 0.78:
  the shell snippet emits OSC 666 `vte.ext.pt.status=<code>` next to `vte.shell.precmd`,
  and Pt records the cursor row on each precmd/preexec signal. That's enough for exit
  badges, "copy last output" and a jump list. Prototype first: rows drift on scrollback
  overflow, on `clear`, and when text rewraps on resize. Collapsing needs a VTE patch.
- **Free today:** VTE's built-in Ctrl+Shift+Left/Right jump to prompt works wherever the
  shell emits OSC 133 (`vte.sh` does this for bash). Document it in v1 at no cost.
- **Survive the helper process.** All shells run under `pt-term-agent`. If it is killed, Pt
  closes, as Ptyxis does. Pt could keep the window and offer to start again.
- **Check middle-click paste.** VTE handles it by itself. It needs a gesture that runs
  before VTE's, on Wayland and X11.
- **GNOME test in CI.** The GNOME checks in TESTING.md are driven by a script against a
  headless GNOME Shell in a container. It could run on every push.
- **Pink thumbnail.** With GTK's software renderer (`GSK_RENDERER=cairo`) the tab overview
  shows one tab as a pink box. Ptyxis does the same; it does not happen with a GPU or with
  Mesa's software driver. Report it to GTK.
