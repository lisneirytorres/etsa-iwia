# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-TEC-021, TUT-001 y RIO-001 a 005; P-TEC-04 y P-TEC-05: mapas del tutorial (semilla 3)
## y de la 4.1 (semilla 11) iguales casilla por casilla a test/golden/maps_ref.json.

const GoldenData := preload("res://test/support/golden_data.gd")

var _ref: Dictionary = {}


func before() -> void:
	_ref = GoldenData.load_json("maps_ref.json")["stages"]


func _layout(stage_id: String) -> LevelLayout:
	return LevelLayout.build(stage_id, RunState.new_run(), null)


func _assert_tiles(stage_id: String) -> void:
	var m: Dictionary = _ref[stage_id]["map"]
	var lay: LevelLayout = _layout(stage_id)
	assert_int(lay.map.width).is_equal(int(m["MW"] as float))
	assert_int(lay.map.height).is_equal(int(m["MH"] as float))
	var want: Array = m["M"]
	var diffs := PackedStringArray()
	for i: int in want.size():
		if lay.map.tiles[i] != int(want[i] as float):
			diffs.append(
				(
					"(%d,%d) %d!=%d"
					% [
						i % lay.map.width,
						i / lay.map.width,
						lay.map.tiles[i],
						int(want[i] as float)
					]
				)
			)
	assert_array(Array(diffs)).is_empty()


static func _vec(a: Variant) -> Vector2:
	var arr: Array = a
	return Vector2(arr[0] as float, arr[1] as float)


func test_req_tec_021_tutorial_map_286_tiles() -> void:
	_assert_tiles("tut")


func test_req_tec_021_b1_map_900_tiles(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_assert_tiles("b1")


func test_p_tec_04_generation_is_deterministic(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var a: LevelLayout = _layout("b1")
	var b: LevelLayout = _layout("b1")
	assert_bool(a.map.tiles == b.map.tiles).is_true()


func test_tut_001_start_exit_and_shadow() -> void:
	var m: Dictionary = _ref["tut"]["map"]
	var lay: LevelLayout = _layout("tut")
	assert_vector(lay.player_start).is_equal(_vec([_ref["tut"]["P"]["x"], _ref["tut"]["P"]["y"]]))
	assert_vector(lay.exit_pos).is_equal(_vec(m["ex"]))
	assert_vector(lay.last_safe).is_equal(_vec(m["ls"]))
	assert_float(lay.chaser_pos.x).is_equal(m["chs"]["x"] as float)
	assert_int(lay.arena_state).is_equal(2)
	assert_int(lay.npcs.size()).is_equal(0)
	assert_int(lay.logs.size()).is_equal(0)


func test_rio_b1_exit_npcs_lever_and_eye(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var m: Dictionary = _ref["b1"]["map"]
	var lay: LevelLayout = _layout("b1")
	assert_vector(lay.player_start).is_equal(Vector2(88, 120))
	assert_vector(lay.exit_pos).is_equal(_vec(m["ex"]))
	assert_vector(lay.last_safe).is_equal(_vec(m["ls"]))
	var npcs: Array = m["npcs"]
	assert_int(lay.npcs.size()).is_equal(npcs.size())
	for i: int in npcs.size():
		var want: Array = npcs[i]
		assert_vector(lay.npcs[i]["pos"] as Vector2).is_equal(_vec(want))
		assert_str(lay.npcs[i]["k"] as String).is_equal(want[2] as String)
	var sw: Dictionary = m["sw"]
	assert_int(lay.eye_index).is_equal(int(sw["i"] as float))
	assert_vector(lay.eye_pos).is_equal(Vector2(sw["x"] as float, sw["y"] as float))
	assert_int(lay.map.tiles[273]).is_equal(15)


func test_rio_b1_arena_and_chaser(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var m: Dictionary = _ref["b1"]["map"]
	var lay: LevelLayout = _layout("b1")
	assert_int(lay.arena_state).is_equal(0)
	assert_vector(lay.arena_pos).is_equal(
		Vector2(m["arena"]["x"] as float, m["arena"]["y"] as float)
	)
	assert_vector(lay.chaser_pos).is_equal(Vector2(m["chs"]["x"] as float, m["chs"]["y"] as float))


func test_rio_b1_36_logs(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var want: Array = _ref["b1"]["map"]["logs"]
	var lay: LevelLayout = _layout("b1")
	assert_int(lay.logs.size()).is_equal(36)
	for i: int in want.size():
		var w: Dictionary = want[i]
		var got: Dictionary = lay.logs[i]
		assert_float(got["x"] as float).is_equal(w["x"] as float)
		assert_float(got["y"] as float).is_equal(w["y"] as float)
		assert_float(got["h"] as float).is_equal(w["h"] as float)
		assert_float(got["vy"] as float).is_equal(w["vy"] as float)
		assert_bool(got["c"] as bool).is_equal(w["c"] as bool)


func test_rio_b1_feathers_fixed_species(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var want: Array = _ref["b1"]["plumas"]
	var lay: LevelLayout = _layout("b1")
	assert_int(lay.feathers.size()).is_equal(2)
	for i: int in want.size():
		var w: Dictionary = want[i]
		assert_vector(lay.feathers[i]["pos"] as Vector2).is_equal(_vec(w["px"]))
		assert_str(lay.feathers[i]["sp"] as String).is_equal(w["especie"] as String)
		(
			assert_int(lay.map.tile(int(w["casilla"][0] as float), int(w["casilla"][1] as float)))
			. is_equal(0)
		)


func test_rio_b1_zones(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var lay: LevelLayout = _layout("b1")
	var names: Array = []
	for z: Dictionary in lay.zones:
		names.append(z["n"])
	assert_bool(names.has("Claro de la orilla")).is_true()
	assert_int(lay.zones.size()).is_equal(6)
