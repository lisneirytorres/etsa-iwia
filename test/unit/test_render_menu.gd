extends GdUnitTestSuite
## Vistas de menú (drawTitle, drawSelect, drawHelp, drawInfo, drawCredits).

var _g: RecordingGfx
var _flow: GameFlow


func before_test() -> void:
	_g = RecordingGfx.new()
	_g.begin()
	var rng := GameRng.new()
	rng.set_seed(1)
	_flow = GameFlow.new(GameEvents.new(), rng, false)


func test_title_buttons() -> void:
	var btns: Array[Dictionary] = MenuView.draw_title(_g, -1, _flow, false)
	assert_int(btns.size()).is_equal(4)
	assert_dict(btns[1]).is_equal({"x": 80, "y": 93, "w": 160, "h": 13, "id": 1})
	assert_float(MenuView.saturation(_flow)).is_equal(0.9)
	var rng := GameRng.new()
	rng.set_seed(1)
	var rel := GameFlow.new(GameEvents.new(), rng, true)
	assert_int(MenuView.draw_title(_g, 1, rel, true).size()).is_equal(3)


func test_title_layers_split_the_drawing() -> void:
	MenuView.draw_title(_g, -1, _flow, false)
	var both: int = _g.calls.size()
	_g.begin()
	MenuView.draw_title(_g, 0, _flow, false)
	var back: int = _g.calls.size()
	_g.begin()
	MenuView.draw_title(_g, 1, _flow, false)
	assert_int(back + _g.calls.size()).is_equal(both)


func test_select_lists_every_stage() -> void:
	var btns: Array[Dictionary] = MenuView.draw_select(_g, _flow, false, 3)
	assert_int(btns.size()).is_equal(Stages.LIST.size())
	assert_int(btns[2]["y"] as int).is_equal(41)


func test_help_rows_only_for_their_stage() -> void:
	var sec: Dictionary = (Texts.HELP as Array)[1]
	var in_info: Array[Dictionary] = MenuView.help_rows(sec, true, "")
	var in_b1: Array[Dictionary] = MenuView.help_rows(sec, false, "b1")
	var in_tut: Array[Dictionary] = MenuView.help_rows(sec, false, "tut")
	assert_int(in_info.size()).is_equal(in_b1.size())
	var has_only: bool = (sec["rows"] as Array).any(
		func(r: Dictionary) -> bool: return r.has("only")
	)
	if has_only:
		assert_int(in_tut.size()).is_equal(in_b1.size() - 1)
		var marked: bool = in_info.any(_ends_marked)
		assert_bool(marked).is_true()


func test_info_pages() -> void:
	for page: int in 2:
		for touch: bool in [false, true]:
			_flow.info_page = page
			_g.begin()
			MenuView.draw_info(_g, _flow, touch)
			assert_int(_g.of("image").size()).is_greater(8)


func test_coming_soon_names_the_next_stage() -> void:
	for touch: bool in [false, true]:
		_g.begin()
		MenuView.draw_soon(_g, touch)
		assert_bool(_g.has_text("4.2 Baja: La cueva")).is_true()
		assert_bool(_g.has_text("Próximamente")).is_true()
	assert_bool(_g.has_text("Toca para volver al título")).is_true()


func test_credits_scroll_and_summary() -> void:
	_flow.s_t = 0.0
	MenuView.draw_credits(_g, -1, _flow, false)
	var early: int = _g.of("image").size()
	_flow.s_t = 1000.0
	_g.begin()
	MenuView.draw_credits(_g, -1, _flow, false)
	assert_int(_g.of("image").size()).is_less(early + 3)
	assert_str(MenuView.fmt(125.9)).is_equal("2:05")
	assert_float(MenuView.saturation(_flow)).is_equal(0.9)


func _ends_marked(r: Dictionary) -> bool:
	return (r["a"] as String).ends_with("(solo en 4.1)")
