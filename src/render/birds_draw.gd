class_name BirdsDraw
extends RefCounted
## Aves pequeñas: port de bird() (L423-L446), featherIco() (L447-L452) y birdSil()
## (L453-L457). Los colores salen de Birds.BC. El collar de la paloma sigue a
## Sprites.dove_collar (doveCollarVis del .tsx).

const SIL_COLOR: Color = Color("#0c0806")

## Mientras es true, todo se pinta del color de la silueta (birdSil).
static var _sil: bool = false


static func _c(k: String, i: int) -> Color:
	return Gfx.css(((Birds.BC[k] as Array)[i]) as String)


static func _r2(g: Gfx, r: Rect2i, col: Color) -> void:
	g.fill_style = SIL_COLOR if _sil else col
	g.fill_rect(r.position.x, r.position.y, r.size.x, r.size.y)


static func _rs(g: Gfx, rects: Array, col: Color) -> void:
	for r: Rect2i in rects:
		_r2(g, r, col)


## bird(x, y, k, fl, flip, s): ave de lado; fl es la fase del aleteo.
static func bird(g: Gfx, at: Vector2, k: String, fl: float, flip: bool, s: float) -> void:
	g.save()
	g.translate(Gfx.r0(at.x), Gfx.r0(at.y))
	g.scale(-s if flip else s, s)
	if k == "garza":
		_garza(g)
		g.restore()
		return
	var up: bool = sin(fl) > 0
	var c0: Color = _c(k, 0)
	var c1: Color = _c(k, 1)
	var c2: Color = _c(k, 2)
	if up:
		_rs(g, [Rect2i(-3, -6, 3, 4), Rect2i(0, -5, 2, 3)], c1)
	else:
		_rs(g, [Rect2i(-3, 1, 3, 3), Rect2i(0, 1, 2, 2)], c1)
	_rs(g, [Rect2i(-4, -2, 7, 4), Rect2i(2, -4, 3, 3)], c0)
	_r2(g, Rect2i(-7, -1, 3, 2), c1)
	_r2(g, Rect2i(3, -3, 1, 1), Color.BLACK)
	_species(g, k, up, [c0, c1, c2])
	g.restore()


static func _garza(g: Gfx) -> void:
	var c0: Color = _c("garza", 0)
	var c1: Color = _c("garza", 1)
	_rs(g, [Rect2i(-1, 2, 1, 6), Rect2i(1, 2, 1, 6)], c1)
	_rs(g, [Rect2i(-4, -2, 7, 5), Rect2i(2, -8, 2, 6), Rect2i(3, -9, 3, 2)], c0)
	_r2(g, Rect2i(-4, -1, 4, 3), c1)
	_r2(g, Rect2i(6, -8, 4, 1), _c("garza", 2))
	_r2(g, Rect2i(4, -9, 1, 1), Color.BLACK)


static func _species(g: Gfx, k: String, up: bool, c: Array[Color]) -> void:
	match k:
		"guacamayo":
			_r2(g, Rect2i(-3, 0, 6, 2), c[2])
			_r2(g, Rect2i(-11, -1, 5, 1), c[0])
			_r2(g, Rect2i(3, -2, 2, 1), Color("#f4f4f4"))
			_r2(g, Rect2i(5, -3, 2, 2), Color("#111"))
		"mirlo":
			_r2(g, Rect2i(-3, 0, 5, 2), c[2])
			_r2(g, Rect2i(5, -3, 2, 1), Color("#111"))
		"vencejo":
			_r2(g, Rect2i(-6, -8 if up else 2, 5, 2), c[1])
			_r2(g, Rect2i(1, -7 if up else 2, 4, 2), c[1])
			_rs(g, [Rect2i(-9, -2, 2, 1), Rect2i(-9, 1, 2, 1)], c[1])
			_r2(g, Rect2i(5, -3, 1, 1), Color("#333"))
		"ermitano":
			_r2(g, Rect2i(-3, 0, 5, 2), c[2])
			_r2(g, Rect2i(5, -3, 4, 1), Color("#222"))
			_r2(g, Rect2i(9, -2, 1, 1), Color("#222"))
			_r2(g, Rect2i(-10, -1, 3, 1), Color("#f0f0f0"))
		"carpintero":
			_rs(g, [Rect2i(1, -6, 3, 2), Rect2i(2, -4, 3, 2)], c[2])
			_r2(g, Rect2i(1, -1, 3, 1), Color("#f0f0f0"))
			_r2(g, Rect2i(-3, 0, 5, 2), Color("#d8c890"))
			_rs(g, [Rect2i(-2, 1, 1, 1), Rect2i(0, 1, 1, 1)], Color("#1a1a1a"))
			_r2(g, Rect2i(5, -3, 2, 1), Color("#cfcfcf"))
			_r2(g, Rect2i(3, -3, 1, 1), Color("#ffe08a"))
		"halcon":
			_r2(g, Rect2i(3, -2, 2, 1), Color("#f0e8d8"))
			_r2(g, Rect2i(-3, 0, 5, 2), c[2])
			_r2(g, Rect2i(5, -3, 1, 2), Color("#e8c040"))
		"eufonia":
			_r2(g, Rect2i(3, -4, 2, 1), Color("#ffd21a"))
			_r2(g, Rect2i(-3, 0, 6, 2), c[2])
			_r2(g, Rect2i(2, -1, 2, 1), Color("#ffd21a"))
			_r2(g, Rect2i(5, -3, 1, 1), Color("#333"))
		"tucan":
			_r2(g, Rect2i(2, -1, 2, 2), c[2])
			_r2(g, Rect2i(5, -4, 5, 2), Color("#1a1a1a"))
			_r2(g, Rect2i(5, -4, 5, 1), Color("#e8c020"))
			_r2(g, Rect2i(5, -2, 4, 1), Color("#8a2a1a"))
			_r2(g, Rect2i(3, -3, 1, 1), Color("#3a8ad8"))
			_r2(g, Rect2i(-6, 1, 2, 1), Color("#d82a2a"))
		"hoacin":
			_rs(g, [Rect2i(2, -7, 1, 3), Rect2i(3, -8, 1, 3), Rect2i(4, -7, 1, 2)], c[2])
			_r2(g, Rect2i(3, -3, 2, 2), Color("#3a7ad8"))
			_r2(g, Rect2i(4, -3, 1, 1), Color("#e02a1a"))
			_r2(g, Rect2i(-3, 0, 5, 2), Color("#d8b070"))
			_r2(g, Rect2i(5, -2, 1, 1), Color("#555"))
		"perico":
			_r2(g, Rect2i(-2, 0, 3, 1), c[2])
			_r2(g, Rect2i(5, -3, 1, 2), Color("#f0e0b0"))
		"paloma":
			_paloma(g, c)
		_:
			_r2(g, Rect2i(5, -3, 2, 1), c[2])


static func _paloma(g: Gfx, c: Array[Color]) -> void:
	_rs(g, [Rect2i(1, -7, 1, 3), Rect2i(2, -9, 1, 4), Rect2i(3, -8, 1, 3)], Color.WHITE)
	_rs(g, [Rect2i(0, -8, 1, 1), Rect2i(4, -9, 1, 1)], Color("#eaf0f6"))
	_r2(g, Rect2i(5, -3, 1, 1), Color("#c4b4aa"))
	if Sprites.dove_collar:
		_r2(g, Rect2i(2, 0, 3, 1), Color("#e8c860"))
		_r2(g, Rect2i(3, 1, 1, 1), Color("#a8e0f0"))
	_r2(g, Rect2i(-11, -1, 4, 2), c[0])
	_r2(g, Rect2i(-13, 0, 2, 2), c[1])
	_r2(g, Rect2i(-14, 2, 2, 1), c[0])
	_r2(g, Rect2i(-12, 3, 1, 1), c[1])


## featherIco(x, y, sp, a): pluma girada a.
static func feather_ico(g: Gfx, at: Vector2, sp: String, a: float) -> void:
	g.save()
	g.translate(Gfx.r0(at.x), Gfx.r0(at.y))
	g.rotate(a)
	g.fill_style = Color("#e8e0c8")
	g.fill_rect(0, -5, 1, 10)
	g.fill_style = _c(sp, 0)
	g.fill_rect(-2, -5, 2, 7)
	g.fill_style = _c(sp, 2)
	g.fill_rect(1, -5, 2, 6)
	g.fill_style = _c(sp, 1)
	g.fill_rect(-1, -7, 3, 2)
	g.restore()


## birdSil(x, y, k): silueta oscura del ave (aves aún no rescatadas). El .tsx la componía
## en un lienzo aparte con source-in; aquí se pinta el ave de un solo color.
static func bird_sil(g: Gfx, at: Vector2, k: String) -> void:
	_sil = true
	bird(g, Vector2(Gfx.r0(at.x), Gfx.r0(at.y)), k, 0.0, false, 1.0)
	_sil = false
