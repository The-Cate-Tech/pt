# ADR 0008: The first features, as built

Date: 2026-12-23. Status: accepted for the first three; the helper is waiting.

**Ask Before Pasting.** Differs from the plan in one way: a single line that starts with
`sudo` and has no line ending does not ask. It cannot run until you press Enter, and a
question that is always answered with yes teaches people not to read it.

**Hide Secrets.**
- Covers are drawn in the same step that draws the text, so no frame shows a secret.
- The text is not changed. Changing it would break programs and need a patched VTE.
- VTE has no call that says which row is at the top of the view. Pt compares the text VTE
  says is in view with the rows around the cursor. If nothing matches, it covers all.
- Off by default: patterns can be wrong, and covering text nobody asked to cover is a bug.
- It is a help for screen sharing, not a security boundary, and the settings say so.

**GPU in Status Bar.** NVML is opened when the program runs, so Pt needs no NVIDIA package
to build or start. AMD is read from `/sys`. The same sources as Phosphor's own readout. Off
by default, because asking NVIDIA's driver can keep a laptop GPU awake.

**Local helper: not built.** It needs an answer to "which local model does it talk to":
Phosphor, llama.cpp, Ollama or a choice. It would also be the first code in Pt that opens a
connection, even if only to this computer, and that ends today's simple proof that there is
none. It deserves its own decision and tests with real models.

**OSC 52 policy: not needed.** VTE ignores OSC 52 completely.

**Credit line.** Asked for by the owner: name, version and "By Dennis Godowsky, a.k.a.
Cate-Tech" in the status bar, small, below the terminal, and in the About dialog.
