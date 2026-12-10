extends GdUnitTestSuite
## REQ-CTL-017, 018, 022 y 023: el nodo táctil alimenta el InputRouter.

var _tc: TouchControls
var _router: InputRouter


func before_test() -> void:
	_router = InputRouter.new()
	_tc = auto_free(TouchControls.new())
	_tc.auto_metrics = false
	add_child(_tc)
	_tc.router = _router
	_tc.layout.css_size = Vector2(800, 360)
	_tc.sync("top", "", "b1", false, false, true)


func _touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	_tc._input(e)


func _drag(index: int, pos: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	_tc._input(e)


func _button(id: String) -> Vector2:
	for b: Dictionary in _tc.layout.ui()["buttons"] as Array:
		if b["id"] == id:
			return Vector2(b["x"] as float, b["y"] as float)
	return Vector2(-1, -1)


func test_req_ctl_017_first_touch_turns_touch_on() -> void:
	_tc.set_touch_on(false)
	var seen: Array[bool] = []
	_tc.touch_mode_changed.connect(func(on: bool) -> void: seen.append(on))
	_touch(0, Vector2(400, 20), true)
	assert_bool(_tc.is_touch_on()).is_true()
	assert_array(seen).contains_exactly([true])


func test_button_press_and_release_feed_the_router() -> void:
	_touch(0, _button("atk"), true)
	var f: InputFrame = _router.build_frame(0.016)
	assert_bool(f.attack).is_true()
	_router.end_frame()
	_touch(0, _button("atk"), false)
	assert_bool(_router.build_frame(0.016).attack).is_false()


func test_multitouch_reload_while_moving() -> void:
	_touch(0, Vector2(100, 250), true)
	_drag(0, Vector2(200, 250))
	_touch(1, _button("rel"), true)
	var f: InputFrame = _router.build_frame(0.016)
	assert_bool(f.reload_pressed("b1")).is_true()
	assert_vector(f.move).is_equal(Vector2(1, 0))
	_router.end_frame()
	_touch(0, Vector2(200, 250), false)
	assert_vector(_router.build_frame(0.016).move).is_equal(Vector2.ZERO)


func test_req_ctl_018_small_tilt_does_not_move() -> void:
	_touch(0, Vector2(100, 250), true)
	var jr: float = _tc.layout.ui()["jr"]
	_drag(0, Vector2(100 + jr * 0.1, 250))
	assert_vector(_router.build_frame(0.016).move).is_equal(Vector2.ZERO)


func test_req_ctl_022_skip_button_in_cinematic() -> void:
	_tc.sync("cine", "", "c1", false, false, false)
	_touch(0, _button("skip"), true)
	assert_bool(_router.build_frame(0.016).skip).is_true()


func test_req_ctl_023_plain_touch_is_a_click() -> void:
	_tc.sync("title", "", "", false, false, false)
	var g: Rect2 = _tc.layout.game_rect()
	_touch(0, g.get_center(), true)
	var f: InputFrame = _router.build_frame(0.016)
	assert_bool(f.click).is_true()
	assert_vector(f.mouse_pos).is_equal_approx(Vector2(160, 90), Vector2(0.01, 0.01))
	assert_float(f.mouse_used).is_less_equal(0.0)


func test_vertical_ignores_touches() -> void:
	_tc.layout.css_size = Vector2(360, 800)
	_touch(0, Vector2(100, 700), true)
	var f: InputFrame = _router.build_frame(0.016)
	assert_bool(f.click).is_false()
	assert_bool(_tc.is_vertical()).is_true()


## REQ-CTL-020: en la web, dpr es el devicePixelRatio del navegador (que Godot da como
## screen_get_scale()); sin él los botones salen 2 o 3 veces más chicos en un celular.
func test_req_ctl_020_pixel_ratio_comes_from_the_screen_on_web() -> void:
	assert_float(TouchControls.pixel_ratio(true, 2.625)).is_equal(2.625)
	assert_float(TouchControls.pixel_ratio(true, 0.0)).is_equal(1.0)
	assert_float(TouchControls.pixel_ratio(false, 1.5)).is_equal(1.0)


## REQ-CTL-020: con dpr 3, un botón sigue midiendo al menos TMIN px CSS y se toca en px físicos.
func test_req_ctl_020_buttons_keep_css_size_on_high_density_screens() -> void:
	_tc.layout.dpr = 3.0
	for b: Dictionary in _tc.layout.ui()["buttons"] as Array:
		assert_float(b["r"] as float).is_greater_equal(TouchLayout.TMIN / 2)
	_touch(0, _button("atk") * 3.0, true)
	assert_bool(_router.build_frame(0.016).attack).is_true()


func test_hl_expires() -> void:
	_tc.hl("e", 0.1)
	assert_str(_tc.layout.highlight_id(-1, _tc.hl_b, _tc.hl_t)).is_equal("e")
	_tc.step(0.2)
	assert_str(_tc.layout.highlight_id(-1, _tc.hl_b, _tc.hl_t)).is_equal("")
