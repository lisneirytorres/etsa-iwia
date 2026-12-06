extends GdUnitTestSuite
## REQ-CMB-001 a 008 y P-CMB-01/02: cerbatana, recarga, avisos y choque del dardo.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _ev: GameEvents
var _rng: GameRng
var _c: Combat
var _p: Player
var _map: TileMapData


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(1)
	_c = Combat.new(_ev, _rng)
	_p = Fx.player_at(80, 80)
	_map = Fx.open_map()


func test_req_cmb_001_dart_shot() -> void:
	_c.attack(_p, _run, [], 0.0, Vector2.RIGHT)
	assert_int(_p.ammo).is_equal(7)
	assert_float(_p.cd).is_equal_approx(0.26, 0.000001)
	assert_int(_c.projectiles.size()).is_equal(1)
	var d: Projectile = _c.projectiles[0]
	assert_vector(d.pos).is_equal(Vector2(88, 68))
	assert_vector(d.vel).is_equal(Vector2(240, 0))
	assert_float(d.dmg).is_equal(10.0)
	assert_float(d.life).is_equal(0.9)
	assert_bool(d.foe).is_false()


func test_req_cmb_001_pierce_from_perk_and_carpintero_speed() -> void:
	_run.pierce = 2
	_run.grant_bird("carpintero")
	_c.attack(_p, _run, [], 0.0, Vector2.RIGHT)
	assert_int(_c.projectiles[0].pierce).is_equal(2)
	assert_float(_p.cd).is_equal_approx(0.26 * 0.65, 0.000001)


func test_req_cmb_002_no_darts() -> void:
	_p.ammo = 0
	_c.attack(_p, _run, [], 5.0, Vector2.RIGHT)
	assert_int(_c.projectiles.size()).is_equal(0)
	assert_float(_p.cd).is_equal(0.3)
	assert_int(_ev.count("float_text")).is_equal(1)
	assert_bool(_ev.has("float_text", ["sin dardos", Color("#c9b48c")])).is_true()
	_c.attack(_p, _run, [], 6.0, Vector2.RIGHT)
	assert_int(_ev.count("float_text")).is_equal(1)
	_c.attack(_p, _run, [], 6.7, Vector2.RIGHT)
	assert_int(_ev.count("float_text")).is_equal(2)


func test_req_cmb_003_auto_reload_outside_b1() -> void:
	_p.ammo = 5
	_p.ammo_timer = 0.0
	for i: int in 12:
		_c.step_ammo(_p, _run, 0.05, "tut")
	assert_int(_p.ammo).is_equal(6)


func test_p_cmb_01_ammo_bounds() -> void:
	for i: int in 400:
		_c.step_ammo(_p, _run, 0.05, "tut")
		if i % 3 == 0:
			_p.cd = 0.0
			_c.attack(_p, _run, [], i * 0.05, Vector2.RIGHT)
		assert_bool(_p.ammo >= 0 and _p.ammo <= _run.ammo_max).is_true()


func test_req_cmb_004_p_cmb_02_no_auto_reload_in_b1() -> void:
	_p.ammo = 3
	for i: int in 100:
		_c.step_ammo(_p, _run, 0.05, "b1")
	assert_int(_p.ammo).is_equal(3)


func test_req_cmb_004_manual_reload_in_b1() -> void:
	_p.ammo = 2
	_c.reload(_p, _run, "b1")
	assert_int(_p.ammo).is_equal(8)
	assert_float(_c.reload_flash).is_equal(0.28)
	assert_bool(_ev.has("burst", [8, Color("#ffd21a")])).is_true()
	assert_bool(_ev.has("tone", [880.0, 0.06, "square"])).is_true()
	assert_bool(_ev.has("tone", [1175.0, 0.07, "square"])).is_true()


func test_req_cmb_004_reload_ignored_when_full_or_outside_b1() -> void:
	_c.reload(_p, _run, "b1")
	assert_int(_ev.count("tone")).is_equal(0)
	_p.ammo = 1
	_c.reload(_p, _run, "tut")
	assert_int(_p.ammo).is_equal(1)


func test_req_cmb_005_reload_tip_4s_on_b1() -> void:
	_c.begin_stage("b1")
	assert_float(_c.reload_tip).is_equal(4.0)
	assert_bool(_c.reload_notice_visible(_p, "b1", 0.0, false)).is_true()
	_c.step_notices(4.1, _p, "b1")
	assert_bool(_c.reload_notice_visible(_p, "b1", 0.0, false)).is_false()
	_c.begin_stage("tut")
	assert_float(_c.reload_tip).is_equal(0.0)


func test_req_cmb_006_fixed_notice_until_first_reload() -> void:
	_c.begin_stage("b1")
	_p.ammo = 0
	_c.step_notices(0.0, _p, "b1")
	assert_bool(_c.reload_hold).is_true()
	assert_bool(_c.reload_notice_visible(_p, "b1", 0.5, true)).is_true()
	_c.reload(_p, _run, "b1")
	assert_bool(_c.reload_hold).is_false()
	assert_bool(_c.reload_taught).is_true()


func test_req_cmb_007_blinks_three_times_per_second_after_taught() -> void:
	_c.begin_stage("b1")
	_c.reload_taught = true
	_p.ammo = 0
	_c.step_notices(1.0, _p, "b1")
	assert_bool(_c.reload_notice_visible(_p, "b1", 0.0, false)).is_true()
	assert_bool(_c.reload_notice_visible(_p, "b1", 0.34, false)).is_false()
	assert_bool(_c.reload_notice_visible(_p, "b1", 0.67, false)).is_true()


func test_req_cmb_008_dart_breaks_on_solid() -> void:
	_map.set_tile(6, 5, 3)
	_c.attack(_p, _run, [], 0.0, Vector2.RIGHT)
	for i: int in 10:
		_c.step_projectiles(0.02, _p, _run, [], _map, "b1")
	assert_int(_c.projectiles.size()).is_equal(0)
	assert_bool(_ev.has("burst", [3])).is_true()


func test_req_cmb_008_dart_hits_once_and_pierces() -> void:
	_run.pierce = 1
	_run.crit = 0.0
	var a: Enemy = Enemy.make("sombra", Vector2(110, 74), 3, 0, _rng)
	var b: Enemy = Enemy.make("sombra", Vector2(140, 74), 3, 0, _rng)
	var enemies: Array[Enemy] = [a, b]
	_c.attack(_p, _run, enemies, 0.0, Vector2.RIGHT)
	for i: int in 20:
		_c.step_projectiles(0.01, _p, _run, enemies, _map, "b1")
	assert_float(a.hp).is_equal(a.max_hp - 10.0)
	assert_float(b.hp).is_equal(b.max_hp - 10.0)
	assert_int(_c.projectiles.size()).is_equal(0)


func test_req_cmb_008_bat_hitbox_is_higher() -> void:
	_run.crit = 0.0
	var bat: Enemy = Enemy.make("murci", Vector2(110, 82), 3, 0, _rng)
	var enemies: Array[Enemy] = [bat]
	_c.attack(_p, _run, enemies, 0.0, Vector2.RIGHT)
	for i: int in 20:
		_c.step_projectiles(0.01, _p, _run, enemies, _map, "b1")
	assert_float(bat.hp).is_equal(bat.max_hp - 10.0)
