#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Dennis Godowsky
"""Write Pt's built-in palettes from the suite's look tokens.

Source of the colours: phosphor-repo/phosphor/ui/theme.py (looks CRT, MODERN, SYNTHWAVE).
GLASS is left out: it is MODERN made see-through, and Pt has its own transparency setting.

One change from the suite: CRT's bright black (#5c6b61) is 3.5:1 on its background, below
WCAG AA (4.5:1). Shells use that colour for comments and suggestions, so Pt lifts it to
#748a7d (5.3:1).

Each palette has a single [Palette] face, so Ptyxis treats it as dark-only.

Usage: art/make_palettes.py <output dir>
"""
import sys
from pathlib import Path

ORDER = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white",
         "brightblack", "brightred", "brightgreen", "brightyellow", "brightblue",
         "brightmagenta", "brightcyan", "brightwhite"]

LOOKS = {
    "phosphor-crt": dict(
        name="Phosphor CRT", fg="#b8f5c8", bg="#050d08", cursor="#33ff8a",
        title_bg="#15130f", title_fg="#c9b98f", bell="#ffb84a", root="#ff5a4a", remote="#7fb8ff",
        ansi=["#0b0f0c", "#e05a4f", "#3fd17a", "#d9b54a", "#5a8de0", "#c66bd6", "#4fc9c9", "#c9d6cc",
              "#748a7d", "#ff7a6b", "#6dffa4", "#ffe07a", "#86b0ff", "#ef95ff", "#7ff5f5", "#f2fff5"]),
    "phosphor-modern": dict(
        name="Phosphor Modern", fg="#e3e6ec", bg="#111318", cursor="#8ab4ff",
        title_bg="#0d0f13", title_fg="#c4c9d4", bell="#f2b25c", root="#f26b6b", remote="#8ab4ff",
        ansi=["#1e2127", "#e06c75", "#98c379", "#e5c07b", "#61afef", "#c678dd", "#56b6c2", "#d7dae0",
              "#7a8291", "#ff7b86", "#b5e890", "#f0d58c", "#8cc4ff", "#d99bec", "#86d9e2", "#ffffff"]),
    "phosphor-synthwave": dict(
        name="Phosphor Synthwave", fg="#f4eeff", bg="#140a22", cursor="#36f9f6",
        title_bg="#170d26", title_fg="#e2c6ff", bell="#fede5d", root="#fe4450", remote="#36f9f6",
        ansi=["#1b1028", "#fe4450", "#72f1b8", "#fede5d", "#6d77ff", "#ff7edb", "#36f9f6", "#e6dcff",
              "#8f80b0", "#ff6e78", "#9bffd3", "#fff08a", "#9aa2ff", "#ffa6ea", "#8afcfa", "#ffffff"]),
}


def palette(p):
    lines = ["[Palette]", f"Name={p['name']}", "Primary=true",
             f"Foreground={p['fg']}", f"Background={p['bg']}",
             f"TitlebarBackground={p['title_bg']}", f"TitlebarForeground={p['title_fg']}",
             f"Cursor={p['cursor']}"]
    lines += [f"Color{i}={c}" for i, c in enumerate(p["ansi"])]
    lines += [f"BellForeground={p['bg']}", f"BellBackground={p['bell']}",
              f"SuperuserForeground={p['bg']}", f"SuperuserBackground={p['root']}",
              f"RemoteForeground={p['bg']}", f"RemoteBackground={p['remote']}"]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for pid, p in LOOKS.items():
        (out / f"{pid}.palette").write_text(palette(p))
        print(out / f"{pid}.palette")
