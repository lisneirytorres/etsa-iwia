# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Recorrido de la escena real (iteración 16): título, Pesadilla, tutorial, La verdad,
## 4.1 y campamento, con teclas simuladas y dibujo en el SubViewport.
## REQ-ALC-008 (parte automática: escritorio; web y celular son manuales) y REQ-RIO-018.

const MAIN: String = "res://src/scenes/main.tscn"


func _key(runner: GdUnitSceneRunner, k: Key) -> void:
	runner.simulate_key_pressed(k)
	await runner.simulate_frames(3, 20)


func test_walkthrough_to_the_camp(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN)
	var game: Node = runner.scene()
	await runner.simulate_frames(5, 20)
	var flow: GameFlow = game.get("flow")
	assert_str(flow.scene).is_equal("title")
	await _key(runner, KEY_ENTER)
	assert_str(flow.scene).is_equal("cine")
	await _key(runner, KEY_TAB)
	assert_int(flow.stage_index).is_equal(1)
	assert_str(flow.scene).is_equal("top")
	assert_object(game.get("world")).is_not_null()
	await runner.simulate_frames(10, 20)
	await _key(runner, KEY_TAB)
	assert_int(flow.stage_index).is_equal(2)
	assert_str(flow.scene).is_equal("cine")
	await runner.simulate_frames(20, 20)
	await _key(runner, KEY_TAB)
	assert_int(flow.stage_index).is_equal(3)
	assert_bool(flow.run.has_amulet()).is_true()
	for i: int in 8:
		if flow.overlay == "":
			break
		await _key(runner, KEY_ENTER)
	assert_str(flow.overlay).is_equal("")
	var w: StageWorld = game.get("world")
	for f: Dictionary in w.birds.feathers:
		w.birds.revive(f, w.player, w.run)
	w.player.pos = w.lay.exit_pos
	await runner.simulate_frames(10, 20)
	for i: int in 12:
		if flow.scene != "top":
			break
		await _key(runner, KEY_1 if flow.overlay == "lvlup" else KEY_ENTER)
		w.player.pos = w.lay.exit_pos
		await runner.simulate_frames(5, 20)
	assert_str(flow.scene).is_equal("camp")
	assert_bool(flow.run.has_bird("guacamayo")).is_true()


func test_pause_from_the_menu_key() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN)
	var game: Node = runner.scene()
	var flow: GameFlow = game.get("flow")
	await runner.simulate_frames(3, 20)
	await _key(runner, KEY_ENTER)
	await _key(runner, KEY_TAB)
	await runner.simulate_frames(5, 20)
	await _key(runner, KEY_ESCAPE)
	assert_str(flow.overlay).is_equal("pause")
	await _key(runner, KEY_ESCAPE)
	assert_str(flow.overlay).is_equal("")


func test_click_on_play_starts_the_game() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MAIN)
	var game: Node = runner.scene()
	var flow: GameFlow = game.get("flow")
	# La raíz ocupa toda la ventana: si consumiera el mouse, el clic no llegaría al juego
	# (pasaba en la web). En headless la GUI no recorre los eventos, así que la guardia es
	# esta aserción; se comprobó con un clic real en ventana (Input.parse_input_event).
	assert_int((game as Control).mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	await runner.simulate_frames(5, 20)
	var touch: TouchControls = game.get("touch")
	var r: Rect2 = touch.game_rect()
	var at: Vector2 = r.position + Vector2(160, 84) * r.size / Vector2(320, 180)
	runner.set_mouse_position(at)
	runner.simulate_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	await runner.simulate_frames(5, 20)
	assert_str(flow.scene).is_equal("cine")
