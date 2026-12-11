class_name StageWorld
extends RefCounted
## Mundo de una etapa jugable (tutorial y niveles): loadLevel (L990) y updTop (L1225)
## en el mismo orden del prototipo, uniendo las piezas de la simulación. La
## presentación lee sus campos; la lógica no conoce nodos.

## Se emite cuando Etsa llega a la salida o termina el tutorial.
signal completed

const DASH_HINT_EVERY: float = 2.5
const EXIT_RADIUS: float = 14.0
const CAM_SMOOTH: float = 8.0
const CAM_Y_OFFSET: float = 10.0
## say() L573: en la vista desde arriba un aviso dura como mucho 3,2 s (REQ-UI-010).
const SAY_MAX: float = 3.2
const DASH_HINT: String = "Aún no tienes dash: te lo dará el ermitaño (nivel 4.2)"

var stage_id: String = ""
var stage_index: int = 0
var reg: int = 0
var lay: LevelLayout
var player: Player
var run: RunState
var ev: GameEvents
var rng: GameRng
var combat: Combat
var enemies: Enemies
var mech: Mechanisms
var birds: BirdSystem
var river: River
var ambush: Ambush
var intro: StageIntro
var tutorial: Tutorial
var particles: ParticlePool
var floats: FloatTextPool
var shake: ScreenShake
var cam: Vector2 = Vector2.ZERO
## Tiempo de la etapa (sT del prototipo).
var s_t: float = 0.0
var done: bool = false
var touch: bool = false
## Cartel superior (say): texto y segundos restantes.
var say_text: String = ""
var say_t: float = 0.0
var big_card: String = ""
var big_t: float = 0.0
## Avisos en el suelo (tels): {"pos", "r", "t", "max" (negativo = anillo), "a", "len"}.
var tels: Array[Dictionary] = []
## Aves que salen volando al revivir (flys): {"k", "pos", "vel", "t"}.
var flys: Array[Dictionary] = []

var _w: EnemyWorld
var _dash_hint_at: float = -99.0


static func create(
	index: int, run_state: RunState, events: GameEvents, game_rng: GameRng, is_touch: bool
) -> StageWorld:
	var sw := StageWorld.new()
	sw._load(index, run_state, events, game_rng, is_touch)
	return sw


func _load(
	index: int, run_state: RunState, events: GameEvents, game_rng: GameRng, is_touch: bool
) -> void:
	stage_index = index
	stage_id = Stages.LIST[index]["id"]
	reg = (Stages.LIST[index] as Dictionary).get("reg", 0)
	run = run_state
	ev = events
	rng = game_rng
	touch = is_touch
	ev.event.connect(_on_event)
	lay = LevelLayout.build(stage_id, run, rng)
	player = Player.new()
	player.pos = lay.player_start
	player.ammo = run.ammo_max
	player.reset_feather_shield(run)
	combat = Combat.new(ev, rng)
	combat.begin_stage(stage_id)
	combat.eye_index = lay.eye_index
	_w = EnemyWorld.new()
	_w.player = player
	_w.run = run
	_w.map = lay.map
	_w.combat = combat
	_w.ev = ev
	_w.rng = rng
	_w.stage_id = stage_id
	_w.stage_index = index
	_w.reg = reg
	enemies = Enemies.new(_w)
	enemies.begin_level(lay)
	mech = Mechanisms.new(lay, ev, rng)
	birds = BirdSystem.new(lay, ev, rng)
	birds.begin_stage(run)
	river = River.new(lay, ev)
	ambush = Ambush.new(lay, _w, enemies, mech)
	intro = StageIntro.new(ev)
	particles = ParticlePool.new()
	floats = FloatTextPool.new(rng)
	shake = ScreenShake.new(rng)
	combat.enemy_killed.connect(func(e: Enemy) -> void: mech.on_enemy_killed(e, stage_id))
	combat.eye_hit.connect(mech.hit_eye)
	if stage_id == "tut":
		tutorial = Tutorial.new(lay, ev, enemies, birds, mech, combat)
		tutorial.begin(player, run)
	else:
		intro.begin(stage_id, touch)
		if run.has_amulet():
			ev.emit_event("codex", ["paloma"])
		if not run.birds.is_empty():
			ev.emit_event("codex", ["aves"])
	cam = _cam_target(1.0)


## Suelta las conexiones con GameEvents (al cambiar de etapa).
func dispose() -> void:
	if ev.event.is_connected(_on_event):
		ev.event.disconnect(_on_event)
	if tutorial != null and ev.event.is_connected(tutorial._on_event):
		ev.event.disconnect(tutorial._on_event)


func _on_event(kind: String, args: Array) -> void:
	match kind:
		"burst":
			_burst(
				args[0] as int,
				args[1] as Color,
				args[2] as Vector2,
				args[3] as float,
				args[4] as float
			)
		"float_text":
			var p: Vector2 = args[2]
			floats.spawn(p.x, p.y, args[0] as String, args[1] as Color)
		"shake":
			shake.add(args[0] as float)
		"say":
			say_text = args[0]
			say_t = minf(args[1] as float, SAY_MAX)
		"big_card":
			big_card = args[0]
			big_t = args[1]
		"telegraph":
			tels.append(
				{"pos": args[0], "r": args[1], "t": 0.0, "max": args[2], "a": 0.0, "len": 0.0}
			)
		"ring":
			var dur: float = args[2]
			tels.append({"pos": args[0], "r": args[1], "t": 0.0, "max": -dur, "a": 0.0, "len": 0.0})
		"revive_fx":
			_revive_fx(args[0] as String, args[1] as Vector2)


## burst() del prototipo (L587): n partículas en todas direcciones.
func _burst(n: int, c: Color, at: Vector2, speed: float, gravity: float) -> void:
	for i: int in n:
		var a: float = rng.randf_range(0.0, TAU)
		var s: float = rng.randf_range(0.3, 1.0) * speed
		particles.spawn(
			at,
			Vector2(cos(a), sin(a)) * s,
			rng.randf_range(0.3, 0.7),
			c,
			1 if rng.randf() < 0.5 else 2,
			gravity
		)


## revive(): plumas de colores, anillo y el ave que sale volando (L1147-L1149).
func _revive_fx(sp: String, at: Vector2) -> void:
	var cols: Array = Birds.BC[sp]
	for i: int in 26:
		var a: float = rng.randf_range(0.0, TAU)
		var v: float = rng.randf_range(30.0, 120.0)
		var lf: float = rng.randf_range(0.5, 1.1)
		var vel := Vector2(cos(a) * v, sin(a) * v - 30.0)
		particles.spawn(at - Vector2(0, 8), vel, lf, Color(cols[i % 3] as String), 2, 80.0)
	tels.append({"pos": at, "r": 40.0, "t": 0.0, "max": -0.3, "a": 0.0, "len": 0.0})
	flys.append(
		{
			"k": sp,
			"pos": at - Vector2(0, 8),
			"vel": Vector2(rng.randf_range(-30.0, 30.0), -60.0),
			"t": 1.6
		}
	)


func exit_open() -> bool:
	return birds.exit_open


func _cam_target(_k: float) -> Vector2:
	var mw: float = lay.map.width * TileMapData.TS
	var mh: float = lay.map.height * TileMapData.TS
	return Vector2(
		clampf(player.pos.x - Gfx.W / 2.0, 0.0, mw - Gfx.W),
		clampf(player.pos.y - CAM_Y_OFFSET - Gfx.H / 2.0, 0.0, mh - Gfx.H)
	)


## Efectos visuales que corren aunque haya una capa abierta.
func step_fx(dt: float) -> void:
	particles.step(dt)
	floats.step(dt)
	shake.step(dt)
	say_t -= dt
	big_t -= dt
	for t: Dictionary in tels:
		t["t"] = (t["t"] as float) + dt
	tels = tels.filter(
		func(t: Dictionary) -> bool:
			var mx: float = t["max"]
			return (t["t"] as float) < (-mx if mx < 0 else mx)
	)
	for fl: Dictionary in flys:
		fl["t"] = (fl["t"] as float) - dt
		var vel: Vector2 = fl["vel"]
		fl["pos"] = (fl["pos"] as Vector2) + vel * dt
		fl["vel"] = vel - Vector2(0, 30.0 * dt)
	flys = flys.filter(func(fl: Dictionary) -> bool: return (fl["t"] as float) > 0)


## updTop(): un cuadro del mundo. f es la entrada del cuadro.
func step(dt: float, f: InputFrame) -> void:
	if done:
		return
	s_t += dt
	run.add_time(dt)
	var p: Player = player
	_actions(f)
	p.step(f, dt, lay.map, run, cam)
	p.step_feather_shield(dt, run, ev)
	combat.step_ammo(p, run, dt, stage_id)
	combat.step_notices(dt, p, stage_id)
	birds.step(dt, p, run, f.blow)
	river.step(dt, p, run)
	ambush.step(dt)
	mech.step(dt, p, run)
	if f.attack and f.attack_allowed and p.cd <= 0 and not p.blowing and not p.shield_up:
		var aim: Vector2 = combat.aim_dir(
			p, f.mouse_used, enemies.list, lay.eye_pos, mech.has_eye() and not mech.eye_on
		)
		combat.attack(p, run, enemies.list, s_t, aim)
	for e: Enemy in enemies.list:
		combat.step_dot(e, dt, run)
	enemies.step(dt, birds.exit_open, ambush.is_active())
	combat.step_projectiles(dt, p, run, enemies.list, lay.map, stage_id)
	intro.step(dt, false, stage_id, touch)
	if tutorial != null:
		if f.skip:
			tutorial.skip(p, run)
		else:
			tutorial.step(dt, p, run)
		if tutorial.completed:
			_finish()
			return
	if birds.exit_open and p.pos.distance_to(lay.exit_pos) < EXIT_RADIUS:
		ev.tone(523.0, 0.3, "triangle", 0.05, 0.0)
		ev.tone(784.0, 0.4, "triangle", 0.05, 0.0, 0.15)
		_finish()
		return
	cam += (_cam_target(1.0) - cam) * minf(1.0, dt * CAM_SMOOTH)


func _actions(f: InputFrame) -> void:
	var p: Player = player
	if f.dash and stage_id != "tut" and not run.has_bird("ermitano"):
		if s_t - _dash_hint_at > DASH_HINT_EVERY:
			_dash_hint_at = s_t
			ev.say(DASH_HINT, 2.2)
	if f.weapon_switch:
		combat.switch_weapon(p)
		if tutorial != null:
			tutorial.on_weapon_switch(p.weapon)
	if f.eat and mech.eat(p, run, touch) and tutorial != null:
		tutorial.on_ate()
	if f.reload_pressed(stage_id):
		combat.reload(p, run, stage_id)
	if f.call_dove:
		birds.call_dove(p, run, enemies.list, combat, mech)
	if f.interact:
		mech.interact(p, run, touch)
	if f.harvest:
		mech.interact(p, run, touch, true)


func _finish() -> void:
	done = true
	completed.emit()
