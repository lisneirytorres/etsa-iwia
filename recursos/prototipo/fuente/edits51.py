#!/usr/bin/env python3
"""Ronda 11 dic (specs finales 2026-12-11) — edits51:
1) Depuración vs release (REQ-ALC-009, TEC-027, FLU-025, NIV-004): release por defecto; depuración con ?debug=1.
2) Sin cartel «AMAZONÍA BAJA» al final de La verdad (FLU-010).   3) Nanki base 22 fija (CMB-009).
4) 2 s sin mover el mouse → puntería automática (CTL-003).        5) Tutorial paso 6: comer con Z (TUT-016/017).
6) Subida de nivel pendiente no se pierde (FLU-009).              7) Garza sin chontaduros: G / Cosechar (OBJ-020).
8) Códices: pie por códice, chonta táctil, cueva → claro de rocas (UI-015/016/023, DSH-005).
9) Retrato J = cabeza de camaleón de corteza (UI-014, MJF-004).  10) Mini jefe: salida solo con la jaula abierta (NIV-017, MJF-016/019).
11) Cola de avisos: emboscada/subregión y luego sendero de luz (NIV-008/012, MEG-004)."""
from pathlib import Path
p = Path("/workspace/etsa_full_test/src6.tsx"); s = p.read_text()
def R(a, b, label, n=1):
    global s
    c = s.count(a); assert c == n, (c, label, a[:160]); s = s.replace(a, b); print("ok", label)

# ---------- 1) depuración vs release ----------
R('''  // ---------- estado global ----------
  let scene: Scene = "title",''', '''  // ---------- build de depuración vs release ----------
  // Release por defecto (la Page). Depuración solo con ?debug=1 en la URL: ganchos window.__etsa,
  // «Elegir sección (para el equipo)» y el registro de enemigos en la consola.
  const DEBUG = ((): boolean => { try { return new URLSearchParams(window.location.search).get("debug") === "1"; } catch (err) { return false; } })();
  // ---------- estado global ----------
  let scene: Scene = "title",''', "DEBUG flag")
R('''    console.log(`Ok, este nivel tiene ${nlN} ${nlN === 1 ? "enemigo" : "enemigos"}, los ubico de acuerdo a esto`);
    console.log(`[${st.n}] cantidad_enemigos.${D.key} = ${nlN}\\n- ` + nlPlan.join("\\n- "));''',
  '''    if (DEBUG) {
      console.log(`Ok, este nivel tiene ${nlN} ${nlN === 1 ? "enemigo" : "enemigos"}, los ubico de acuerdo a esto`);
      console.log(`[${st.n}] cantidad_enemigos.${D.key} = ${nlN}\\n- ` + nlPlan.join("\\n- "));
    }''', "consola solo en depuración")
R('''  const TITLE_OPTS = ["Jugar", "Elegir sección (para el equipo)", "Controles", "Leyenda e invención"];''',
  '''  // id de cada opción: 0 Jugar · 1 Elegir sección (solo depuración) · 2 Controles · 3 Leyenda e invención
  const TITLE_IDS = DEBUG ? [0, 1, 2, 3] : [0, 2, 3];
  const TITLE_TXT = ["Jugar", "Elegir sección (para el equipo)", "Controles", "Leyenda e invención"];
  const TITLE_OPTS = TITLE_IDS.map((id: number) => TITLE_TXT[id]);''', "opciones del título")
R('''    btns = []; frameBox(78, 76, 164, 62);''', '''    btns = []; frameBox(78, 76, 164, DEBUG ? 62 : 49);''', "marco del título")
R('''      if (pr("ArrowUp", "KeyW")) menuSel = (menuSel + 3) % 4; if (pr("ArrowDown", "KeyS")) menuSel = (menuSel + 1) % 4;
      let c = -1; if (pr("Enter", "Space")) c = menuSel; if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) c = b.id;
      if (c === 0) { R = newRun(); goStage(0); } else if (c === 1) { scene = "select"; menuSel = 0; } else if (c === 2 || c === 3) { scene = "info"; infoPage = c === 2 ? 0 : 1; }''',
  '''      const nT = TITLE_OPTS.length; menuSel = Math.min(menuSel, nT - 1);
      if (pr("ArrowUp", "KeyW")) menuSel = (menuSel + nT - 1) % nT; if (pr("ArrowDown", "KeyS")) menuSel = (menuSel + 1) % nT;
      let ci = -1; if (pr("Enter", "Space")) ci = menuSel; if (mClick) for (const b of btns) if (mx >= b.x && my >= b.y && mx < b.x + b.w && my < b.y + b.h) ci = b.id;
      const c = ci >= 0 && ci < nT ? TITLE_IDS[ci] : -1;
      if (c === 0) { R = newRun(); goStage(0); } else if (c === 1 && DEBUG) { scene = "select"; menuSel = 0; } else if (c === 2 || c === 3) { scene = "info"; infoPage = c === 2 ? 0 : 1; }''', "título: entrada")
R('''    if (scene === "select") {
      const n = STAGES.length;''', '''    if (scene === "select" && !DEBUG) { scene = "title"; menuSel = 0; return; }
    if (scene === "select") {
      const n = STAGES.length;''', "select solo depuración")
R('''{ scene = "title"; menuSel = infoPage ? 3 : 2; }''', '''{ scene = "title"; menuSel = Math.max(0, TITLE_IDS.indexOf(infoPage ? 3 : 2)); }''', "volver de info")
R('''  (window as unknown as { __etsa?: unknown }).__etsa = api;''', '''  if (DEBUG) (window as unknown as { __etsa?: unknown }).__etsa = api;''', "__etsa solo depuración")

# ---------- 2) sin cartel final en La verdad ----------
R('''l("N", "Recibiste el amuleto''', '''l("N", "Recibiste el amuleto''', "c3 última línea (ancla)")
i = s.index('l("N", "Recibiste el amuleto'); j = s.index('\n', i) + 1
card = '    { bg: "card", card: "AMAZONÍA BAJA", dur: 2.5, L: [] },\n'
assert s[j:j + len(card)] == card, s[j:j + 80]
s = s[:j] + s[j + len(card):]; print("ok c3 sin cartel")

# ---------- 3) Nanki ----------
R('''      const dmg = 22 * (1 + pk("nankiF") * 0.25);''', '''      const dmg = 22;''', "Nanki base 22")

# ---------- 4) mouse quieto 2 s ----------
R('''if (il > 0) { ix /= il; iy /= il; mUsed -= dt * 0.5; }''', '''if (il > 0) { ix /= il; iy /= il; }''', "mouse: no baja solo al moverse")
R('''if (e.pointerType === "mouse") mUsed = 3; };''', '''if (e.pointerType === "mouse") mUsed = 2; };''', "mouse: 2 s")
R('''      if (mUsed > 0 && scene !== "top" && scene !== "side") mUsed = 3;''', '''      if (mUsed > 0 && scene !== "top" && scene !== "side") mUsed = 2;''', "mouse menús")
R('''    if (rdG > 0) { rdG -= dt;''', '''    // 2 s sin mover el mouse: vuelve la puntería automática (igual que solo con teclado)
    if (mUsed > 0) mUsed -= dt;
    if (rdG > 0) { rdG -= dt;''', "mouse: reposo de 2 s")

# ---------- 5) tutorial paso 6 ----------
R('''let tutPicked = false; let tutPend = -1''', '''let tutPicked = false, tutAte = false; let tutPend = -1''', "tutAte")
R('''      tutPicked = false; P.eatCd = 0; R.hp''', '''      tutPicked = false; tutAte = false; P.eatCd = 0; R.hp''', "tutAte reset")
R('''R.cht--; chtShow = 3; P.eatCd = 1; heal(30); tone(660, 0.1, "sine", 0.04, 200); }''',
  '''R.cht--; chtShow = 3; P.eatCd = 1; heal(30); tone(660, 0.1, "sine", 0.04, 200); if (STAGES[stageI].id === "tut" && tutStep === 5) tutAte = true; }''', "comer completa el paso 6")
R('''    else if (tutStep === 5 && ((ready && tutPicked) || late)) { picks.length = 0; R.hp = R.maxHp; tutDone(6); }''',
  '''    else if (tutStep === 5 && ((ready && tutAte) || late)) { picks.length = 0; if (!tutAte && R.flags.indexOf("tutFull") < 0) R.flags.push("tutFull"); tutDone(6); }''', "paso 6 al comer")
for k in ["const TUT = ", "const TUTT = "]:
    i = s.index(k); j = s.index("\n", i); line = s[i:j]
    old = "Chontaduro: cómelo con Z para curarte, o guárdalo para cambiarlo por mejoras en los campamentos de los siguientes niveles." if k == "const TUT = " else "Chontaduro: recógelo en la palma. Toca Comer para curarte, o guárdalo para el campamento."
    new = "Recoge el chontaduro y presiona Z para comerlo" if k == "const TUT = " else "Recoge el chontaduro y toca Comer"
    assert line.count('"' + old + '"') == 1, k
    s = s[:i] + line.replace('"' + old + '"', '"' + new + '"') + s[j:]; print("ok texto paso 6", k)
R('''    stageI = i; const st = STAGES[i]; ov = ""; dlg = null; codexQ.length = 0; pendLv = 0; banner = ""; bannerT = 0;''',
  '''    stageI = i; const st = STAGES[i]; ov = ""; dlg = null; codexQ.length = 0; banner = ""; bannerT = 0; sayQs.length = 0;
    // paso 6 del tutorial sin comer: al entrar al Nivel 1, Etsa empieza con la vida llena
    if (st.id === "b1" && R.flags.indexOf("tutFull") >= 0) { R.hp = R.maxHp; R.flags = R.flags.filter((f: string) => f !== "tutFull"); }''', "inicio de etapa: conserva pendLv + vida llena N1")

# ---------- 6) subida de nivel pendiente en el campamento ----------
R('''  function updCamp(dt: number): void {
    R.time += dt;''', '''  function updCamp(dt: number): void {
    // subida de nivel pendiente: se elige al entrar al campamento
    if (ov === "lvlup") { updOverlay(dt); return; }
    if (pendLv > 0) { openLvlUp(); return; }
    R.time += dt;''', "lvlup en campamento")
R('''else if (scene === "camp") drawCamp();''', '''else if (scene === "camp") { drawCamp(); if (ov === "lvlup") drawOverlays(); }''', "dibujar lvlup en campamento")

# ---------- 7) garza ----------
R('''T("con E", "tocando Hablar")''', '''T("con G", "tocando Cosechar")''', "garza G/Cosechar")

# ---------- 8) códices ----------
i = s.index('  cueva: { t: "La cueva (invento del juego)"'); j = s.index("\n", i)
s = s[:i] + '  cueva: { t: "El claro de rocas (invento del juego)", d: "Invento del equipo: este rincón de rocas no sale en la leyenda de Etsa. En la selva amazónica, los claros rodeados de piedras sirven de refugio natural.", g: "En el juego: en el nivel 2, el cofre de la isla está rodeado de rocas." },' + s[j:]; print("ok códice cueva")
R('''  chonta: "En el juego: toca Chontaduro para comer y curarte, o guárdalo para el campamento.",''', '''  chonta: "En el juego: toca Comer para comer y curarte, o guárdalo para el campamento.",''', "códice chonta táctil")
R('''tx(STAGES[stageI].id === "b1" ? "Basado en relatos de la tradición shuar." : "Fuente: material del equipo. Verifícalo con fuentes shuar.", W / 2, 142''',
  '''tx(["corteza", "cueva", "cascada", "aves"].indexOf(codexK) >= 0 ? "Creado para el juego." : "Basado en relatos de la tradición shuar.", W / 2, 142''', "pie por códice")

# ---------- 9) retrato J ----------
R('''    else if (k === "J") { rect(x + 6, y + 10, 28, 24, "#120e18"); rect(x + 6, y + 6, 6, 6, "#120e18"); rect(x + 28, y + 6, 6, 6, "#120e18"); rect(x + 12, y + 18, 4, 3, "#ffd21a"); rect(x + 24, y + 18, 4, 3, "#ffd21a"); rect(x + 14, y + 26, 12, 3, "#3a0608"); for (let i = 0; i < 4; i++) rect(x + 9 + i * 7, y + 12 + (i % 2) * 14, 2, 2, "#2a2238"); }''',
  '''    else if (k === "J") portraitCorteza(x, y);''', "retrato J")
R('''  function portrait(k: string, x: number, y: number): void {''', '''  // Retrato del Emboscado de corteza: cabeza de camaleón de corteza oscura, lianas y musgo verde, ojo amarillo brillante (igual paleta que drawCorteza)
  function portraitCorteza(x: number, y: number): void {
    const B = "#6a4424", D = "#3e2614", Hh = "#8a6038", K = "#24140a", G1 = "#4a8a30", G2 = "#7ac04a";
    const poly = (pts: number[], c: string): void => { g.fillStyle = c; g.beginPath(); g.moveTo(x + pts[0], y + pts[1]); for (let i = 2; i < pts.length; i += 2) g.lineTo(x + pts[i], y + pts[i + 1]); g.closePath(); g.fill(); };
    g.save(); g.beginPath(); g.rect(x, y, 40, 40); g.clip();
    // cuello y lomo
    poly([22, 40, 25, 29, 40, 25, 40, 40], K); poly([24, 40, 26, 30, 40, 27, 40, 40], B); for (const q of [28, 33, 38]) rect(x + q, y + 29, 1, 9, D);
    // casco (cresta) que sube hacia atrás
    poly([11, 17, 29, 3, 37, 21, 24, 22], K); poly([13, 17, 29, 5, 35, 20, 24, 21], Hh); for (let i = 0; i < 4; i++) rect(x + 17 + i * 4, y + 13 - i * 2, 1, 6 + i, D);
    // cabeza con hocico redondeado hacia la izquierda
    poly([2, 23, 7, 15, 25, 13, 36, 21, 34, 32, 20, 35, 5, 30], K); poly([3, 23, 8, 16, 25, 14, 35, 22, 33, 31, 20, 34, 6, 29], B);
    rect(x + 8, y + 16, 16, 2, Hh);
    // grietas de corteza
    for (const q of [[22, 19, 7], [27, 22, 6], [31, 24, 5], [11, 29, 3], [17, 30, 3]]) rect(x + q[0], y + q[1], 1, q[2], D);
    // boca con dientes
    rect(x + 4, y + 26, 19, 2, K); for (let i = 0; i < 6; i++) rect(x + 6 + i * 3, y + 26, 1, 1, "#f4ead8"); rect(x + 4, y + 22, 1, 1, K);
    // musgo y lianas
    rect(x + 15, y + 10, 8, 2, G1); rect(x + 20, y + 7, 6, 1, G2); rect(x + 26, y + 5, 4, 2, G1); rect(x + 8, y + 15, 6, 2, G1); rect(x + 10, y + 14, 3, 1, G2);
    rect(x + 30, y + 20, 1, 15, G1); rect(x + 29, y + 26, 3, 2, G2); rect(x + 31, y + 33, 2, 2, G1); rect(x + 24, y + 31, 8, 2, G1); rect(x + 26, y + 30, 4, 1, G2);
    rect(x + 6, y + 30, 1, 7, G1); rect(x + 5, y + 35, 3, 2, G2);
    // ojo de torreta con brillo amarillo
    const pu = 0.3 + Math.sin(sT * 3) * 0.12; g.fillStyle = `rgba(255,210,26,${pu})`; g.beginPath(); g.arc(x + 15, y + 21, 8, 0, 6.283); g.fill();
    g.fillStyle = K; g.beginPath(); g.arc(x + 15, y + 21, 6, 0, 6.283); g.fill(); g.fillStyle = D; g.beginPath(); g.arc(x + 15, y + 21, 5, 0, 6.283); g.fill();
    g.fillStyle = "#ffd21a"; g.beginPath(); g.arc(x + 15, y + 21, 3.2, 0, 6.283); g.fill();
    rect(x + 14, y + 19, 2, 4, K); rect(x + 16, y + 19, 1, 1, "#fff6a0");
    g.restore();
  }
  function portrait(k: string, x: number, y: number): void {''', "función retrato camaleón")

# ---------- 10) mini jefe ----------
R('''if (nearCage() && cageG) { if (bossDead) cageG.req = true; else say("La jaula está cerrada: primero vence al Emboscado de corteza", 2.4); }''',
  '''if (nearCage() && cageG) { if (bossDead) cageG.req = true; }''', "sin aviso de jaula cerrada")
R('''if (!hint && cageG && !cageG.open && Math.hypot(cageG.x - P.x, cageG.y - P.y) < 40) { hint = bossDead ? T("F: abrir la jaula", "Toca Abrir: abrir la jaula") : "Jaula cerrada: vence al jefe"; hb = "f"; }''',
  '''if (!hint && cageG && !cageG.open && bossDead && Math.hypot(cageG.x - P.x, cageG.y - P.y) < 40) { hint = T("F: abrir la jaula", "Toca Abrir: abrir la jaula"); hb = "f"; }''', "pista de jaula solo con el jefe vencido")
R('''    if (exitOpen || STAGES[stageI].k === "mini" && bossDead) { const ex = exitX - cx''', '''    if (exitOpen) { const ex = exitX - cx''', "salida del mini jefe solo con la jaula abierta")

# ---------- 11) cola de avisos ----------
R('''  function say(s: string, d?: number): void { banner = s; bannerT = scene === "top" ? Math.min(d || 2.6, 3.2) : d || 2.6; }''',
  '''  function say(s: string, d?: number): void { banner = s; bannerT = scene === "top" ? Math.min(d || 2.6, 3.2) : d || 2.6; }
  // cola de avisos: si hay un aviso a la vista, el nuevo sale cuando termine
  const sayQs: [string, number][] = [];
  function sayQ(s: string, d: number): void { if (bannerT > 0.05) sayQs.push([s, d]); else say(s, d); }''', "sayQ")
R('''exitOpen = true; say("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3); }''', '''exitOpen = true; sayQ("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3); }''', "sendero en cola (updNew)")
R('''setTimeout(() => say("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3.2), 1200); }''', '''setTimeout(() => sayQ("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3.2), 1200); }''', "sendero en cola (pluma)")
R('''    bannerT -= dt; bigT -= dt;''', '''    bannerT -= dt; if (bannerT <= 0 && sayQs.length && (scene === "top" || scene === "side")) { const q = sayQs.shift() as [string, number]; say(q[0], q[1]); } bigT -= dt;''', "cola: siguiente aviso")

R('''if (scene === "top" && STAGES[stageI] === st && ov === "") say(T(LT.tk, LT.tt), 5); }, 3300);''', '''if (scene === "top" && STAGES[stageI] === st && ov === "" && !exitOpen) sayQ(T(LT.tk, LT.tt), 5); }, 3300);''', "consejo del nivel en cola (no pisa avisos)")

# ganchos de prueba extra (solo existen en depuración, dentro de window.__etsa)
R('''hl: () => (hlT > 0 ? hlB : "") };''', '''hl: () => (hlT > 0 ? hlB : ""), msg: () => ({ banner, bannerT, q: sayQs.map((q: [string, number]) => q[0]) }), mouse: () => mUsed, codexK: () => codexK, pend: () => pendLv, setPend: (n: number) => { pendLv = n; }, debug: DEBUG };''', "ganchos r51")

p.write_text(s); print("edits51 listo")
