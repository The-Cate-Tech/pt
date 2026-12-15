# Pt artwork

Everything here is generated from scripts, so the art can be rebuilt and reviewed like code.

- `make_icon.py` writes the full-colour icon, the small-size icon and the symbolic icon.
  The glyphs "Pt >_" are stroked paths, not a font, so every renderer draws them alike.
  The bezel, tube, scanlines, sheen and amber power light match the Phosphor suite icon.
- `pt-small.svg` is the 16–24 px art: ">_" only, no scanlines or glow.
- `make_palettes.py` writes the Phosphor CRT / Modern / Synthwave palettes from the
  suite's theme tokens.

Regenerate the shipped files into `overlay/` (PNGs need `rsvg-convert`, from librsvg2-tools):

```
python3 art/make_icon.py full > overlay/data/icons/pt.svg
python3 art/make_icon.py symbolic > overlay/data/icons/pt-symbolic.svg
python3 art/make_icon.py small > art/pt-small.svg
for s in 16 24; do rsvg-convert -w $s -h $s art/pt-small.svg -o overlay/data/icons/hicolor/${s}x${s}/pt.png; done
for s in 32 48 64 128 256 512; do rsvg-convert -w $s -h $s overlay/data/icons/pt.svg -o overlay/data/icons/hicolor/${s}x${s}/pt.png; done
python3 art/make_palettes.py overlay/src/palettes
```

License: GPL-3.0-or-later, the same as the code, © 2026 Dennis Godowsky. The handoff
suggested CC-BY-SA-4.0 as an option; using the code's license keeps a single license for
the whole repo. Change it here if you'd rather have CC-BY-SA.
