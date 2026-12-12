# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Ganchos de prueba de depuración (iteración 17): equivalentes a window.__etsa
## (REQ-TEC-027…034, REQ-ALC-009, P-TEC-07). Corren sobre la escena principal real.

const MAIN: String = "res://src/scenes/main.tscn"
const HOOKS: String = "res://debug/debug_hooks.gd"

var _runner: GdUnitSceneRunner
var _game: Node


func _hooks() -> Object:
	assert_bool(ResourceLoader.exists(HOOKS)).override_failure_message("falta " + HOOKS).is_true()
	if _game == null:
		return null
	return _game.get_node_or_null("DebugHooks")


func _start() -> Object:
	_runner = scene_runner(MAIN)
	_game = _runner.scene()
	await _runner.simulate_frames(3, 20)
	return _hooks()


func test_hooks_exist_in_debug_builds() -> void:
	var h: Object = await _start()
	assert_object(h).is_not_null()


func test_state_reads_without_changing_the_run(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	var before: RunState = (_game.get("flow") as GameFlow).run.snapshot()
	var s: Dictionary = h.call("state")
	for k: String in [
		"scene",
		"ov",
		"stageI",
		"hp",
		"time",
		"ents",
		"tutStep",
		"pend",
		"exitOpen",
		"feas",
		"lvl",
		"birds"
	]:
		assert_bool(s.has(k)).override_failure_message("falta " + k).is_true()
	assert_int(s["stageI"] as int).is_equal(3)
	assert_int(s["lvl"] as int).is_equal(2)
	assert_array(s["feas"] as Array).has_size(2)
	assert_bool((_game.get("flow") as GameFlow).run.equals(before)).is_true()


func test_map_of_the_river_level(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	var m: Dictionary = h.call("map")
	assert_int(m["MW"] as int).is_equal(60)
	assert_int(m["MH"] as int).is_equal(15)
	assert_array(m["M"] as Array).has_size(900)
	for k: String in ["ex", "npcs", "logs", "chs", "eye", "ls", "arena"]:
		assert_bool(m.has(k)).override_failure_message("falta " + k).is_true()
	assert_int((m["logs"] as Array).size()).is_greater(0)


func test_player_and_run_data(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	var p: Dictionary = h.call("player")
	assert_bool(p.has("x") and p.has("y") and p.has("weapon") and p.has("ammo")).is_true()
	var r: Dictionary = h.call("run")
	assert_float(r["hp"] as float).is_equal(104.0)
	assert_int(r["cht"] as int).is_equal(3)
	assert_int(r["dove"] as int).is_equal(3)
	assert_array(h.call("ents") as Array).is_not_empty()
	assert_array(h.call("feas") as Array).has_size(2)
	assert_array(h.call("npcs") as Array).is_not_empty()


func test_go_and_warp(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	var flow: GameFlow = _game.get("flow")
	assert_str(flow.scene).is_equal("top")
	assert_int(flow.stage_index).is_equal(3)
	h.call("warp", 100.0, 120.0)
	var w: StageWorld = _game.get("world")
	assert_vector(w.player.pos).is_equal(Vector2(100, 120))


func test_go_refuses_stages_after_4_1(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	assert_bool(h.call("go", 4) as bool).is_false()
	assert_str((_game.get("flow") as GameFlow).scene).is_equal("title")


func test_done_opens_the_camp(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	h.call("clear_ov")
	h.call("done")
	await _runner.simulate_frames(2, 20)
	assert_str((_game.get("flow") as GameFlow).scene).is_equal("camp")
	var c: Dictionary = h.call("camp")
	assert_bool(c.has("campNew") and c.has("offers") and c.has("campSel")).is_true()


func test_dove_and_clear_overlays(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	var flow: GameFlow = _game.get("flow")
	flow.overlay = "pause"
	h.call("clear_ov")
	assert_str(flow.overlay).is_equal("")
	var w: StageWorld = _game.get("world")
	assert_float(w.say_t).is_less_equal(0.0)
	assert_float(w.big_t).is_less_equal(0.0)
	h.call("dove")
	assert_int(flow.run.dove).is_equal(2)


func test_tutorial_hooks() -> void:
	var h: Object = await _start()
	h.call("go", 1)
	await _runner.simulate_frames(2, 20)
	h.call("tut_go", 4)
	assert_int((h.call("state") as Dictionary)["tutStep"] as int).is_equal(4)
	h.call("tut", 2)
	assert_int((h.call("state") as Dictionary)["tutStep"] as int).is_equal(2)
	h.call("tut_skip")
	await _runner.simulate_frames(3, 20)
	assert_int((_game.get("flow") as GameFlow).stage_index).is_equal(2)


func test_cine_to_the_amulet_line() -> void:
	var h: Object = await _start()
	h.call("go", 2)
	await _runner.simulate_frames(2, 20)
	var cine: Cinematic = (_game.get("flow") as GameFlow).cinematic
	var p: Vector2i = Cinematic.amu_line_pos(cine.shots)
	h.call("cine_to", p.x, p.y)
	var c: Dictionary = h.call("cine_st")
	assert_bool(cine.is_amu_line()).is_true()
	assert_str(c["t"] as String).is_equal(cine.current_line()["t"] as String)
	for k: String in [
		"cineId", "cineI", "lineI", "lineT", "amuFly", "amuDone", "amuFlash", "amu", "collar"
	]:
		assert_bool(c.has(k)).override_failure_message("falta " + k).is_true()


func test_touch_hooks(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(2, 20)
	h.call("set_touch", true)
	# Con una capa abierta (los avisos de la paloma y las aves) no hay botones de juego.
	(_game.get("flow") as GameFlow).codex_q.clear()
	h.call("clear_ov")
	await _runner.simulate_frames(2, 20)
	var ids: Array = h.call("touch")
	assert_array(ids).contains(["atk"])
	var lay: Dictionary = h.call("touch_lay")
	for k: String in ["jx", "jy", "jr", "gx", "gy", "gw", "gh", "btns"]:
		assert_bool(lay.has(k)).override_failure_message("falta " + k).is_true()
	assert_str(h.call("hl") as String).is_not_null()


func test_json_bridge_calls_by_prototype_name(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var h: Object = await _start()
	var out: String = h.call("call_json", "go", "[3]")
	await _runner.simulate_frames(2, 20)
	assert_str(out).is_equal("true")
	var st: Dictionary = JSON.parse_string(h.call("call_json", "state", "[]") as String)
	assert_int(int(st["stageI"] as float)).is_equal(3)
	var cine: String = h.call("call_json", "cineSt", "[]")
	assert_str(cine).is_not_empty()


# ------------------------------------------------- niveles con nodos (fase final)
# REQ-TEC-028…032 en el Nivel 1 (b1): 70 × 16 casillas, 2 plumas, 3 + 4 enemigos que ya
# esperan y la salida en (67, 8). Antes estos ganchos devolvían vacío en los niveles.


func _nivel_1() -> Object:
	var h: Object = await _start()
	h.call("go", 3)
	await _runner.simulate_frames(3, 20)
	return h


func test_state_in_a_node_level_counts_enemies_and_feathers() -> void:
	var h: Object = await _nivel_1()
	var before: RunState = (_game.get("flow") as GameFlow).run.snapshot()
	var s: Dictionary = h.call("state")
	assert_int(s["stageI"] as int).is_equal(3)
	assert_int(s["ents"] as int).is_equal(7)
	assert_array(s["feas"] as Array).is_equal([false, false])
	assert_bool(s["exitOpen"] as bool).is_false()
	assert_bool((_game.get("flow") as GameFlow).run.equals(before)).is_true()


func test_map_of_a_node_level() -> void:
	var h: Object = await _nivel_1()
	var m: Dictionary = h.call("map")
	assert_int(m["MW"] as int).is_equal(70)
	assert_int(m["MH"] as int).is_equal(16)
	assert_array(m["M"] as Array).has_size(70 * 16)
	for k: String in ["ex", "npcs", "logs", "chs", "eye", "ls", "arena"]:
		assert_bool(m.has(k)).override_failure_message("falta " + k).is_true()
	assert_array(m["ex"] as Array).is_equal([67 * 16 + 8.0, 8 * 16 + 8.0])


func test_player_entities_and_feathers_in_a_node_level() -> void:
	var h: Object = await _nivel_1()
	var p: Dictionary = h.call("player")
	for k: String in ["x", "y", "weapon", "ammo", "inv", "dash", "stamina"]:
		assert_bool(p.has(k)).override_failure_message("falta " + k).is_true()
	assert_int(p["ammo"] as int).is_equal(8)
	var e: Array = h.call("ents")
	assert_array(e).has_size(7)
	assert_str((e[0] as Dictionary)["k"] as String).is_not_empty()
	var f: Array = h.call("feas")
	assert_array(f).has_size(2)
	(
		assert_array(f.map(func(x: Dictionary) -> String: return x["sp"]))
		. contains_exactly_in_any_order(["mirlo", "guacamayo"])
	)


func test_warp_moves_etsa_in_a_node_level() -> void:
	var h: Object = await _nivel_1()
	h.call("warp", 600.0, 120.0)
	var p: Dictionary = h.call("player")
	assert_float(p["x"] as float).is_equal_approx(600.0, 0.01)
	assert_float(p["y"] as float).is_equal_approx(120.0, 0.01)


func test_dove_and_clear_overlays_in_a_node_level() -> void:
	var h: Object = await _nivel_1()
	var flow: GameFlow = _game.get("flow")
	flow.overlay = "pause"
	h.call("clear_ov")
	assert_str(flow.overlay).is_equal("")
	var n: Nivel = _game.get("nivel")
	assert_float(n.aviso_t).is_less_equal(0.0)
	assert_float(n.cartel_t).is_less_equal(0.0)
	h.call("dove")
	assert_int(flow.run.dove).is_equal(2)


func test_json_bridge_reads_a_node_level() -> void:
	var h: Object = await _nivel_1()
	var out: Variant = JSON.parse_string(h.call("call_json", "ents", "[]") as String)
	assert_array(out as Array).has_size(7)
	var npc: Variant = JSON.parse_string(h.call("call_json", "feas", "[]") as String)
	assert_array(npc as Array).has_size(2)
