"""Extrae las constantes de datos del prototipo (etsa_iwia.tsx) y genera src/data/*.gd.

Uso:  py -3 -I tools/extract_data.py
Los archivos generados llevan la cabecera "GENERADO" y no se editan a mano: si el
prototipo cambia, se vuelve a correr este script. La prueba test/unit/test_data_strings.gd
compara cada cadena contra el texto crudo del .tsx sin pasar por este parser.
"""

from __future__ import annotations

import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TSX = ROOT / "recursos" / "prototipo" / "fuente" / "etsa_iwia.tsx"
OUT = ROOT / "src" / "data"


# ---------------------------------------------------------------- lexer y parser
class Parser:
    """Parser mínimo de literales de JavaScript: objetos, arreglos, cadenas, números,
    true/false/null y las llamadas l(w, t) y SC(...) que usa CINE."""

    SC_KEYS = ["sat", "dark", "birds", "huts", "fire", "sky", "ruin"]

    def __init__(self, text: str, pos: int) -> None:
        self.s = text
        self.i = pos

    def ws(self) -> None:
        s = self.s
        while self.i < len(s):
            if s[self.i].isspace():
                self.i += 1
            elif s.startswith("//", self.i):
                self.i = s.index("\n", self.i)
            elif s.startswith("/*", self.i):
                self.i = s.index("*/", self.i) + 2
            else:
                break

    def peek(self) -> str:
        self.ws()
        return self.s[self.i]

    def expect(self, ch: str) -> None:
        self.ws()
        if self.s[self.i] != ch:
            ctx = self.s[self.i : self.i + 40]
            raise ValueError(f"Se esperaba {ch!r} en {self.i}: {ctx!r}")
        self.i += 1

    def value(self):
        c = self.peek()
        if c == "{":
            return self.obj()
        if c == "[":
            return self.arr()
        if c in "\"'`":
            return self.string()
        if c == "-" or c.isdigit() or c == ".":
            return self.number()
        ident = self.ident()
        if ident == "true":
            return True
        if ident == "false":
            return False
        if ident in ("null", "undefined"):
            return None
        if self.peek() == "(":
            args = self.call_args()
            if ident == "l":
                return {"w": args[0], "t": args[1]}
            if ident == "SC":
                return dict(zip(self.SC_KEYS, args))
        raise ValueError(f"Identificador no soportado: {ident} en {self.i}")

    def ident(self) -> str:
        self.ws()
        m = re.compile(r"[A-Za-z_$][A-Za-z0-9_$]*").match(self.s, self.i)
        if not m:
            raise ValueError(f"Identificador esperado en {self.i}: {self.s[self.i:self.i+30]!r}")
        self.i = m.end()
        return m.group(0)

    def call_args(self) -> list:
        self.expect("(")
        args = []
        while self.peek() != ")":
            args.append(self.value())
            if self.peek() == ",":
                self.i += 1
        self.expect(")")
        return args

    def number(self):
        self.ws()
        m = re.compile(r"-?(0x[0-9a-fA-F]+|\d*\.?\d+(e-?\d+)?)").match(self.s, self.i)
        self.i = m.end()
        tok = m.group(0)
        if "x" in tok:
            return int(tok, 16)
        if re.fullmatch(r"-?\d+", tok):
            return int(tok)
        return float(tok)

    def string(self) -> str:
        q = self.s[self.i]
        self.i += 1
        out = []
        esc = {"n": "\n", "t": "\t", "\\": "\\", '"': '"', "'": "'", "`": "`"}
        while self.s[self.i] != q:
            ch = self.s[self.i]
            if ch == "\\":
                nxt = self.s[self.i + 1]
                if nxt == "u":
                    out.append(chr(int(self.s[self.i + 2 : self.i + 6], 16)))
                    self.i += 6
                    continue
                out.append(esc.get(nxt, nxt))
                self.i += 2
                continue
            if q == "`" and ch == "$" and self.s[self.i + 1] == "{":
                raise ValueError("Plantilla con interpolación no soportada")
            out.append(ch)
            self.i += 1
        self.i += 1
        return "".join(out)

    def key(self):
        c = self.peek()
        if c in "\"'":
            return self.string()
        if c.isdigit():
            return self.number()
        return self.ident()

    def obj(self) -> dict:
        self.expect("{")
        d = {}
        while self.peek() != "}":
            k = self.key()
            self.expect(":")
            d[k] = self.value()
            if self.peek() == ",":
                self.i += 1
        self.expect("}")
        return d

    def arr(self) -> list:
        self.expect("[")
        a = []
        while self.peek() != "]":
            a.append(self.value())
            if self.peek() == ",":
                self.i += 1
        self.expect("]")
        return a


def extract(src: str, name: str):
    m = re.search(r"\bconst " + re.escape(name) + r"\b", src)
    if not m:
        raise KeyError(name)
    i = m.end()
    while True:  # primer "=" que no sea "=>"
        i = src.index("=", i)
        if src[i + 1] != ">":
            break
        i += 2
    return Parser(src, i + 1).value()


# ---------------------------------------------------------------- emisión GDScript
def gd(v) -> str:
    if isinstance(v, bool):
        return "true" if v else "false"
    if v is None:
        return "null"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        r = repr(v)
        return r if ("." in r or "e" in r) else r + ".0"
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list):
        return "[" + ", ".join(gd(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{" + ", ".join(f"{gd(k)}: {gd(x)}" for k, x in v.items()) + "}"
    raise TypeError(type(v))


FILES = {
    "stages.gd": (
        "Stages",
        "Etapas, configuración de niveles y mapas por zonas (STAGES, LCF, LV, LZ, CUTF, CQ).",
        [
            ("LIST", "STAGES", "Array"),
            ("LCF", "LCF", "Dictionary"),
            ("LV", "LV", "Dictionary"),
            ("LZ", "LZ", "Dictionary"),
            ("CUTF", "CUTF", "Dictionary"),
            ("CQ", "CQ", "Dictionary"),
        ],
    ),
    "birds.gd": (
        "Birds",
        "Aves: orden (SPL), nombres, nombres científicos y dones (AB) y colores (BC).",
        [("SPL", "SPL", "Array"), ("AB", "AB", "Dictionary"), ("BC", "BC", "Dictionary")],
    ),
    "glyph_data.gd": (
        "GlyphData",
        "Glifos de la fuente de píxeles (GLY): [desplazamiento de fila, filas con '#'].",
        [("GLY", "GLY", "Dictionary")],
    ),
    "sprite_data.gd": (
        "SpriteData",
        "Sprites en cadenas de píxeles y sus paletas (EF, EPAL, DOVE, DPAL, IW16_PAL, IW16_DAT).",
        [
            ("EF", "EF", "Array"),
            ("EPAL", "EPAL", "Dictionary"),
            ("DOVE", "DOVE", "Array"),
            ("DPAL", "DPAL", "Dictionary"),
            ("IW16_PAL", "IW16_PAL", "Dictionary"),
            ("IW16_DAT", "IW16_DAT", "Dictionary"),
        ],
    ),
    "perks.gd": ("Perks", "Mejoras al subir de nivel (PERKS).", [("LIST", "PERKS", "Array")]),
    "shop.gd": ("Shop", "Ofertas del campamento (SHOP).", [("LIST", "SHOP", "Array")]),
    "texts.gd": (
        "Texts",
        "Textos literales del prototipo (DOD-06): códices, cinemáticas, tutorial, ayuda y títulos.",
        [
            ("CODEX", "CODEX", "Dictionary"),
            ("CODEXT", "CODEXT", "Dictionary"),
            ("WHO", "WHO", "Dictionary"),
            ("CINE", "CINE", "Dictionary"),
            ("TUT", "TUT", "Array"),
            ("TUTT", "TUTT", "Array"),
            ("TUTB", "TUTB", "Array"),
            ("INFO", "INFO", "Array"),
            ("INFOT", "INFOT", "Array"),
            ("HELP", "HELP", "Array"),
            ("HELPT", "HELPT", "Array"),
            ("CREDITS", "CREDITS", "Array"),
            ("TITLE_OPTS", "TITLE_OPTS", "Array"),
        ],
    ),
}


def nfd_base_table() -> dict:
    import unicodedata

    table = {}
    for cp in range(0xC0, 0x250):
        ch = chr(cp)
        base = unicodedata.normalize("NFD", ch)[0]
        if base != ch:
            table[ch] = base
    return table


def main() -> int:
    raw = TSX.read_bytes()
    src = raw.decode("utf-8")
    sha = hashlib.sha256(raw).hexdigest()
    OUT.mkdir(parents=True, exist_ok=True)
    for file_name, (cls, doc, consts) in FILES.items():
        lines = [
            "# gdlint: disable=max-line-length,max-file-lines",
            f"class_name {cls}",
            "extends RefCounted",
            f"## {doc}",
            "## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx",
            f"## (sha256 {sha}). No editar a mano.",
            "",
        ]
        for gd_name, js_name, typ in consts:
            value = extract(src, js_name)
            lines.append(f"const {gd_name}: {typ} = {gd(value)}")
            lines.append("")
        if file_name == "glyph_data.gd":
            lines.append("## Letra base de ch.normalize(\"NFD\").charAt(0) para U+00C0..U+024F.")
            lines.append(f"const NFD_BASE: Dictionary = {gd(nfd_base_table())}")
            lines.append("")
        (OUT / file_name).write_text("\n".join(lines), encoding="utf-8", newline="\n")
        print(f"{file_name}: {', '.join(c[0] for c in consts)}")
    gdformat = shutil.which("gdformat") or next(
        (str(p) for p in Path.home().glob("AppData/Roaming/Python/Python3*/Scripts/gdformat.exe")), None
    )
    if gdformat:
        subprocess.run([gdformat, str(OUT)], check=True)
    else:
        print("Aviso: no se encontró gdformat; corre `gdformat src/data` a mano.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
