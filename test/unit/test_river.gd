# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-RIO-006 a 009, 012, 013 y 016; P-RIO-01 a 04.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _ev: GameEvents
var _lay: LevelLayout
var _river: River
var _p: Player


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()
	_lay = LevelLayout.build("b1", _run, null)
	_river = River.new(_lay, _ev)
	_p = Fx.player_at(0, 0)
	_p.pos = _lay.player_start


func _steps(n: int, dt: float = 0.05) -> void:
	for i: int in n:
		_river.step(dt, _p, _run)


func test_p_rio_02_logs_count_and_range(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	assert_int(_river.logs.size()).is_equal(36)
	for i: int in 4000:
		_river.step(0.05, _p, _run)
	for lg: Dictionary in _river.logs:
		assert_float(lg["y"]).is_between(-6.0, 208.0)


func test_req_rio_006_current_wraps(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var lg: Dictionary = _river.logs[0]
	lg["y"] = 207.0
	lg["vy"] = 10.0
	_steps(2)
	assert_float(lg["y"]).is_equal(208.0)
	_steps(1)
	assert_float(lg["y"]).is_equal(-6.0)


func test_req_rio_007_ride_a_log(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var lg: Dictionary = _river.logs[0]
	lg["y"] = 80.0
	_p.pos = Vector2(lg["x"] as float, 90.0)
	var vy: float = lg["vy"]
	_river.step(0.1, _p, _run)
	assert_bool(_river.on_log).is_true()
	assert_float(_p.pos.y).is_equal_approx(90.0 + vy * 0.1, 0.0001)
	for i: int in 10:
		_river.step(0.05, _p, _run)
	assert_float(_run.hp).is_equal(100.0)


func test_req_rio_008_p_rio_03_fall_into_river(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_river.logs.clear()
	_p.pos = _lay.player_start
	_steps(1)
	var safe: Vector2 = _p.pos
	_p.pos = Vector2(20 * 16 + 8, 100)
	_steps(5)
	assert_float(_run.hp).is_equal(100.0)
	_steps(2)
	assert_float(_run.hp).is_equal(94.0)
	assert_vector(_p.pos).is_equal(safe)
	assert_float(_p.inv).is_greater_equal(1.0)
	assert_bool(_ev.has("burst", [14, Color("#a8d0e0")])).is_true()
	assert_bool(_ev.has("float_text", ["¡El río te arrastró!", Color("#8ac8ff")])).is_true()
	assert_int(_lay.map.tile_at(_p.pos.x, _p.pos.y)).is_not_equal(8)


func test_req_rio_008_no_fall_while_dashing() -> void:
	_river.logs.clear()
	_p.pos = Vector2(20 * 16 + 8, 100)
	_p.dash = 1.0
	_steps(20)
	assert_float(_run.hp).is_equal(100.0)


func test_req_rio_009_last_safe_only_on_dry_ground() -> void:
	_river.logs.clear()
	_p.pos = _lay.player_start
	_steps(1)
	assert_vector(_river.last_safe).is_equal(_lay.player_start)
	var bank := Vector2(19 * 16 - 3, 100)
	_p.pos = bank
	_steps(1)
	assert_vector(_river.last_safe).is_equal(_lay.player_start)


func test_req_rio_013_zone_names_once(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_steps(1)
	assert_str(_river.zone_name).is_equal("Claro de la orilla")
	assert_float(_river.zone_t).is_equal_approx(2.6 - 0.0, 0.06)
	_river.zone_t = 0.0
	_steps(1)
	assert_float(_river.zone_t).is_less(0.0)


func test_req_rio_012_p_rio_04_bridge_once(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var m := Mechanisms.new(_lay, _ev, GameRng.new())
	var lever: Dictionary = {}
	for n: Dictionary in m.npcs:
		if n["k"] == "palanca":
			lever = n
	assert_vector(lever["pos"]).is_equal(Vector2(47 * 16 + 8, 12 * 16 + 8))
	for i: int in _lay.gen.shortcut_gates:
		assert_int(_lay.map.tiles[i]).is_equal(8)
	_p.pos = lever["pos"]
	m.interact(_p, _run, false)
	m.interact(_p, _run, false)
	assert_int(_ev.count("say")).is_equal(1)
	assert_bool(_ev.has("burst", [3, Color("#c9a060")])).is_true()
	for i: int in _lay.gen.shortcut_gates:
		assert_int(_lay.map.tiles[i]).is_equal(12)


func test_p_rio_01_player_stays_inside() -> void:
	var dirs: Array[Vector2] = [Vector2.LEFT, Vector2.UP, Vector2.DOWN, Vector2.RIGHT]
	for d: Vector2 in dirs:
		for i: int in 400:
			_p.step(Fx.frame_moving(d), 0.05, _lay.map, _run, Vector2.ZERO)
			var tx: int = floori(_p.pos.x / 16)
			var ty: int = floori(_p.pos.y / 16)
			assert_bool(tx >= 2 and tx <= 57 and ty >= 2 and ty <= 12).is_true()


func test_req_rio_016_entry(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var intro := StageIntro.new(_ev)
	intro.begin("b1", false)
	assert_bool(_ev.has("big_card", ["AMAZONÍA BAJA", 2.6])).is_true()
	var msg := "Baja: Río crecido — sopla 2 plumas · C: recargar"
	assert_bool(_ev.has("say", [msg, 3.2])).is_true()
	assert_int(_ev.count("say")).is_equal(1)
	for i: int in 65:
		intro.step(0.05, false, "b1", false)
	assert_int(_ev.count("say")).is_equal(1)
	for i: int in 2:
		intro.step(0.05, false, "b1", false)
	assert_bool(_ev.has("say", [Stages.LV["b1"]["tk"], 3.2])).is_true()


func test_req_rio_016_entry_touch_and_tip_skipped_with_overlay(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var intro := StageIntro.new(_ev)
	intro.begin("b1", true)
	assert_bool(_ev.has("say", ["Baja: Río crecido — sopla 2 plumas · Recargar", 3.2])).is_true()
	for i: int in 70:
		intro.step(0.05, true, "b1", true)
	assert_int(_ev.count("say")).is_equal(1)
