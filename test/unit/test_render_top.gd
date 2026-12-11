# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Vista desde arriba, HUD, capas y campamento (iteración 16) dibujados en un Gfx grabador.

var _ev: GameEvents
var _rng: GameRng
var _flow: GameFlow


func before_test() -> void:
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(7)
	_flow = GameFlow.new(_ev, _rng, false)


func _world(i: int) -> StageWorld:
	_flow.run = GameFlow.preset(i)
	_flow.stage_index = i
	_flow.scene = "top"
	var w := StageWorld.create(i, _flow.run, _ev, _rng, false)
	_flow.player = w.player
	return w


func _draw_all(w: StageWorld, tv: TopView) -> RecordingGfx:
	var g := RecordingGfx.new()
	g.begin()
	tv.draw(g)
	var hud := HudView.new()
	hud.draw(g, w, tv.painter)
	OverlayView.draw(g, _flow, false)
	return g


func test_map_painter_sizes_and_canopies(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	var mp := MapPainter.new(w.lay.map, "b1", 0)
	assert_int(mp.map_img.get_width()).is_equal(w.lay.map.width * 16)
	assert_int(mp.mini_img.get_height()).is_equal(w.lay.map.height)
	assert_int(mp.cans.size()).is_greater(0)
	var c: Color = mp.mini_img.get_pixel(0, 0)
	assert_str(c.to_html(false)).is_equal(
		MapPainter.mini_color(w.lay.map.tile(0, 0), 0).trim_prefix("#")
	)
	w.dispose()


func test_map_painter_is_deterministic() -> void:
	var w: StageWorld = _world(1)
	var a := MapPainter.new(w.lay.map, "tut", 0)
	var b := MapPainter.new(w.lay.map, "tut", 0)
	assert_bool(a.map_img.get_data() == b.map_img.get_data()).is_true()
	w.dispose()


func test_tutorial_frame_shows_panel_and_dove() -> void:
	var w: StageWorld = _world(1)
	var tv := TopView.new(w)
	var g: RecordingGfx = _draw_all(w, tv)
	assert_bool(g.has_text("Paso 1/7  ·  Tab: saltar tutorial")).is_true()
	assert_bool(g.has_text("Menú")).is_true()
	assert_bool(g.has_text("Sigue a la paloma blanca")).is_true()
	assert_int(g.button_at(Vector2(10, 8))).is_equal(HudView.MENU_BUTTON)
	tv.dispose()
	w.dispose()


func test_river_frame_feathers_and_exit(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	var tv := TopView.new(w)
	var g: RecordingGfx = _draw_all(w, tv)
	assert_bool(g.has_text("Plumas 0/2")).is_true()
	assert_bool(g.has_text("AMAZONÍA BAJA")).is_true()
	for f: Dictionary in w.birds.feathers:
		w.birds.revive(f, w.player, w.run)
	w.cam = w.lay.exit_pos - Vector2(160, 90)
	g = _draw_all(w, tv)
	assert_bool(g.has_text("¡A la salida!")).is_true()
	assert_bool(g.has_text("Salida")).is_true()
	tv.dispose()
	w.dispose()


func test_frames_while_playing_have_no_errors(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	var tv := TopView.new(w)
	var f := InputFrame.new()
	f.move = Vector2.RIGHT
	f.attack = true
	for i: int in 120:
		w.step_fx(0.05)
		w.step(0.05, f)
		_draw_all(w, tv)
	assert_float(w.run.time).is_greater(5.0)
	tv.dispose()
	w.dispose()


func test_overlays_draw_their_buttons(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	var tv := TopView.new(w)
	for ov: String in ["pause", "aves", "dead", "codex", "lvlup"]:
		_flow.overlay = ov
		_flow.codex_k = "chonta"
		_flow.progression.options.assign(["dmg", "hp", "spd"])
		var g: RecordingGfx = _draw_all(w, tv)
		match ov:
			"pause":
				assert_bool(g.has_text("PAUSA")).is_true()
				assert_int(g.button_at(Vector2(30, 133))).is_equal(0)
				assert_int(g.button_at(Vector2(160, 150))).is_equal(GameFlow.PAUSE_AVES)
			"aves":
				assert_bool(g.has_text("MIS AVES")).is_true()
				assert_int(g.button_at(Vector2(290, 160))).is_equal(2)
			"dead":
				assert_bool(g.has_text("ETSA CAYÓ")).is_true()
			"codex":
				assert_bool(g.has_text("Enter para continuar")).is_true()
			"lvlup":
				assert_int(g.button_at(Vector2(120, 80))).is_equal(1)
	tv.dispose()
	w.dispose()


func test_camp_draws_rows_as_buttons() -> void:
	_flow.run = GameFlow.preset(4)
	_flow.camp.open(3, _flow.run)
	_flow.scene = "camp"
	var g := RecordingGfx.new()
	g.begin()
	CampView.draw(g, 0, _flow, false)
	CampView.draw(g, 1, _flow, false)
	assert_bool(g.has_text("Campamento")).is_true()
	var last: int = _flow.camp.offers.size()
	assert_bool(g.has_text(_flow.camp.row_text(last))).is_true()
	assert_int(g.btns.size()).is_equal(last + 1)


func test_edge_point_stays_inside() -> void:
	var e: Vector2 = TopView.edge_point(1000, 90)
	assert_float(e.x).is_equal(310.0)
	assert_float(e.y).is_equal(90.0)
	var up: Vector2 = TopView.edge_point(160, -500)
	assert_float(up.y).is_equal(22.0)
