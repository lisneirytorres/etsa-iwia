class_name CineView
extends RefCounted
## Dibujo de las cinemáticas: port de drawCine (L3363-L3409), dlgBoxCine (L3173-L3202),
## amuWornVis/doveCollarVis para c3 (L384, L401), isAfterAmuLine (L646), doveNeckPt,
## etsaChestPt y amuArcPt (L673-L687). Iwia y Etsa usan la versión v16 (iwia16On()
## es verdadero en c1, tut, c3 y b1). El cartel final de c3 ya no existe (OBS-01).
## Capas (ver LayeredCanvas): 0 = fondo (se desatura a saturation()), 1 = el resto,
## -1 = todo en un solo pase.

const W: int = 320
const H: int = 180
const C_TEXT: Color = Color("#f4ead8")
const C_HINT: Color = Color("#a89878")
const C_GO: Color = Color("#ffd27a")
const C_BOX_BG: Color = Color(16 / 255.0, 10 / 255.0, 8 / 255.0, 0.88)


## Saturación del fondo de la toma actual (1 = sin desaturar).
static func saturation(c: Cinematic) -> float:
	var sh: Dictionary = _shot(c)
	if sh.is_empty() or sh.has("card") or sh.get("bg", "") == "jea" or not sh.has("s"):
		return 1.0
	return Scenery.saturation(sh["s"] as Dictionary)


static func _shot(c: Cinematic) -> Dictionary:
	return c.shots[c.shot_i] if c.shot_i >= 0 and c.shot_i < c.shots.size() else {}


## isAfterAmuLine(): ya pasó la línea del amuleto (solo en c3).
static func after_amu_line(c: Cinematic) -> bool:
	if c.id != "c3":
		return false
	for i: int in mini(c.shot_i + 1, c.shots.size()):
		var lines: Array = c.shots[i].get("L", [])
		var last: int = c.line_i if i == c.shot_i else lines.size() - 1
		for j: int in mini(last + 1, lines.size()):
			var t: String = (lines[j] as Dictionary)["t"]
			if t.begins_with(Cinematic.AMU_LINE_PREFIX) and (i < c.shot_i or j < c.line_i):
				return true
	return false


## amuWornVis() en una cinemática.
static func amu_worn(c: Cinematic, run: RunState) -> bool:
	if c.id == "c3":
		if after_amu_line(c):
			return true
		return c.is_amu_line() and (c.amu_done or c.amu_fly >= Cinematic.AMU_END)
	return run.has_amulet()


## doveCollarVis() en una cinemática.
static func dove_collar_vis(c: Cinematic, run: RunState) -> bool:
	if c.id == "c3":
		if after_amu_line(c):
			return false
		return not (c.is_amu_line() and c.amu_fly >= Cinematic.AMU_GLOW)
	return not run.has_amulet()


## doveNeckPt(): cuello de la paloma (de donde sale el amuleto).
static func dove_neck_pt(c: Cinematic) -> Vector2:
	var sh: Dictionary = _shot(c)
	var t: float = c.shot_t + c.shot_i * 7
	var d: Array = sh.get("dove", [236, 86])
	return Vector2(Gfx.num(d[0]) - 3, Gfx.num(d[1]) + sin(t * 2) * 2 - 8)


## etsaChestPt(): pecho de Etsa (adonde llega el amuleto).
static func etsa_chest_pt(c: Cinematic) -> Vector2:
	var sh: Dictionary = _shot(c)
	var e: Array = sh.get("etsa", [86, 126, 0])
	var loc: Dictionary = Sprites.etsa_amu_local(int(Gfx.num(e[2])), false)
	return Vector2(Gfx.num(e[0]) + Gfx.num(loc["px"]), Gfx.num(e[1]) + Gfx.num(loc["py"]))


## amuArcPt(p): punto del arco del vuelo (p de 0 a 1, con suavizado).
static func amu_arc_pt(c: Cinematic, p: float) -> Vector2:
	var t: float = p * p * (3 - 2 * p)
	var a: Vector2 = dove_neck_pt(c)
	var b: Vector2 = etsa_chest_pt(c)
	var m := Vector2((a.x + b.x) / 2, minf(a.y, b.y) - 42)
	var u: float = 1 - t
	return a * (u * u) + m * (2 * u * t) + b * (t * t)


## drawCine(). s_t es el sT del .tsx; touch, touchOn.
static func draw(g: Gfx, layer: int, c: Cinematic, run: RunState, s_t: float, touch: bool) -> void:
	var sh: Dictionary = _shot(c)
	if sh.is_empty():
		return
	Sprites.amu_worn = amu_worn(c, run)
	Sprites.dove_collar = dove_collar_vis(c, run)
	Sprites.amu_flash = c.amu_flash
	Sprites.top_scene = false
	if sh.has("card"):
		if layer != 0:
			_card(g, c, sh)
		return
	var t: float = c.shot_t + c.shot_i * 7
	if layer != 1:
		if sh.get("bg", "") == "jea":
			Scenery.jea_in_cine(g, t)
		elif sh.has("s"):
			Scenery.scenery_cine(g, sh["s"] as Dictionary, t, sh)
	if layer == 0:
		return
	if sh.has("s") and sh.get("bg", "") != "jea":
		Scenery.scenery_dark(g, sh["s"] as Dictionary)
	_props(g, sh, t)
	_actors(g, c, sh, t)
	if sh.has("lab"):
		var lab: String = sh["lab"]
		Sprites.frame_box(g, 6, 6, Gfx.tw(lab, 9) + 12, 15)
		g.tx(lab, 12, 9, C_GO, 9, 0)
	var ln: Dictionary = c.current_line()
	if not ln.is_empty():
		var kh: bool = c.id == "c1" or c.id == "c3"
		var len: int = (ln["t"] as String).length()
		dlg_box_cine(
			g, ln, floori(c.line_t * 45), c.line_t * 45 >= len, kh, {"t": s_t, "touch": touch}
		)
	_amulet(g, c, sh, s_t)
	if not touch:
		g.tx("Tab: saltar", W - 4, 3, Color("#c9b48c"), 8, 2)
	if c.shot_t < 0.4:
		g.fill_style = Color(0, 0, 0, 1 - c.shot_t / 0.4)
		g.fill_rect(0, 0, W, H)


static func _card(g: Gfx, c: Cinematic, sh: Dictionary) -> void:
	g.rect(0, 0, W, H, Color.BLACK)
	var dur: float = Gfx.num(sh.get("dur", Cinematic.CARD_DEFAULT))
	g.global_alpha = clampf(minf(c.shot_t, dur - c.shot_t), 0.0, 1.0)
	g.tx(sh["card"] as String, W / 2.0, 78, C_TEXT, 14, 1)
	var i: int = 100
	while i < 220:
		g.rect(i, 100 + ((i >> 2) % 2), 2, 1, Color("#b5201c"))
		i += 4
	g.global_alpha = 1


## Guarida (bg "lair") y haz de luz (beam).
static func _props(g: Gfx, sh: Dictionary, t: float) -> void:
	if sh.get("bg", "") == "lair":
		g.fill_style = Color("#16121a")
		g.tri(0, 160, 40, 120, 90, 160)
		g.tri(170, 160, 200, 132, 230, 160)
		for i: int in 6:
			g.rect(20 + i * 30, 156, 6, 2, Color("#c8bca8"))
		if sin(t * 1.3) > 0.985:
			g.fill_style = Color(1, 1, 1, 0.35)
			g.fill_rect(0, 0, W, H)
	if sh.get("beam", false):
		var bx: float = Gfx.num((sh["dove"] as Array)[0]) if sh.has("dove") else 214.0
		g.fill_style = Gfx.rgba(255, 250, 230, 0.12 + sin(t * 2) * 0.03)
		g.tri(bx - 24, 0, bx + 26, 0, bx + 14, 150)
		g.tri(bx - 24, 0, bx - 14, 150, bx + 14, 150)


static func _actors(g: Gfx, c: Cinematic, sh: Dictionary, t: float) -> void:
	if sh.has("iw"):
		var iw: Array = sh["iw"]
		Sprites.draw_iwia16(g, Vector2(Gfx.num(iw[0]), Gfx.num(iw[1])), t)
	if sh.has("dove"):
		var d: Array = sh["dove"]
		Sprites.dove_big(g, Vector2(Gfx.num(d[0]), Gfx.num(d[1])), t, true, true)
	if not sh.has("etsa"):
		return
	var e: Array = sh["etsa"]
	var x: float = Gfx.num(e[0])
	var f: int = int(Gfx.num(e[2]))
	if sh.get("walk", false):
		x += c.shot_t * 7
		f = 1 + floori(c.shot_t * 7) % 4
	if c.id == "c1":
		# Etsa a 2x en toda la sección 1; en la 3 y en el juego, a 32 px.
		var frames: Array[Image] = PixelSpriteBuilder.etsa_frames()
		var im: Image = frames[f] if f >= 0 and f < frames.size() else frames[0]
		var sc: int = 2
		g.save()
		g.translate(Gfx.r0(x), Gfx.r0(Gfx.num(e[1])))
		g.image_region(
			im,
			Rect2(0, 0, im.get_width(), im.get_height()),
			Rect2(-11 * sc, -(im.get_height() * sc - 1), im.get_width() * sc, im.get_height() * sc)
		)
		g.restore()
	else:
		Sprites.draw_etsa(g, Vector2(x, Gfx.num(e[1])), f, false, false)


## Vuelo del amuleto con su estela y destello al llegar.
static func _amulet(g: Gfx, c: Cinematic, sh: Dictionary, s_t: float) -> void:
	if c.is_amu_line() and c.amu_fly >= 0 and c.amu_fly < Cinematic.AMU_END:
		for p: Dictionary in c.amu_trail:
			var a: float = p["a"]
			if a <= 0:
				continue
			var q: Vector2 = amu_arc_pt(c, p["p"] as float)
			g.global_alpha = maxf(0.0, a) * 0.7
			g.fill_style = Color("#ffe28a")
			g.fill_rect(Gfx.r0(q.x), Gfx.r0(q.y), 1, 1)
			g.fill_style = Color("#fff6c8")
			g.fill_rect(Gfx.r0(q.x) - 1, Gfx.r0(q.y), 1, 1)
		g.global_alpha = 1
		var glow_t: bool = c.amu_fly < Cinematic.AMU_GLOW
		var at: Vector2 = dove_neck_pt(c) if glow_t else amu_arc_pt(c, c.flight_progress())
		var glow: float = 0.85 + sin((c.shot_t + s_t) * 12) * 0.15 if glow_t else 0.7
		Sprites.draw_amulet(g, at, glow)
	if c.amu_flash > 0 and Sprites.amu_worn and sh.has("etsa"):
		var ch: Vector2 = etsa_chest_pt(c)
		var ga: float = g.global_alpha
		g.global_alpha = ga * minf(1.0, c.amu_flash * 2.5)
		g.fill_style = Color("#fff6c8")
		for p: Vector2i in [
			Vector2i(-5, 0),
			Vector2i(5, 0),
			Vector2i(0, -5),
			Vector2i(0, 5),
			Vector2i(-3, -3),
			Vector2i(3, -3),
			Vector2i(-3, 3),
			Vector2i(3, 3),
			Vector2i(-6, 1),
			Vector2i(6, -1),
			Vector2i(0, 0)
		]:
			g.fill_rect(Gfx.r0(ch.x) + p.x, Gfx.r0(ch.y) + p.y, 1, 1)
		g.global_alpha = ga


## Alto de la caja de diálogo de una línea (para pruebas y para quien la mida).
static func dlg_box_height(ln: Dictionary) -> int:
	var has_p: bool = ln["w"] != "N"
	var text_r: int = 4 + 312 - 4 - 40 - 5 if has_p else 4 + 312 - 6
	var lines: PackedStringArray = Gfx.wrap(ln["t"] as String, text_r - 12, 8)
	var text_h: int = 6 + 9 + lines.size() * 9 + 11
	return maxi(text_h, 4 + 40 + 4 if has_p else 0)


## dlgBoxCine(ln, n, full): caja única con texto, nombre y retrato. kh: mostrar la ayuda
## de teclas (c1 y c3). ctx: {"t": sT, "touch": touchOn}.
static func dlg_box_cine(
	g: Gfx, ln: Dictionary, n: int, full: bool, kh: bool, ctx: Dictionary
) -> void:
	var w_key: String = ln["w"]
	var who: Dictionary = Texts.WHO.get(w_key, Texts.WHO["N"])
	var has_p: bool = w_key != "N"
	var touch: bool = ctx.get("touch", false)
	var s_t: float = ctx.get("t", 0.0)
	var ac := Color("#ff4a2a") if who.has("tag") else Color("#b5201c")
	var pw: int = 40
	var box_x: int = 4
	var box_w: int = 312
	var pad: int = 4
	var text_r: int = box_x + box_w - pad - pw - 5 if has_p else box_x + box_w - 6
	var lines: PackedStringArray = Gfx.wrap(ln["t"] as String, text_r - 12, 8)
	var h: int = dlg_box_height(ln)
	var by: int = H - 4 - h
	_box(g, Rect2i(box_x, by, box_w, h), ac)
	var px: int = 0
	if has_p:
		px = box_x + box_w - pad - pw
		var py: int = by + ((h - pw) >> 1)
		g.rect(px - 3, by + 3, 1, h - 6, Color("#8a5a2a"))
		Sprites.portrait(g, w_key, px, py, s_t)
	var name_s: String = who["n"]
	g.tx(name_s, 10, by + 5, Gfx.css(who["c"] as String), 8, 0)
	if who.has("tag"):
		g.tx(who["tag"] as String, 12 + Gfx.tw(name_s, 8), by + 5, Color("#ff8a6a"), 8, 0)
	var rem: int = n
	for i: int in lines.size():
		g.tx(lines[i], 10, by + 14 + i * 9, C_TEXT, 8, 0, rem)
		rem -= lines[i].length() + 1
	if kh and not full:
		var s2: String = TextVariant.pick(
			"Shift »  Retroceso ◂  Tab saltar", "Saltar: omitir", touch
		)
		g.tx(s2, 10, by + h - 12, C_HINT, 8, 0)
	if full:
		var go: String = TextVariant.pick("Enter ▸", "Toca ▸", touch)
		var gx: int = px - 6 if has_p else box_x + box_w - 8
		if floori(s_t * 2.5) % 2 == 0:
			g.tx(go, gx, by + h - 13, C_GO, 9, 2)


## Marco de la caja de diálogo (igual que frameBox con fondo 0,88).
static func _box(g: Gfx, r: Rect2i, ac: Color) -> void:
	var bx: int = r.position.x
	var by: int = r.position.y
	var bw: int = r.size.x
	var h: int = r.size.y
	var edge := Color("#0a0605")
	var line := Color("#8a5a2a")
	g.rect(bx, by, bw, h, C_BOX_BG)
	g.rect(bx, by, bw, 1, edge)
	g.rect(bx, by + h - 1, bw, 1, edge)
	g.rect(bx, by, 1, h, edge)
	g.rect(bx + bw - 1, by, 1, h, edge)
	g.rect(bx + 1, by + 1, bw - 2, 1, line)
	g.rect(bx + 1, by + h - 2, bw - 2, 1, line)
	g.rect(bx + 1, by + 1, 1, h - 2, line)
	g.rect(bx + bw - 2, by + 1, 1, h - 2, line)
	var i: int = bx + 4
	while i < bx + bw - 4:
		g.rect(i, by + 2 + ((i >> 2) % 2), 2, 1, ac)
		i += 4
	if h > 24:
		i = bx + 4
		while i < bx + bw - 4:
			g.rect(i, by + h - 3 - ((i >> 2) % 2), 2, 1, ac)
			i += 4
	for c: Vector2i in [
		Vector2i(bx + 1, by + 1),
		Vector2i(bx + bw - 2, by + 1),
		Vector2i(bx + 1, by + h - 2),
		Vector2i(bx + bw - 2, by + h - 2)
	]:
		g.rect(c.x, c.y - 1, 1, 3, Color("#ffd21a"))
		g.rect(c.x - 1, c.y, 3, 1, Color("#ffd21a"))
