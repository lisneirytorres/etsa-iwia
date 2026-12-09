extends GdUnitTestSuite
## Vista de las cinemáticas (drawCine L3363, dlgBoxCine L3173, amuleto L642-L687).

var _g: RecordingGfx
var _run: RunState
var _ev: GameEvents


func before_test() -> void:
	_g = RecordingGfx.new()
	_g.begin()
	_run = RunState.new_run()
	_ev = GameEvents.new()


func _every_line(id: String) -> int:
	var c := Cinematic.new(id, _run, _ev)
	var drawn: int = 0
	for si: int in c.shots.size():
		var lines: Array = c.shots[si].get("L", [])
		for li: int in maxi(1, lines.size()):
			c.cine_to(si, li)
			for touch: bool in [false, true]:
				_g.begin()
				CineView.draw(_g, -1, c, _run, 1.5, touch)
				assert_int(_g.calls.size()).is_greater(0)
				assert_int(_g.depth).is_equal(0)
				var both: int = _g.calls.size()
				_g.begin()
				CineView.draw(_g, 0, c, _run, 1.5, touch)
				var back: int = _g.calls.size()
				_g.begin()
				CineView.draw(_g, 1, c, _run, 1.5, touch)
				assert_int(back + _g.calls.size()).is_equal(both)
				drawn += 1
	return drawn


func test_every_shot_and_line_of_c1_and_c3_draws() -> void:
	assert_int(_every_line("c1")).is_greater(20)
	assert_int(_every_line("c3")).is_equal(24)


func test_obs_01_truth_shows_no_card() -> void:
	var c := Cinematic.new("c3", _run, _ev)
	for si: int in c.shots.size():
		assert_bool(c.shots[si].has("card")).is_false()


func test_card_fades_in_and_out() -> void:
	var c := Cinematic.new("c1", _run, _ev)
	c.cine_to(c.shots.size() - 1, 0)
	c.shot_t = 0.25
	CineView.draw(_g, -1, c, _run, 0.0, false)
	assert_float(_g.of("image")[0]["alpha"] as float).is_equal_approx(0.25, 0.001)
	assert_float(CineView.saturation(c)).is_equal(1.0)


func test_saturation_follows_the_shot() -> void:
	var c := Cinematic.new("c3", _run, _ev)
	c.cine_to(3, 0)
	assert_float(CineView.saturation(c)).is_equal(0.0)
	c.cine_to(1, 0)
	assert_float(CineView.saturation(c)).is_equal(1.0)
	c.cine_to(0, 0)
	assert_float(CineView.saturation(c)).is_equal(0.7)


func test_amulet_visibility_around_its_line() -> void:
	var c := Cinematic.new("c3", _run, _ev)
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	c.cine_to(p.x, p.y - 1)
	assert_bool(CineView.amu_worn(c, _run)).is_false()
	assert_bool(CineView.dove_collar_vis(c, _run)).is_true()
	c.cine_to(p.x, p.y)
	c.step(0.5, InputFrame.new())
	assert_bool(CineView.dove_collar_vis(c, _run)).is_false()
	assert_bool(CineView.amu_worn(c, _run)).is_false()
	c.cine_to(p.x, p.y + 1)
	assert_bool(CineView.after_amu_line(c)).is_true()
	assert_bool(CineView.amu_worn(c, _run)).is_true()
	assert_bool(CineView.dove_collar_vis(c, _run)).is_false()
	var c1 := Cinematic.new("c1", _run, _ev)
	assert_bool(CineView.after_amu_line(c1)).is_false()
	assert_bool(CineView.amu_worn(c1, _run)).is_true()


func test_amulet_arc_goes_from_the_dove_to_etsa() -> void:
	var c := Cinematic.new("c3", _run, _ev)
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	c.cine_to(p.x, p.y)
	assert_vector(CineView.amu_arc_pt(c, 0.0)).is_equal_approx(
		CineView.dove_neck_pt(c), Vector2(0.01, 0.01)
	)
	assert_vector(CineView.amu_arc_pt(c, 1.0)).is_equal_approx(
		CineView.etsa_chest_pt(c), Vector2(0.01, 0.01)
	)
	assert_float(CineView.amu_arc_pt(c, 0.5).y).is_less(CineView.etsa_chest_pt(c).y - 20)
	assert_vector(CineView.etsa_chest_pt(c)).is_equal(Vector2(82, 115))


func test_amulet_flight_is_drawn() -> void:
	var c := Cinematic.new("c3", _run, _ev)
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	c.cine_to(p.x, p.y)
	c.step(1.0, InputFrame.new())
	c.step(0.1, InputFrame.new())
	CineView.draw(_g, 1, c, _run, 0.0, false)
	var gold: Array[Dictionary] = _g.calls.filter(
		func(d: Dictionary) -> bool: return d["color"] == Color("#ffe28a")
	)
	assert_int(gold.size()).is_greater(0)


func test_dialog_box_height() -> void:
	assert_int(CineView.dlg_box_height({"w": "N", "t": "Hola"})).is_equal(35)
	assert_int(CineView.dlg_box_height({"w": "Y", "t": "Hola"})).is_equal(48)


func test_dialog_box_writes_letters_progressively() -> void:
	var ln: Dictionary = {"w": "E", "t": "Mis pesadillas no eran sueños"}
	CineView.dlg_box_cine(_g, ln, 5, false, true, {"t": 0.0, "touch": false})
	var some: int = _g.of("image").size()
	_g.begin()
	CineView.dlg_box_cine(_g, ln, 999, true, true, {"t": 0.0, "touch": false})
	assert_int(_g.of("image").size()).is_greater_equal(some)


func test_fade_from_black_at_shot_start() -> void:
	var c := Cinematic.new("c1", _run, _ev)
	c.shot_t = 0.1
	CineView.draw(_g, -1, c, _run, 0.0, false)
	var last: Dictionary = _g.calls.back()
	assert_float((last["color"] as Color).a).is_equal_approx(0.75, 0.001)
