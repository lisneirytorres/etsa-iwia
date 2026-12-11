class_name Combat
extends RefCounted
## Combate top-down: attack(), hitE(), dotHit(), killE(), startRel() y el avance de los
## proyectiles del prototipo (L1036-L1111, L1234, L1276-L1300, L1337).

signal enemy_killed(enemy: Enemy)
signal eye_hit

const DART_COOLDOWN: float = 0.26
const DART_SPEED: float = 240.0
const DART_DAMAGE: float = 10.0
const DART_LIFE: float = 0.9
const DART_MUZZLE: float = 8.0
const DRY_COOLDOWN: float = 0.3
const DRY_NOTICE_EVERY: float = 1.6
const AUTO_RELOAD_EVERY: float = 0.55
const AMMO_TIMER_AFTER_SHOT: float = -0.3
const RELOAD_FLASH: float = 0.28
const RELOAD_TIP_SECONDS: float = 4.0
const NOTICE_BLINK_HZ: float = 3.0
const NANKI_COOLDOWN: float = 0.42
const NANKI_SLASH: float = 0.14
## Base fija del Nanki (P-CMB-05, OBS-04): ninguna mejora la cambia.
const NANKI_DAMAGE: float = 22.0
const NANKI_REACH: float = 26.0
const NANKI_ARC: float = 1.05
const NANKI_KNOCK: float = 120.0
const NANKI_BREAK_RADIUS: float = 24.0
const CARPINTERO_ATTACK_MULT: float = 0.65
const CRIT_MULT: float = 2.0
const MARK_CRIT_BONUS: float = 0.1
const MARK_DAMAGE_MULT: float = 1.25
const GUARDIAN_RAGE_MULT: float = 1.5
const ENEMY_FLASH: float = 0.08
const EXP_BY_KIND: Dictionary = {
	"sombra": 6, "murci": 5, "espinero": 9, "guardian": 16, "jaguar": 120, "lazo": 3
}
const ELITE_EXP_MULT: float = 1.6
const KNOCK_MULT: Dictionary = {"jaguar": 0.15, "espinero": 0.0, "guardian": 0.4}
const DOT_EVERY: float = 0.5
const POISON_SECONDS: float = 3.0
const BLEED_SECONDS: float = 3.0
const BURN_SECONDS: float = 2.0
const PROJ_HIT_RADIUS: float = 7.0
const PROJ_CHEST_Y: float = 10.0
const BLOCK_ARC: float = 1.3
const BLOCK_STAMINA: float = 8.0
const PARRY_WINDOW: float = 0.3
const PARRY_SPEED_MULT: float = 1.6
const PARRY_DAMAGE: float = 20.0
const PARRY_LIFE: float = 1.0
const AUTO_AIM_RANGE: float = 150.0
const EYE_AIM_RANGE: float = 140.0
const RELOAD_STAGE: String = "b1"
const COLOR_DRY: Color = Color("#c9b48c")
const COLOR_GOLD: Color = Color("#ffd21a")
const COLOR_HIT: Color = Color("#f4ead8")
const COLOR_POISON: Color = Color("#8cff5a")
const COLOR_BLEED: Color = Color("#ff5050")
const COLOR_BURN: Color = Color("#ffa030")

var projectiles: Array[Projectile] = []
var reload_flash: float = 0.0
var reload_tip: float = 0.0
var reload_hold: bool = false
var reload_taught: bool = false
## Bloqueos de proyectil (tutBlocks).
var blocks: int = 0
## Índice de casilla del ojo de piedra activo (sw.i), o -1.
var eye_index: int = -1

var _ev: GameEvents
var _rng: GameRng


func _init(ev: GameEvents, rng: GameRng) -> void:
	_ev = ev
	_rng = rng


static func attack_mult(run: RunState) -> float:
	return CARPINTERO_ATTACK_MULT if run.has_bird("carpintero") else 1.0


## manRel(): recarga manual con C en los niveles y el mini jefe; automática en el tutorial.
static func manual_reload(stage_id: String) -> bool:
	for st: Dictionary in Stages.LIST:
		if st["id"] == stage_id:
			return st["k"] == "lvl" or st["k"] == "mini"
	return false


## Al cargar una etapa (L1028).
func begin_stage(stage_id: String) -> void:
	reload_tip = RELOAD_TIP_SECONDS if manual_reload(stage_id) else 0.0
	reload_flash = 0.0
	reload_hold = false
	reload_taught = false
	projectiles.clear()


## aimDir(): con ratón, el frente; si no, el enemigo vivo más cercano (< 150 px),
## luego el ojo de piedra (< 140 px) y por último el frente.
func aim_dir(
	p: Player, mouse_used: float, enemies: Array[Enemy], eye_pos: Vector2, eye_active: bool
) -> Vector2:
	if mouse_used > 0.0:
		return p.facing
	var best: Enemy = null
	var bd: float = AUTO_AIM_RANGE
	for e: Enemy in enemies:
		if e.dead:
			continue
		var d: float = e.pos.distance_to(p.pos)
		if d < bd:
			bd = d
			best = e
	if best != null:
		return _unit(best.pos - Vector2(0, 4) - (p.pos - Vector2(0, PROJ_CHEST_Y)))
	if eye_active and eye_pos.distance_to(p.pos) < EYE_AIM_RANGE:
		return _unit(eye_pos - Vector2(0, 8) - (p.pos - Vector2(0, PROJ_CHEST_Y)))
	return p.facing


static func _unit(v: Vector2) -> Vector2:
	var d: float = v.length()
	return v / (d if d > 0.0 else 1.0)


func switch_weapon(p: Player) -> void:
	p.weapon = 1 - p.weapon
	_ev.tone(400.0 if p.weapon == 1 else 800.0, 0.06, "square", 0.02, 0.0)
	if p.weapon == 1:
		_ev.emit_event("codex", ["nanki"])


## attack(false): disparo o golpe en la vista cenital. session_time es sT.
func attack(
	p: Player, run: RunState, enemies: Array[Enemy], session_time: float, aim: Vector2
) -> void:
	p.facing = aim
	var origin: Vector2 = p.pos - Vector2(0, Player.AIM_Y_OFFSET)
	if p.weapon == 0:
		_shoot(p, run, session_time, origin, aim)
	else:
		_swing(p, run, enemies, origin, aim)


func _shoot(p: Player, run: RunState, session_time: float, origin: Vector2, aim: Vector2) -> void:
	if p.ammo <= 0:
		p.cd = DRY_COOLDOWN
		if absf(session_time - p.dry) > DRY_NOTICE_EVERY:
			p.dry = session_time
			_ev.float_text("sin dardos", COLOR_DRY, p.pos - Vector2(0, 34))
		return
	p.ammo -= 1
	p.ammo_timer = AMMO_TIMER_AFTER_SHOT
	p.cd = DART_COOLDOWN * attack_mult(run)
	var d := Projectile.new()
	d.pos = origin + aim * DART_MUZZLE
	d.vel = aim * DART_SPEED
	d.dmg = DART_DAMAGE
	d.life = DART_LIFE
	d.pierce = run.pierce
	projectiles.append(d)
	_ev.tone(1400.0, 0.05, "triangle", 0.03, -700.0)
	_ev.emit_event("noise", [0.05, 3000.0, 2.0, 0.02])


func _swing(p: Player, run: RunState, enemies: Array[Enemy], origin: Vector2, aim: Vector2) -> void:
	p.cd = NANKI_COOLDOWN * attack_mult(run)
	p.slash = NANKI_SLASH
	p.slash_angle = aim.angle()
	_ev.emit_event("noise", [0.12, 1400.0, 1.0, 0.05])
	_ev.tone(300.0, 0.08, "triangle", 0.03, -150.0)
	for e: Enemy in enemies:
		if e.dead:
			continue
		var delta: Vector2 = Vector2(e.pos.x - p.pos.x, e.pos.y - 6.0 - origin.y)
		var d: float = delta.length()
		var ang: float = absf(angle_difference(p.slash_angle, delta.angle()))
		if d < NANKI_REACH + e.r and ang < NANKI_ARC:
			hit_enemy(e, NANKI_DAMAGE, "n", _unit(delta) * NANKI_KNOCK, false, run)
	for pr: Projectile in projectiles:
		if (
			pr.foe
			and Vector2(pr.pos.x - p.pos.x, pr.pos.y - origin.y).length() < NANKI_BREAK_RADIUS
		):
			pr.life = 0.0
			_ev.burst(4, Color("#c080ff"), pr.pos, 50.0)


## hitE(): src "d" dardo, "n" Nanki, "b" aves.
func hit_enemy(
	e: Enemy, base: float, src: String, knock: Vector2, force_crit: bool, run: RunState
) -> void:
	if e.dead:
		return
	var crit: bool = (
		force_crit or _rng.randf() < run.crit + (MARK_CRIT_BONUS if e.mark > 0 else 0.0)
	)
	var mult: float = run.dmg * (CRIT_MULT if crit else 1.0)
	mult *= MARK_DAMAGE_MULT if e.mark > 0 else 1.0
	mult *= GUARDIAN_RAGE_MULT if e.kind == "guardian" and e.st == "r" else 1.0
	var dmg: int = maxi(1, GameRng.js_round(base * mult))
	e.hp -= dmg
	e.flash = ENEMY_FLASH
	e.knock += knock * (KNOCK_MULT.get(e.kind, 1.0) as float)
	var at: Vector2 = e.pos - Vector2(0, 18)
	_ev.float_text(str(dmg) + ("!" if crit else ""), COLOR_GOLD if crit else COLOR_HIT, at)
	if crit:
		_ev.hit_stop(GameClock.HIT_STOP_CRIT)
		_ev.shake(2.0)
		_ev.tone(1200.0, 0.08, "square", 0.02, 400.0)
	if src == "d":
		e.poison_t = POISON_SECONDS if run.poison > 0 else e.poison_t
		e.burn_t = BURN_SECONDS if run.burn > 0 else e.burn_t
	if src == "n":
		_ev.hit_stop(GameClock.HIT_STOP_NANKI)
		e.bleed_t = BLEED_SECONDS if run.bleed > 0 else e.bleed_t
	var col: Color = Color("#5a8a3a") if e.kind == "espinero" else Color("#3a2050")
	_ev.burst(4, col, e.pos - Vector2(0, 6), 60.0)
	_ev.tone(_rng.randf_range(260.0, 340.0), 0.05, "square", 0.018, -120.0)
	if e.hp <= 0:
		kill(e, run)


func _dot_hit(e: Enemy, d: float, col: Color, run: RunState) -> void:
	if e.dead:
		return
	e.hp -= d
	_ev.float_text(str(GameRng.js_round(d)), col, e.pos - Vector2(0, 14))
	if e.hp <= 0:
		kill(e, run)


## killE(): emite la EXP del enemigo; la progresión la suma al escuchar "exp".
func kill(e: Enemy, run: RunState) -> void:
	if e.dead:
		return
	e.dead = true
	run.kills += 1
	var xp: float = (EXP_BY_KIND.get(e.kind, 0) as int) * (ELITE_EXP_MULT if e.elite else 1.0)
	_ev.emit_event("exp", [GameRng.js_round(xp)])
	_ev.burst(14, Color("#1a1024"), e.pos - Vector2(0, 6), 90.0)
	_ev.burst(6, Color("#8a5ad0"), e.pos - Vector2(0, 6), 120.0)
	_ev.emit_event("noise", [0.2, 400.0, 2.0, 0.04])
	enemy_killed.emit(e)


## Daño en el tiempo de updEnt() (L1337).
func step_dot(e: Enemy, dt: float, run: RunState) -> void:
	if e.poison_t > 0 or e.bleed_t > 0 or e.burn_t > 0:
		e.dot += dt
		if e.dot >= DOT_EVERY:
			e.dot = 0.0
			if e.poison_t > 0:
				_dot_hit(e, 1.5 + 1.5 * run.poison, COLOR_POISON, run)
			if e.bleed_t > 0:
				_dot_hit(e, 4.0, COLOR_BLEED, run)
			if e.burn_t > 0:
				_dot_hit(e, 4.0, COLOR_BURN, run)
		e.poison_t -= dt
		e.bleed_t -= dt
		e.burn_t -= dt


## Recarga automática fuera de la 4.1 (L1234).
func step_ammo(p: Player, run: RunState, dt: float, stage_id: String) -> void:
	if manual_reload(stage_id):
		return
	p.ammo_timer += dt
	if p.ammo_timer > AUTO_RELOAD_EVERY * attack_mult(run) and p.ammo < run.ammo_max:
		p.ammo += 1
		p.ammo_timer = 0.0


## startRel() (L1111): tecla C o botón Recargar en la 4.1.
func reload(p: Player, run: RunState, stage_id: String) -> void:
	if not manual_reload(stage_id) or p.ammo >= run.ammo_max:
		return
	p.ammo = run.ammo_max
	reload_hold = false
	reload_taught = true
	reload_flash = RELOAD_FLASH
	_ev.burst(8, COLOR_GOLD, p.pos - Vector2(0, 12), 55.0)
	_ev.tone(880.0, 0.06, "square", 0.025, 200.0)
	_ev.tone(1175.0, 0.07, "square", 0.02, 0.0, 0.04)


func step_notices(dt: float, p: Player, stage_id: String) -> void:
	reload_flash -= dt
	reload_tip -= dt
	if manual_reload(stage_id) and p.ammo <= 0 and not reload_taught:
		reload_hold = true


## Aviso "C: recargar" (L3114 y L3605): fijo hasta la primera recarga, también con una
## capa abierta; si no, parpadea sin dardos o se ve los primeros 4 s.
func reload_notice_visible(
	p: Player, stage_id: String, session_time: float, overlay_open: bool
) -> bool:
	if not manual_reload(stage_id):
		return false
	if reload_hold:
		return true
	if overlay_open:
		return false
	var blink_on: bool = floori(session_time * NOTICE_BLINK_HZ) % 2 == 0
	return (p.ammo <= 0 and reload_flash <= 0 and blink_on) or (reload_tip > 0 and p.ammo > 0)


## Avance de proyectiles (L1276-L1293). Las aves en órbita llegan en la iteración 10.
func step_projectiles(
	dt: float, p: Player, run: RunState, enemies: Array[Enemy], map: TileMapData, stage_id: String
) -> void:
	for pr: Projectile in projectiles:
		pr.pos += pr.vel * dt
		pr.life -= dt
		if not pr.foe and eye_index >= 0 and _tile_index(map, pr.pos + Vector2(0, 8)) == eye_index:
			pr.life = 0.0
			eye_hit.emit()
			continue
		if map.solid_at(pr.pos.x, pr.pos.y + 8):
			pr.life = 0.0
			_ev.burst(3, Color("#a08060"), pr.pos, 40.0)
			continue
		if pr.foe:
			_foe_projectile(pr, p, run, stage_id)
		else:
			_player_projectile(pr, enemies, run)
	projectiles = projectiles.filter(func(x: Projectile) -> bool: return x.life > 0)


static func _tile_index(map: TileMapData, at: Vector2) -> int:
	return floori(at.y / TileMapData.TS) * map.width + floori(at.x / TileMapData.TS)


func _foe_projectile(pr: Projectile, p: Player, run: RunState, stage_id: String) -> void:
	if pr.life <= 0 or pr.pos.distance_to(p.pos - Vector2(0, PROJ_CHEST_Y)) >= PROJ_HIT_RADIUS:
		return
	var a: float = (pr.pos - p.pos).angle()
	if p.shield_up and absf(angle_difference(a, p.facing.angle())) < BLOCK_ARC:
		blocks += 1
		p.stamina -= BLOCK_STAMINA / run.shield
		_ev.tone(500.0, 0.06, "square", 0.03, -200.0)
		if p.shield_time < PARRY_WINDOW:
			pr.foe = false
			pr.vel = -pr.vel * PARRY_SPEED_MULT
			pr.life = PARRY_LIFE
			pr.dmg = PARRY_DAMAGE
			_ev.float_text("¡Parada!", COLOR_GOLD, p.pos - Vector2(0, 30))
			_ev.hit_stop(GameClock.HIT_STOP_PARRY)
		else:
			pr.life = 0.0
			_ev.burst(5, Player.COLOR_BLOCK, pr.pos, 50.0)
	else:
		pr.life = 0.0
		p.hurt(pr.dmg, pr.pos, run, stage_id, _ev)


func _player_projectile(pr: Projectile, enemies: Array[Enemy], run: RunState) -> void:
	for e: Enemy in enemies:
		if e.dead or pr.life <= 0 or pr.hits.has(e):
			continue
		if e.hit_point().distance_to(pr.pos) < e.r + 3:
			pr.hits.append(e)
			hit_enemy(e, pr.dmg, "d", pr.vel * 0.3, false, run)
			if pr.pierce > 0:
				pr.pierce -= 1
			else:
				pr.life = 0.0
