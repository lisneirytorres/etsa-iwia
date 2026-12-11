"""Genera recursos/plan/cierre/matriz-14-resultados.md (Fase D, DOD-01 y DOD-02).

Cruza cada requisito y propiedad de la matriz 14 con las pruebas que lo citan (en los
comentarios ## de test/, con rangos como "REQ-CMB-009 a 013, 016 y P-CMB-03 a 05") y con
el último reporte JUnit de GdUnit4 (reports/report_N/results.xml).

Reglas (DOD-01: un caso no probado cuenta como no pasa):
- Automática con prueba en verde -> "Pasa (automática)".
- Ambas con prueba en verde -> "Automática: pasa · Manual: pendiente".
- Manual -> "Manual: pendiente".
- Sin prueba que lo cite (Automática o Ambas) -> "No probado".
- Si alguna prueba de los archivos que lo citan falla -> "No pasa".
- Si depende de un Pendiente de Luis (citado en una línea con "PEND-") -> "Pendiente de
  decisión": no se puede certificar hasta que se responda (DOD-08).

Uso: py -3.12 -I tools/matriz_resultados.py <raíz del proyecto> [final]
Con "final" usa la matriz de la fase final (specs-etsa/fase-final) y escribe en
recursos/plan/cierre/fase-final/. Una suite con todos sus casos omitidos (las pruebas
retiradas de la 4.1 antigua) no cuenta como prueba en verde.
"""

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
FINAL = len(sys.argv) > 2 and sys.argv[2] == "final"
FASE = "fase-final" if FINAL else "fase-1"
MATRIX = ROOT / f"recursos/specs-etsa/{FASE}/14-matriz-de-trazabilidad.md"
OUT = ROOT / (
    "recursos/plan/cierre/fase-final/matriz-14-resultados.md"
    if FINAL
    else "recursos/plan/cierre/matriz-14-resultados.md"
)

AREAS = "ALC|TEC|CTL|JUG|CMB|OBJ|AVE|ENE|UI|FLU|TUT|RIO|CAM|NIV|EMB|DER|DSH|MEG|MJF|IWI"
# Un grupo: prefijo opcional (REQ- o P-), área, número y una cola de rangos/listas.
GROUP = re.compile(
    rf"\b(REQ-|P-)?({AREAS})-(\d{{2,3}})((?:\s*(?:a|…|\.\.\.|,|y)\s*\d{{2,3}}\b)*)"
)
NUM = re.compile(r"(a|…|\.\.\.|,|y)\s*(\d{2,3})")


def expand(prefix: str, area: str, first: str, tail: str) -> list[str]:
    width = len(first)
    kind = "P" if prefix == "P-" or (not prefix and width == 2) else "REQ"
    ids = [int(first)]
    for sep, n in NUM.findall(tail):
        if len(n) != width:
            break
        if sep in ("a", "…", "..."):
            ids.extend(range(ids[-1] + 1, int(n) + 1))
        else:
            ids.append(int(n))
    return [f"{kind}-{area}-{i:0{width}d}" for i in ids]


PENDING: set[str] = set()


def cited_ids() -> dict[str, set[str]]:
    by_id: dict[str, set[str]] = {}
    for f in sorted((ROOT / "test").rglob("*.gd")):
        rel = f.relative_to(ROOT).as_posix()
        for line in f.read_text(encoding="utf-8").splitlines():
            s = line.strip()
            if not s.startswith("#"):
                continue
            for m in GROUP.finditer(s):
                for rid in expand(*m.groups()):
                    if "PEND-" in s:
                        PENDING.add(rid)
                    else:
                        by_id.setdefault(rid, set()).add(rel)
    return by_id


def latest_report() -> tuple[Path | None, dict[str, bool | None]]:
    reps = sorted(
        (p for p in (ROOT / "reports").glob("report_*") if (p / "results.xml").exists()),
        key=lambda p: int(p.name.split("_")[1]),
    )
    if not reps:
        return None, {}
    ok: dict[str, bool | None] = {}
    tree = ET.parse(reps[-1] / "results.xml")
    for suite in tree.iter("testsuite"):
        name = suite.get("name", "")
        failed = int(suite.get("failures", "0")) + int(suite.get("errors", "0"))
        skipped = int(suite.get("skipped", "0"))
        if failed == 0 and skipped >= int(suite.get("tests", "0")):
            ok[name] = None
        else:
            ok[name] = failed == 0
    return reps[-1], ok


def suite_ok(rel: str, ok: dict[str, bool | None]) -> bool | None:
    stem = Path(rel).stem
    for name, passed in ok.items():
        if name == stem or name.endswith("/" + stem) or name.endswith("." + stem):
            return passed
    return None


def main() -> None:
    by_id = cited_ids()
    rep, ok = latest_report()
    rows = []
    props = []
    for line in MATRIX.read_text(encoding="utf-8").splitlines():
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        if line.startswith("| REQ-") and len(c) >= 9:
            rows.append({"id": c[0], "title": c[1], "file": c[2], "ver": c[6], "state": c[8]})
        elif line.startswith("| P-") and len(c) >= 3:
            props.append({"id": c[0], "file": c[2]})
    counts: dict[str, int] = {}
    out_rows = []
    for r in rows:
        tests = sorted(t for t in by_id.get(r["id"], set()) if "/support/" not in t)
        states = [suite_ok(t, ok) for t in tests]
        # Solo cuentan las suites que corrieron (no las retiradas ni las ausentes del reporte).
        tests = [t for t, st in zip(tests, states) if st is not None]
        if any(s is False for s in states):
            res = "No pasa"
        elif r["id"] in PENDING:
            res = "Pendiente de decisión"
        elif r["ver"] == "Manual":
            res = "Manual: pendiente"
        elif not tests:
            res = "No probado"
        elif r["ver"] == "Ambas":
            res = "Automática: pasa · Manual: pendiente"
        else:
            res = "Pasa (automática)"
        counts[res] = counts.get(res, 0) + 1
        out_rows.append((r, res, tests))
    p_cov = sum(1 for p in props if by_id.get(p["id"]))
    lines = [
        f"# Matriz 14 con resultados ({'fase final' if FINAL else 'Fase D'})",
        "",
        "Generada por `tools/matriz_resultados.py` a partir de la matriz 14, de las citas de",
        "requisitos en los comentarios de `test/` y del último reporte de GdUnit4"
        + (f" (`{rep.relative_to(ROOT).as_posix()}`)." if rep else " (no hay reporte)."),
        "Un caso no probado cuenta como no pasa (DOD-01). Las pruebas manuales quedan pendientes:",
        "las hace una persona que no hizo el desarrollo (DOD-05), también en un celular real (DOD-09).",
        "",
        "## Resumen",
        "",
        "| Resultado | Requisitos |",
        "|---|---|",
    ]
    for k in ["Pasa (automática)", "Automática: pasa · Manual: pendiente", "Manual: pendiente",
              "Pendiente de decisión", "No probado", "No pasa"]:
        lines.append(f"| {k} | {counts.get(k, 0)} |")
    lines += [f"| **Total** | **{len(rows)}** |", "",
              f"Propiedades citadas por alguna prueba: {p_cov} de {len(props)}.", "",
              "## Por archivo", "",
              "| Archivo | Requisitos | Automática en pasa | Manual pendiente | Pendiente de decisión"
              " | No probado o no pasa |",
              "|---|---|---|---|---|---|"]
    files: dict[str, list[str]] = {}
    for r, res, _t in out_rows:
        files.setdefault(r["file"], []).append(res)
    for f, rs in files.items():
        auto = sum(1 for x in rs if x.startswith("Pasa") or x.startswith("Automática"))
        man = sum(1 for x in rs if "Manual" in x)
        pend = sum(1 for x in rs if x == "Pendiente de decisión")
        bad = sum(1 for x in rs if x in ("No probado", "No pasa"))
        lines.append(f"| {f} | {len(rs)} | {auto} | {man} | {pend} | {bad} |")
    lines += ["", "## Por requisito", "",
              "| REQ | Título | Verificación | Resultado | Pruebas |", "|---|---|---|---|---|"]
    for r, res, tests in out_rows:
        t = ", ".join(f"`{Path(x).name}`" for x in tests) or "—"
        lines.append(f"| {r['id']} | {r['title']} | {r['ver']} | {res} | {t} |")
    lines += ["", "## Propiedades sin prueba que las cite", ""]
    miss = [p["id"] for p in props if not by_id.get(p["id"])]
    lines.append(", ".join(miss) if miss else "Ninguna.")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(counts, f"propiedades {p_cov}/{len(props)}")


if __name__ == "__main__":
    main()
