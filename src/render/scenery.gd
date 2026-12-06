class_name Scenery
extends RefCounted
## Escenarios: port de jea, sceneryTrees, sceneryFx, scenery, jeaIn (L1526-L1583) y de
## cineTree, jeaInCine, sceneryCine (L3313-L3361).
## El .tsx desaturaba con globalCompositeOperation "saturation" dentro de sceneryFx. Aquí
## eso lo hace LayeredCanvas: el escenario se pinta en la capa de atrás, se desatura a
## saturation(o) y lo que sigue (scenery_dark() y personajes) va en la capa de adelante.
## o = SC(...) como Dictionary: sat, dark, birds, huts, fire, sky, ruin.

const W: int = 320
const H: int = 180
const SKIES: Array = [
	["#07070f", "#3a0e10"], ["#24304a", "#e8945a"], ["#5aa8c8", "#d8ecc0"], ["#0e0e16", "#3a2838"]
]
const C_FIRE_WASH: Color = Color(1.0, 90 / 255.0, 20 / 255.0, 0.16)
const GROUND_Y: int = 126


static func _i(o: Dictionary, k: String) -> int:
	return int(Gfx.num(o.get(k, 0)))


static func _f(o: Dictionary, k: String) -> float:
	return Gfx.num(o.get(k, 0.0))


static func _b(o: Dictionary, k: String) -> bool:
	return o.get(k, false) == true


## Saturación que pide el escenario (1 = sin cambio).
static func saturation(o: Dictionary) -> float:
	return _f(o, "sat") if o.has("sat") else 1.0


## Parte final de sceneryFx(): oscurecer (va después de la desaturación).
static func scenery_dark(g: Gfx, o: Dictionary) -> void:
	if _f(o, "dark") > 0:
		g.fill_style = Gfx.rgba(2, 4, 8, _f(o, "dark"))
		g.fill_rect(0, 0, W, H)


## jea(x, y, ruin, fire, t): casa shuar.
static func jea(g: Gfx, at: Vector2, ruin: bool, fire: bool, t: float) -> void:
	var x: float = at.x
	var y: float = at.y
	g.rect(x - 22, y - 14, 44, 14, Color("#3a281a") if ruin else Color("#6a4424"))
	var i: int = -20
	while i < 22:
		g.rect(x + i, y - 14, 1, 14, Color("#24180e") if ruin else Color("#4a2e18"))
		i += 4
	g.rect(x - 4, y - 10, 8, 10, Color("#120a06"))
	g.fill_style = Color("#4a3a20") if ruin else Color("#8a6a34")
	g.ell(x, y - 18, 28, 11)
	g.fill_style = Color("#3a2c18") if ruin else Color("#a8844a")
	g.ell(x, y - 21, 22, 7)
	i = -24
	while i < 24:
		var odd: bool = (i / 3) % 2 != 0
		g.rect(
			x + i, y - 12 + (1 if odd else 0), 2, 1, Color("#ffd21a") if odd else Color("#b5201c")
		)
		i += 3
	if ruin:
		g.fill_style = Color("#0a0a12")
		g.tri(x + 4, y - 29, x + 18, y - 26, x + 10, y - 14)
	if fire:
		for k: int in 5:
			var fx: float = x - 18 + k * 9
			var h: float = 8 + sin(t * 9 + k * 2) * 4 + (k % 2) * 4
			g.fill_style = Color("#ff6a1a")
			g.tri(fx - 4, y - 18, fx + 4, y - 18, fx + sin(t * 6 + k) * 2, y - 18 - h)
			g.fill_style = Color("#ffd21a")
			g.tri(fx - 2, y - 18, fx + 2, y - 18, fx, y - 18 - h * 0.55)


## sceneryTrees(layer): "all", "back" (sin el árbol de adelante) o "front" (solo ese).
static func scenery_trees(g: Gfx, layer: String) -> void:
	var rng := SeededRng.new(9)
	for i: int in 9:
		var x: float = rng.next_range(0, 320)
		var h: float = rng.next_range(60, 110)
		var fg: bool = i == 8
		if layer == "back" and fg:
			continue
		if layer == "front" and not fg:
			continue
		g.rect(x, 140 - h, 5, h, Color("#2a1a10"))
		g.fill_style = Color("#1a4a24") if i % 2 else Color("#163e20")
		g.ell(x + 2, 140 - h, 22, 13)
		g.fill_style = Color("#2a6a30")
		g.ell(x - 4, 136 - h, 9, 4)


## sceneryFx(o, t, wash) sin la desaturación ni el oscurecido (ver arriba).
static func scenery_fx(g: Gfx, o: Dictionary, t: float, wash: bool) -> void:
	if not _b(o, "fire"):
		return
	if wash:
		g.fill_style = C_FIRE_WASH
		g.fill_rect(0, 0, W, H)
	for i: int in 40:
		var ex: float = fmod(i * 47 + t * 8 + sin(t + i) * 10, 320.0)
		var ey: float = 180 - fmod(t * 30 + i * 23, 180.0)
		g.rect(ex, ey, 1, 1, Color("#ff8a2a") if i % 3 else Color("#ffd21a"))
	for i: int in 10:
		BirdsDraw.feather_ico(
			g,
			Vector2(fmod(i * 37 + t * 6, 320.0), fmod(t * 14 + i * 29, 180.0)),
			Birds.SPL[i % 6] as String,
			t + i
		)


## Cielo en degradado; sol del atardecer (sun1), sol de día (sun2) y luna (moon).
static func _sky(g: Gfx, o: Dictionary, sun1: Vector2, sun2: Vector2, moon: Vector2) -> void:
	var sky: int = _i(o, "sky")
	var sk: Array = SKIES[sky]
	g.vgradient(Rect2(0, 0, W, H), 0, 140, Gfx.css(sk[0] as String), Gfx.css(sk[1] as String))
	if sky == 1 or sky == 2:
		g.fill_style = Color("#ffd27a") if sky == 1 else Color("#fff6c8")
		var sun: Vector2 = sun1 if sky == 1 else sun2
		g.ell(sun.x, sun.y, 13, 13)
	if sky == 0 and not _b(o, "fire"):
		g.fill_style = Color("#d8d8c8")
		g.ell(moon.x, moon.y, 8, 8)


static func _flying_birds(g: Gfx, o: Dictionary, t: float, top: int, span: int) -> void:
	for i: int in _i(o, "birds"):
		var x: float = fmod(i * 53 + t * (22 + (i % 5) * 6), 360.0) - 20
		var y: float = top + ((i * 37) % span) + sin(t * 2 + i) * 4
		BirdsDraw.bird(g, Vector2(x, y), Birds.SPL[i % 6] as String, t * 14 + i, false, 1.0)


## scenery(o, t, layer): fondo de título, campamento y créditos.
static func scenery(g: Gfx, o: Dictionary, t: float, layer: String = "all") -> void:
	if layer == "front":
		scenery_trees(g, "front")
		return
	_sky(g, o, Vector2(250, 104), Vector2(250, 30), Vector2(60, 30))
	var rng := SeededRng.new(5)
	for i: int in 14:
		var x: float = rng.next_range(-20, 340)
		var r: float = rng.next_range(20, 40)
		g.fill_style = Color("#0f2a1a") if i % 2 else Color("#14341e")
		g.ell(x, 122, r, r * 0.8)
	scenery_trees(g, "back" if layer == "back" else "all")
	g.rect(0, 140, W, 40, Color("#24502a"))
	rng.reseed(13)
	for i: int in 60:
		var gx: float = rng.next_range(0, 320)
		var gy: float = rng.next_range(140, 178)
		g.rect(gx, gy, 2, 2, Color("#2e6232") if i % 2 else Color("#1c4222"))
	g.rect(0, 150, W, 6, Color("#5a4026"))
	var huts: int = _i(o, "huts")
	for i: int in huts:
		jea(g, Vector2(46 + i * 96, 152), _b(o, "ruin"), _b(o, "fire"), t)
	if _i(o, "birds") and huts and not _b(o, "fire"):
		for i: int in huts:
			g.fill_style = Gfx.rgba(220, 220, 220, 0.25)
			g.ell(46 + i * 96 + 6 + sin(t + i) * 3, 120 - fmod(t * 8 + i * 9, 30.0), 3, 2)
	_flying_birds(g, o, t, 16, 80)
	if layer == "all":
		scenery_fx(g, o, t, true)
	elif _b(o, "fire"):
		g.fill_style = C_FIRE_WASH
		g.fill_rect(0, 0, W, H)


## jeaIn(t): interior de la casa (versión anterior a la v16).
static func jea_in(g: Gfx, t: float) -> void:
	_jea_inside(g, t, 226, 200, Vector2i(30, 60))


static func _jea_inside(g: Gfx, t: float, door: int, beam: int, left: Vector2i) -> void:
	g.rect(0, 0, W, H, Color("#4a3018"))
	var x: int = 0
	while x < W:
		g.rect(x, 0, 1, 150, Color("#3a2410"))
		x += 7
	g.rect(0, 126, W, 54, Color("#2e2014"))
	g.rect(0, 126, W, 2, Color("#1a120a"))
	g.vgradient(Rect2(door, 60, 56, 66), 60, 126, Color("#e8945a"), Color("#ffd27a"))
	g.fill_style = Gfx.rgba(255, 210, 140, 0.12)
	g.tri(door, 126, door + 56, 126, beam, 180)
	var bench: int = left.x
	var bench_w: int = 70 if bench == 30 else 62  # jeaIn: 70 px; jeaInCine: 62 px
	g.rect(bench, 116, bench_w, 8, Color("#a08050"))
	var i: int = bench + 2
	while i < bench + bench_w - 2:
		g.rect(i, 117, 2, 6, Color("#806030"))
		i += 4
	g.rect(140, 40, 50, 2, Color("#5a3a1e"))
	g.rect(186, 39, 4, 4, Color("#c9b48c"))
	g.fill_style = Color("#5a3418")
	g.ell(left.y, 70, 10, 16)
	for k: int in 5:
		g.rect(left.y - 6, 60 + k * 5, 12, 1, Color("#b5201c") if k % 2 else Color("#111"))
	for k: int in 4:
		var a: float = sin(t * 2 + k) * 0.5 + 0.5
		g.fill_style = Gfx.rgba(255, 230, 180, 0.15 + a * 0.15)
		g.fill_rect(door + 4 + k * 12, 70 + fmod(t * 10 + k * 20, 70.0), 1, 1)


## cineTree(x, h, c0, c1): árbol fijo de las cinemáticas.
static func cine_tree(g: Gfx, x: float, h: float, c0: Color, c1: Color) -> void:
	g.rect(x, GROUND_Y - h, 5, h, Color("#2a1a10"))
	g.fill_style = c0
	g.ell(x + 2, GROUND_Y - h, 22, 13)
	g.fill_style = c1
	g.ell(x - 4, GROUND_Y - 4 - h, 9, 4)


## jeaInCine(t): interior de la casa con hueco para Iwia v16.
static func jea_in_cine(g: Gfx, t: float) -> void:
	_jea_inside(g, t, 248, 222, Vector2i(16, 44))


## sceneryCine(o, t, sh): selva y aldea de las cinemáticas c1-c3. Sin la desaturación.
static func scenery_cine(g: Gfx, o: Dictionary, t: float, sh: Dictionary) -> void:
	_sky(g, o, Vector2(268, 100), Vector2(250, 28), Vector2(48, 28))
	var night: bool = _f(o, "dark") > 0.2 or _i(o, "sky") == 0
	var leaf0 := Color("#163820") if night else Color("#1a4a24")
	var leaf1 := Color("#1a4a24") if night else Color("#2a6a30")
	var bush := Color("#0c2416") if night else Color("#14341e")
	var bush2 := Color("#102c1a") if night else Color("#1a4022")
	var huts: int = _i(o, "huts")
	var has_iw: bool = sh.has("iw")
	var bushes: Array = (
		[[14, 118, 18]]
		if has_iw
		else (
			[[14, 118, 18], [310, 120, 16]]
			if huts
			else [[16, 118, 20], [48, 121, 16], [292, 119, 20], [318, 121, 16]]
		)
	)
	for b: Array in bushes:
		g.fill_style = bush if (int(Gfx.num(b[0])) & 2) else bush2
		g.ell(b[0] as int, b[1] as int, b[2] as int, (b[2] as int) * 0.65)
	if huts:
		if has_iw:
			cine_tree(g, 8, 86, leaf0, leaf1)
		else:
			cine_tree(g, 12, 88, leaf0, leaf1)
			cine_tree(g, 104, 80, leaf0, leaf1)
			cine_tree(g, 214, 76, leaf1, leaf0)
	else:
		cine_tree(g, 24, 92, leaf0, leaf1)
		cine_tree(g, 58, 76, leaf1, leaf0)
		cine_tree(g, 276, 84, leaf0, leaf1)
		cine_tree(g, 308, 68, leaf1, leaf0)
	_cine_ground(g, o, t, has_iw)
	_flying_birds(g, o, t, 14, 70)
	if _b(o, "fire"):
		g.fill_style = C_FIRE_WASH
		g.fill_rect(0, 0, W, H)
	scenery_fx(g, o, t, false)


static func _cine_ground(g: Gfx, o: Dictionary, t: float, has_iw: bool) -> void:
	g.rect(0, GROUND_Y, W, H - GROUND_Y, Color("#24502a"))
	var rng := SeededRng.new(13)
	for i: int in 60:
		var gx: float = rng.next_range(0, 320)
		var gy: float = rng.next_range(GROUND_Y, 178)
		g.rect(gx, gy, 2, 2, Color("#2e6232") if i % 2 else Color("#1c4222"))
	g.rect(0, GROUND_Y + 10, W, 6, Color("#5a4026"))
	var huts: int = _i(o, "huts")
	if huts:
		var hx: Array[int] = [48, 160, 270]
		if has_iw:
			hx = [58, 116, 168]
		for i: int in mini(huts, hx.size()):
			jea(g, Vector2(hx[i], GROUND_Y), _b(o, "ruin"), _b(o, "fire"), t)
	if _i(o, "birds") and huts and not _b(o, "fire"):
		for i: int in huts:
			g.fill_style = Gfx.rgba(220, 220, 220, 0.25)
			g.ell(48 + i * 110 + 6 + sin(t + i) * 3, 100 - fmod(t * 8 + i * 9, 24.0), 3, 2)
