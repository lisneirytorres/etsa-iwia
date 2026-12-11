# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-ENE-013; P-ENE-02 y P-ENE-04.

var _w: EnemyWorld
var _en: Enemies
var _lay: LevelLayout


func before_test() -> void:
	var rng := GameRng.new()
	rng.set_seed(4)
	var ev := GameEvents.new()
	_w = EnemyWorld.new()
	_w.run = RunState.new_run()
	_lay = LevelLayout.build("b1", _w.run, null)
	_w.map = _lay.map
	_w.player = Player.new()
	_w.player.pos = _lay.player_start
	_w.player.inv = 1.0e9
	_w.ev = ev
	_w.rng = rng
	_w.combat = Combat.new(ev, rng)
	_w.stage_id = "b1"
	_w.stage_index = 3
	_en = Enemies.new(_w)
	_en.begin_level(_lay)
	_en.list.clear()


func _non_lazo() -> int:
	return _en.list.filter(func(e: Enemy) -> bool: return e.kind != "lazo" and not e.dead).size()


func test_req_ene_013_first_at_2s_then_every_6s(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	for i: int in 38:
		_en.step(0.05, false, false)
	assert_int(_non_lazo()).is_equal(0)
	for i: int in 3:
		_en.step(0.05, false, false)
	assert_int(_non_lazo()).is_equal(1)
	assert_bool(_w.ev.has("burst", [10, Color("#2a1040")])).is_true()
	var e: Enemy = _en.list[0]
	assert_bool(["sombra", "murci"].has(e.kind)).is_true()
	assert_float(e.pos.distance_to(_w.player.pos)).is_between(160.0, 270.0)
	for i: int in 118:
		_en.step(0.05, false, false)
	assert_int(_non_lazo()).is_equal(1)
	for i: int in 4:
		_en.step(0.05, false, false)
	assert_int(_non_lazo()).is_equal(2)


func test_p_ene_02_cap_of_4(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	for i: int in 1600:
		_en.step(0.05, false, false)
		assert_int(_non_lazo()).is_less_equal(4)
	assert_int(_non_lazo()).is_equal(4)


func test_p_ene_04_no_reinforcements_with_exit_open_or_arena() -> void:
	for i: int in 400:
		_en.step(0.05, true, false)
	for i: int in 400:
		_en.step(0.05, false, true)
	assert_int(_non_lazo()).is_equal(0)
