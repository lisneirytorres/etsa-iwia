class_name LevelLayout
extends RefCounted
## Parte determinista de loadLevel() (L990-L1022): genera el mapa y ubica a Etsa, la salida,
## las plumas, los personajes y objetos, los troncos del río, las zonas, la arena y la
## sombra perseguidora. Los enemigos (azar de la jugabilidad) se ubican en el spawner.

const TS: int = 16
const LOGS_PER_COLUMN: int = 4
const LOG_HEIGHT: float = 38.0
const CHASER_OFFSET_X: float = 80.0

var stage_id: String = ""
var map: TileMapData
var gen: MapGenResult
var player_start: Vector2 = Vector2.ZERO
var exit_pos: Vector2 = Vector2.ZERO
var last_safe: Vector2 = Vector2.ZERO
var chaser_pos: Vector2 = Vector2.ZERO
## {"pos": Vector2, "sp": String}
var feathers: Array[Dictionary] = []
## {"pos": Vector2, "k": String}
var npcs: Array[Dictionary] = []
## {"x", "y", "h", "vy", "c"} como en el prototipo.
var logs: Array[Dictionary] = []
## {"pos": Vector2, "r": float, "n": String}
var zones: Array[Dictionary] = []
var islands: Array[Vector2] = []
var cages: Array[Vector2] = []
var arena_state: int = 2
var arena_pos: Vector2 = Vector2.ZERO
var arena_radius: float = 0.0
var eye_index: int = -1
var eye_pos: Vector2 = Vector2.ZERO


static func stage_info(id: String) -> Dictionary:
	for st: Dictionary in Stages.LIST:
		if st["id"] == id:
			return st
	return {}


## semilla_mapa >= 0 genera otro mapa con esa semilla en vez de la de la etapa (lo usa el
## botón "Generar mapa nuevo" de la versión con nodos; el juego no la pasa).
static func build(id: String, run: RunState, rng: GameRng, semilla_mapa: int = -1) -> LevelLayout:
	var lay := LevelLayout.new()
	lay.stage_id = id
	var st: Dictionary = stage_info(id)
	var lc: Dictionary = Stages.LCF[id]
	if semilla_mapa >= 0:
		lc = lc.duplicate()
		lc["seed"] = semilla_mapa
	var reg: int = st["reg"]
	var lv: Dictionary = Stages.LV.get(id, {})
	if lv.is_empty():
		lay.gen = MapGen.new().generate(id, lc, reg)
	else:
		lay.gen = LevelGen.new().generate(id, lv, lc["seed"] as int, reg)
	lay.map = lay.gen.map
	lay.player_start = _px(lay.gen.start)
	lay.exit_pos = _px(lay.gen.exit)
	lay._place_feathers(st, run, rng)
	if not (lc["npc"] as String).is_empty():
		lay.npcs.append({"pos": _px(lay.gen.npc), "k": lc["npc"]})
	lay.last_safe = lay.player_start
	lay.chaser_pos = lay.player_start - Vector2(CHASER_OFFSET_X, 0)
	if not lv.is_empty():
		lay._place_level_extras(lv)
	if lay.gen.eye_index >= 0:
		lay.eye_index = lay.gen.eye_index
		lay.eye_pos = Vector2(
			(lay.gen.eye_index % lay.map.width) * TS + 8,
			floori(float(lay.gen.eye_index) / lay.map.width) * TS + 8
		)
	return lay


static func _px(t: Vector2i) -> Vector2:
	return Vector2(t.x * TS + 8, t.y * TS + 8)


static func _room_px(lv: Dictionary, i: int) -> Vector2:
	var r: Array = (lv["r"] as Array)[i]
	return Vector2(
		GameRng.js_round(r[0] as float) * TS + 8, GameRng.js_round(r[1] as float) * TS + 8
	)


func _place_feathers(st: Dictionary, run: RunState, rng: GameRng) -> void:
	var sps: Array = st.get("sp", [])
	for i: int in gen.feathers.size():
		var sp: String = "perico"
		if i < sps.size():
			sp = sps[i]
		elif run.birds.size() > 0 and rng != null:
			sp = run.birds[rng.pick_index(run.birds.size())]
		feathers.append({"pos": _px(gen.feathers[i]), "sp": sp})


func _place_level_extras(lv: Dictionary) -> void:
	var rooms: Array = lv["r"]
	var zn: Dictionary = lv["zn"]
	for k: Variant in zn:
		var i: int = k
		zones.append(
			{"pos": _room_px(lv, i), "r": ((rooms[i] as Array)[2] as float + 0.5) * TS, "n": zn[k]}
		)
	if lv["m"] == "rio" and lv.has("rv"):
		_place_logs(lv["rv"] as Array)
	for i: int in lv.get("cg", []) as Array:
		cages.append(_room_px(lv, i))
	for i: int in lv.get("hz", []) as Array:
		islands.append(_room_px(lv, i))
	var sec: Array = lv["sec"]
	npcs.append({"pos": _room_px(lv, sec[1] as int), "k": sec[0]})
	if gen.has_shortcut:
		npcs.append({"pos": gen.shortcut_lever, "k": "palanca"})
	var ar: Array = rooms[lv["ar"] as int]
	arena_state = 0
	arena_pos = Vector2((ar[0] as int) * TS + 8, (ar[1] as int) * TS + 8)
	arena_radius = ar[2]


func _place_logs(rivers: Array) -> void:
	var y0: float = 2.0 * TS
	var y1: float = (map.height - 2.0) * TS
	for rv: Array in rivers:
		for x: int in range(rv[0] as int, (rv[1] as int) + 1):
			var vy: float = 10 + ((x * 7) % 5) * 3
			for i: int in LOGS_PER_COLUMN:
				(
					logs
					. append(
						{
							"x": float(x * TS + 8),
							"y": y0 + (i * (y1 - y0)) / LOGS_PER_COLUMN + ((x * 37) % 50),
							"h": LOG_HEIGHT,
							"vy": vy,
							"c": (x + i) % 3 == 0,
						}
					)
				)
