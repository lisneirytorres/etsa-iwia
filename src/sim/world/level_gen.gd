class_name LevelGen
extends RefCounted
## Port línea a línea de genLevel() (L737-L835): niveles por zonas de LV (4.1 a 4.6).
## Mismo orden y número de llamadas a sr(); distancias con sqrt en doble precisión.

const TS: int = 16

var _rng: SeededRng
var _m: TileMapData
var _w: int = 0
var _h: int = 0
var _kind: String = ""
var _path: int = 1


func generate(stage_id: String, lv: Dictionary, seed_value: int, reg: int) -> MapGenResult:
	_w = lv["w"]
	_h = lv["h"]
	_m = TileMapData.new(_w, _h)
	_rng = SeededRng.new(seed_value)
	_kind = lv["m"]
	var base: int = _pick_kind({"ceibo": 9, "pantano": 10, "cueva": 4}, 3)
	_path = _pick_kind({"ceibo": 12, "pantano": 10}, 1)
	var room: int = _pick_kind({"ceibo": 13, "pantano": 13}, 0)
	_fill(base, reg)
	var rooms: Array = lv["r"]
	for k: Array in lv["k"] as Array:
		_carve(_room_tile(rooms, k[0] as int), _room_tile(rooms, k[1] as int), k[2] as int)
	_paint_rooms(rooms, room)
	var feather_rooms: Array = lv["f"]
	var exit_room: int = lv["ex"]
	var npc_room: int = lv.get("npc", -1)
	if _kind != "ceibo":
		_decor()
		for i: int in rooms.size():
			var r: Array = rooms[i]
			var rad: float = r[2]
			var special: bool = i == 0 or feather_rooms.has(i) or i == exit_room or i == npc_room
			if rad >= 2.5 and not special:
				var x: int = (r[0] as int) + GameRng.js_round(rad) - 1
				var y: int = (r[1] as int) - GameRng.js_round(rad) + 1
				if _inside(x, y):
					_m.set_tile(x, y, 6)
	if _kind == "rio" and lv.has("rv"):
		_river(lv["rv"] as Array)
	if stage_id == "b1":
		_b1_palm()
	if _kind == "trampas":
		for y: int in range(2, _h - 2):
			for x: int in range(2, _w - 2):
				if _at(x, y) == 1 and (x + y) % 3 != 0:
					_m.set_tile(x, y, 11)
	if _kind == "cueva":
		_cave(rooms, lv)
	if _kind == "cascada":
		_waterfall()
	var res := MapGenResult.new()
	res.map = _m
	if lv.has("sc"):
		_shortcut(lv["sc"] as Array, res)
	_sealed(rooms[(lv["sec"] as Array)[1] as int] as Array, res)
	res.start = _room_tile(rooms, 0)
	for i: int in feather_rooms:
		res.feathers.append(_room_tile(rooms, i))
	res.exit = _room_tile(rooms, exit_room)
	res.npc = _room_tile(rooms, npc_room) if npc_room >= 0 else Vector2i.ZERO
	return res


func _pick_kind(table: Dictionary, fallback: int) -> int:
	return table.get(_kind, fallback)


func _at(x: int, y: int) -> int:
	return _m.tile(x, y)


func _inside(x: int, y: int) -> bool:
	return x > 1 and y > 1 and x < _w - 2 and y < _h - 2


static func _dist(ax: float, ay: float, bx: float, by: float) -> float:
	return sqrt((ax - bx) * (ax - bx) + (ay - by) * (ay - by))


static func _room_tile(rooms: Array, i: int) -> Vector2i:
	var r: Array = rooms[i]
	return Vector2i(GameRng.js_round(r[0] as float), GameRng.js_round(r[1] as float))


func _fill(base: int, reg: int) -> void:
	for y: int in _h:
		for x: int in _w:
			if not _inside(x, y):
				if _kind == "ceibo":
					_m.set_tile(x, y, 9)
				elif _kind == "cueva":
					_m.set_tile(x, y, 4)
				else:
					_m.set_tile(x, y, 4 if reg != 0 and _rng.next_float() < 0.3 else 3)
			elif base == 3:
				_m.set_tile(x, y, 4 if reg != 0 and _rng.next_float() < 0.3 else 3)
			elif _kind == "pantano" and _rng.next_float() < 0.12:
				_m.set_tile(x, y, 3)
			else:
				_m.set_tile(x, y, base)


func _carve(a: Vector2i, b: Vector2i, w: int) -> void:
	var x: int = a.x
	var y: int = a.y
	var guard: int = 0
	var lo: int = -floori((w - 1) / 2.0)
	var hi: int = lo + w - 1
	_paint(x, y, lo, hi)
	while (x != b.x or y != b.y) and guard < 999:
		guard += 1
		var ddx: int = b.x - x
		var ddy: int = b.y - y
		if _kind == "ceibo" and w >= 3:
			if ddx != 0:
				x += signi(ddx)
			if ddy != 0 and (absi(ddy) >= absi(ddx) or _rng.next_float() < 0.5):
				y += signi(ddy)
		elif (_rng.next_float() < 0.6 and ddx != 0) or ddy == 0:
			x += signi(ddx)
		else:
			y += signi(ddy)
		_paint(x, y, lo, hi)


func _paint(x: int, y: int, lo: int, hi: int) -> void:
	for dy: int in range(lo, hi + 1):
		for dx: int in range(lo, hi + 1):
			if _inside(x + dx, y + dy):
				_m.set_tile(x + dx, y + dy, _path)


func _paint_rooms(rooms: Array, room: int) -> void:
	for r: Array in rooms:
		var rad: float = r[2]
		var rr: int = ceili(rad)
		var cx: int = r[0]
		var cy: int = r[1]
		for dy: int in range(-rr, rr + 1):
			for dx: int in range(-rr, rr + 1):
				if dx * dx + dy * dy <= rad * rad and _inside(cx + dx, cy + dy):
					_m.set_tile(cx + dx, cy + dy, room)


func _decor() -> void:
	for y: int in range(2, _h - 2):
		for x: int in range(2, _w - 2):
			if _at(x, y) == 0:
				var v: float = _rng.next_float()
				if v < 0.07:
					_m.set_tile(x, y, 5)
				elif v < 0.11:
					_m.set_tile(x, y, 7)


func _river(rivers: Array) -> void:
	for rv: Array in rivers:
		for y: int in range(2, _h - 2):
			for x: int in range(rv[0] as int, (rv[1] as int) + 1):
				_m.set_tile(x, y, 8)
	for rv: Array in rivers:
		var x0: int = rv[0]
		var x1: int = rv[1]
		for y: int in range(3, _h - 3):
			for x: int in [x0 - 3, x0 - 2, x0 - 1, x1 + 1, x1 + 2, x1 + 3]:
				var t: int = _at(x, y)
				if t == 3 or t == 4 or t == 6:
					_m.set_tile(x, y, 0)


func _b1_palm() -> void:
	for c: Vector2i in [
		Vector2i(3, 5), Vector2i(3, 6), Vector2i(3, 8), Vector2i(4, 5), Vector2i(2, 6)
	]:
		var t: int = _at(c.x, c.y)
		var ok: bool = _inside(c.x, c.y) and t != 8 and t != 9
		if ok and not TileMapData.is_solid_tile(t) and not (c.x == 5 and c.y == 7):
			_m.set_tile(c.x, c.y, 6)
			break


func _floor(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < _w and y < _h and not TileMapData.is_solid_tile(_at(x, y))


func _cave(rooms: Array, lv: Dictionary) -> void:
	for pass_i: int in 2:
		var add: Array[int] = []
		for y: int in range(3, _h - 3):
			for x: int in range(3, _w - 3):
				if _at(x, y) != 4:
					continue
				var n: int = 0
				for q: Vector2i in [
					Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)
				]:
					if _floor(x + q.x, y + q.y):
						n += 1
				if n >= 1 and _rng.next_float() < (0.1 if pass_i == 1 else 0.2):
					add.append(y * _w + x)
		for i: int in add:
			_m.tiles[i] = 0
	var skip: Array = [0, lv["ex"], lv.get("npc", -1), (lv["sec"] as Array)[1]]
	skip.append_array(lv["f"] as Array)
	for i: int in rooms.size():
		if skip.has(i):
			continue
		_cave_pillars(rooms[i] as Array)


func _cave_pillars(r: Array) -> void:
	var rx: float = r[0]
	var ry: float = r[1]
	var rad: float = r[2]
	for y: int in range(floori(ry - rad), ceili(ry + rad) + 1):
		for x: int in range(floori(rx - rad), ceili(rx + rad) + 1):
			var d: float = _dist(x, y, rx, ry)
			if d < 1.3 or d > rad - 0.5 or _at(x, y) != 0 or _rng.next_float() > 0.22:
				continue
			var ok: bool = true
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					if not _floor(x + dx, y + dy):
						ok = false
			if ok:
				_m.set_tile(x, y, 4)


func _rect(x0: int, y0: int, x1: int, y1: int, v: int) -> void:
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			_m.set_tile(x, y, v)


func _solid_g(x: int, y: int) -> bool:
	return TileMapData.is_solid_tile(_at(x, y))


func _waterfall() -> void:
	var cq: Dictionary = Stages.CQ
	for y: int in range(2, _h - 2):
		for x: int in range(2, _w - 2):
			if _at(x, y) == 6:
				_m.set_tile(x, y, 0)
	for y: int in range(10, 48):
		for x: int in _w:
			if _at(x, y) == 3:
				_m.set_tile(x, y, 4)
	for y: int in range(34, 48):
		for x: int in range(3, _w - 3):
			if _solid_g(x, y):
				_m.set_tile(x, y, 8)
	for y: int in range(11, 14):
		for x: int in range((cq["x0"] as int) - 1, (cq["x1"] as int) + 2):
			if _solid_g(x, y):
				_m.set_tile(x, y, 8)
	for y: int in range(48, 50):
		for x: int in range(3, _w - 3):
			if _solid_g(x, y):
				_m.set_tile(x, y, 0)
	for y: int in range(cq["y0"] as int, (cq["y1"] as int) + 1):
		for x: int in range(cq["x0"] as int, (cq["x1"] as int) + 1):
			_m.set_tile(x, y, 18 if y >= (cq["c0"] as int) and y <= (cq["c1"] as int) else 17)
	for y: int in range(cq["c0"] as int, (cq["c1"] as int) + 1):
		var x0: int = cq["x0"]
		var x1: int = cq["x1"]
		for x: int in [x0 - 2, x0 - 1, x1 + 1, x1 + 2]:
			if _solid_g(x, y):
				_m.set_tile(x, y, 1)
	_rect(22, 45, 23, 47, 11)
	_rect(20, 43, 23, 44, 1)
	_rect(19, 39, 20, 42, 11)
	_rect(14, 37, 19, 38, 1)


func _shortcut(c: Array, res: MapGenResult) -> void:
	var open: int = 12 if _kind == "ceibo" else 1
	res.shortcut_open_tile = 12 if _kind == "rio" or _kind == "ceibo" else 1
	res.has_shortcut = true
	for y: int in range(c[1] as int, (c[3] as int) + 1):
		for x: int in range(c[0] as int, (c[2] as int) + 1):
			if not _inside(x, y):
				continue
			var gate: bool = (
				x >= (c[4] as int)
				and x <= (c[6] as int)
				and y >= (c[5] as int)
				and y <= (c[7] as int)
			)
			if gate:
				res.shortcut_gates.append(y * _w + x)
				_m.set_tile(x, y, _pick_kind({"rio": 8, "ceibo": 9}, 14))
			elif _at(x, y) != 8:
				_m.set_tile(x, y, open)
	res.shortcut_lever = Vector2((c[8] as int) * TS + 8, (c[9] as int) * TS + 8)


func _walk(t: int) -> bool:
	return not TileMapData.is_solid_tile(t) and t != 8 and t != 9


func _sealed(r: Array, res: MapGenResult) -> void:
	var rx: float = r[0]
	var ry: float = r[1]
	var rad: float = r[2]
	res.sealed_open_tile = _pick_kind({"ceibo": 12, "pantano": 10}, 1)
	for y: int in range(2, _h - 2):
		for x: int in range(2, _w - 2):
			var d: float = _dist(x, y, rx, ry)
			if d > rad + 0.3 and d <= rad + 1.3 and _walk(_at(x, y)):
				_m.set_tile(x, y, 14)
				res.sealed_gates.append(y * _w + x)
	if _kind != "ceibo" and _kind != "pantano":
		for y: int in range(2, _h - 2):
			for x: int in range(2, _w - 2):
				var d: float = _dist(x, y, rx, ry)
				if d > rad + 1.3 and d <= rad + 2.3 and _at(x, y) == 1:
					_m.set_tile(x, y, 16)
	var gx: float = rx
	var gy: float = ry
	if res.sealed_gates.size() > 0:
		gx = 0.0
		gy = 0.0
		for i: int in res.sealed_gates:
			gx += i % _w
			gy += floori(float(i) / _w)
		gx /= res.sealed_gates.size()
		gy /= res.sealed_gates.size()
	var best: int = _find_eye(gx, gy, rx, ry, rad)
	if best >= 0:
		_m.tiles[best] = 15
		res.eye_index = best
		for d: int in [-1, 1, -_w, _w]:
			if _m.tiles[best + d] == 11:
				_m.tiles[best + d] = 1
	else:
		for i: int in res.sealed_gates:
			_m.tiles[i] = res.sealed_open_tile


func _find_eye(gx: float, gy: float, rx: float, ry: float, rad: float) -> int:
	var best: int = -1
	var bd: float = 1e9
	for y: int in range(2, _h - 2):
		for x: int in range(2, _w - 2):
			var t: int = _at(x, y)
			if not (t == 3 or t == 4 or t == 9):
				continue
			var d: float = _dist(x, y, gx, gy)
			var dr: float = _dist(x, y, rx, ry)
			if d < 2.5 or d > 7.0 or dr < rad + 2.0:
				continue
			var nb: int = 0
			for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var tt: int = _at(x + q.x, y + q.y)
				if _walk(tt) and tt != 14 and tt != 11:
					nb += 1
			if nb > 0 and absf(d - 4.0) < bd:
				bd = absf(d - 4.0)
				best = y * _w + x
	return best
