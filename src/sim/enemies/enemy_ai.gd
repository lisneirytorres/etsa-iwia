class_name EnemyAI
extends RefCounted
## Conducta de sombra, murciélago, espinero y monstruito (updEnt L1335-L1385).
## Guardián y Jaguar quedan fuera de la fase 1 (etapas posteriores a la 4.1).

const SHADOW_RANGE: float = 220.0
const BAT_RANGE: float = 200.0
const BAT_DIVE_RANGE: float = 90.0
const BAT_WINDUP: float = 0.45
const BAT_DIVE_TIME: float = 0.35
const BAT_DIVE_SPEED: float = 150.0
const BAT_WEAVE: float = 40.0
const THORN_RANGE: float = 150.0
const THORN_WINDUP: float = 0.6
const THORN_SPEED: float = 90.0
const THORN_DAMAGE: float = 10.0
const THORN_LIFE: float = 2.2
const THORN_SPREAD: float = 0.3
const TUT_THORN_COOLDOWN: float = 1.4
const LAZO_NEAR: float = 56.0
const LAZO_BLOW_NEAR: float = 130.0
const LAZO_GIVE_UP: float = 120.0
const LAZO_LEASH: float = 150.0
const LAZO_CHASE_MULT: float = 1.7
const LAZO_COOLDOWN: float = 1.5
const FLY_MARGIN: float = 20.0
const CONTACT_PAD: float = 6.0
const HIT_WAIT_HURT: float = 0.9
const HIT_WAIT_MISS: float = 0.4
const KNOCK_DECAY: float = 0.002
const REG_DAMAGE_MULT: float = 1.3


static func update(e: Enemy, dt: float, w: EnemyWorld) -> void:
	e.t += dt
	e.flash -= dt
	e.cd -= dt
	e.hc -= dt
	e.mark -= dt
	w.combat.step_dot(e, dt, w.run)
	if e.dead:
		return
	var p: Player = w.player
	var delta: Vector2 = p.pos - e.pos
	var d: float = delta.length()
	if d == 0.0:
		d = 1.0
	var u: Vector2 = delta / d
	var mv: Vector2 = Vector2.ZERO
	var dmg: float = 10.0
	if e.stun > 0:
		e.stun -= dt
	elif e.kind == "sombra":
		if d < SHADOW_RANGE:
			mv = u * e.spd
	elif e.kind == "murci":
		dmg = 8.0
		mv = _bat(e, d, u, w)
	elif e.kind == "espinero":
		_thornbush(e, d, delta, w)
	elif e.kind == "lazo":
		dmg = 8.0
		mv = _lazo(e, d, u, p)
	_move(e, mv, dt, w)
	e.knock *= pow(KNOCK_DECAY, dt)
	if d < e.r + CONTACT_PAD and e.hc <= 0 and e.stun <= 0 and e.kind != "espinero":
		var amount: float = dmg * (REG_DAMAGE_MULT if w.reg != 0 else 1.0)
		var hurt: bool = p.hurt(amount, e.pos, w.run, w.stage_id, w.ev)
		e.hc = HIT_WAIT_HURT if hurt else HIT_WAIT_MISS


static func _bat(e: Enemy, d: float, u: Vector2, w: EnemyWorld) -> Vector2:
	if e.st == "w":
		if e.t > BAT_WINDUP:
			e.st = "s"
			e.t = 0.0
		return Vector2.ZERO
	if e.st == "s":
		if e.t > BAT_DIVE_TIME:
			e.st = ""
			e.t = 0.0
			e.cd = w.rng.randf_range(1.6, 2.6)
		return e.aim * BAT_DIVE_SPEED
	var mv: Vector2 = Vector2.ZERO
	if d < BAT_RANGE:
		var wv: float = sin(e.t * 4.0) * BAT_WEAVE
		mv = Vector2(u.x * e.spd - u.y * wv, u.y * e.spd + u.x * wv)
	if d < BAT_DIVE_RANGE and e.cd <= 0:
		e.st = "w"
		e.t = 0.0
		e.aim = u
	return mv


static func _thornbush(e: Enemy, d: float, delta: Vector2, w: EnemyWorld) -> void:
	if e.st == "w":
		if e.t > THORN_WINDUP:
			var n: int = 3 if w.reg != 0 else 1
			var a0: float = atan2(w.player.pos.y - 10.0 - (e.pos.y - 8.0), delta.x)
			for i: int in n:
				var a: float = a0 + (i - (n - 1) / 2.0) * THORN_SPREAD
				var pr := Projectile.new()
				pr.pos = e.pos - Vector2(0, 8)
				pr.vel = Vector2(cos(a), sin(a)) * THORN_SPEED
				pr.dmg = THORN_DAMAGE * (REG_DAMAGE_MULT if w.reg != 0 else 1.0)
				pr.life = THORN_LIFE
				pr.foe = true
				pr.kind = 1
				w.combat.projectiles.append(pr)
			e.st = ""
			var tut: bool = w.stage_index == Enemy.TUTORIAL_STAGE
			e.cd = TUT_THORN_COOLDOWN if tut else w.rng.randf_range(2.0, 2.8)
			w.ev.tone(500.0, 0.08, "square", 0.02, -200.0)
	elif d < THORN_RANGE and e.cd <= 0:
		e.st = "w"
		e.t = 0.0


static func _lazo(e: Enemy, d: float, u: Vector2, p: Player) -> Vector2:
	var ta: float = e.t * (1.1 + e.ph * 0.25)
	var goal := Vector2(e.anchor.x + sin(ta) * 26.0, e.anchor.y + sin(ta * 2.0) * 12.0)
	if e.st != "c" and e.cd <= 0 and (d < LAZO_NEAR or (p.blowing and d < LAZO_BLOW_NEAR)):
		e.st = "c"
	if e.st == "c":
		if d > LAZO_GIVE_UP or e.pos.distance_to(e.anchor) > LAZO_LEASH:
			e.st = ""
			e.cd = LAZO_COOLDOWN
		return u * e.spd * LAZO_CHASE_MULT
	return (goal - e.pos) * 3.0


static func _move(e: Enemy, mv: Vector2, dt: float, w: EnemyWorld) -> void:
	var step: Vector2 = (mv + e.knock) * dt
	if e.kind == "murci" or e.kind == "lazo":
		var ts: float = TileMapData.TS
		e.pos.x = clampf(e.pos.x + step.x, FLY_MARGIN, w.map.width * ts - FLY_MARGIN)
		e.pos.y = clampf(e.pos.y + step.y, FLY_MARGIN, w.map.height * ts - FLY_MARGIN)
		return
	var r: float = minf(6.0, e.r * 0.7)
	if not _bad(w.map, e.pos.x + step.x, e.pos.y, r):
		e.pos.x += step.x
	if not _bad(w.map, e.pos.x, e.pos.y + step.y, r):
		e.pos.y += step.y


## moveE(): choca con sólidos y con casillas de caída (agua del río 8, vacío 9).
static func _bad(map: TileMapData, x: float, y: float, r: float) -> bool:
	if map.box_hit(x, y, r):
		return true
	var t: int = map.tile_at(x, y)
	return t == 8 or t == 9
