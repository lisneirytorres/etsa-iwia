class_name MapGen
extends RefCounted
## Port línea a línea de genMap() (L701-L733): mapas sin LV (el tutorial). Mantiene el
## mismo orden y número de llamadas a sr() para salir igual casilla por casilla.

var _rng: SeededRng
var _m: TileMapData
var _w: int = 0
var _h: int = 0


func generate(stage_id: String, lc: Dictionary, reg: int) -> MapGenResult:
	_w = lc["w"]
	_h = lc["h"]
	_m = TileMapData.new(_w, _h)
	_rng = SeededRng.new(lc["seed"] as int)
	var tut: bool = stage_id == "tut"
	var mini: bool = stage_id == "mini"
	var has_npc: bool = not (lc["npc"] as String).is_empty()
	var n_feathers: int = lc["n"]
	_border(reg)
	if lc["river"] as bool:
		_river(lc["seed"] as int)
	_clusters(8.0 if mini else (0.0 if tut else float(_w * _h) / 30.0), reg != 0 or mini)
	_decor()
	if not mini and not tut:
		for i: int in 5:
			var x: int = floori(_rng.next_range(3, _w - 3))
			var y: int = floori(_rng.next_range(3, _h - 3))
			if _at(x, y) == 0 or _at(x, y) == 5:
				_m.set_tile(x, y, 6)
	var res := MapGenResult.new()
	res.map = _m
	res.start = Vector2i(3, 6 if tut else floori(_h / 2.0))
	for i: int in n_feathers:
		var fx: int = floori(_w * (0.28 + (i * 0.56) / maxf(1.0, n_feathers - 1.0)))
		res.feathers.append(Vector2i(fx, floori(_rng.next_range(3, _h - 4))))
	res.exit = Vector2i(_w - 4, floori(_rng.next_range(3, _h - 4)))
	if has_npc:
		res.npc = Vector2i(floori(_w * 0.42), floori(_rng.next_range(4, _h - 5)))
	var way: Array[Vector2i] = [res.start]
	way.append_array(res.feathers)
	if has_npc:
		way.insert(2, res.npc)
	way.append(res.exit)
	if tut:
		way = [res.start, Vector2i(_w - 4, res.start.y)]
	for i: int in way.size() - 1:
		_carve(way[i], way[i + 1])
	_clear(res.start, 2)
	for p: Vector2i in res.feathers:
		_clear(p, 2)
	_clear(res.exit, 2)
	if has_npc:
		_clear(res.npc, 2)
	if mini:
		for y: int in range(3, _h - 3):
			for x: int in range(3, _w - 3):
				var d: float = sqrt(pow(x - _w / 2.0, 2.0) + pow(y - _h / 2.0, 2.0))
				if TileMapData.is_solid_tile(_at(x, y)) and d < 6.0:
					_m.set_tile(x, y, 0)
	return res


func _at(x: int, y: int) -> int:
	return _m.tile(x, y)


func _border(reg: int) -> void:
	for y: int in _h:
		for x: int in _w:
			if x < 2 or y < 2 or x >= _w - 2 or y >= _h - 2:
				_m.set_tile(x, y, 4 if reg != 0 and _rng.next_float() < 0.3 else 3)


func _river(seed_value: int) -> void:
	for x: int in range(2, _w - 2):
		var ry: int = floori(_h * 0.5 + sin(x * 0.2 + seed_value) * _h * 0.2)
		for k: int in range(-1, 2):
			if ry + k > 1 and ry + k < _h - 2:
				_m.set_tile(x, ry + k, 2)


func _clusters(count: float, rocks: bool) -> void:
	var i: int = 0
	while i < count:
		var cx: int = floori(_rng.next_range(2, _w - 2))
		var cy: int = floori(_rng.next_range(2, _h - 2))
		var r: int = 0 if _rng.next_float() < 0.5 else 1
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if _at(cx + dx, cy + dy) == 0 and _rng.next_float() < 0.8:
					_m.set_tile(cx + dx, cy + dy, 4 if rocks and _rng.next_float() < 0.4 else 3)
		i += 1


func _decor() -> void:
	for y: int in range(2, _h - 2):
		for x: int in range(2, _w - 2):
			if _at(x, y) == 0:
				var v: float = _rng.next_float()
				if v < 0.07:
					_m.set_tile(x, y, 5)
				elif v < 0.11:
					_m.set_tile(x, y, 7)


func _carve(a: Vector2i, b: Vector2i) -> void:
	var x: int = a.x
	var y: int = a.y
	var guard: int = 0
	while (x != b.x or y != b.y) and guard < 999:
		guard += 1
		if (_rng.next_float() < 0.6 and x != b.x) or y == b.y:
			x += signi(b.x - x)
		else:
			y += signi(b.y - y)
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var nx: int = x + dx
				var ny: int = y + dy
				if (
					TileMapData.is_solid_tile(_at(nx, ny))
					and nx > 1
					and ny > 1
					and nx < _w - 2
					and ny < _h - 2
				):
					_m.set_tile(nx, ny, 0)
		if _at(x, y) != 2:
			_m.set_tile(x, y, 1)


func _clear(p: Vector2i, r: int) -> void:
	for dy: int in range(-r, r + 1):
		for dx: int in range(-r, r + 1):
			var x: int = p.x + dx
			var y: int = p.y + dy
			if x > 1 and y > 1 and x < _w - 2 and y < _h - 2 and _at(x, y) != 1 and _at(x, y) != 2:
				_m.set_tile(x, y, 0)
