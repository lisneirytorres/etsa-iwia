# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-RIO-014 y 015; P-RIO-05.

var _w: EnemyWorld
var _en: Enemies
var _lay: LevelLayout
var _amb: Ambush
var _m: Mechanisms


func before_test() -> void:
	var rng := GameRng.new()
	rng.set_seed(12)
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
	_m = Mechanisms.new(_lay, ev, rng)
	_amb = Ambush.new(_lay, _w, _en, _m)


func _enter() -> void:
	_w.player.pos = _lay.arena_pos + Vector2(0, 30)
	_amb.step(0.05)


func test_req_rio_014_not_before_2_2_tiles(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_w.player.pos = _lay.arena_pos + Vector2(0, 36)
	_amb.step(0.05)
	assert_int(_amb.state).is_equal(0)


func test_req_rio_014_closes_and_schedules(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var before: PackedByteArray = _lay.map.tiles.duplicate()
	_enter()
	assert_int(_amb.state).is_equal(1)
	assert_bool(_m.arena_active).is_true()
	var c: Vector2i = Vector2i(33, 8)
	var w: int = _lay.map.width
	assert_int(_amb.tiles.size()).is_greater(0)
	for i: int in _amb.tiles:
		var d: float = Vector2(i % w, floori(float(i) / w)).distance_to(Vector2(c))
		assert_float(d).is_greater(3.3)
		assert_float(d).is_less_equal(4.6)
		assert_int(_lay.map.tiles[i]).is_equal(14)
		assert_int(before[i]).is_not_equal(8)
	assert_bool(_w.ev.has("shake", [6.0])).is_true()
	(
		assert_bool(
			_w.ev.has(
				"say", ["¡Emboscada! Las espinas cerraron la zona: vence a todos para salir", 3.0]
			)
		)
		. is_true()
	)
	assert_int(_w.ev.count("telegraph")).is_equal(2)
	assert_int(_en.list.size()).is_equal(0)
	for i: int in 16:
		_amb.step(0.05)
	assert_int(_en.list.size()).is_equal(0)
	for i: int in 3:
		_amb.step(0.05)
	assert_int(_en.list.size()).is_equal(1)
	for i: int in 6:
		_amb.step(0.05)
	assert_int(_en.list.size()).is_equal(2)
	var expect := _lay.arena_pos + Vector2(cos(0.4) * 28.8, sin(0.4) * 28.8 * 0.8)
	assert_vector(_en.list[0].pos).is_equal_approx(expect, Vector2(0.01, 0.01))
	for e: Enemy in _en.list:
		assert_str(e.kind).is_not_equal("espinero")


func test_req_rio_015_p_rio_05_opens_when_all_dead(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var before: PackedByteArray = _lay.map.tiles.duplicate()
	_enter()
	for i: int in 30:
		_amb.step(0.05)
	_w.combat.kill(_en.list[0], _w.run)
	_amb.step(0.05)
	assert_int(_amb.state).is_equal(1)
	_w.combat.kill(_en.list[1], _w.run)
	_amb.step(0.05)
	assert_int(_amb.state).is_equal(2)
	assert_bool(_m.arena_active).is_false()
	for i: int in _amb.tiles:
		assert_int(_lay.map.tiles[i]).is_equal(before[i])
	assert_bool(_w.ev.has("exp", [20])).is_true()
	assert_int(_m.picks.size()).is_equal(1)
	assert_bool(_w.ev.has("burst", [20, Color("#ffd21a")])).is_true()
	assert_bool(_w.ev.has("say", ["¡Zona despejada! Las espinas se retiran", 2.6])).is_true()
	_w.player.pos = _lay.arena_pos
	_amb.step(0.05)
	assert_int(_amb.state).is_equal(2)
