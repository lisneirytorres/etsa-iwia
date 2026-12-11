class_name MapPainter
extends RefCounted
## Pintado del mapa a una imagen (paintMap/paintT L926-L969, canSpr L959-L968): suelo,
## casillas, minimapa de 1 px por casilla y la lista de copas de árboles y palmeras.
## Suelo común de todas las etapas jugables (la cueva y la cascada antiguas no se usan).

const TS: int = TileMapData.TS
const GRASS: Array = [["#1f4a26", "#22512a", "#26582e"], ["#1d3d33", "#20443a", "#244a3e"]]
const FLOWERS: Array[String] = ["#e8262b", "#ffd21a", "#ff7ab0", "#f0f0f0"]
const CANOPY_COLS: Array = [
	["#113a1c", "#1a4a24", "#24602c", "#3a7e3a"], ["#0f2e28", "#164036", "#1e5040", "#2e6a58"]
]

static var _canopies: Array = []

## Imagen del mapa completo (MW*16 x MH*16) y minimapa (MW x MH).
var map_img: Image
var mini_img: Image
## Copas: {"pos": Vector2, "v": int, "palm": bool, "id": int}
var cans: Array[Dictionary] = []

var _map: TileMapData
var _reg: int = 0
var _mech: String = ""
var _sr: SeededRng


func _init(map: TileMapData, stage_id: String, reg: int) -> void:
	_map = map
	_reg = reg
	var lc: Dictionary = Stages.LCF[stage_id]
	_mech = lc.get("mech", "")
	map_img = Image.create_empty(map.width * TS, map.height * TS, false, Image.FORMAT_RGBA8)
	mini_img = Image.create_empty(map.width, map.height, false, Image.FORMAT_RGBA8)
	_sr = SeededRng.new((lc["seed"] as int) * 7 + 1)
	for ty: int in map.height:
		for tx: int in map.width:
			paint_tile(tx, ty, true)


func _r() -> float:
	return _sr.next_float()


func _ri(n: int) -> int:
	return floori(_r() * n)


func _fill(x: int, y: int, w: int, h: int, c: Color) -> void:
	_fill_on(map_img, x, y, w, h, c)


static func _fill_on(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.size.x <= 0 or r.size.y <= 0:
		return
	if c.a >= 1.0:
		img.fill_rect(r, c)
		return
	for yy: int in range(r.position.y, r.end.y):
		for xx: int in range(r.position.x, r.end.x):
			img.set_pixel(xx, yy, img.get_pixel(xx, yy).blend(c))


## Elipse rellena rasterizada por centro de píxel (aprox. de ctx.ellipse + fill).
static func _ell_on(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	rx = maxf(0.5, rx)
	ry = maxf(0.5, ry)
	for yy: int in range(floori(cy - ry), ceili(cy + ry) + 1):
		for xx: int in range(floori(cx - rx), ceili(cx + rx) + 1):
			var dx: float = (xx + 0.5 - cx) / rx
			var dy: float = (yy + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0 and xx >= 0 and yy >= 0:
				if xx < img.get_width() and yy < img.get_height():
					img.set_pixel(xx, yy, img.get_pixel(xx, yy).blend(c))


## paintT(tx, ty, init).
func paint_tile(tx: int, ty: int, init: bool) -> void:
	var t: int = _map.tile(tx, ty)
	var x: int = tx * TS
	var y: int = ty * TS
	var reg: bool = _reg == 1
	_fill(x, y, TS, TS, Color((GRASS[_reg] as Array)[_ri(3)] as String))
	for i: int in 5:
		var dark: bool = _r() >= 0.5
		var col: String = (
			("#16322a" if reg else "#1a3e20") if dark else ("#2c5446" if reg else "#2e6a34")
		)
		_fill(x + _ri(15), y + _ri(15), 1, 2, Color(col))
	_paint_kind(t, tx, ty, init)
	if (t == 12 or t == 13) and ty + 1 < _map.height and _map.tile(tx, ty + 1) == 9:
		_fill(x, y + 13, TS, 3, Color("#2a1808"))
	mini_img.set_pixel(tx, ty, Color(mini_color(t, _reg)))


func _paint_kind(t: int, tx: int, ty: int, init: bool) -> void:
	var x: int = tx * TS
	var y: int = ty * TS
	var reg: bool = _reg == 1
	match t:
		1:
			_fill(x, y, TS, TS, Color("#5a4a3a" if reg else "#6a4a2a"))
			for i: int in 4:
				var c: String = "#7a5a36" if _r() < 0.5 else "#4e3820"
				_fill(x + _ri(14), y + _ri(14), 2, 1, Color(c))
		2:
			_fill(x, y, TS, TS, Color("#24343a" if reg else "#3b2b17"))
			for i: int in 3:
				_fill(x + _ri(10), y + _ri(15), 5, 1, Color("#33474e" if reg else "#54401f"))
		3, 16:
			_ell_on(map_img, x + 8, y + 11, 8, 4, Gfx.rgba(0, 0, 0, 0.3))
			_fill(x + 5, y + 3, 6, 10, Color("#3e2614"))
			_fill(x + 3, y + 11, 10, 2, Color("#3e2614"))
			_fill(x + 6, y + 4, 2, 8, Color("#5a3a1e"))
			if init:
				_add_can(x, y, _ri(3), false, ty * _map.width + tx)
		4:
			_paint_rock(x, y, reg)
		5:
			_fill(x + 3, y + 6, 10, 7, Color("#2a5a48" if reg else "#2f6a34"))
			_fill(x + 5, y + 4, 6, 2, Color("#2a5a48" if reg else "#2f6a34"))
			_fill(x + 5, y + 6, 3, 2, Color("#3a7060" if reg else "#3c7e40"))
		6:
			_fill(x + 7, y + 2, 3, 12, Color("#6a5030"))
			for k: int in range(3, 14, 3):
				_fill(x + 7, y + k, 3, 1, Color("#4a3418"))
			if init or not _has_can(ty * _map.width + tx):
				_add_can(x, y, 0, true, ty * _map.width + tx)
		7:
			for i: int in 4:
				var c: String = FLOWERS[_ri(4)]
				_fill(x + 2 + _ri(11), y + 2 + _ri(11), 2, 2, Color(c))
		8:
			_fill(x, y, TS, TS, Color("#24485a" if reg else "#2a5866"))
			for i: int in 3:
				_fill(x + _ri(13), y + _ri(12), 2, 4, Color("#30586a" if reg else "#367080"))
		_:
			_paint_kind_rare(t, x, y)
			_paint_kind_new(t, tx, ty)


func _paint_rock(x: int, y: int, reg: bool) -> void:
	_fill(x + 2, y + 11, 13, 4, Gfx.rgba(0, 0, 0, 0.3))
	_fill(x + 2, y + 4, 12, 10, Color("#4a4844"))
	_fill(x + 4, y + 2, 8, 2, Color("#4a4844"))
	_fill(x + 4, y + 4, 6, 3, Color("#6e6c66"))
	_fill(x + 3, y + 3, 3, 2, Color("#3a6a50" if reg else "#3a6a34"))


func _paint_kind_rare(t: int, x: int, y: int) -> void:
	match t:
		9:
			_fill(x, y, TS, TS, Color("#08120c"))
			for i: int in 3:
				var c: Color = Color("#102418" if _r() < 0.5 else "#0c1a12")
				var ex: float = x + _r() * 16
				var ey: float = y + _r() * 16
				var erx: float = 3 + _r() * 4
				_ell_on(map_img, ex, ey, erx, 2 + _r() * 3, c)
			if _r() < 0.2:
				_fill(x + _ri(14), y + _ri(14), 1, 1, Color("#1e3a22"))
		10:
			_fill(x, y, TS, TS, Color("#4a3a22"))
			for i: int in 4:
				var c: String = "#3a2c18" if _r() < 0.5 else "#56462a"
				var px: int = x + _ri(12)
				var py: int = y + _ri(14)
				_fill(px, py, 3 + _ri(3), 1, Color(c))
			if _r() < 0.15:
				_fill(x + _ri(13), y + _ri(13), 2, 2, Color("#6a5a3a"))
		11:
			_fill(x, y, TS, TS, Color("#3a3630"))
			_fill(x + 1, y + 1, 14, 14, Color("#5e5a52"))
			_fill(x + 2, y + 2, 12, 2, Color("#6e6a60"))
			_fill(x + 6, y + 7, 4, 1, Color("#4a4640"))
			_fill(x + 7, y + 6, 1, 3, Color("#4a4640"))
		12:
			_fill(x, y, TS, TS, Color("#5e3c20"))
			for i: int in 4:
				var c: String = "#4a2e16" if _r() < 0.5 else "#7a5030"
				var px: int = x + _ri(6)
				var py: int = y + _ri(15)
				_fill(px, py, 6 + _ri(8), 1, Color(c))
		13:
			var base: String = (
				"#2a5a26" if _mech == "ceibo" else ("#2e5a40" if _reg == 1 else "#3a6a2e")
			)
			_fill(x, y, TS, TS, Color(base))
			for i: int in 5:
				var c: String = "#4a8a3a" if _r() < 0.5 else "#1e4a1e"
				_fill(x + _ri(14), y + _ri(14), 2, 2, Color(c))
		14:
			_paint_thorns(x, y)
		15:
			_fill(x + 2, y + 12, 13, 4, Gfx.rgba(0, 0, 0, 0.3))
			_fill(x + 3, y + 2, 10, 12, Color("#4a4844"))
			_fill(x + 4, y + 3, 8, 3, Color("#6e6c66"))
			_fill(x + 5, y + 6, 6, 4, Color("#2a2826"))


## Casillas de los niveles nuevos (paintT L1252-L1255): cascada 17, tierra 19, espinas del
## suelo 20 y tronco bajo 21 (vertical si tiene otro tronco arriba o abajo).
func _paint_kind_new(t: int, tx: int, ty: int) -> void:
	var x: int = tx * TS
	var y: int = ty * TS
	match t:
		17:
			_fill(x, y, TS, TS, Color("#2a5470"))
			for k: int in 4:
				_fill(x + k * 4, y, 2, TS, Color("#3a7090" if k % 2 else "#1f4560"))
			_fill(x + _ri(13), y + 12, 3, 2, Color("#cfe8f4"))
		19:
			_fill(x, y, TS, TS, Color("#3a2614"))
			_fill(x + 1, y + 1, 14, 13, Color("#6a4a2c"))
			_fill(x + 2, y + 1, 11, 3, Color("#8a6a40"))
			for i: int in 4:
				var c: String = "#4a3220" if _r() < 0.5 else "#9a8a70"
				var px: int = x + 2 + _ri(11)
				var py: int = y + 5 + _ri(8)
				_fill(px, py, 2 + _ri(2), 2, Color(c))
			_fill(x, y + 14, TS, 2, Gfx.rgba(0, 0, 0, 0.35))
		20:
			_fill(x, y, TS, TS, Color("#2e2a26" if _reg == 1 else "#33281c"))
			for k: int in 5:
				var sx: int = x + 1 + _ri(13)
				var sy: int = y + 5 + _ri(9)
				# Púa: triángulo de 4 px de base y 6 de alto, punta clara y roja.
				_tri_on(
					map_img, Vector2(sx - 2, sy + 2), Vector2(sx + 2, sy + 2), Vector2(sx, sy - 4)
				)
				_fill(sx, sy - 3, 1, 3, Color("#e0d0a8"))
				_fill(sx, sy - 4, 1, 1, Color("#c04a4a"))
		21:
			var vt: bool = _map.tile(tx, ty - 1) == 21 or _map.tile(tx, ty + 1) == 21
			if vt:
				_fill(x + 10, y, 4, TS, Gfx.rgba(0, 0, 0, 0.3))
				_fill(x + 4, y, 7, TS, Color("#5a3a1e"))
				_fill(x + 4, y, 2, TS, Color("#7a5230"))
				_fill(x + 7, y + 3, 1, 5, Color("#3e2614"))
			else:
				_fill(x, y + 11, TS, 4, Gfx.rgba(0, 0, 0, 0.3))
				_fill(x, y + 5, TS, 7, Color("#5a3a1e"))
				_fill(x, y + 5, TS, 2, Color("#7a5230"))
				_fill(x + 3, y + 8, 5, 1, Color("#3e2614"))
				_fill(x + 10, y + 10, 4, 1, Color("#3e2614"))
			_fill(x + 7, y + 6, 1, 1, Color("#c8a070"))


## Triángulo relleno #1a120c por centro de píxel (aprox. de beginPath/lineTo/fill).
static func _tri_on(img: Image, a: Vector2, b: Vector2, c: Vector2) -> void:
	var col := Color("#1a120c")
	var poly := PackedVector2Array([a, b, c])
	for yy: int in range(floori(minf(a.y, minf(b.y, c.y))), ceili(maxf(a.y, maxf(b.y, c.y)))):
		for xx: int in range(floori(minf(a.x, minf(b.x, c.x))), ceili(maxf(a.x, maxf(b.x, c.x)))):
			var inside: bool = Geometry2D.is_point_in_polygon(Vector2(xx + 0.5, yy + 0.5), poly)
			if inside and xx >= 0 and yy >= 0 and xx < img.get_width() and yy < img.get_height():
				img.set_pixel(xx, yy, col)


func _paint_thorns(x: int, y: int) -> void:
	_fill(x, y, TS, TS, Color("#3a2a18"))
	for k: int in 4:
		_fill(x + 1 + k * 4, y + 2, 2, 13, Color("#5a3a1e"))
		_fill(x + k * 4, y + 4 + (k % 2) * 4, 4, 1, Color("#8a2a3a"))
		_fill(x + 2 + k * 4, y + 9 - (k % 2) * 3, 3, 1, Color("#8a2a3a"))
	_fill(x + 3, y + 3, 1, 1, Color("#e05a6a"))
	_fill(x + 11, y + 6, 1, 1, Color("#e05a6a"))


## Color del minimapa por casilla.
static func mini_color(t: int, reg: int) -> String:
	var table: Dictionary = {
		19: "#8a6a40",
		20: "#b06a7a",
		21: "#9a6a3a",
		17: "#6aa8c8",
		14: "#c04a2a",
		15: "#ffb21a",
		16: "#0e2a14",
		8: "#3a8aaa",
		9: "#040806",
		10: "#5a4a28",
		11: "#8a8478",
		12: "#9a6a3a",
		13: "#5a9a4a",
		1: "#8a6a3a",
		2: "#3a5a6a",
		3: "#0e2a14",
		4: "#6a6a6a",
		6: "#a04020"
	}
	return table.get(t, "#2a4a40" if reg == 1 else "#2a5a30")


func _has_can(id: int) -> bool:
	return cans.any(func(c: Dictionary) -> bool: return c["id"] == id)


func _add_can(x: int, y: int, v: int, palm: bool, id: int) -> void:
	cans.append({"pos": Vector2(x + 8, y + 2), "v": v, "palm": palm, "id": id})


## repaint(ids): vuelve a pintar casillas que cambiaron y quita copas que ya no existen.
func repaint(ids: PackedInt32Array) -> void:
	for id: int in ids:
		var t: int = _map.tiles[id]
		if t != 3 and t != 16 and t != 6:
			cans = cans.filter(func(c: Dictionary) -> bool: return c["id"] != id)
		paint_tile(id % _map.width, id / _map.width, false)
	Gfx.refresh(map_img)
	Gfx.refresh(mini_img)


## canSpr[reg][v]: copa de árbol 36 x 30 con su semilla fija (900 + reg*10 + v).
static func canopy(reg: int, v: int) -> Image:
	if _canopies.is_empty():
		for rg: int in 2:
			var row: Array[Image] = []
			for vv: int in 3:
				row.append(_build_canopy(rg, vv))
			_canopies.append(row)
	return (_canopies[reg] as Array)[v]


static func _build_canopy(rg: int, v: int) -> Image:
	var img: Image = Image.create_empty(36, 30, false, Image.FORMAT_RGBA8)
	var sr := SeededRng.new(900 + rg * 10 + v)
	var cols: Array = CANOPY_COLS[rg]
	_ell_on(img, 18, 15, 17, 13, Color(cols[0] as String))
	for i: int in 9:
		var ex: float = sr.next_range(8, 28)
		var ey: float = sr.next_range(6, 22)
		var erx: float = sr.next_range(5, 9)
		var ery: float = sr.next_range(4, 7)
		_ell_on(img, ex, ey, erx, ery, Color(cols[1 + i % 2] as String))
	for i: int in 18:
		var px: int = floori(sr.next_range(6, 28))
		var py: int = floori(sr.next_range(3, 16))
		_fill_on(img, px, py, 2, 1, Color(cols[3] as String))
	return img
