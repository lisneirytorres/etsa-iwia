class_name Bot41
extends RefCounted
## Port de recursos/prototipo/pruebas/bot41.js: juega la 4.1 con teclas sobre la escena
## principal real a través de DebugHooks. "decent" juega con cuidado y "mediocre" comete
## errores (se mete al río, se confunde al quedarse sin dardos, no retrocede).
## Cada decisión ocurre cada 50 ms de juego (3 cuadros de 1/60 s), como el setInterval.

const SOLID: Array[int] = [3, 4, 6, 14, 15, 17]
const RIVERS: Array = [[19, 22], [37, 41]]
const FRAME: float = 1.0 / 60.0
const FRAMES_PER_TICK: int = 3
const TICK: float = FRAME * FRAMES_PER_TICK

var skill: String
var game: Node
var hooks: Object
var router: InputRouter
var rng := RandomNumberGenerator.new()
var held: Array[String] = []
var taps: Array[String] = []
var result: Dictionary = {}
## Última rama de decisión (para depurar).
var branch: String = ""

var _prev_hp: float = 100.0
var _prev_cht: int = 2
var _hp_min: float = 100.0
var _dmg_hits: int = 0
var _falls: int = 0
var _first_feather: float = -1.0
var _arena_t: float = -1.0
var _last: Vector2 = Vector2.ZERO
var _still_t: float = 0.0
var _confuse_t: float = 0.0
var _empty_wait: float = 0.0


func _init(main: Node, bot_skill: String, seed_value: int) -> void:
	game = main
	skill = bot_skill
	hooks = main.get_node("DebugHooks")
	router = main.get("router")
	rng.seed = seed_value
	(main.get("rng") as GameRng).set_seed(seed_value)


## Juega hasta ganar, morir o pasar cap_sec segundos de partida.
func play(cap_sec: float) -> Dictionary:
	hooks.call("go", 3)
	_frames(4 * FRAMES_PER_TICK)
	_boot()
	var guard: int = int(cap_sec / TICK) + 400
	while result.is_empty() and guard > 0:
		guard -= 1
		_tick(cap_sec)
		_frames(FRAMES_PER_TICK)
		_release_taps()
	_all_up()
	if result.is_empty():
		result = _finish(false, "guard")
	return result


func _frames(n: int) -> void:
	for i: int in n:
		game.call("_physics_process", FRAME)


func _boot() -> void:
	hooks.call("clear_ov")
	var flow: GameFlow = game.get("flow")
	var r: RunState = flow.run
	r.level = 1
	r.max_hp = 100.0
	r.hp = 100.0
	r.dmg = 1.0
	r.cht = 2
	r.poison = 0
	r.pk = {}
	r.birds.clear()
	r.flags.assign(["amuleto"])
	r.dove = 3
	r.time = 0.0
	r.kills = 0
	var w: StageWorld = game.get("world")
	w.player.ammo = 8
	w.player.weapon = 0


# ---------------------------------------------------------------- teclas
func _down(code: String) -> void:
	if held.has(code):
		return
	held.append(code)
	router.key_event(code, true, false)


func _up(code: String) -> void:
	if not held.has(code):
		return
	held.erase(code)
	router.key_event(code, false, false)


func _only(codes: Array[String]) -> void:
	for c: String in held.duplicate():
		if not codes.has(c):
			_up(c)
	for c: String in codes:
		_down(c)


func _all_up() -> void:
	for c: String in held.duplicate():
		_up(c)


func _tap(code: String) -> void:
	router.key_event(code, true, false)
	taps.append(code)


func _release_taps() -> void:
	for c: String in taps:
		if not held.has(c):
			router.key_event(c, false, false)
	taps.clear()


# ---------------------------------------------------------------- decisión
func _finish(win: bool, reason: String) -> Dictionary:
	var r: Dictionary = hooks.call("run")
	return {
		"skill": skill,
		"win": win,
		"reason": reason,
		"time": r["time"],
		"hpMin": _hp_min,
		"falls": _falls,
		"kills": r["kills"],
		"doveUsed": 3 - (r["dove"] as int),
		"firstFeather": _first_feather,
		"arenaT": _arena_t,
		"dmgHits": _dmg_hits,
	}


func _tick(cap_sec: float) -> void:
	var st: Dictionary = hooks.call("state")
	var r: Dictionary = hooks.call("run")
	if st["ov"] == "dead" or (r["hp"] as float) <= 0:
		result = _finish(false, "dead")
		return
	if st["scene"] == "camp" or (st["stageI"] as int) != 3:
		result = _finish(true, "exit")
		return
	if (r["time"] as float) >= cap_sec:
		result = _finish(false, "timeout")
		return
	if st["ov"] == "lvlup":
		_all_up()
		_tap("Digit1")
		return
	if st["ov"] in ["codex", "pause", "aves"]:
		_all_up()
		hooks.call("clear_ov")
		return
	_track(r, st)
	_play(r, st)


func _track(r: Dictionary, st: Dictionary) -> void:
	var hp: float = r["hp"]
	if hp < _prev_hp:
		_dmg_hits += 1
		if _prev_hp - hp >= 5 and _prev_hp - hp <= 7:
			_falls += 1
	_prev_hp = hp
	_prev_cht = r["cht"]
	_hp_min = minf(_hp_min, hp)
	if _first_feather < 0 and (st["feas"] as Array).has(true):
		_first_feather = r["time"]


func _play(r: Dictionary, st: Dictionary) -> void:
	var p: Dictionary = hooks.call("player")
	var pp := Vector2(p["x"] as float, p["y"] as float)
	var m: Dictionary = hooks.call("map")
	var arena: Dictionary = m["arena"]
	if _arena_t < 0 and (arena["st"] as int) == 1:
		_arena_t = r["time"]
	var decent: bool = skill == "decent"
	_still_t = _still_t + TICK if pp.distance_to(_last) < 1.5 else 0.0
	_last = pp
	_confuse_t -= TICK
	_empty_wait -= TICK
	_resources(p, r, arena, decent)
	var ex: Array = m["ex"]
	var tg: Dictionary = {"pos": Vector2(ex[0] as float, ex[1] as float), "k": "exit"}
	if not st["exitOpen"]:
		for f: Dictionary in hooks.call("feas") as Array:
			if not f["done"]:
				var fp: Array = f["pos"]
				tg = {"pos": Vector2(fp[0] as float, fp[1] as float), "k": "feather"}
				break
	var ents: Array = hooks.call("ents")
	var near: Dictionary = {}
	var nd: float = 1e9
	var lazo_d: float = 1e9
	for e: Dictionary in ents:
		var d: float = pp.distance_to(Vector2(e["x"] as float, e["y"] as float))
		if e["k"] == "lazo":
			lazo_d = minf(lazo_d, d)
		elif d < nd:
			nd = d
			near = e
	var threat: bool = not near.is_empty() and nd < (130.0 if decent else 90.0)
	var melee: bool = (not near.is_empty() and nd < 36) or lazo_d < 32
	var tpos: Vector2 = tg["pos"]
	if tg["k"] == "feather" and pp.distance_to(tpos) < 14:
		if not decent or lazo_d >= 48:
			var keys: Array[String] = ["KeyE"]
			if threat:
				keys.append("KeyJ")
			branch = "blow"
			_only(keys)
			return
	branch = "river"
	if _river(pp, tpos, m["logs"] as Array, threat, decent):
		return
	var keys: Array[String] = []
	if threat:
		keys.append("KeyJ")
	branch = "kite"
	# D-12: al retroceder contra una pared, el .tsx se quedaba quieto; aquí, tras 5 s sin
	# moverse, deja de retroceder y sigue el camino (que ya tiene su desvío por atasco).
	if decent and melee and not near.is_empty() and _still_t <= 5:
		var u: Vector2 = (pp - Vector2(near["x"] as float, near["y"] as float)).normalized()
		_steer(pp, pp + u * 40, keys)
		return
	if not decent and melee and rng.randf() < 0.35:
		_only(["KeyJ"])
		return
	branch = "path"
	var dest: Vector2 = tpos
	if _still_t > 5:
		dest = pp + Vector2(80 if rng.randf() < 0.5 else -40, 40 if rng.randf() < 0.5 else -40)
		_still_t = 0.0
	var path: Array[Vector2i] = _bfs(pp / 16.0, dest / 16.0, m)
	var way: Vector2 = dest
	if not path.is_empty():
		var s: Vector2i = path[mini(2, path.size() - 1)]
		way = Vector2(s.x * 16 + 8, s.y * 16 + 8)
	_steer(pp, way, keys)


func _steer(pp: Vector2, to: Vector2, keys: Array[String]) -> void:
	if to.x > pp.x + 3:
		keys.append("KeyD")
	elif to.x < pp.x - 3:
		keys.append("KeyA")
	if to.y > pp.y + 3:
		keys.append("KeyS")
	elif to.y < pp.y - 3:
		keys.append("KeyW")
	_only(keys)


func _resources(p: Dictionary, r: Dictionary, arena: Dictionary, decent: bool) -> void:
	var ammo: int = p["ammo"]
	var hp: float = r["hp"]
	var can_eat: bool = hp < (r["maxHp"] as float) and (r["cht"] as int) > 0
	if ammo <= 0:
		if decent:
			_tap("KeyC")
		elif _empty_wait <= 0 and _confuse_t <= 0:
			_confuse_t = 0.8 + rng.randf() * 0.8
			_empty_wait = 0.01
		elif _confuse_t <= 0:
			_tap("KeyC")
	elif decent and ammo <= 2:
		_tap("KeyC")
	if can_eat and hp <= (70.0 if decent else 40.0):
		_tap("KeyR")
	var dove: int = r["dove"]
	if decent and dove > 0 and (hp <= 28 or ((arena["st"] as int) == 1 and hp <= 50)):
		_tap("KeyV")


## Cruce del río: espera un tronco en la orilla y lo cruza caminando.
func _river(pp: Vector2, tpos: Vector2, logs: Array, threat: bool, decent: bool) -> bool:
	var rv: Array = _river_between(pp.x, tpos.x)
	var on_log: bool = false
	for lg: Dictionary in logs:
		var lx: float = lg["x"]
		var ly: float = lg["y"]
		if absf(pp.x - lx) <= 12 and pp.y >= ly - 6 and pp.y <= ly + (lg["h"] as float) + 6:
			on_log = true
	if rv.is_empty() and not on_log:
		return false
	var going_right: bool = rv.is_empty() or rv[2]
	var band: Array = rv
	if band.is_empty():
		band = [19, 22]
		for b: Array in RIVERS:
			if pp.x / 16 >= (b[0] as int) - 1 and pp.x / 16 <= (b[1] as int) + 1:
				band = b
	var left: int = band[0]
	var right: int = band[1]
	var bank_x: float = left * 16 - 10 if going_right else right * 16 + 26
	var keys: Array[String] = ["KeyD" if going_right else "KeyA"]
	if on_log:
		if threat:
			keys.append("KeyJ")
		_only(keys)
		return true
	if not decent and rng.randf() < 0.22 and pp.x > left * 16 - 30 and pp.x < right * 16 + 30:
		_only(keys)
		return true
	var tol: float = 18.0 if decent else 8.0
	var best: Dictionary = {}
	var bd: float = 1e9
	for lg: Dictionary in logs:
		var lx: float = lg["x"]
		if lx < left * 16 or lx > right * 16 + 16:
			continue
		var mid: float = (lg["y"] as float) + (lg["h"] as float) * 0.45
		var vy: float = lg["vy"] if (lg["vy"] as float) != 0 else 1.0
		var eta: float = (pp.y - mid) / vy
		var score: float = absf(mid - pp.y) + (0.0 if eta > 0 and eta < 1.2 else 20.0)
		if score < bd:
			bd = score
			best = lg
	var ty: float = pp.y
	if not best.is_empty():
		ty = (best["y"] as float) + (best["h"] as float) * 0.45
		if absf(ty - pp.y) <= tol and absf(pp.x - bank_x) < 22:
			_only(keys)
			return true
	var k2: Array[String] = []
	if threat:
		k2.append("KeyJ")
	_steer(pp, Vector2(bank_x, ty), k2)
	return true


static func _river_between(x0: float, x1: float) -> Array:
	var a: float = minf(x0, x1) / 16
	var b: float = maxf(x0, x1) / 16
	for rv: Array in RIVERS:
		if a < (rv[0] as int) + 0.2 and b > (rv[1] as int) - 0.2:
			return [rv[0], rv[1], x1 > x0]
	return []


static func _passable(m: Dictionary, x: int, y: int) -> bool:
	var mw: int = m["MW"]
	var mh: int = m["MH"]
	if x < 1 or y < 1 or x >= mw - 1 or y >= mh - 1:
		return false
	var t: int = (m["M"] as Array)[y * mw + x]
	return not SOLID.has(t) and t != 8 and t != 9


static func _bfs(s: Vector2, t: Vector2, m: Dictionary) -> Array[Vector2i]:
	var mw: int = m["MW"]
	var sx: int = int(s.x)
	var sy: int = int(s.y)
	var tx: int = int(t.x)
	var ty: int = int(t.y)
	if not _passable(m, tx, ty):
		var best: int = 99
		var bt := Vector2i(tx, ty)
		for dy: int in range(-3, 4):
			for dx: int in range(-3, 4):
				if _passable(m, tx + dx, ty + dy) and absi(dx) + absi(dy) < best:
					best = absi(dx) + absi(dy)
					bt = Vector2i(tx + dx, ty + dy)
		tx = bt.x
		ty = bt.y
	if not _passable(m, sx, sy):
		for d: Vector2i in [
			Vector2i(0, 0),
			Vector2i(1, 0),
			Vector2i(-1, 0),
			Vector2i(0, 1),
			Vector2i(0, -1),
			Vector2i(1, 1),
			Vector2i(-1, 1),
			Vector2i(1, -1),
			Vector2i(-1, -1)
		]:
			if _passable(m, sx + d.x, sy + d.y):
				sx += d.x
				sy += d.y
				break
	var start: int = sy * mw + sx
	var goal: int = ty * mw + tx
	var q: Array[int] = [start]
	var prev: Dictionary = {start: -1}
	var i: int = 0
	var found: bool = false
	while i < q.size() and i < 2000:
		var id: int = q[i]
		i += 1
		if id == goal:
			found = true
			break
		var x: int = id % mw
		var y: int = id / mw
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: int = (y + d.y) * mw + x + d.x
			if prev.has(n) or not _passable(m, x + d.x, y + d.y):
				continue
			prev[n] = id
			q.append(n)
	var path: Array[Vector2i] = []
	if not found:
		return path
	var cur: int = goal
	while cur != start and cur != -1:
		path.push_front(Vector2i(cur % mw, cur / mw))
		cur = prev[cur]
	return path
