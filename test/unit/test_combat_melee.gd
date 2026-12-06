extends GdUnitTestSuite
## REQ-CMB-009 a 013, 016 a 019 y P-CMB-03 a 05.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _ev: GameEvents
var _rng: GameRng
var _c: Combat
var _p: Player
var _map: TileMapData


func before_test() -> void:
	_run = RunState.new_run()
	_run.crit = 0.0
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(2)
	_c = Combat.new(_ev, _rng)
	_p = Fx.player_at(80, 80)
	_p.weapon = 1
	_map = Fx.open_map()


func _enemy(k: String, pos: Vector2) -> Enemy:
	return Enemy.make(k, pos, 3, 0, _rng)


func test_req_cmb_009_nanki_swing() -> void:
	var front: Enemy = _enemy("sombra", Vector2(100, 74))
	var behind: Enemy = _enemy("sombra", Vector2(60, 74))
	var far: Enemy = _enemy("sombra", Vector2(130, 74))
	var enemies: Array[Enemy] = [front, behind, far]
	_c.attack(_p, _run, enemies, 0.0, Vector2.RIGHT)
	assert_float(_p.cd).is_equal_approx(0.42, 0.000001)
	assert_float(_p.slash).is_equal(0.14)
	assert_float(front.hp).is_equal(front.max_hp - 22.0)
	assert_float(behind.hp).is_equal(behind.max_hp)
	assert_float(far.hp).is_equal(far.max_hp)
	assert_float(front.knock.x).is_equal_approx(120.0, 0.5)
	assert_bool(_ev.has("hit_stop", [0.035])).is_true()


func test_p_cmb_05_nanki_base_is_always_22() -> void:
	_run.pk["nankiF"] = 3
	_run.dmg = 1.5
	var e: Enemy = _enemy("guardian", Vector2(100, 74))
	_c.attack(_p, _run, [e] as Array[Enemy], 0.0, Vector2.RIGHT)
	assert_float(e.hp).is_equal(e.max_hp - 33.0)


func test_req_cmb_010_nanki_breaks_enemy_projectiles() -> void:
	var near := Projectile.new()
	near.pos = Vector2(90, 68)
	near.foe = true
	near.life = 2.0
	var away := Projectile.new()
	away.pos = Vector2(140, 68)
	away.foe = true
	away.life = 2.0
	_c.projectiles.append(near)
	_c.projectiles.append(away)
	_c.attack(_p, _run, [], 0.0, Vector2.RIGHT)
	assert_float(near.life).is_equal(0.0)
	assert_float(away.life).is_equal(2.0)


func test_req_cmb_011_p_cmb_03_damage_formula() -> void:
	var e: Enemy = _enemy("guardian", Vector2(0, 0))
	_run.dmg = 1.25
	_c.hit_enemy(e, 10.0, "d", Vector2.ZERO, false, _run)
	assert_float(e.hp).is_equal(e.max_hp - 13.0)
	_run.dmg = 0.01
	var before: float = e.hp
	_c.hit_enemy(e, 10.0, "d", Vector2.ZERO, false, _run)
	assert_float(before - e.hp).is_equal(1.0)


func test_req_cmb_012_crit_effects() -> void:
	var e: Enemy = _enemy("guardian", Vector2(0, 0))
	_c.hit_enemy(e, 10.0, "d", Vector2.ZERO, true, _run)
	assert_float(e.hp).is_equal(e.max_hp - 20.0)
	assert_bool(_ev.has("float_text", ["20!", Color("#ffd21a")])).is_true()
	assert_bool(_ev.has("hit_stop", [0.05])).is_true()
	assert_bool(_ev.has("shake", [2.0])).is_true()
	assert_bool(_ev.has("tone", [1200.0, 0.08, "square"])).is_true()


func test_req_cmb_011_crit_probability_from_run() -> void:
	_run.crit = 1.0
	var e: Enemy = _enemy("guardian", Vector2(0, 0))
	_c.hit_enemy(e, 10.0, "d", Vector2.ZERO, false, _run)
	assert_float(e.hp).is_equal(e.max_hp - 20.0)


func test_req_cmb_013_hit_reaction() -> void:
	var s: Enemy = _enemy("sombra", Vector2(0, 0))
	var t: Enemy = _enemy("espinero", Vector2(0, 0))
	_c.hit_enemy(s, 1.0, "d", Vector2(50, 0), false, _run)
	_c.hit_enemy(t, 1.0, "d", Vector2(50, 0), false, _run)
	assert_float(s.flash).is_equal(0.08)
	assert_vector(s.knock).is_equal(Vector2(50, 0))
	assert_vector(t.knock).is_equal(Vector2.ZERO)
	assert_bool(_ev.has("burst", [4, Color("#3a2050")])).is_true()
	assert_bool(_ev.has("burst", [4, Color("#5a8a3a")])).is_true()


func test_kill_counts_and_signals() -> void:
	var e: Enemy = _enemy("murci", Vector2(0, 0))
	var killed: Array = []
	_c.enemy_killed.connect(func(x: Enemy) -> void: killed.append(x))
	_c.hit_enemy(e, 500.0, "d", Vector2.ZERO, false, _run)
	assert_bool(e.dead).is_true()
	assert_int(_run.kills).is_equal(1)
	assert_int(killed.size()).is_equal(1)
	_c.hit_enemy(e, 500.0, "d", Vector2.ZERO, false, _run)
	assert_int(_run.kills).is_equal(1)


func _foe_projectile_at(pos: Vector2, vel: Vector2) -> Projectile:
	var pr := Projectile.new()
	pr.pos = pos
	pr.vel = vel
	pr.foe = true
	pr.dmg = 10.0
	pr.life = 2.0
	_c.projectiles.append(pr)
	return pr


func test_req_cmb_016_p_cmb_04_block_projectile() -> void:
	_p.weapon = 0
	_p.facing = Vector2.RIGHT
	_p.shield_up = true
	_p.shield_time = 0.5
	_foe_projectile_at(Vector2(84, 70), Vector2(-90, 0))
	_c.step_projectiles(0.01, _p, _run, [], _map, "b1")
	assert_float(_p.stamina).is_equal(92.0)
	assert_float(_run.hp).is_equal(100.0)
	assert_int(_c.projectiles.size()).is_equal(0)
	assert_int(_c.blocks).is_equal(1)


func test_req_cmb_017_parry_returns_projectile() -> void:
	_p.facing = Vector2.RIGHT
	_p.shield_up = true
	_p.shield_time = 0.1
	var pr: Projectile = _foe_projectile_at(Vector2(84, 70), Vector2(-90, 0))
	_c.step_projectiles(0.01, _p, _run, [], _map, "b1")
	assert_bool(pr.foe).is_false()
	assert_float(pr.vel.x).is_equal_approx(144.0, 0.0001)
	assert_float(pr.dmg).is_equal(20.0)
	assert_float(pr.life).is_equal(1.0)
	assert_bool(_ev.has("float_text", ["¡Parada!", Color("#ffd21a")])).is_true()
	assert_bool(_ev.has("hit_stop", [0.05])).is_true()


func test_req_cmb_018_unblocked_projectile_hurts() -> void:
	_p.facing = Vector2.LEFT
	_foe_projectile_at(Vector2(84, 70), Vector2(-90, 0))
	_c.step_projectiles(0.01, _p, _run, [], _map, "b1")
	assert_float(_run.hp).is_equal(90.0)
	assert_int(_c.projectiles.size()).is_equal(0)


func test_req_cmb_019_damage_over_time() -> void:
	_run.poison = 2
	_run.bleed = 1
	var e: Enemy = _enemy("guardian", Vector2(0, 0))
	e.poison_t = 3.0
	e.bleed_t = 3.0
	var hp0: float = e.hp
	for i: int in 11:
		_c.step_dot(e, 0.05, _run)
	assert_float(hp0 - e.hp).is_equal_approx(4.5 + 4.0, 0.0001)
	assert_bool(_ev.has("float_text", ["4", Color("#ff5050")])).is_true()


func test_req_cmb_019_dart_applies_poison_and_burn() -> void:
	_run.poison = 1
	_run.burn = 1
	var e: Enemy = _enemy("guardian", Vector2(0, 0))
	_c.hit_enemy(e, 1.0, "d", Vector2.ZERO, false, _run)
	assert_float(e.poison_t).is_equal(3.0)
	assert_float(e.burn_t).is_equal(2.0)


func test_req_ctl_004_auto_aim_nearest_enemy_then_eye_then_facing() -> void:
	_p.facing = Vector2.DOWN
	var e: Enemy = _enemy("sombra", Vector2(180, 74))
	assert_vector(_c.aim_dir(_p, 0.0, [e] as Array[Enemy], Vector2.ZERO, false)).is_equal(
		Vector2.RIGHT
	)
	var too_far: Enemy = _enemy("sombra", Vector2(300, 84))
	var eye_aim: Vector2 = _c.aim_dir(_p, 0.0, [too_far] as Array[Enemy], Vector2(80, 0), true)
	assert_float(eye_aim.y).is_less(0.0)
	assert_vector(_c.aim_dir(_p, 0.0, [], Vector2.ZERO, false)).is_equal(Vector2.DOWN)
	assert_vector(_c.aim_dir(_p, 3.0, [e] as Array[Enemy], Vector2.ZERO, false)).is_equal(
		Vector2.DOWN
	)


func test_req_ctl_006_weapon_switch_tones() -> void:
	_p.weapon = 0
	_c.switch_weapon(_p)
	assert_int(_p.weapon).is_equal(1)
	assert_bool(_ev.has("tone", [400.0, 0.06, "square"])).is_true()
	assert_bool(_ev.has("codex", ["nanki"])).is_true()
	_c.switch_weapon(_p)
	assert_bool(_ev.has("tone", [800.0, 0.06, "square"])).is_true()
