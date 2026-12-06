class_name Enemies
extends RefCounted
## Lista de enemigos del nivel, aparición inicial, monstruitos de cada pluma y refuerzos
## (loadLevel L999-L1001, freeSpot L986, L1319).

const FIRST_SPAWN_AT: float = 2.0
const FREE_SPOT_TRIES: int = 40
const EDGE_MARGIN: float = 40.0
const INITIAL_MIN: float = 140.0
const INITIAL_MAX: float = 600.0
const REINFORCE_MIN: float = 170.0
const REINFORCE_MAX: float = 260.0
const SPAWN_CLOUD: Color = Color("#2a1040")

var list: Array[Enemy] = []
var spawn_t: float = 0.0

var _w: EnemyWorld
var _lc: Dictionary = {}


func _init(w: EnemyWorld) -> void:
	_w = w


func begin_level(lay: LevelLayout) -> void:
	list.clear()
	_lc = Stages.LCF[lay.stage_id]
	spawn_t = FIRST_SPAWN_AT
	for i: int in _lc["n0"] as int:
		var s: Array = free_spot(INITIAL_MIN, INITIAL_MAX)
		if not s.is_empty():
			list.append(_make(_pick_mix(), s[0] as Vector2))
	var nz: int = Stages.LZ.get(lay.stage_id, 0)
	for fi: int in lay.feathers.size():
		var f: Vector2 = lay.feathers[fi]["pos"]
		for k: int in nz:
			var at := Vector2(f.x + _w.rng.randf_range(-20, 20), f.y + _w.rng.randf_range(-14, 14))
			var e: Enemy = _make("lazo", at)
			e.anchor = Vector2(f.x + cos(k * 2.4) * 22.0, f.y + sin(k * 2.4) * 16.0)
			e.ph = (k + fi) % 3
			e.t = k * 1.3
			list.append(e)


func _make(k: String, at: Vector2) -> Enemy:
	return Enemy.make(k, at, _w.stage_index, _w.reg, _w.rng)


## Crea un enemigo y lo agrega a la lista (emboscada, ayudas de otras etapas).
func spawn(k: String, at: Vector2) -> Enemy:
	var e: Enemy = _make(k, at)
	list.append(e)
	return e


func _pick_mix() -> String:
	var mix: Array = _lc["mix"]
	return mix[_w.rng.pick_index(mix.size())]


## freeSpot(): [] si no hay lugar libre tras 40 intentos.
func free_spot(min_d: float, max_d: float) -> Array:
	var m: TileMapData = _w.map
	var p: Vector2 = _w.player.pos
	for i: int in FREE_SPOT_TRIES:
		var a: float = _w.rng.randf_range(0.0, 6.283)
		var d: float = _w.rng.randf_range(min_d, max_d)
		var x: float = p.x + cos(a) * d
		var y: float = p.y + sin(a) * d
		var inside: bool = (
			x > EDGE_MARGIN
			and y > EDGE_MARGIN
			and x < m.width * TileMapData.TS - EDGE_MARGIN
			and y < m.height * TileMapData.TS - EDGE_MARGIN
		)
		if not inside or m.box_hit(x, y, 6):
			continue
		var t: int = m.tile_at(x, y)
		if t != 2 and t != 11 and t != 8 and t != 9:
			return [Vector2(x, y)]
	return []


func step(dt: float, exit_open: bool, arena_active: bool) -> void:
	_reinforce(dt, exit_open, arena_active)
	for e: Enemy in list:
		if not e.dead:
			EnemyAI.update(e, dt, _w)
	list = list.filter(func(e: Enemy) -> bool: return not e.dead)


func _reinforce(dt: float, exit_open: bool, arena_active: bool) -> void:
	if _lc.is_empty() or (_lc["cap"] as int) <= 0 or exit_open or arena_active:
		return
	spawn_t -= dt
	if spawn_t > 0:
		return
	spawn_t = _lc["rate"]
	var live: int = list.filter(func(e: Enemy) -> bool: return e.kind != "lazo").size()
	if live >= (_lc["cap"] as int):
		return
	var s: Array = free_spot(REINFORCE_MIN, REINFORCE_MAX)
	if s.is_empty():
		return
	var at: Vector2 = s[0]
	list.append(_make(_pick_mix(), at))
	_w.ev.burst(10, SPAWN_CLOUD, at - Vector2(0, 6), 50.0)
