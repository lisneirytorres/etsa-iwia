class_name Tutorial
extends RefCounted
## Tutorial de siete pasos (tutGo L1182, tutDone L1203, tutSkip L1205, updTut L1206).
## El paso 6 se completa al comer con R o al llegar a su máximo, no al recoger (OBS-07).

const STEPS: int = 7
const WAIT: float = 1.8
const AHEAD: float = 70.0
const AHEAD_SWAP: float = 50.0
const AHEAD_FEATHER: float = 36.0
const MOVE_NEEDED: float = 50.0
const PRACTICE_HP: float = 4.0
const THORN_HP: float = 999.0
const THORN_CD: float = 0.5
const STEP6_HP_RATIO: float = 0.7
const DOVE_START: Vector2 = Vector2(60, -20)
const DOVE_FOLLOW: Vector2 = Vector2(50, -22)
const DOVE_ABOVE_NPC: float = 14.0
const DOVE_SMOOTH: float = 3.0
const PALM_TILE: int = 6
const COLOR_GOOD: Color = Color("#7cff7a")
const COLOR_LATE: Color = Color("#9ad0ff")
const COLOR_BURST: Color = Color("#fff6c8")
const COLOR_SHADOW: Color = Color("#1a1024")

var step_i: int = 0
var step_t: float = 0.0
var total_t: float = 0.0
## Paso que empieza al terminar la espera (-1 sin espera).
var pending: int = -1
var wait: float = 0.0
var moved: float = 0.0
var swapped: bool = false
var ate: bool = false
var completed: bool = false
var dove_pos: Vector2 = Vector2.ZERO

var _lay: LevelLayout
var _ev: GameEvents
var _en: Enemies
var _birds: BirdSystem
var _mech: Mechanisms
var _combat: Combat
var _p: Player
var _run: RunState
var _last_pos: Vector2 = Vector2.ZERO
var _blocks0: int = 0


func _init(
	lay: LevelLayout,
	ev: GameEvents,
	en: Enemies,
	birds: BirdSystem,
	mech: Mechanisms,
	combat: Combat
) -> void:
	_lay = lay
	_ev = ev
	_en = en
	_birds = birds
	_mech = mech
	_combat = combat
	_ev.event.connect(_on_event)


func begin(p: Player, run: RunState) -> void:
	_p = p
	_run = run
	step_i = 0
	step_t = 0.0
	pending = -1
	completed = false
	p.weapon = 0
	_last_pos = p.pos
	dove_pos = p.pos + DOVE_START
	_ev.say("Sigue a la paloma blanca", 2.0)


func _on_event(kind: String, args: Array) -> void:
	if kind == "npc" and not args.is_empty() and args[0] == "paloma" and step_i == 6:
		completed = true


func on_weapon_switch(weapon: int) -> void:
	if weapon == 1:
		swapped = true


func on_ate() -> void:
	ate = true


## tutAh(): un punto adelante de Etsa, o atrás si adelante pasa de la casilla 23.
func _ahead(d: float) -> float:
	var limit: float = (_lay.map.width - 3) * TileMapData.TS
	return _p.pos.x + d if _p.pos.x + d <= limit else _p.pos.x - d


func _alive() -> int:
	return _en.list.filter(func(e: Enemy) -> bool: return not e.dead).size()


func _practice(kind: String, x: float, hp: float) -> Enemy:
	var e: Enemy = _en.spawn(kind, Vector2(x, _p.pos.y))
	e.hp = hp
	e.max_hp = hp
	return e


func _clear() -> void:
	for e: Enemy in _en.list:
		if not e.dead:
			e.dead = true
			_ev.burst(10, COLOR_SHADOW, e.pos - Vector2(0, 6), 70.0)


func go_step(n: int) -> void:
	step_i = n
	step_t = 0.0
	_blocks0 = _combat.blocks
	match n:
		1:
			_practice("sombra", _ahead(AHEAD), PRACTICE_HP).spd = 0.0
		2:
			swapped = _p.weapon == 1
			_practice("sombra", _ahead(AHEAD_SWAP), PRACTICE_HP).spd = 0.0
		3:
			_practice("espinero", _ahead(AHEAD), THORN_HP).cd = THORN_CD
			_ev.emit_event("codex", ["tantar"])
		4:
			_birds.feathers.append(
				{
					"pos": Vector2(_ahead(AHEAD_FEATHER), _p.pos.y),
					"sp": "perico",
					"done": false,
					"prog": 0.0,
					"opt": false
				}
			)
		5:
			_begin_eat_step()
		6:
			var x: float = (_lay.map.width - 4) * TileMapData.TS
			_mech.npcs.append({"pos": Vector2(x, _p.pos.y), "k": "paloma", "done": false})


func _begin_eat_step() -> void:
	ate = false
	_mech.eat_cd = 0.0
	_run.hp = minf(_run.hp, roundf(_run.max_hp * STEP6_HP_RATIO))
	var fx: float = _ahead(AHEAD)
	_mech.drop_at(Vector2(fx, _p.pos.y))
	if _mech.tut_palm_id >= 0:
		return
	var m: TileMapData = _lay.map
	var tx0: int = floori(fx / TileMapData.TS)
	var ty0: int = floori(_p.pos.y / TileMapData.TS) - 1
	for s: Vector2i in [
		Vector2i(tx0 + 1, ty0),
		Vector2i(tx0, ty0),
		Vector2i(tx0 - 1, ty0),
		Vector2i(tx0, ty0 - 1),
		Vector2i(tx0, ty0 + 2)
	]:
		if (
			s.x > 1
			and s.y > 1
			and s.x < m.width - 2
			and s.y < m.height - 2
			and m.tile(s.x, s.y) == 0
		):
			m.set_tile(s.x, s.y, PALM_TILE)
			_mech.tut_palm_id = s.y * m.width + s.x
			_ev.emit_event("repaint", [PackedInt32Array([_mech.tut_palm_id])])
			return


func _done(n: int) -> void:
	pending = n
	wait = WAIT
	var ok: bool = step_t <= (Tuning.TUT_MAX[step_i] as float)
	_ev.float_text(
		"¡Bien hecho!" if ok else "¡Sigamos!",
		COLOR_GOOD if ok else COLOR_LATE,
		_p.pos - Vector2(0, 32)
	)
	_ev.tone(660.0, 0.07, "triangle", 0.04, 0.0)
	_ev.tone(990.0, 0.1, "triangle", 0.04, 0.0, 0.07)
	_ev.burst(8, COLOR_BURST, _p.pos - Vector2(0, 14), 50.0)


func step(dt: float, p: Player, run: RunState) -> void:
	_p = p
	_run = run
	if completed:
		return
	total_t += dt
	moved += p.pos.distance_to(_last_pos)
	_last_pos = p.pos
	if pending >= 0:
		wait -= dt
		if wait <= 0:
			var n: int = pending
			pending = -1
			go_step(n)
		return
	step_t += dt
	_check_step(p, run)
	_move_dove(dt, p)


func _check_step(p: Player, run: RunState) -> void:
	var ready: bool = step_t >= (Tuning.TUT_MIN[step_i] as float)
	var late: bool = step_t > (Tuning.TUT_MAX[step_i] as float)
	var alive: int = _alive()
	match step_i:
		0:
			if (ready and moved > MOVE_NEEDED) or late:
				_done(1)
		1:
			if (ready and alive == 0) or late:
				_clear()
				_done(2)
		2:
			if (ready and swapped and alive == 0) or late:
				_clear()
				_done(3)
			elif ready and alive == 0:
				_practice("sombra", _ahead(AHEAD_SWAP), PRACTICE_HP).spd = 0.0
				_ev.say("Primero cambia al Nanki", 1.5)
		3:
			if (ready and _combat.blocks - _blocks0 >= 1) or late:
				_clear()
				_done(4)
		4:
			var all_done: bool = (
				not _birds.feathers.is_empty()
				and _birds.feathers.all(func(f: Dictionary) -> bool: return f["done"])
			)
			if (ready and all_done) or late:
				for f: Dictionary in _birds.feathers:
					if not f["done"]:
						_birds.revive(f, p, run)
				_done(5)
		5:
			# updTut() L1704: comer con Z (no recoger) completa el paso; si se acaba el tiempo
			# sin comer, la marca tutFull llena la vida al entrar al Nivel 1 (PEND-10 cerrado).
			if (ready and ate) or late:
				_mech.picks.clear()
				if not ate and not run.flags.has("tutFull"):
					run.flags.append("tutFull")
				_done(6)
		6:
			if late:
				completed = true


func _move_dove(dt: float, p: Player) -> void:
	var target: Vector2 = p.pos + DOVE_FOLLOW
	if step_i == 6:
		for n: Dictionary in _mech.npcs:
			if n["k"] == "paloma":
				target = (n["pos"] as Vector2) - Vector2(0, DOVE_ABOVE_NPC)
	dove_pos += (target - dove_pos) * minf(1.0, dt * DOVE_SMOOTH)


## tutSkip(): Tab o botón Saltar.
func skip(p: Player, run: RunState) -> void:
	_p = p
	run.hp = run.max_hp
	_mech.picks.clear()
	_clear()
	for f: Dictionary in _birds.feathers:
		f["done"] = true
	for k: String in ["nanki", "tantar"]:
		_ev.emit_event("codex", [k])
	_ev.say("Tutorial saltado", 1.5)
	completed = true


func panel_text(touch: bool) -> String:
	if pending >= 0:
		return "¡Bien! Siguiente paso..."
	return (Texts.TUTT if touch else Texts.TUT)[step_i]


func panel_footer(touch: bool) -> String:
	var tail: String = "Botón: Saltar tutorial" if touch else "Tab: saltar tutorial"
	return "Paso %d/%d  ·  %s" % [step_i + 1, STEPS, tail]


func bar_fraction() -> float:
	return clampf(1.0 - step_t / (Tuning.TUT_MAX[step_i] as float), 0.0, 1.0)
