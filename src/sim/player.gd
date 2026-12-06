class_name Player
extends RefCounted
## Etsa en la vista desde arriba: movimiento, orientación, Tantar y resistencia, daño y
## curación. Port de updTop() (L1226-L1271), hurtP() (L1072), heal() (L1109) y
## etsaFrame() (L2638).

const BASE_SPEED: float = 72.0
const SHIELD_SPEED_MULT: float = 0.5
const WATER_SPEED_MULT: float = 0.6
const MUD_SPEED_MULT: float = 0.68
const BOOST_SPEED_MULT: float = 1.5
const FEET_RADIUS: float = 4.0
const AIM_Y_OFFSET: float = 12.0
const STAMINA_MAX: float = 100.0
const STAMINA_DRAIN: float = 10.0
const STAMINA_REGEN: float = 28.0
const STAMINA_MIN_TO_RAISE: float = 4.0
const HURT_INVULNERABILITY: float = 0.7
const HURT_SHAKE: float = 4.0
const HURT_FLASH: float = 0.25
const SHIELD_ARC: float = 1.2
const SHIELD_DAMAGE_MULT: float = 0.15
const SHIELD_STAMINA_COST: float = 12.0
const SHIELD_ABSORB_BELOW: float = 3.0
const SHIELD_ABSORB_INV: float = 0.25
const MIRLO_DAMAGE_MULT: float = 0.75
const WALK_FPS: float = 8.0
const BOB_HZ: float = 2.0
const SIDE_RATIO: float = 0.8
const COLOR_DAMAGE: Color = Color("#ff5a4a")
const COLOR_CAREFUL: Color = Color("#ffd21a")
const COLOR_HEAL: Color = Color("#7cff7a")
const FEATHER_SHIELD_MAX: int = 3
const FEATHER_SHIELD_INV: float = 0.6
const FEATHER_SHIELD_REGEN: float = 12.0
const COLOR_FEATHER: Color = Color("#8ac8ff")
const COLOR_BLOCK: Color = Color("#d8b070")

var pos: Vector2 = Vector2.ZERO
var facing: Vector2 = Vector2.RIGHT
var shield_up: bool = false
var stamina: float = STAMINA_MAX
var blowing: bool = false
var moving: bool = false
var inv: float = 0.0
var dash: float = 0.0
var speed_timer: float = 0.0
var anim: float = 0.0
var hurt_flash: float = 0.0
## Armas: 0 cerbatana, 1 Nanki. ammo_timer arranca en -0,3 tras cada disparo (L1094).
var weapon: int = 0
var ammo: int = RunState.AMMO_MAX_START
var ammo_timer: float = 0.0
var cd: float = 0.0
var slash: float = 0.0
var slash_angle: float = 0.0
## Momento (tiempo de sesión) del último aviso "sin dardos".
var dry: float = -99.0
## Escudo de plumas del guacamayo (P.sh3, P.shRg): cargas y recarga.
var feather_shield: int = 0
var feather_regen: float = 0.0
## Tiempo que lleva levantado el Tantar (P.shT): ventana de parada.
var shield_time: float = 0.0


static func speed_mult(run: RunState) -> float:
	return (1.2 if run.has_bird("vencejo") else 1.0) * (1.08 if run.has_bird("hoacin") else 1.0)


## Un paso de la vista desde arriba (movimiento, orientación, Tantar, temporizadores).
func step(frame: InputFrame, dt: float, map: TileMapData, run: RunState, cam: Vector2) -> void:
	inv -= dt
	cd -= dt
	slash -= dt
	speed_timer -= dt
	hurt_flash -= dt
	anim += dt
	_update_facing(frame, cam)
	_update_shield(frame, dt, run)
	var tile_here: int = map.tile_at(pos.x, pos.y)
	var speed: float = BASE_SPEED * speed_mult(run)
	speed *= BOOST_SPEED_MULT if speed_timer > 0.0 else 1.0
	speed *= SHIELD_SPEED_MULT if shield_up else 1.0
	speed *= WATER_SPEED_MULT if tile_here == 2 else 1.0
	speed *= MUD_SPEED_MULT if tile_here == 10 else 1.0
	var velocity: Vector2 = Vector2.ZERO if blowing else frame.move * speed
	pos = map.move_collide(pos, velocity * dt, FEET_RADIUS)
	moving = frame.move.length() > 0.0 and not blowing


## hurtP(): devuelve true si Etsa perdió vida.
func hurt(amount: float, source: Vector2, run: RunState, stage_id: String, ev: GameEvents) -> bool:
	if inv > 0.0 or dash > 0.0:
		return false
	if stage_id == "tut":
		inv = HURT_INVULNERABILITY
		ev.float_text("¡Cuidado!", COLOR_CAREFUL, pos + Vector2(0, -30))
		ev.tone(220.0, 0.08, "square", 0.03, -60.0)
		return false
	if _feather_shield_hit(run, ev):
		return false
	var d: float = amount
	if shield_up and _faces(source):
		stamina -= SHIELD_STAMINA_COST / run.shield
		d *= SHIELD_DAMAGE_MULT
		ev.tone(320.0, 0.06, "square", 0.03, -100.0)
		ev.burst(5, COLOR_BLOCK, pos + Vector2(facing.x * 8.0, -10.0 + facing.y * 8.0), 60.0)
		if d < SHIELD_ABSORB_BELOW:
			inv = SHIELD_ABSORB_INV
			return false
	var lost: int = GameRng.js_round(d * (MIRLO_DAMAGE_MULT if run.has_bird("mirlo") else 1.0))
	run.hp -= lost
	inv = HURT_INVULNERABILITY
	hurt_flash = HURT_FLASH
	blowing = false
	ev.shake(HURT_SHAKE)
	ev.hit_stop(GameClock.HIT_STOP_HURT)
	ev.float_text("-%d" % lost, COLOR_DAMAGE, pos + Vector2(0, -30))
	ev.tone(150.0, 0.18, "sawtooth", 0.05, -70.0)
	if run.hp <= 0.0:
		run.hp = 0.0
		ev.defeat()
		ev.tone(110.0, 1.0, "sawtooth", 0.06, -60.0)
	return true


## heal(): suma lo que entra y muestra "+n" si sumó algo.
func heal(amount: float, run: RunState, ev: GameEvents) -> void:
	var h: float = minf(run.max_hp - run.hp, amount)
	run.hp += h
	if h > 0.0:
		ev.float_text("+%d" % GameRng.js_round(h), COLOR_HEAL, pos + Vector2(0, -34))
	ev.burst(10, COLOR_HEAL, pos + Vector2(0, -12), 50.0)


## Al cargar un nivel: 3 plumas de escudo si tiene el guacamayo (L994).
func reset_feather_shield(run: RunState) -> void:
	feather_shield = FEATHER_SHIELD_MAX if run.has_bird("guacamayo") else 0
	feather_regen = 0.0


## shieldHit() (L1064): una pluma absorbe el golpe.
func _feather_shield_hit(run: RunState, ev: GameEvents) -> bool:
	if feather_shield <= 0 or not run.has_bird("guacamayo"):
		return false
	feather_shield -= 1
	feather_regen = 0.0
	inv = FEATHER_SHIELD_INV
	var at: Vector2 = pos - Vector2(0, 14)
	ev.burst(12, Color("#2a6ad8"), at, 70.0)
	ev.burst(6, Color("#ffc21a"), at, 60.0)
	var txt: String = "Escudo %d" % feather_shield if feather_shield > 0 else "¡Escudo roto!"
	ev.float_text(txt, COLOR_FEATHER, at - Vector2(0, 20))
	ev.tone(700.0, 0.08, "triangle", 0.04, -300.0)
	return true


## shieldRegen() (L1069): una pluma vuelve cada 12 s.
func step_feather_shield(dt: float, run: RunState, ev: GameEvents) -> void:
	if not run.has_bird("guacamayo") or feather_shield >= FEATHER_SHIELD_MAX:
		return
	feather_regen += dt
	if feather_regen > FEATHER_SHIELD_REGEN:
		feather_regen = 0.0
		feather_shield += 1
		ev.float_text("Escudo %d" % feather_shield, COLOR_FEATHER, pos - Vector2(0, 34))


## etsaFrame(): (cuadro, volteado).
func etsa_frame() -> Vector2i:
	var side: bool = absf(facing.x) >= absf(facing.y) * SIDE_RATIO
	var flip: int = 1 if facing.x < 0.0 else 0
	if moving:
		var k: int = floori(anim * WALK_FPS) % 4
		return Vector2i(1 + k, flip) if side else Vector2i(5 + k, 0)
	return Vector2i(0, flip) if side else Vector2i(5, 0)


## Vaivén de 1 px a 2 Hz cuando está quieta.
func bob() -> int:
	return 1 if not moving and floori(anim * BOB_HZ) % 2 == 1 else 0


func _update_facing(frame: InputFrame, cam: Vector2) -> void:
	if frame.mouse_used > 0.0:
		var aim: Vector2 = frame.mouse_pos + cam - Vector2(pos.x, pos.y - AIM_Y_OFFSET)
		var length: float = aim.length()
		facing = aim / (length if length > 0.0 else 1.0)
	elif frame.move.length() > 0.0:
		facing = frame.move


func _update_shield(frame: InputFrame, dt: float, run: RunState) -> void:
	var was_up: bool = shield_up
	shield_up = frame.shield and stamina > STAMINA_MIN_TO_RAISE and dash <= 0.0
	if shield_up and not was_up:
		shield_time = 0.0
	shield_time += dt
	if shield_up:
		stamina = maxf(0.0, stamina - STAMINA_DRAIN * dt / run.shield)
	else:
		stamina = minf(STAMINA_MAX, stamina + STAMINA_REGEN * dt)


func _faces(source: Vector2) -> bool:
	var to_source: float = (source - pos).angle()
	return absf(angle_difference(facing.angle(), to_source)) < SHIELD_ARC
