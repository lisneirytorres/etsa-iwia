# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-ENE-001 a 011 y 014; P-ENE-01 y P-ENE-03.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _w: EnemyWorld
var _en: Enemies


func before_test() -> void:
	var rng := GameRng.new()
	rng.set_seed(9)
	var ev := GameEvents.new()
	_w = EnemyWorld.new()
	_w.player = Fx.player_at(80, 80)
	_w.run = RunState.new_run()
	_w.map = Fx.open_map(40, 20)
	_w.ev = ev
	_w.rng = rng
	_w.combat = Combat.new(ev, rng)
	_w.stage_id = "b1"
	_w.stage_index = 3
	_en = Enemies.new(_w)


func _add(k: String, pos: Vector2) -> Enemy:
	var e: Enemy = Enemy.make(k, pos, _w.stage_index, _w.reg, _w.rng)
	_en.list.append(e)
	return e


func _run_for(seconds: float, dt: float = 0.05) -> void:
	var n: int = roundi(seconds / dt)
	for i: int in n:
		_en.step(dt, false, false)


func test_req_ene_001_base_stats() -> void:
	var expect: Dictionary = {
		"sombra": [26.0, 30.0, 6.0],
		"murci": [16.0, 42.0, 5.0],
		"espinero": [34.0, 0.0, 6.0],
		"lazo": [14.0, 34.0, 5.0],
	}
	for k: String in expect:
		var e: Enemy = Enemy.make(k, Vector2.ZERO, 3, 0, _w.rng)
		var v: Array = expect[k]
		assert_float(e.max_hp).is_equal(v[0])
		assert_float(e.hp).is_equal(v[0])
		assert_float(e.spd).is_equal(v[1])
		assert_float(e.r).is_equal(v[2])


func test_req_ene_002_tutorial_weakened() -> void:
	var e: Enemy = Enemy.make("sombra", Vector2.ZERO, 1, 0, _w.rng)
	assert_float(e.max_hp).is_equal_approx(26.0 * 0.45, 0.0001)
	assert_float(e.spd).is_equal(15.0)


func test_req_ene_014_kill_gives_exp() -> void:
	var e: Enemy = _add("espinero", Vector2(300, 80))
	_w.combat.hit_enemy(e, 999.0, "d", Vector2.ZERO, false, _w.run)
	assert_bool(_w.ev.has("exp", [9])).is_true()
	assert_bool(_w.ev.has("burst", [14, Color("#1a1024")])).is_true()
	assert_bool(_w.ev.has("burst", [6, Color("#8a5ad0")])).is_true()


func test_req_ene_003_shadow_chases_within_220() -> void:
	var near: Enemy = _add("sombra", Vector2(280, 80))
	var far: Enemy = _add("sombra", Vector2(80, 310))
	_run_for(1.0)
	assert_float(near.pos.x).is_equal_approx(250.0, 0.01)
	assert_float(near.pos.y).is_equal_approx(80.0, 0.01)
	assert_vector(far.pos).is_equal(Vector2(80, 310))


func test_req_ene_004_bat_weaves_toward_player() -> void:
	var b: Enemy = _add("murci", Vector2(230, 80))
	b.cd = 9.0
	_run_for(0.5)
	assert_float(b.pos.x).is_less(230.0)
	assert_float(absf(b.pos.y - 80.0)).is_greater(0.5)


func test_req_ene_005_bat_dive() -> void:
	var b: Enemy = _add("murci", Vector2(160, 80))
	b.cd = 0.0
	_run_for(0.05)
	assert_str(b.st).is_equal("w")
	var x0: float = b.pos.x
	_run_for(0.5)
	assert_float(b.pos.x).is_equal_approx(x0, 0.01)
	assert_str(b.st).is_equal("s")
	_run_for(0.1)
	assert_float(b.pos.x).is_equal_approx(x0 - 15.0, 0.01)
	_run_for(0.3)
	assert_str(b.st).is_equal("")
	assert_float(b.cd).is_between(1.6 - 0.06, 2.6)


func test_req_ene_006_thornbush_shot() -> void:
	var e: Enemy = _add("espinero", Vector2(180, 80))
	e.cd = 0.0
	_run_for(0.05)
	assert_str(e.st).is_equal("w")
	_run_for(0.65)
	assert_int(_w.combat.projectiles.size()).is_equal(1)
	var pr: Projectile = _w.combat.projectiles[0]
	assert_bool(pr.foe).is_true()
	assert_float(pr.vel.length()).is_equal_approx(90.0, 0.001)
	assert_float(pr.vel.x).is_less(0.0)
	assert_float(pr.dmg).is_equal(10.0)
	assert_float(pr.life).is_equal(2.2)
	assert_float(e.cd).is_between(2.0 - 0.06, 2.8)
	assert_bool(_w.ev.has("tone", [500.0, 0.08, "square"])).is_true()


func test_req_ene_006_tutorial_cooldown() -> void:
	_w.stage_index = 1
	_w.stage_id = "tut"
	var e: Enemy = _add("espinero", Vector2(180, 80))
	e.cd = 0.0
	_run_for(0.7)
	assert_float(e.cd).is_equal_approx(1.4, 0.06)


func test_req_ene_007_008_lazo_patrol_and_chase() -> void:
	var e: Enemy = _add("lazo", Vector2(220, 80))
	e.anchor = Vector2(220, 80)
	e.cd = 0.0
	_run_for(0.05)
	assert_str(e.st).is_equal("")
	_w.player.pos = Vector2(260, 80)
	_run_for(0.05)
	assert_str(e.st).is_equal("c")
	_w.player.pos = Vector2(600, 80)
	_run_for(0.05)
	assert_str(e.st).is_equal("")
	assert_float(e.cd).is_equal(1.5)
	e.cd = 0.0
	_w.player.pos = Vector2(320, 80)
	_w.player.blowing = true
	_run_for(0.05)
	assert_str(e.st).is_equal("c")


func test_req_ene_009_lazos_per_feather_and_012_initial_spawn(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var lay: LevelLayout = LevelLayout.build("b1", _w.run, null)
	_w.map = lay.map
	_w.player.pos = lay.player_start
	_en.begin_level(lay)
	var lazos: Array[Enemy] = _en.list.filter(func(e: Enemy) -> bool: return e.kind == "lazo")
	assert_int(lazos.size()).is_equal(4)
	var f0: Vector2 = lay.feathers[0]["pos"]
	assert_vector(lazos[1].anchor).is_equal_approx(
		f0 + Vector2(cos(2.4) * 22, sin(2.4) * 16), Vector2(0.001, 0.001)
	)
	assert_int(lazos[1].ph).is_equal(1)
	assert_float(lazos[1].t).is_equal_approx(1.3, 0.0001)
	assert_float(absf(lazos[0].pos.x - f0.x)).is_less_equal(20.0)
	var others: Array[Enemy] = _en.list.filter(func(e: Enemy) -> bool: return e.kind != "lazo")
	# freeSpot() puede fallar tras 40 intentos, igual que en el prototipo.
	assert_int(others.size()).is_between(1, 3)
	for e: Enemy in others:
		assert_bool(["sombra", "murci"].has(e.kind)).is_true()
		var d: float = e.pos.distance_to(lay.player_start)
		assert_float(d).is_between(140.0, 600.0)
		assert_bool(lay.map.box_hit(e.pos.x, e.pos.y, 6)).is_false()
	assert_float(_en.spawn_t).is_equal(2.0)


func test_req_ene_010_walkers_collide_fliers_clamp() -> void:
	for y: int in _w.map.height:
		_w.map.set_tile(6, y, 8)
	_w.player.pos = Vector2(200, 80)
	_w.player.inv = 999.0
	var s: Enemy = _add("sombra", Vector2(80, 80))
	var b: Enemy = _add("murci", Vector2(25, 25))
	b.cd = 99.0
	b.knock = Vector2(-5000, -5000)
	_run_for(3.0)
	assert_float(s.pos.x).is_less(96.0)
	assert_float(b.pos.x).is_greater_equal(20.0)
	assert_float(b.pos.y).is_greater_equal(20.0)


func test_req_ene_011_contact_damage() -> void:
	var e: Enemy = _add("sombra", Vector2(86, 80))
	_run_for(0.05)
	assert_float(_w.run.hp).is_equal(90.0)
	assert_float(e.hc).is_equal(0.9)


func test_req_ene_011_bat_deals_8() -> void:
	var b: Enemy = _add("murci", Vector2(86, 80))
	b.cd = 9.0
	_run_for(0.05)
	assert_float(_w.run.hp).is_equal(92.0)


func test_p_ene_03_stunned_and_thornbush_no_contact() -> void:
	var e: Enemy = _add("sombra", Vector2(86, 80))
	e.stun = 1.0
	var t: Enemy = _add("espinero", Vector2(76, 80))
	t.cd = 9.0
	_run_for(0.05)
	assert_float(_w.run.hp).is_equal(100.0)


func test_req_ene_011_blocked_contact_short_wait() -> void:
	_w.stage_id = "tut"
	var e: Enemy = _add("sombra", Vector2(86, 80))
	_run_for(0.05)
	assert_float(e.hc).is_equal(0.4)


func test_p_ene_01_hp_never_above_max() -> void:
	var e: Enemy = _add("sombra", Vector2(300, 80))
	e.poison_t = 3.0
	_w.run.poison = 1
	for i: int in 100:
		_en.step(0.05, false, false)
		assert_bool(e.hp <= e.max_hp).is_true()
