"""Genera recursos/plan/cierre/hoja-pruebas-manuales.md: los requisitos con parte manual
(o pendientes de decisión) según matriz-14-resultados.md, con su criterio Gherkin y casillas
para anotar el resultado en escritorio, web y celular.
Uso: py -3.12 -I tools/hoja_manual.py <raíz del proyecto> [final]
Con "final" usa las specs de la fase final y escribe en recursos/plan/cierre/fase-final/."""

import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
FINAL = len(sys.argv) > 2 and sys.argv[2] == "final"
SPECS = ROOT / ("recursos/specs-etsa/fase-final" if FINAL else "recursos/specs-etsa/fase-1")
CIERRE = ROOT / ("recursos/plan/cierre/fase-final" if FINAL else "recursos/plan/cierre")
RES = CIERRE / "matriz-14-resultados.md"
OUT = CIERRE / "hoja-pruebas-manuales.md"


def gherkin(rid: str) -> tuple[str, str]:
    for f in sorted(SPECS.glob("[01][0-9]*-*.md")):
        txt = f.read_text(encoding="utf-8")
        m = re.search(rf"^### {rid} · (.+?)$(.*?)(?=^### |\Z)", txt, re.M | re.S)
        if m:
            g = re.search(r"```gherkin\n(.*?)```", m.group(2), re.S)
            return m.group(1).strip(), (g.group(1).strip() if g else "")
    return "", ""


rows = []
for line in RES.read_text(encoding="utf-8").splitlines():
    c = [x.strip() for x in line.strip().strip("|").split("|")]
    if line.startswith("| REQ-") and len(c) >= 4 and ("Manual" in c[3] or "Pendiente" in c[3]):
        rows.append((c[0], c[3]))

out = [
    f"# Hoja de pruebas manuales ({'fase final' if FINAL else 'Fase D'})",
    "",
    "Generada por `tools/hoja_manual.py` desde `matriz-14-resultados.md`. La completa una persona",
    "que no hizo el desarrollo (DOD-05). En cada plataforma anota P (pasa), N (no pasa) o — (no aplica).",
    "Los marcados «Pendiente de decisión» se prueban cuando Luis responda su PEND.",
    "",
    "Persona: ____________  Fecha: ____________  Build (commit): ____________",
    "",
]
for rid, res in rows:
    title, g = gherkin(rid)
    out += [f"## {rid} · {title}", "", f"Estado en la matriz: {res}", "", "```gherkin", g, "```", "",
            "| Escritorio | Web | Celular táctil | Notas |", "|---|---|---|---|", "| | | | |", ""]
OUT.write_text("\n".join(out), encoding="utf-8", newline="\n")
print(len(rows))
