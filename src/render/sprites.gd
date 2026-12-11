class_name Sprites
extends RefCounted
## Sprites dibujados con Gfx (REQ-TEC-025): port de etsaAmuLocal, drawPendant, drawAmulet,
## drawEtsaCollar, drawWornCollar, drawEtsa (L319-L398), doveFrm, doveBig (L401-L422),
## frameBox, wIcon (L458-L472), portrait (L3155-L3172) e iwia16Frame, drawIwia16,
## portraitIwia16 (L1597-L1615).
## Lo que el .tsx leía del estado global (amuWornVis, doveCollarVis, amuFlash, scene, P)
## llega por las variables estáticas de abajo: quien dibuja las pone antes de cada cuadro.

const C_DARK: Color = Color("#1c0e08")
const C_HI: Color = Color("#fff6c8")
const C_GOLD: Color = Color("#e8c860")
const C_GOLD_DARK: Color = Color("#b08830")
const C_GLOW_LOW: Color = Color("#ffe28a")
const C_FRAME_BG: Color = Color(16 / 255.0, 10 / 255.0, 8 / 255.0, 0.9)
const C_FRAME_EDGE: Color = Color("#0a0605")
const C_FRAME_LINE: Color = Color("#8a5a2a")
const C_FRAME_ACC: Color = Color("#b5201c")
const C_FRAME_STAR: Color = Color("#ffd21a")
const DOVE_CYCLE: Array[int] = [0, 1, 0, 2]
## Dónde dibujaba el .tsx cada imagen respecto de los pies; es el offset por defecto del
## nodo Sprite de cada escena. Si el offset del nodo cambia, se mueve la diferencia.
const ETSA_ANCHOR: Vector2 = Vector2(-11, -31)
const DOVE_ANCHOR: Vector2 = Vector2(-16, -19)
const IWIA_ANCHOR: Vector2 = Vector2(-23, -52.5)
const DOVE_SPARKS: Array[Vector2i] = [
	Vector2i(-14, -14),
	Vector2i(12, -18),
	Vector2i(16, -4),
	Vector2i(-10, 2),
	Vector2i(4, -22),
	Vector2i(-18, -4)
]

## amuWornVis(): Etsa lleva el amuleto puesto.
static var amu_worn: bool = false
## doveCollarVis(): la paloma todavía lleva el collar.
static var dove_collar: bool = true
## amuFlash del .tsx (destello al recibir el amuleto).
static var amu_flash: float = 0.0
## scene === "top" (el collar del mapa lo dibuja drawWornCollar, no drawEtsa).
static var top_scene: bool = false
## Recorte opcional para drawEtsaCollar (g.clip() del retrato); tamaño 0 = sin recorte.
static var clip_rect: Rect2 = Rect2()


## etsaAmuLocal(f): posición del colgante relativa a los pies. `back` es el caso
## "top-down mirando hacia arriba" que el .tsx calculaba con scene y P.
static func etsa_amu_local(f: int, back: bool) -> Dictionary:
	var bob: int = 1 if f in [2, 4, 6, 8] else 0
	if f < 5:
		return {"mode": "side", "px": -4, "py": -11 + bob}
	if back:
		return {"mode": "back", "px": -1, "py": -17 + bob}
	return {"mode": "front", "px": -1, "py": -13 + bob}


static func _px(g: Gfx, o: Vector2, s: int, xy: Vector2i, c: Color) -> void:
	var x: float = o.x + xy.x * s
	var y: float = o.y + xy.y * s
	if clip_rect.size != Vector2.ZERO:
		if not clip_rect.has_point(Vector2(x, y)):
			return
	g.fill_style = c
	g.fill_rect(x, y, s, s)


## drawPendant(ax, ay, sc, glow, big).
static func draw_pendant(g: Gfx, a: Vector2, sc: int, glow: float, big: bool) -> void:
	var o := Vector2(Gfx.r0(a.x), Gfx.r0(a.y))
	var s: int = maxi(1, sc)
	if glow > 0:
		var ga: float = g.global_alpha
		g.global_alpha = ga * (0.1 + 0.25 * glow)
		g.fill_style = C_HI if glow > 0.7 else C_GLOW_LOW
		var d: Array[Vector2i] = [
			Vector2i(-2, -1), Vector2i(2, -1), Vector2i(0, -3), Vector2i(0, 2)
		]
		if big:
			d = [Vector2i(-3, -1), Vector2i(3, -1), Vector2i(0, -4), Vector2i(0, 3)]
		for q: Vector2i in d:
			g.fill_rect(o.x + q.x * s, o.y + q.y * s, s, s)
		g.global_alpha = ga
	var rows: Array = (
		[
			[0, -3, "C"],
			[-2, -2, "O"],
			[-1, -2, "G"],
			[0, -2, "H"],
			[1, -2, "G"],
			[2, -2, "O"],
			[-2, -1, "O"],
			[-1, -1, "G"],
			[0, -1, "G"],
			[1, -1, "G"],
			[2, -1, "O"],
			[-2, 0, "O"],
			[-1, 0, "G"],
			[0, 0, "G"],
			[1, 0, "G"],
			[2, 0, "O"],
			[-2, 1, "O"],
			[-1, 1, "G"],
			[0, 1, "G"],
			[1, 1, "G"],
			[2, 1, "O"],
			[-1, 2, "O"],
			[0, 2, "M"],
			[1, 2, "O"],
			[0, 3, "O"]
		]
		if big
		else [
			[0, -3, "C"],
			[-1, -2, "O"],
			[0, -2, "H"],
			[1, -2, "O"],
			[-1, -1, "O"],
			[0, -1, "G"],
			[1, -1, "O"],
			[-1, 0, "O"],
			[0, 0, "M"],
			[1, 0, "O"],
			[0, 1, "O"]
		]
	)
	var pal: Dictionary = {"O": C_DARK, "C": C_DARK, "H": C_HI, "G": C_GOLD, "M": C_GOLD_DARK}
	for r: Array in rows:
		_px(g, o, s, Vector2i(r[0] as int, r[1] as int), pal[r[2]] as Color)


static func draw_amulet(g: Gfx, a: Vector2, glow: float) -> void:
	draw_pendant(g, a, 1, glow, false)


## drawEtsaCollar(mode, px, py, sc, glow, big). big: -1 = según el modo (frente = grande).
static func draw_etsa_collar(
	g: Gfx, mode: String, p: Vector2, sc: int, glow: float, big: int = -1
) -> void:
	var o := Vector2(Gfx.r0(p.x), Gfx.r0(p.y))
	var s: int = maxi(1, sc)
	var use_big: bool = mode == "front" if big < 0 else big == 1
	var pts: Array[Vector2i] = []
	if mode == "back":
		pts = [
			Vector2i(-2, -1),
			Vector2i(-1, -1),
			Vector2i(0, -1),
			Vector2i(1, -1),
			Vector2i(2, -1),
			Vector2i(-2, 0),
			Vector2i(2, 0)
		]
		for q: Vector2i in pts:
			_px(g, o, s, q, C_DARK)
		return
	if mode == "front":
		pts = [
			Vector2i(-3, -4),
			Vector2i(3, -4),
			Vector2i(-2, -4),
			Vector2i(2, -4),
			Vector2i(-2, -3),
			Vector2i(2, -3),
			Vector2i(-1, -3),
			Vector2i(1, -3),
			Vector2i(0, -3)
		]
	else:
		pts = [
			Vector2i(-2, -6),
			Vector2i(1, -6),
			Vector2i(-2, -5),
			Vector2i(1, -5),
			Vector2i(-1, -4),
			Vector2i(0, -4)
		]
	for q: Vector2i in pts:
		_px(g, o, s, q, C_DARK)
	draw_pendant(g, p, sc, glow, use_big)


## drawWornCollar(feetX, feetY, f, flip): collar sobre Etsa en el mapa. `back` como en
## etsa_amu_local.
static func draw_worn_collar(g: Gfx, feet: Vector2, f: int, flip: bool, back: bool) -> void:
	if not amu_worn:
		return
	var a: Dictionary = etsa_amu_local(f, back)
	var gl: float = minf(1.0, amu_flash * 3) if amu_flash > 0 else 0.0
	g.save()
	g.translate(Gfx.r0(feet.x), Gfx.r0(feet.y))
	if flip:
		g.scale(-1, 1)
	_apply_look(g, PixelSpriteBuilder.look(PixelSpriteBuilder.ETSA), ETSA_ANCHOR)
	var mode: String = a["mode"]
	draw_etsa_collar(
		g, mode, Vector2(a["px"] as int, a["py"] as int), 1, 0.0 if mode == "back" else gl
	)
	g.restore()


## drawEtsa(x, y, f, flip, white): pies en (x, y).
static func draw_etsa(g: Gfx, at: Vector2, f: int, flip: bool, white: bool) -> void:
	var frames: Array[Image] = (
		PixelSpriteBuilder.etsa_white_frames() if white else PixelSpriteBuilder.etsa_frames()
	)
	var im: Image = frames[f] if f >= 0 and f < frames.size() else frames[0]
	g.save()
	g.translate(Gfx.r0(at.x), Gfx.r0(at.y))
	if flip:
		g.scale(-1, 1)
	var lk: Dictionary = PixelSpriteBuilder.look(PixelSpriteBuilder.ETSA)
	_apply_look(g, lk, ETSA_ANCHOR)
	_image(g, im, ETSA_ANCHOR, Color.WHITE if white else lk["modulate"] as Color, false)
	if amu_worn and not top_scene:
		var a: Dictionary = etsa_amu_local(f, false)
		draw_etsa_collar(g, a["mode"] as String, Vector2(a["px"] as int, a["py"] as int), 1, 0.0)
	g.restore()


## doveFrm(f): cuadro de Yápankam con o sin collar.
static func dove_frame(f: int) -> Image:
	var ims: Array[Image] = PixelSpriteBuilder.dove_frames(dove_collar)
	return ims[f] if f >= 0 and f < ims.size() else ims[0]


## doveBig(x, y, t, flip, sparks): Yápankam grande flotando, con chispas.
static func dove_big(g: Gfx, at: Vector2, t: float, flip: bool, sparks: bool) -> void:
	var f: int = DOVE_CYCLE[floori(t * 2.5) % 4]
	var x: float = Gfx.r0(at.x)
	var y: float = Gfx.r0(at.y + sin(t * 2) * 2)
	g.save()
	g.translate(x, y)
	if flip:
		g.scale(-1, 1)
	var lk: Dictionary = PixelSpriteBuilder.look(PixelSpriteBuilder.DOVE)
	_apply_look(g, lk, DOVE_ANCHOR)
	_image(g, dove_frame(f), DOVE_ANCHOR, lk["modulate"] as Color, false)
	g.restore()
	if not sparks:
		return
	for i: int in DOVE_SPARKS.size():
		var p: Vector2i = DOVE_SPARKS[i]
		var a: float = sin(t * 3 + i * 1.7)
		if a < 0.1:
			continue
		g.global_alpha = a
		var sx: float = x + (-p.x if flip else p.x)
		var sy: float = y + p.y
		g.fill_style = Color.WHITE
		g.fill_rect(sx, sy, 1, 1)
		if a > 0.7:
			g.fill_style = Color("#d8f4ff")
			g.fill_rect(sx - 1, sy, 1, 1)
			g.fill_rect(sx + 1, sy, 1, 1)
			g.fill_rect(sx, sy - 1, 1, 1)
			g.fill_rect(sx, sy + 1, 1, 1)
		g.global_alpha = 1
	for i: int in 3:
		var k: float = fmod(t * 0.6 + i / 3.0, 1.0)
		g.global_alpha = 1 - k
		g.fill_style = Color("#c8ecff")
		g.fill_rect(x + (1 if flip else -1) * (-6 + i * 7), y + 6 + Gfx.r0(k * 14), 1, 2)
	g.global_alpha = 1


## frameBox(x, y, w, h, acc): marco con zigzag y rombos.
static func frame_box(
	g: Gfx, x0: float, y0: float, w0: float, h0: float, acc: Color = C_FRAME_ACC
) -> void:
	var x: int = int(Gfx.r0(x0))
	var y: int = int(Gfx.r0(y0))
	var w: int = int(Gfx.r0(w0))
	var h: int = int(Gfx.r0(h0))
	g.rect(x, y, w, h, C_FRAME_BG)
	g.rect(x, y, w, 1, C_FRAME_EDGE)
	g.rect(x, y + h - 1, w, 1, C_FRAME_EDGE)
	g.rect(x, y, 1, h, C_FRAME_EDGE)
	g.rect(x + w - 1, y, 1, h, C_FRAME_EDGE)
	g.rect(x + 1, y + 1, w - 2, 1, C_FRAME_LINE)
	g.rect(x + 1, y + h - 2, w - 2, 1, C_FRAME_LINE)
	g.rect(x + 1, y + 1, 1, h - 2, C_FRAME_LINE)
	g.rect(x + w - 2, y + 1, 1, h - 2, C_FRAME_LINE)
	var i: int = x + 4
	while i < x + w - 4:
		g.rect(i, y + 2 + ((i >> 2) % 2), 2, 1, acc)
		if h > 24:
			g.rect(i, y + h - 3 - ((i >> 2) % 2), 2, 1, acc)
		i += 4
	for c: Vector2i in [
		Vector2i(x + 1, y + 1),
		Vector2i(x + w - 2, y + 1),
		Vector2i(x + 1, y + h - 2),
		Vector2i(x + w - 2, y + h - 2)
	]:
		g.rect(c.x, c.y - 1, 1, 3, C_FRAME_STAR)
		g.rect(c.x - 1, c.y, 3, 1, C_FRAME_STAR)


## wIcon(w, x, y): icono del arma (0 cerbatana, 1 Nanki).
static func w_icon(g: Gfx, w: int, x: float, y: float) -> void:
	if w == 0:
		g.rect(x - 7, y, 14, 2, Color("#6a4426"))
		g.rect(x - 7, y, 3, 2, Color("#3a2414"))
		g.rect(x + 6, y - 1, 2, 4, Color("#c9b48c"))
		return
	g.save()
	g.translate(x, y)
	g.rotate(-0.7)
	g.rect(-8, 0, 15, 2, Color("#7a4a24"))
	g.rect(7, -1, 4, 4, Color("#d8d0c0"))
	g.rect(-6, 2, 2, 3, Color("#e8262b"))
	g.rect(-4, 2, 2, 3, Color("#2a74e8"))
	g.restore()


## portrait(k, x, y): retrato de 40 x 40. s_t es el sT del .tsx. En las etapas que se
## portan (c1, tut, c3, b1) Iwia siempre usa el retrato v16 (iwia16On()).
static func portrait(g: Gfx, k: String, x: float, y: float, s_t: float) -> void:
	g.rect(x, y, 40, 40, Color("#0e0a08"))
	match k:
		"E":
			g.image_region(
				PixelSpriteBuilder.etsa_frames()[5],
				Rect2(2, 0, 19, 19),
				Rect2(x + 1, y + 1, 38, 38)
			)
			if amu_worn:
				clip_rect = Rect2(x, y, 40, 40)
				draw_etsa_collar(g, "front", Vector2(x + 1 + 16, y + 1 + 34), 2, 0.0, 0)
				clip_rect = Rect2()
		"I", "IE":
			portrait_iwia16(g, x, y)
		"Y", "Q":
			var f: int = DOVE_CYCLE[floori(s_t * 2.5) % 4]
			g.image_region(dove_frame(f), Rect2(9, 3, 19, 19), Rect2(x + 1, y + 1, 38, 38))
		"G":
			BirdsDraw.bird(g, Vector2(x + 18, y + 26), "garza", 0.0, false, 3.0)
		"A":
			g.fill_style = Gfx.rgba(90, 232, 208, 0.3 + sin(s_t * 2) * 0.1)
			g.ell(x + 20, y + 20, 15, 18)
			g.rect(x + 12, y + 10, 16, 20, Color("#1a3a38"))
			g.rect(x + 14, y + 16, 4, 2, Color("#5ae8d0"))
			g.rect(x + 22, y + 16, 4, 2, Color("#5ae8d0"))
			for i: int in 4:
				g.rect(
					x + 13 + i * 4,
					y + 24 + (i % 2),
					3,
					1,
					Color("#b5201c") if i % 2 else Color("#ffd21a")
				)
		"J":
			_portrait_corteza(g, x, y, s_t)


## portraitCorteza(x, y) (L3752, REQ-UI-014): cabeza de camaleón de corteza oscura con
## lianas, musgo y el ojo de torreta amarillo que pulsa (paleta de drawCorteza).
static func _portrait_corteza(g: Gfx, x: float, y: float, s_t: float) -> void:
	var b := Color("#6a4424")
	var d := Color("#3e2614")
	var hh := Color("#8a6038")
	var k := Color("#24140a")
	var g1 := Color("#4a8a30")
	var g2 := Color("#7ac04a")
	var poly := func(pts: Array[int], c: Color) -> void:
		var pv := PackedVector2Array()
		for i: int in range(0, pts.size(), 2):
			pv.append(Vector2(x + pts[i], y + pts[i + 1]))
		g.fill_style = c
		g.fill_poly(pv)
	# Cuello y lomo.
	poly.call([22, 40, 25, 29, 40, 25, 40, 40] as Array[int], k)
	poly.call([24, 40, 26, 30, 40, 27, 40, 40] as Array[int], b)
	for q: int in [28, 33, 38]:
		g.rect(x + q, y + 29, 1, 9, d)
	# Casco (cresta) que sube hacia atrás.
	poly.call([11, 17, 29, 3, 37, 21, 24, 22] as Array[int], k)
	poly.call([13, 17, 29, 5, 35, 20, 24, 21] as Array[int], hh)
	for i: int in 4:
		g.rect(x + 17 + i * 4, y + 13 - i * 2, 1, 6 + i, d)
	# Cabeza con el hocico redondeado hacia la izquierda.
	poly.call([2, 23, 7, 15, 25, 13, 36, 21, 34, 32, 20, 35, 5, 30] as Array[int], k)
	poly.call([3, 23, 8, 16, 25, 14, 35, 22, 33, 31, 20, 34, 6, 29] as Array[int], b)
	g.rect(x + 8, y + 16, 16, 2, hh)
	for q: Vector3i in [
		Vector3i(22, 19, 7),
		Vector3i(27, 22, 6),
		Vector3i(31, 24, 5),
		Vector3i(11, 29, 3),
		Vector3i(17, 30, 3)
	]:
		g.rect(x + q.x, y + q.y, 1, q.z, d)
	g.rect(x + 4, y + 26, 19, 2, k)
	for i: int in 6:
		g.rect(x + 6 + i * 3, y + 26, 1, 1, Color("#f4ead8"))
	g.rect(x + 4, y + 22, 1, 1, k)
	for r: Array in [
		[15, 10, 8, 2, g1],
		[20, 7, 6, 1, g2],
		[26, 5, 4, 2, g1],
		[8, 15, 6, 2, g1],
		[10, 14, 3, 1, g2],
		[30, 20, 1, 15, g1],
		[29, 26, 3, 2, g2],
		[31, 33, 2, 2, g1],
		[24, 31, 8, 2, g1],
		[26, 30, 4, 1, g2],
		[6, 30, 1, 7, g1],
		[5, 35, 3, 2, g2]
	]:
		g.rect(x + (r[0] as int), y + (r[1] as int), r[2] as int, r[3] as int, r[4] as Color)
	# Ojo: halo amarillo de alfa 0,3 ± 0,12 a 3 rad/s.
	g.fill_style = Gfx.rgba(255, 210, 26, 0.3 + sin(s_t * 3) * 0.12)
	g.ell(x + 15, y + 21, 8, 8)
	for e: Array in [[6.0, k], [5.0, d], [3.2, Color("#ffd21a")]]:
		g.fill_style = e[1] as Color
		g.ell(x + 15, y + 21, e[0] as float, e[0] as float)
	g.rect(x + 14, y + 19, 2, 4, k)
	g.rect(x + 16, y + 19, 1, 1, Color("#fff6a0"))


## iwia16Frame(anim, t): idle a 1,8 cuadros/s, walk a 7.
static func iwia16_frame(anim: String, t: float) -> Image:
	var fr: Array[Image] = PixelSpriteBuilder.iwia16_frames(anim)
	return fr[floori(t * (7.0 if anim == "walk" else 1.8)) % fr.size()]


## drawIwia16(x, y, t, anim): Iwia v16 con los pies en (x, y); a 2x con la escala por
## defecto de su nodo Sprite.
static func draw_iwia16(g: Gfx, at: Vector2, t: float, anim: String = "idle") -> void:
	var lk: Dictionary = PixelSpriteBuilder.look(PixelSpriteBuilder.IWIA)
	g.save()
	g.translate(Gfx.r0(at.x), Gfx.r0(at.y))
	_apply_look(g, lk, IWIA_ANCHOR)
	_image(g, iwia16_frame(anim, t), IWIA_ANCHOR, lk["modulate"] as Color, true)
	g.restore()


## Aplica el nodo Sprite de un personaje sobre los pies: position, scale y lo que su
## offset se aparta de `anchor`. Con los valores por defecto no cambia nada.
static func _apply_look(g: Gfx, lk: Dictionary, anchor: Vector2) -> void:
	var p: Vector2 = lk["position"]
	var s: Vector2 = lk["scale"]
	var d: Vector2 = (lk["offset"] as Vector2) - anchor
	if p != Vector2.ZERO:
		g.translate(p.x, p.y)
	if s != Vector2.ONE:
		g.scale(s.x, s.y)
	if d != Vector2.ZERO:
		g.translate(d.x, d.y)


## Imagen entera en `at`; teñida si `mod` no es blanco. `region` usa image_region como
## el .tsx en los dibujos escalados.
static func _image(g: Gfx, img: Image, at: Vector2, mod: Color, region: bool) -> void:
	var size: Vector2 = Vector2(img.get_size())
	if mod != Color.WHITE:
		g.image_tinted(img, Rect2(at, size), mod)
	elif region:
		g.image_region(img, Rect2(Vector2.ZERO, size), Rect2(at, size))
	else:
		g.image(img, at.x, at.y)


## portraitIwia16(x, y): cabeza de 20 x 20 a 2x.
static func portrait_iwia16(g: Gfx, x: float, y: float) -> void:
	g.image_region(iwia16_frame("idle", 0.0), Rect2(13, 3, 20, 20), Rect2(x, y, 40, 40))
