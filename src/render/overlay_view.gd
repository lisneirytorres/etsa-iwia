class_name OverlayView
extends RefCounted
## Capas sobre la vista desde arriba (drawOverlays L4115): diálogo, códice, mejora,
## pausa, Mis aves y derrota.

const W: int = Gfx.W
const H: int = Gfx.H
const C_KEY: Color = Color("#ffd27a")
const C_TEXT: Color = Color("#f4ead8")
const C_SOFT: Color = Color("#a89878")
const C_TEAL: Color = Color("#5ae8d0")
const DOVE_CYCLE: Array[int] = [0, 1, 0, 2]


static func draw(g: Gfx, flow: GameFlow, touch: bool) -> void:
	match flow.overlay:
		"dialog":
			g.btns.clear()
			if flow.dialog != null:
				_dialog(g, flow, touch)
		"codex":
			_codex(g, flow, touch)
		"lvlup":
			g.btns.clear()
			_level_up(g, flow, touch)
		"pause":
			g.btns.clear()
			_pause(g, flow, touch)
		"aves":
			g.btns.clear()
			_birds(g, flow, touch)
		"dead":
			g.rect(0, 0, W, H, Gfx.rgba(20, 0, 0, 0.65))
			g.tx("ETSA CAYÓ", W / 2.0, 60, Color("#ff6a4a"), 16, 1)
			g.tx(
				TextVariant.pick(
					"Enter: reintentar desde el inicio de esta etapa",
					"Toca para reintentar desde el inicio de esta etapa",
					touch
				),
				W / 2.0,
				92,
				C_TEXT,
				9,
				1
			)
			if not touch:
				g.tx("Esc: volver al título", W / 2.0, 106, C_SOFT, 8, 1)


## dlgBox(ln, n, sel, full): caja ancha abajo; retrato de 48 x 48 a la derecha con el
## nombre debajo y la etiqueta encima; opciones "▸ 1. …" como botones.
static func _dialog(g: Gfx, flow: GameFlow, touch: bool) -> void:
	var d: Dialogo = flow.dialog
	var ln: Dictionary = d.line()
	var full: bool = d.full()
	var w_key: String = ln["w"]
	var who: Dictionary = Texts.WHO.get(w_key, Texts.WHO["N"])
	var tag: String = who.get("tag", "")
	var name: String = who["n"]
	var name_c := Color(who["c"] as String)
	var ac := Color("#ff4a2a") if tag != "" else Color("#b5201c")
	var tr: float = 316
	if w_key != "N":
		var px: float = 268
		var nw: float = maxf(48, Gfx.tw(name, 8) + 10)
		var nx: float = 316 - nw
		Sprites.frame_box(g, px, 96, 48, 48, ac)
		Sprites.portrait(g, w_key, px + 4, 100, flow.s_t)
		Sprites.frame_box(g, nx, 145, nw, 15, Color("#ff4a2a") if tag != "" else Color("#ffd21a"))
		g.tx(name, nx + nw / 2, 147, name_c, 8, 1)
		if tag != "":
			var tg: float = Gfx.tw(tag, 8) + 10
			Sprites.frame_box(g, 316 - tg, 83, tg, 12, Color("#ff4a2a"))
			g.tx(tag, 316 - tg / 2, 85, Color("#ff8a6a"), 8, 1)
		tr = minf(px, nx) - 3
	else:
		Sprites.frame_box(g, 4, 112, Gfx.tw(name, 8) + 10, 13, Color("#ffd21a"))
		g.tx(name, 9, 115, name_c, 8, 0)
	Sprites.frame_box(g, 4, 124, tr - 4, 52, ac)
	var lx: float = 11
	var lines: PackedStringArray = Gfx.wrap(ln["t"] as String, int(tr - lx - 8), 9)
	var rem: int = d.chars()
	for i: int in lines.size():
		g.tx(lines[i], lx, 131 + i * 10, C_TEXT, 9, 0, rem)
		rem -= lines[i].length() + 1
	var ch: Array = d.choices()
	if not ch.is_empty() and full:
		for i: int in ch.size():
			var yy: float = 131 + lines.size() * 10 + i * 9
			var on: bool = i == d.sel
			var s: String = ("▸ " if on else "  ") + str(i + 1) + ". " + (ch[i] as String)
			g.tx(s, lx, yy, C_KEY if on else Color("#c9b48c"), 8, 0)
			g.button(lx, yy, tr - lx - 6, 9, i)
	if not flow.run.flags.has("kh") and not full:
		var hs: String = TextVariant.pick(
			"Shift »  Retroceso ◂  Tab saltar", "Toca para avanzar", touch
		)
		g.rect(10, 168, Gfx.tw(hs, 8) + 6, 8, Gfx.rgba(16, 10, 8, 0.95))
		g.tx(hs, 13, 168, C_SOFT, 8, 0)
	if ch.is_empty() and full and floori(flow.s_t * 2.5) % 2 == 0:
		g.tx(TextVariant.pick("Enter ▸", "Toca ▸", touch), tr - 4, 166, C_KEY, 9, 2)


static func _codex(g: Gfx, flow: GameFlow, touch: bool) -> void:
	var k: String = flow.codex_k
	var c: Dictionary = Texts.CODEX[k]
	g.rect(0, 0, W, H, Gfx.rgba(0, 0, 0, 0.55))
	Sprites.frame_box(g, 20, 14, 280, 152, Color("#ffd21a"))
	g.tx("Códice: " + (c["t"] as String), W / 2.0, 20, C_KEY, 10, 1)
	var y: float = 38
	for s: String in Gfx.wrap(c["d"] as String, 260, 9):
		g.tx(s, 30, y, C_TEXT, 9, 0)
		y += 11
	y += 5
	var guide: String = c["g"]
	if touch and Texts.CODEXT.has(k):
		guide = Texts.CODEXT[k]
	for s: String in Gfx.wrap(guide, 260, 8):
		g.tx(s, 30, y, Color("#a8e8d0"), 8, 0)
		y += 10
	g.tx(pie_codice(k), W / 2.0, 142, C_SOFT, 8, 1)
	g.tx(
		TextVariant.pick("Enter para continuar", "Toca para continuar", touch),
		W / 2.0,
		153,
		C_KEY,
		8,
		1
	)


static func _level_up(g: Gfx, flow: GameFlow, touch: bool) -> void:
	g.rect(0, 0, W, H, Gfx.rgba(0, 0, 0, 0.6))
	var hint: String = TextVariant.pick("(1, 2, 3 o clic)", "(toca una)", touch)
	g.tx("¡Nivel %d! Elige una mejora %s" % [flow.run.level, hint], W / 2.0, 34, C_KEY, 10, 1)
	var opts: Array[String] = flow.progression.options
	for i: int in opts.size():
		var p: Dictionary = Perks.LIST[0]
		for q: Dictionary in Perks.LIST:
			if q["id"] == opts[i]:
				p = q
		var x: float = 14 + i * 100
		Sprites.frame_box(g, x, 54, 92, 70, Color("#5ae8f0"))
		g.tx("[%d]" % (i + 1), x + 46, 58, C_KEY, 8, 1)
		var ln: PackedStringArray = Gfx.wrap(p["n"] as String, 82, 9)
		for j: int in ln.size():
			g.tx(ln[j], x + 46, 72 + j * 11, C_TEXT, 9, 1)
		var dl: PackedStringArray = Gfx.wrap(p["d"] as String, 82, 8)
		for j: int in dl.size():
			g.tx(dl[j], x + 46, 96 + j * 9, Color("#a8c8b0"), 8, 1)
		g.button(x, 54, 92, 70, i)


static func _pause(g: Gfx, flow: GameFlow, touch: bool) -> void:
	g.rect(0, 0, W, H, Gfx.rgba(0, 0, 0, 0.65))
	Sprites.frame_box(g, 14, 8, 292, 164)
	g.tx("PAUSA", W / 2.0, 12, C_KEY, 11, 1)
	var sid: String = Stages.LIST[flow.stage_index]["id"]
	MenuView.draw_help(
		g,
		Texts.HELPT if touch else Texts.HELP,
		{"info": false, "stage_id": sid, "x0": 18, "x1": 302, "y": 23, "lh": 8}
	)
	var labels: Array[String] = [
		"Seguir", "Reiniciar", "Pantalla", "Sonido: no" if flow.muted else "Sonido: sí", "Título"
	]
	for i: int in labels.size():
		var x: float = 22 + i * 57
		Sprites.frame_box(g, x, 128, 54, 14)
		g.tx(labels[i], x + 27, 130, C_KEY if i == flow.menu_sel else Color("#e8dcc0"), 8, 1)
		g.button(x, 128, 54, 14, i)
	var bx: float = W / 2.0 - 34
	Sprites.frame_box(g, bx, 145, 68, 14, C_TEAL)
	g.tx(
		"Mis aves %d/10" % BirdSystem.count(flow.run),
		W / 2.0,
		147,
		C_KEY if flow.menu_sel == GameFlow.PAUSE_AVES else Color("#e8dcc0"),
		8,
		1
	)
	g.button(bx, 145, 68, 14, GameFlow.PAUSE_AVES)
	var name: String = Stages.LIST[flow.stage_index]["n"]
	g.tx(
		"Etapa: %s%s" % [name, TextVariant.pick(" · flechas y Enter", "", touch)],
		W / 2.0,
		162,
		C_SOFT,
		8,
		1
	)


static func _birds(g: Gfx, flow: GameFlow, touch: bool) -> void:
	var run: RunState = flow.run
	var t: float = flow.s_t
	var pg: int = flow.av_page
	g.rect(0, 0, W, H, Gfx.rgba(0, 0, 0, 0.7))
	Sprites.frame_box(g, 8, 4, 304, 172, C_TEAL)
	g.tx("MIS AVES", 18, 9, C_KEY, 10, 0)
	g.tx("Aves %d/10" % BirdSystem.count(run), W / 2.0 + 10, 10, Color("#a8e8b0"), 9, 1)
	g.tx("Pág. %d/2" % (pg + 1), 302, 10, C_SOFT, 8, 2)
	var list: Array[String] = ["paloma"]
	for sp: String in Birds.SPL:
		list.append(sp)
	var page: Array[String] = list.slice(pg * 5, pg * 5 + 5)
	for i: int in page.size():
		_bird_row(g, page[i], i, t, run, touch)
	g.button(14, 155, 40, 15, 1)
	g.button(W / 2.0 - 34, 155, 68, 15, 0)
	g.button(266, 155, 40, 15, 2)
	Sprites.frame_box(g, 14, 155, 40, 15, Color("#4a4038") if pg == 0 else C_TEAL)
	g.tx("◂ Ant.", 34, 158, Color("#6a6058") if pg == 0 else Color("#e8dcc0"), 8, 1)
	Sprites.frame_box(g, W / 2.0 - 34, 155, 68, 15, C_KEY)
	g.tx("Volver", W / 2.0, 158, C_KEY, 8, 1)
	Sprites.frame_box(g, 266, 155, 40, 15, Color("#4a4038") if pg == 1 else C_TEAL)
	g.tx("Sig. ▸", 286, 158, Color("#6a6058") if pg == 1 else Color("#e8dcc0"), 8, 1)
	if not touch:
		g.tx("←/→ página · Enter o Esc: volver", W / 2.0, 146, C_SOFT, 8, 1)


static func _bird_row(g: Gfx, k: String, i: int, t: float, run: RunState, touch: bool) -> void:
	var y: float = 25 + i * 24
	var got: bool = run.has_amulet() if k == "paloma" else run.has_bird(k)
	g.rect(14, y - 2, 292, 23, Gfx.rgba(255, 255, 255, 0.04 if i % 2 == 1 else 0.08))
	if got:
		if k == "paloma":
			var fr: Image = Sprites.dove_frame(DOVE_CYCLE[floori(t * 2.5) % 4])
			g.image_region(fr, Rect2(9, 1, 20, 20), Rect2(20, y, 20, 20))
		else:
			BirdsDraw.bird(g, Vector2(30, y + 10), k, t * 6 + i, false, 1)
	else:
		BirdsDraw.bird_sil(g, Vector2(30, y + 10), k)
		g.tx("?", 30, y + 3, Color("#c9b48c"), 8, 1)
		g.tx("???", 46, y, Color("#8a7a68"), 9, 0)
		var why: String = (
			"Sigue la historia para conocerla"
			if k == "paloma"
			else "Sopla su pluma para rescatarla"
		)
		g.tx(why, 46, y + 11, Color("#6a6058"), 8, 0)
		return
	if k == "paloma":
		g.tx("Yápankam, la paloma", 46, y, Color("#f4f4f4"), 9, 0)
		g.tx("Llamadas a Yápankam: %d de 3" % run.dove, 46, y + 11, Color("#a8e8f0"), 8, 0)
		return
	var a: Dictionary = Birds.AB[k]
	var d: String = (
		"Dash desbloqueado: botón Dash" if touch and k == "ermitano" else a["d"] as String
	)
	var ab: String = a["a"]
	g.tx(a["n"] as String, 46, y, C_KEY, 9, 0)
	g.tx(d if d.find(ab) == 0 else ab + ": " + d, 46, y + 11, Color("#a8e8b0"), 8, 0)


## Pie del códice según su clave, en cualquier etapa (REQ-UI-016 y 023, PEND-07 cerrado).
static func pie_codice(k: String) -> String:
	if k in ["corteza", "cueva", "cascada", "aves"]:
		return "Creado para el juego."
	return "Basado en relatos de la tradición shuar."
