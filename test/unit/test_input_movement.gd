extends GdUnitTestSuite
## REQ-CTL-001, 002 y 025, y P-CTL-01: movimiento, mouse, foco y textos.

var _in: InputRouter


func before_test() -> void:
	_in = InputRouter.new()


func _tap(code: String) -> void:
	_in.key_event(code, true, false)


func _hold(code: String) -> void:
	_in.key_event(code, true, false)


func _release(code: String) -> void:
	_in.key_event(code, false, false)


func _frame(dt: float = 0.016) -> InputFrame:
	var f: InputFrame = _in.build_frame(dt)
	_in.end_frame()
	return f


func test_req_ctl_001_wasd_and_arrows_move() -> void:
	_hold("KeyD")
	assert_vector(_frame().move).is_equal(Vector2(1, 0))
	_release("KeyD")
	_hold("ArrowUp")
	assert_vector(_frame().move).is_equal(Vector2(0, -1))


func test_req_ctl_001_diagonal_is_normalized() -> void:
	_hold("KeyW")
	_hold("KeyA")
	var m: Vector2 = _frame().move
	assert_float(m.length()).is_equal_approx(1.0, 0.000001)
	assert_float(m.x).is_equal_approx(-sqrt(0.5), 0.000001)


func test_req_ctl_001_opposite_keys_cancel() -> void:
	_hold("KeyA")
	_hold("KeyD")
	assert_vector(_frame().move).is_equal(Vector2.ZERO)


func test_req_ctl_001_joystick_counts_only_above_022() -> void:
	_in.set_joystick(true, Vector2(0.2, 0.0))
	assert_vector(_frame().move).is_equal(Vector2.ZERO)
	_in.set_joystick(true, Vector2(0.0, 0.5))
	assert_vector(_frame().move).is_equal(Vector2(0, 1))


func test_p_ctl_01_move_magnitude_never_above_1() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var codes: Array[String] = ["KeyW", "KeyA", "KeyS", "KeyD", "ArrowUp", "ArrowLeft"]
	for i: int in 500:
		for c: String in codes:
			_in.key_event(c, rng.randf() < 0.5, false)
		_in.set_joystick(rng.randf() < 0.5, Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)))
		assert_bool(_frame().move.length() <= 1.000001).is_true()


func test_req_ctl_002_mouse_motion_marks_mouse_use() -> void:
	_in.mouse_motion(Vector2(100, 50))
	var f: InputFrame = _frame()
	# mUsed = 2 al mover el mouse y baja 1 por segundo (el cuadro ya restó dt).
	assert_float(f.mouse_used).is_less_equal(2.0)
	assert_float(f.mouse_used).is_greater(1.9)
	assert_vector(f.mouse_pos).is_equal(Vector2(100, 50))


func test_req_ctl_003_auto_aim_returns_two_seconds_after_mouse() -> void:
	_in.mouse_motion(Vector2(10, 10))
	assert_float(_frame(1.0).mouse_used).is_equal_approx(1.0, 0.000001)
	assert_float(_frame(1.0).mouse_used).is_less_equal(0.0)


func test_focus_loss_releases_everything() -> void:
	_hold("KeyD")
	_in.mouse_button(MOUSE_BUTTON_LEFT, true)
	_in.focus_lost()
	var f: InputFrame = _frame()
	assert_vector(f.move).is_equal(Vector2.ZERO)
	assert_bool(f.attack).is_false()
	assert_bool(f.focus_lost).is_true()


func test_req_ctl_025_text_variant() -> void:
	assert_str(TextVariant.pick("Enter ▸", "Toca ▸", false)).is_equal("Enter ▸")
	assert_str(TextVariant.pick("Enter ▸", "Toca ▸", true)).is_equal("Toca ▸")
