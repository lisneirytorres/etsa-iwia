class_name BirdSystem
extends RefCounted
## Plumas, soplido, revivir aves, salida y Yápankam en la vista cenital
## (revive L1143, callDove L1124, shortcut L1113, chirp L488, soplido L1250-L1259).

const BLOW_RADIUS: float = 14.0
const BLOW_SECONDS: float = 1.2
const BLOW_STEPS: float = 6.0
const REVIVE_EXP: int = 20
const EXIT_SAY_DELAY: float = 1.2
const EXIT_SAY: String = "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
const DOVE_HEAL: float = 40.0
const DOVE_REVEAL: float = 12.0
const DOVE_LAZO_RADIUS: float = 240.0
const DOVE_STUN_RADIUS: float = 160.0
const DOVE_STUN: float = 4.0
const DOVE_DAMAGE: float = 60.0
const DOVE_DAMAGE_JAGUAR: float = 120.0
const PLAIN_NAMES: Array[String] = ["perico", "paloma", "garza"]
const SPECIES_TOTAL: int = 10

## {"pos": Vector2, "sp": String, "done": bool, "prog": float, "opt": bool}
var feathers: Array[Dictionary] = []
var exit_open: bool = false
## Revelación de Yápankam (P.pal).
var reveal_t: float = 0.0
## Puntos del camino abierto (trail).
var trail: Array[Vector2] = []

var _lay: LevelLayout
var _ev: GameEvents
var _rng: GameRng
var _stage: Dictionary
var _exit_say_t: float = -1.0


func _init(lay: LevelLayout, ev: GameEvents, rng: GameRng) -> void:
	_lay = lay
	_ev = ev
	_rng = rng
	_stage = LevelLayout.stage_info(lay.stage_id)
	for f: Dictionary in lay.feathers:
		feathers.append({"pos": f["pos"], "sp": f["sp"], "done": false, "prog": 0.0, "opt": false})


static func count(run: RunState) -> int:
	return run.birds.size() + (1 if run.has_amulet() else 0)


## Códices encolados al entrar al nivel (REQ-AVE-020); codex() ignora los ya vistos.
func begin_stage(run: RunState) -> void:
	if run.has_amulet():
		_ev.emit_event("codex", ["paloma"])
	if run.birds.size() > 0:
		_ev.emit_event("codex", ["aves"])


func _mandatory_done() -> bool:
	for f: Dictionary in feathers:
		if not f["opt"] and not f["done"]:
			return false
	return true


func step(dt: float, p: Player, run: RunState, blow_held: bool) -> void:
	reveal_t = maxf(0.0, reveal_t - dt)
	if _exit_say_t >= 0.0:
		_exit_say_t -= dt
		if _exit_say_t < 0.0:
			_ev.say(EXIT_SAY, Tuning.TOAST_MAX_SECONDS)
	var near: Dictionary = {}
	for f: Dictionary in feathers:
		if not f["done"] and (f["pos"] as Vector2).distance_to(p.pos) < BLOW_RADIUS:
			near = f
	if blow_held and not near.is_empty() and p.dash <= 0:
		p.blowing = true
		var before: float = near["prog"]
		var prog: float = minf(1.0, before + dt / BLOW_SECONDS)
		near["prog"] = prog
		if floori(prog * BLOW_STEPS) != floori(before * BLOW_STEPS):
			_ev.emit_event("noise", [0.2, 900.0 + prog * 900.0, 1.2, 0.04])
		_ev.emit_event("breath", [p.pos - Vector2(0, 18), near["pos"]])
		if prog >= 1.0:
			revive(near, p, run)
	else:
		p.blowing = false
		for f: Dictionary in feathers:
			if not f["done"]:
				f["prog"] = maxf(0.0, (f["prog"] as float) - dt)


func revive(f: Dictionary, p: Player, run: RunState) -> void:
	if f["done"]:
		return
	f["done"] = true
	run.revived += 1
	p.blowing = false
	_ev.emit_event("exp", [REVIVE_EXP])
	var cf: int = Stages.CUTF.get(_lay.stage_id, 0)
	if cf > 0 and _mandatory_done():
		run.revived += cf
		_ev.emit_event("exp", [REVIVE_EXP * cf])
	var sp: String = f["sp"]
	var at: Vector2 = f["pos"]
	_ev.emit_event("revive_fx", [sp, at])
	_ev.shake(3.0)
	chirp(_ev, sp)
	_ev.tone((Tuning.PEN[run.revived % 8] as float) * 2.0, 0.6, "sine", 0.04, 0.0, 0.1)
	_ev.say(_revive_message(sp, run), _revive_seconds(sp, run))
	if _mandatory_done() and _stage.get("k", "") == "lvl" and not exit_open:
		exit_open = true
		_exit_say_t = EXIT_SAY_DELAY


func _is_new_species(sp: String, run: RunState) -> bool:
	var news: Array = _stage.get("sp", [])
	return not PLAIN_NAMES.has(sp) and news.has(sp) and not run.has_bird(sp)


func _revive_message(sp: String, run: RunState) -> String:
	if PLAIN_NAMES.has(sp):
		return "¡Un %s vuelve a volar!" % sp
	var ab: Dictionary = Birds.AB[sp]
	if _is_new_species(sp, run):
		return "¡%s revivió! Al final del nivel te dará: %s" % [ab["n"], ab["a"]]
	return "¡Un %s vuelve a volar!" % (ab["n"] as String).to_lower()


func _revive_seconds(sp: String, run: RunState) -> float:
	return Tuning.NEW_SPECIES_TOAST_SECONDS if _is_new_species(sp, run) else 2.0


## callDove() en la vista cenital.
func call_dove(
	p: Player, run: RunState, enemies: Array[Enemy], combat: Combat, mech: Mechanisms
) -> void:
	if not run.has_amulet():
		_ev.say("Aún no tienes el amuleto de Yápankam", 1.8)
		return
	if run.dove <= 0:
		_ev.say("Ya llamaste a Yápankam tres veces", 2.0)
		return
	run.dove -= 1
	reveal_t = DOVE_REVEAL
	chirp(_ev, "paloma")
	_ev.tone(523.0, 0.6, "triangle", 0.05, 0.0)
	_ev.tone(659.0, 0.6, "triangle", 0.05, 0.0, 0.12)
	_ev.tone(784.0, 0.9, "triangle", 0.05, 0.0, 0.24)
	_ev.shake(6.0)
	p.heal(DOVE_HEAL, run, _ev)
	combat.projectiles = combat.projectiles.filter(func(x: Projectile) -> bool: return not x.foe)
	_ev.emit_event("chaser_calm", [])
	for e: Enemy in enemies:
		if e.dead:
			continue
		var d: float = e.pos.distance_to(p.pos)
		if e.kind == "lazo" and d < DOVE_LAZO_RADIUS:
			combat.kill(e, run)
		elif d < DOVE_STUN_RADIUS:
			e.stun = maxf(e.stun, DOVE_STUN)
			var base: float = DOVE_DAMAGE_JAGUAR if e.kind == "jaguar" else DOVE_DAMAGE
			combat.hit_enemy(e, base, "a", Vector2.ZERO, false, run)
	_ev.emit_event("ring", [p.pos, DOVE_STUN_RADIUS, 0.6])
	mech.reveal_chest()
	if _stage.get("k", "") == "lvl":
		open_path(p, mech)
	_ev.say(_dove_message(run.dove), 3.0)


static func _dove_message(left: int) -> String:
	if left <= 0:
		return "Yápankam te ayudó. Ya no te quedan llamadas."
	if left == 1:
		return "Yápankam te ayudó. Te queda 1 llamada."
	return "Yápankam te ayudó. Te quedan %d llamadas." % left


## shortcut(): línea en casillas hasta la pluma pendiente más cercana (o la salida) que
## abre bloques de 2 x 2. Por P-AVE-07 nunca abre espinas (14) ni el ojo de piedra (15).
func open_path(p: Player, mech: Mechanisms) -> void:
	var target: Vector2 = _lay.exit_pos
	var bd: float = 1e9
	for f: Dictionary in feathers:
		if not f["done"]:
			var d: float = (f["pos"] as Vector2).distance_to(p.pos)
			if d < bd:
				bd = d
				target = f["pos"]
	var m: TileMapData = _lay.map
	var ts: float = TileMapData.TS
	var x0: int = floori(p.pos.x / ts)
	var y0: int = floori(p.pos.y / ts)
	var x1: int = floori(target.x / ts)
	var y1: int = floori(target.y / ts)
	var n: int = maxi(maxi(absi(x1 - x0), absi(y1 - y0)), 1)
	var opened: PackedInt32Array = PackedInt32Array()
	trail.clear()
	for i: int in n + 1:
		var x: int = GameRng.js_round(x0 + float((x1 - x0) * i) / n)
		var y: int = GameRng.js_round(y0 + float((y1 - y0) * i) / n)
		trail.append(Vector2(x * ts + 8, y * ts + 8))
		for dy: int in 2:
			for dx: int in 2:
				var xx: int = x + dx
				var yy: int = y + dy
				var inside: bool = xx > 1 and yy > 1 and xx < m.width - 2 and yy < m.height - 2
				if not inside:
					continue
				var id: int = yy * m.width + xx
				var t: int = m.tiles[id]
				if TileMapData.is_solid_tile(t) and t != 14 and t != 15:
					m.tiles[id] = 1
					opened.append(id)
	if opened.size() > 0:
		mech.palms = mech.palms.filter(
			func(c: Dictionary) -> bool: return not opened.has(c["id"] as int)
		)
		_ev.emit_event("repaint", [opened])


## chirp(): canto de cada especie (REQ-AVE-009).
static func chirp(ev: GameEvents, sp: String, z: float = 0.0) -> void:
	match sp:
		"guacamayo":
			ev.tone(900.0, 0.18, "sawtooth", 0.02, -400.0, z)
			ev.tone(800.0, 0.16, "sawtooth", 0.018, -350.0, z + 0.2)
		"mirlo":
			ev.tone(1600.0, 0.1, "sine", 0.03, 300.0, z)
			ev.tone(1900.0, 0.12, "sine", 0.03, -400.0, z + 0.12)
			ev.tone(1500.0, 0.14, "sine", 0.03, 200.0, z + 0.26)
		"vencejo":
			for i: int in 4:
				ev.tone(3200.0 + i * 120.0, 0.04, "square", 0.01, -400.0, z + i * 0.05)
		"ermitano":
			ev.tone(4000.0, 0.05, "sine", 0.025, -800.0, z)
			ev.tone(4200.0, 0.05, "sine", 0.025, -800.0, z + 0.12)
		"carpintero":
			for i: int in 6:
				ev.emit_event("noise", [0.03, 1800.0, 3.0, 0.05, z + i * 0.045])
		"halcon":
			for i: int in 4:
				ev.tone(2200.0, 0.07, "sawtooth", 0.015, -300.0, z + i * 0.09)
		"eufonia":
			ev.tone(2600.0, 0.08, "sine", 0.03, -600.0, z)
			ev.tone(2400.0, 0.1, "sine", 0.03, -500.0, z + 0.11)
		"tucan":
			ev.tone(700.0, 0.12, "triangle", 0.04, -200.0, z)
			ev.tone(650.0, 0.12, "triangle", 0.04, -200.0, z + 0.15)
		"hoacin":
			ev.emit_event("noise", [0.35, 500.0, 1.5, 0.05, z])
			ev.tone(200.0, 0.3, "sawtooth", 0.02, -60.0, z)
		"paloma":
			ev.tone(520.0, 0.2, "sine", 0.03, -80.0, z)
			ev.tone(480.0, 0.3, "sine", 0.03, -60.0, z + 0.25)
		_:
			ev.tone(1300.0, 0.1, "square", 0.015, -300.0, z)
			ev.tone(1000.0, 0.14, "square", 0.015, -200.0, z + 0.12)
