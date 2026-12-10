class_name MenuView
extends RefCounted
## Pantallas de menú: port de drawTitle, drawSelect, helpRows, drawHelpCol, drawHelp,
## drawInfo (L3245-L3312) y drawCredits (L3479-L3485).
## Capas como en CineView: 0 = fondo (escenario), 1 = el resto, -1 = todo.

const W: int = 320
const H: int = 180
const C_GOLD: Color = Color("#ffd27a")
const C_TEXT: Color = Color("#e8dcc0")
const C_TEXT2: Color = Color("#f4ead8")
const C_HINT: Color = Color("#a89878")
const C_SUB: Color = Color("#c9b48c")
const C_GREY: Color = Color("#6a6258")
## SC(0.9, 0.1, 6, 1, false, 1, false) del título.
const TITLE_SC: Dictionary = {
	"sat": 0.9, "dark": 0.1, "birds": 6, "huts": 1, "fire": false, "sky": 1, "ruin": false
}
## SC(1, 0.35, 12, 2, false, 2, false) de los créditos.
const CREDITS_SC: Dictionary = {
	"sat": 1, "dark": 0.35, "birds": 12, "huts": 2, "fire": false, "sky": 2, "ruin": false
}


## Saturación del fondo de la escena del flujo (1 = sin desaturar).
static func saturation(flow: GameFlow) -> float:
	if flow.scene == "title":
		return Scenery.saturation(TITLE_SC)
	if flow.scene == "credits":
		return Scenery.saturation(CREDITS_SC)
	return 1.0


## drawTitle(). Devuelve los botones [{x, y, w, h, id}] para el toque y el mouse.
static func draw_title(g: Gfx, layer: int, flow: GameFlow, touch: bool) -> Array[Dictionary]:
	var btns: Array[Dictionary] = []
	if layer != 1:
		Scenery.scenery(g, TITLE_SC, flow.s_t)
	if layer == 0:
		return btns
	Scenery.scenery_dark(g, TITLE_SC)
	g.rect(0, 0, W, H, Color(0, 0, 0, 0.25))
	g.tx("ETSA", W / 2.0, 16, C_GOLD, 30, 1)
	g.tx("y el demonio Iwia", W / 2.0, 50, C_TEXT2, 12, 1)
	var i: int = 70
	while i < 250:
		g.rect(i, 68 + ((i >> 2) % 2), 2, 1, Color("#b5201c") if i % 8 else Color("#ffd21a"))
		i += 4
	Sprites.frame_box(g, 78, 76, 164, 62)
	var opts: Array[String] = flow.title_options()
	for k: int in opts.size():
		var sel: bool = k == flow.menu_sel
		g.tx(("▸ " if sel else "") + opts[k], W / 2.0, 82 + k * 13, C_GOLD if sel else C_TEXT, 9, 1)
		btns.append({"x": 80, "y": 80 + k * 13, "w": 160, "h": 13, "id": k})
	g.tx("Equipo Pluma viva · ESPOL PyWeekend", W / 2.0, 142, C_SUB, 8, 1)
	g.tx(
		TextVariant.pick("Flechas/W/S y Enter, o clic · M: sonido", "Toca una opción", touch),
		W / 2.0,
		152,
		C_HINT,
		8,
		1
	)
	return btns


## drawSelect(). max_playable: índice de la última etapa jugable (las de después se ven en
## gris, iteración 17); -1 = todas normales.
static func draw_select(
	g: Gfx, flow: GameFlow, touch: bool, max_playable: int = -1
) -> Array[Dictionary]:
	var btns: Array[Dictionary] = []
	g.rect(0, 0, W, H, Color("#0e0a08"))
	Sprites.frame_box(g, 4, 2, 312, 176)
	g.tx("Elegir sección (prueba del equipo)", W / 2.0, 6, C_GOLD, 9, 1)
	for i: int in Stages.LIST.size():
		var y: int = 20 + i * 11
		var sel: bool = i == flow.menu_sel
		if sel:
			g.rect(10, y - 1, 300, 11, Color(181 / 255.0, 32 / 255.0, 28 / 255.0, 0.4))
		var col: Color = C_GOLD if sel else C_TEXT
		if max_playable >= 0 and i > max_playable:
			col = C_GREY
		g.tx((Stages.LIST[i] as Dictionary)["n"] as String, 16, y, col, 8, 0)
		btns.append({"x": 10, "y": y - 1, "w": 300, "h": 11, "id": i})
	g.tx(
		TextVariant.pick(
			"Enter: jugar desde ahí (con progreso simulado) · Esc: volver",
			"Toca una sección para jugarla (con progreso simulado)",
			touch
		),
		W / 2.0,
		166,
		C_HINT,
		8,
		1
	)
	return btns


## helpRows(sec, info): filas de una sección de ayuda; las de "only" se marcan en info o se
## muestran solo en su etapa.
static func help_rows(sec: Dictionary, info: bool, stage_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r: Dictionary in sec["rows"] as Array:
		if not r.has("only"):
			out.append(r)
		elif info:
			out.append({"k": r["k"], "a": (r["a"] as String) + " (solo en 4.1)"})
		elif r["only"] == stage_id:
			out.append(r)
	return out


## drawHelpCol(rows, x, y, cw, lh): devuelve la y siguiente.
static func draw_help_col(g: Gfx, rows: Array[Dictionary], at: Vector2, cw: int, lh: int) -> float:
	var kw: int = 0
	var max_a: int = 0
	for r: Dictionary in rows:
		kw = maxi(kw, Gfx.tw(r["k"] as String, 8))
		max_a = maxi(max_a, Gfx.tw(r["a"] as String, 8))
	kw = mini(kw, maxi(0, cw - 5 - max_a))
	var y: float = at.y
	for r: Dictionary in rows:
		var k: String = r["k"]
		g.tx(k, at.x, y, C_GOLD, 8, 0)
		g.tx(r["a"] as String, at.x + maxi(kw, Gfx.tw(k, 8)) + 5, y, C_TEXT2, 8, 0)
		y += lh
	return y


## drawHelp(secs, info, x0, x1, y, lh). opts: {"info", "stage_id", "x0", "x1", "y", "lh"}.
static func draw_help(g: Gfx, secs: Array, opts: Dictionary) -> void:
	var info: bool = opts.get("info", false)
	var sid: String = opts.get("stage_id", "")
	var x0: int = opts["x0"]
	var x1: int = opts["x1"]
	var y: float = opts["y"]
	var lh: int = opts["lh"]
	var mid: int = (x0 + x1) >> 1
	var col0: int = x0
	var col1: int = mid + 3
	var w0: int = mid - 3 - col0
	var w1: int = x1 - col1
	var s0: Dictionary = secs[0]
	var s1: Dictionary = secs[1]
	var s2: Dictionary = secs[2]
	g.tx(s0["t"] as String, col0, y, C_GOLD, 8, 0)
	g.tx(s1["t"] as String, col1, y, C_GOLD, 8, 0)
	y += lh
	var y_l: float = draw_help_col(g, help_rows(s0, info, sid), Vector2(col0, y), w0, lh)
	var y_r: float = draw_help_col(g, help_rows(s1, info, sid), Vector2(col1, y), w1, lh)
	y = maxf(y_l, y_r) + (5 if info else 3)
	var drows: Array[Dictionary] = help_rows(s2, info, sid)
	g.tx(s2["t"] as String, col0, y, C_GOLD, 8, 0)
	y += lh
	var half: int = ceili(drows.size() / 2.0)
	draw_help_col(g, drows.slice(0, half), Vector2(col0, y), w0, lh)
	draw_help_col(g, drows.slice(half), Vector2(col1, y), w1, lh)


## drawInfo(): página 0 controles, página 1 leyenda.
static func draw_info(g: Gfx, flow: GameFlow, touch: bool) -> void:
	g.rect(0, 0, W, H, Color("#0e0a08"))
	Sprites.frame_box(g, 4, 4, 312, 172)
	if flow.info_page == 0:
		var title: String = (
			Texts.INFOT[0] as String if touch else (Texts.INFO[0] as Array)[0] as String
		)
		g.tx(title, W / 2.0, 10, C_GOLD, 9, 1)
		draw_help(
			g,
			Texts.HELPT if touch else Texts.HELP,
			{"info": true, "x0": 12, "x1": 308, "y": 26, "lh": 10}
		)
	else:
		var p: Array = Texts.INFO[flow.info_page]
		for i: int in p.size():
			g.tx(
				p[i] as String,
				14.0 if i else W / 2.0,
				10 + i * 13,
				C_TEXT if i else C_GOLD,
				8 if i else 9,
				0 if i else 1
			)
	g.tx(
		TextVariant.pick("Enter o Esc: volver", "Toca para volver", touch),
		W / 2.0,
		162,
		C_HINT,
		8,
		1
	)


## "Próximamente": la entrega llega hasta la 4.1 y "Continuar" trae aquí en vez de a la 4.2.
static func draw_soon(g: Gfx, touch: bool) -> void:
	g.rect(0, 0, W, H, Color("#0e0a08"))
	Sprites.frame_box(g, 4, 4, 312, 172)
	g.tx("Próximamente", W / 2.0, 44, C_GOLD, 9, 1)
	g.tx(
		(Stages.LIST[GameFlow.SELECTABLE_STAGES] as Dictionary)["n"] as String,
		W / 2.0,
		64,
		C_TEXT2,
		8,
		1
	)
	g.tx("llegará en la próxima entrega.", W / 2.0, 78, C_TEXT, 8, 1)
	g.tx("¡Gracias por jugar!", W / 2.0, 104, C_SUB, 8, 1)
	g.tx(
		TextVariant.pick("Enter: volver al título", "Toca para volver al título", touch),
		W / 2.0,
		162,
		C_HINT,
		8,
		1
	)


## fmt(t): m:ss.
static func fmt(t: float) -> String:
	var s: int = floori(t)
	return "%d:%02d" % [s / 60, s % 60]


## drawCredits(): créditos que suben a 30 px/s sobre el escenario.
static func draw_credits(g: Gfx, layer: int, flow: GameFlow, touch: bool) -> void:
	if layer != 1:
		Scenery.scenery(g, CREDITS_SC, flow.s_t)
	if layer == 0:
		return
	Scenery.scenery_dark(g, CREDITS_SC)
	g.rect(0, 0, W, H, Color(0, 0, 0, 0.45))
	var y0: float = H - flow.s_t * 30
	var cr: Array = Texts.CREDITS
	for i: int in cr.size():
		var s: String = cr[i]
		var y: float = y0 + i * 12
		if y > -12 and y < H:
			var head: bool = i == 0 or s == s.to_upper()
			g.tx(s, W / 2.0, y, C_GOLD if head else C_TEXT2, 12 if i == 0 else 8, 1)
	var end_y: float = y0 + cr.size() * 12 + 10
	if end_y < H:
		var r: RunState = flow.run
		g.tx(
			(
				"Tu tiempo: %s · Aves rescatadas: %d/10 · Nivel %d"
				% [fmt(r.time), BirdSystem.count(r), r.level]
			),
			W / 2.0,
			maxf(70.0, end_y),
			Color("#a8e8b0"),
			8,
			1
		)
	g.rect(W - 104, 0, 104, 13, Color(0, 0, 0, 0.7))
	g.tx(
		TextVariant.pick("Enter: volver al título", "Toca: volver al título", touch),
		W - 4,
		3,
		C_HINT,
		8,
		2
	)
