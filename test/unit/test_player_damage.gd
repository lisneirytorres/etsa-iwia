extends GdUnitTestSuite
## REQ-JUG-010 a 013 y 016; P-JUG-01, 03 y 04.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _ev: GameEvents
var _p: Player


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()
	_p = Fx.player_at(50, 50)


func test_req_jug_010_damage_effects() -> void:
	_p.blowing = true
	assert_bool(_p.hurt(12.0, Vector2(80, 50), _run, "b1", _ev)).is_true()
	assert_float(_run.hp).is_equal(88.0)
	assert_float(_p.inv).is_equal(0.7)
	assert_bool(_p.blowing).is_false()
	assert_float(_p.hurt_flash).is_equal(0.25)
	assert_bool(_ev.has("shake", [4.0])).is_true()
	assert_bool(_ev.has("hit_stop", [0.04])).is_true()
	assert_bool(_ev.has("float_text", ["-12", Color("#ff5a4a")])).is_true()
	assert_bool(_ev.has("tone", [150.0, 0.18, "sawtooth", 0.05, -70.0])).is_true()


func test_req_jug_011_invulnerable_or_dashing_ignores_damage() -> void:
	_p.inv = 0.3
	assert_bool(_p.hurt(10.0, Vector2.ZERO, _run, "b1", _ev)).is_false()
	_p.inv = 0.0
	_p.dash = 0.1
	assert_bool(_p.hurt(10.0, Vector2.ZERO, _run, "b1", _ev)).is_false()
	assert_float(_run.hp).is_equal(100.0)


func test_req_jug_012_tutorial_no_damage() -> void:
	assert_bool(_p.hurt(30.0, Vector2.ZERO, _run, "tut", _ev)).is_false()
	assert_float(_run.hp).is_equal(100.0)
	assert_float(_p.inv).is_equal(0.7)
	assert_bool(_ev.has("float_text", ["¡Cuidado!", Color("#ffd21a")])).is_true()
	assert_bool(_ev.has("tone", [220.0, 0.08, "square", 0.03, -60.0])).is_true()


func test_req_jug_013_defeat() -> void:
	_run.hp = 5.0
	_p.hurt(12.0, Vector2.ZERO, _run, "b1", _ev)
	assert_float(_run.hp).is_equal(0.0)
	assert_bool(_ev.has("defeat", [])).is_true()
	assert_bool(_ev.has("tone", [110.0, 1.0, "sawtooth", 0.06, -60.0])).is_true()


func test_mirlo_reduces_damage_25_percent() -> void:
	_run.grant_bird("mirlo")
	_p.hurt(10.0, Vector2.ZERO, _run, "b1", _ev)
	assert_float(_run.hp).is_equal(92.0)


func test_frontal_shield_blocks_85_percent() -> void:
	_p.shield_up = true
	_p.facing = Vector2.RIGHT
	_p.hurt(40.0, Vector2(80, 50), _run, "b1", _ev)
	assert_float(_run.hp).is_equal(94.0)
	assert_float(_p.stamina).is_equal(88.0)


func test_frontal_shield_small_hits_are_absorbed() -> void:
	_p.shield_up = true
	_p.facing = Vector2.RIGHT
	assert_bool(_p.hurt(10.0, Vector2(80, 50), _run, "b1", _ev)).is_false()
	assert_float(_run.hp).is_equal(100.0)
	assert_float(_p.inv).is_equal(0.25)


func test_shield_from_behind_does_not_block() -> void:
	_p.shield_up = true
	_p.facing = Vector2.RIGHT
	_p.hurt(10.0, Vector2(20, 50), _run, "b1", _ev)
	assert_float(_run.hp).is_equal(90.0)


func test_req_jug_016_heal_clamps_and_shows_amount() -> void:
	_run.hp = 90.0
	_p.heal(25.0, _run, _ev)
	assert_float(_run.hp).is_equal(100.0)
	assert_bool(_ev.has("float_text", ["+10", Color("#7cff7a")])).is_true()
	assert_bool(_ev.has("burst", [10, Color("#7cff7a")])).is_true()


func test_req_jug_016_full_hp_shows_no_number() -> void:
	_p.heal(25.0, _run, _ev)
	assert_int(_ev.count("float_text")).is_equal(0)
	assert_int(_ev.count("burst")).is_equal(1)


func test_p_jug_03_at_least_07s_between_damage() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var t: float = 0.0
	var last_hit: float = -10.0
	var map: TileMapData = Fx.open_map()
	for i: int in 2000:
		var dt: float = rng.randf_range(0.0, 0.05)
		t += dt
		_p.step(Fx.frame_idle(), dt, map, _run, Vector2.ZERO)
		if rng.randf() < 0.3 and _p.hurt(1.0, Vector2.ZERO, _run, "b1", _ev):
			assert_float(t - last_hit).is_greater_equal(0.7 - 0.000001)
			last_hit = t
		if _run.hp <= 0.0:
			_run.hp = 100.0


func test_p_jug_01_and_04_hp_bounds() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var map: TileMapData = Fx.open_map()
	for i: int in 2000:
		_p.step(Fx.frame_idle(), 0.05, map, _run, Vector2.ZERO)
		if rng.randf() < 0.5:
			_p.hurt(rng.randf_range(0, 60), Vector2.ZERO, _run, "tut", _ev)
		else:
			_p.heal(rng.randf_range(0, 60), _run, _ev)
		assert_float(_run.hp).is_equal(100.0)
	for i: int in 2000:
		_p.step(Fx.frame_idle(), 0.05, map, _run, Vector2.ZERO)
		if rng.randf() < 0.5:
			_p.hurt(rng.randf_range(0, 60), Vector2.ZERO, _run, "b1", _ev)
		else:
			_p.heal(rng.randf_range(0, 60), _run, _ev)
		assert_bool(_run.hp >= 0.0 and _run.hp <= _run.max_hp).is_true()
		if _run.hp <= 0.0:
			_run.hp = _run.max_hp
