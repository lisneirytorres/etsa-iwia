"""Genera test/golden/gfx_ref.json: imágenes de referencia de la fuente y los sprites.

Implementa por su cuenta timg() (L292) y spr() (L316) del prototipo, leyendo los datos con
el parser de tools/extract_data.py. Uso: py -3 -I tools/make_gfx_golden.py
"""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import extract_data as ed  # noqa: E402

SHADOW = "#120a06"


def fsc(sz):
    return 4 if sz >= 26 else 2 if sz >= 13 else 1


def glyph(gly, ch):
    import unicodedata

    if ch in gly:
        return gly[ch]
    base = unicodedata.normalize("NFD", ch)[0]
    return gly.get(base, gly["?"])


def glyph_px(g):
    off, s = g
    rows = s.split("/")
    px = [(x, y + off) for y, r in enumerate(rows) for x, c in enumerate(r) if c == "#"]
    return len(rows[0]), px


def tw(gly, s, sz):
    sc = fsc(sz)
    return max(0, sum((glyph_px(glyph(gly, ch))[0] + 1) * sc for ch in s) - sc)


def timg(gly, s, color, sz):
    sc = fsc(sz)
    w, h = tw(gly, s, sz) + 1, 11 * sc + 1
    grid = [["." for _ in range(w)] for _ in range(h)]
    for mark, d in (("s", 1), ("c", 0)):
        x = 0
        for ch in s:
            gw, px = glyph_px(glyph(gly, ch))
            for gx, gy in px:
                for yy in range(sc):
                    for xx in range(sc):
                        X, Y = x + gx * sc + d + xx, (gy + 2) * sc + d + yy
                        if 0 <= X < w and 0 <= Y < h:
                            grid[Y][X] = mark
            x += (gw + 1) * sc
    return {"w": w, "h": h, "rows": ["".join(r) for r in grid]}


def spr(rows, pal):
    return {
        "w": len(rows[0]),
        "h": len(rows),
        "rows": [",".join(pal.get(c, ".") if c in pal else "." for c in r) for r in rows],
    }


def main():
    src = ed.TSX.read_text(encoding="utf-8")
    gly = ed.extract(src, "GLY")
    ef, epal = ed.extract(src, "EF"), ed.extract(src, "EPAL")
    dove, dpal = ed.extract(src, "DOVE"), ed.extract(src, "DPAL")
    iwp, iwd = ed.extract(src, "IW16_PAL"), ed.extract(src, "IW16_DAT")
    dpalb = dict(dpal, y=dpal["w"], Y=dpal["l"], c=dpal["w"], C=dpal["l"])
    out = {
        "text": {
            "ETSA|30": timg(gly, "ETSA", "#ffd27a", 30),
            "Río crecido|8": timg(gly, "Río crecido", "#ffffff", 8),
            "Yápankam ¿Qué?|14": timg(gly, "Yápankam ¿Qué?", "#ffffff", 14),
            "àẞ€|8": timg(gly, "àẞ€", "#ffffff", 8),
        },
        "widths": {f"{s}|{sz}": tw(gly, s, sz) for s in ("ETSA", "Plumas 0/2", "Mis aves 1/10") for sz in (8, 14, 30)},
        "sprites": {
            "etsa0": spr(ef[0].split("|"), epal),
            "etsa8": spr(ef[8].split("|"), epal),
            "dove0": spr(dove[0].split("|"), dpal),
            "dove0_collarless": spr(dove[0].split("|"), dpalb),
            "iw16_idle0": spr(iwd["idle"][0].split("|"), iwp),
            "iw16_walk3": spr(iwd["walk"][3].split("|"), iwp),
        },
        "counts": {"EF": len(ef), "DOVE": len(dove), "idle": len(iwd["idle"]), "walk": len(iwd["walk"])},
    }
    dst = ed.ROOT / "test" / "golden" / "gfx_ref.json"
    dst.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(out["counts"], {k: (v["w"], v["h"]) for k, v in out["sprites"].items()})
    print(out["widths"])


if __name__ == "__main__":
    main()
