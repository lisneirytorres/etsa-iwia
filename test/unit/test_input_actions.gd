extends GdUnitTestSuite
## REQ-CTL-005 a 016 y P-CTL-02 y 03: acciones, pulsaciones y guarda.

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


func test_req_ctl_016_autorepeat_is_not_a_press() -> void:
	_in.key_event("KeyQ", true, false)
	assert_bool(_frame().weapon_switch).is_true()
	_in.key_event("KeyQ", true, true)
	assert_bool(_frame().weapon_switch).is_false()


func test_req_ctl_016_press_lasts_one_frame() -> void:
	_tap("KeyE")
	assert_bool(_frame().interact).is_true()
	assert_bool(_frame().interact).is_false()
	# edits51: R mantenida sopla la pluma (E solo habla).
	_hold("KeyR")
	assert_bool(_frame().blow).is_true()


func test_req_ctl_005_attack_with_left_click_or_j() -> void:
	_in.mouse_button(MOUSE_BUTTON_LEFT, true)
	assert_bool(_frame().attack).is_true()
	_in.mouse_button(MOUSE_BUTTON_LEFT, false)
	assert_bool(_frame().attack).is_false()
	_hold("KeyJ")
	assert_bool(_frame().attack).is_true()


func test_req_ctl_006_switch_with_q_or_wheel() -> void:
	_in.wheel(1)
	assert_bool(_frame().weapon_switch).is_true()
	assert_bool(_frame().weapon_switch).is_false()


func test_req_ctl_007_shield_with_right_click_or_k() -> void:
	_hold("KeyF")
	assert_bool(_frame().shield).is_false()
	_release("KeyF")
	for code: String in ["KeyK"]:
		_hold(code)
		assert_bool(_frame().shield).is_true()
		_release(code)
		assert_bool(_frame().shield).is_false()
	_in.mouse_button(MOUSE_BUTTON_RIGHT, true)
	assert_bool(_frame().shield).is_true()


func test_req_ctl_008_to_011_action_keys() -> void:
	_tap("KeyZ")
	_tap("KeyV")
	_tap("KeyF")
	_tap("KeyG")
	var f: InputFrame = _frame()
	assert_bool(f.eat).is_true()
	assert_bool(f.call_dove).is_true()
	assert_bool(f.open).is_true()
	assert_bool(f.harvest).is_true()


func test_req_cmb_019_reload_in_levels_and_mini_not_tutorial() -> void:
	_tap("KeyC")
	var f: InputFrame = _frame()
	for id: String in ["b1", "b2", "b3", "mini", "a1", "a2"]:
		assert_bool(f.reload_pressed(id)).is_true()
	assert_bool(f.reload_pressed("tut")).is_false()


func test_req_ctl_012_dash_keys() -> void:
	for code: String in ["Space", "ShiftLeft", "ShiftRight"]:
		_tap(code)
		assert_bool(_frame().dash).is_true()


func test_req_ctl_013_pause_with_p_or_escape() -> void:
	_tap("KeyP")
	assert_bool(_frame().pause).is_true()
	_tap("Escape")
	assert_bool(_frame().pause).is_true()


func test_req_ctl_014_dialog_keys() -> void:
	for code: String in ["Enter", "Space", "KeyE", "NumpadEnter"]:
		_tap(code)
		assert_bool(_frame().confirm).is_true()
	_in.mouse_button(MOUSE_BUTTON_LEFT, true)
	assert_bool(_frame().confirm).is_true()
	_in.mouse_button(MOUSE_BUTTON_LEFT, false)
	_tap("Backspace")
	assert_bool(_frame().back).is_true()
	_tap("Tab")
	assert_bool(_frame().skip).is_true()
	_hold("ShiftLeft")
	assert_bool(_frame().fast).is_true()


func test_req_ctl_015_guard_ignores_listed_keys_for_025s() -> void:
	_in.start_guard()
	for code: String in ["Space", "ShiftLeft", "ShiftRight", "Enter", "KeyE", "KeyW", "ArrowUp"]:
		_tap(code)
	_in.mouse_button(MOUSE_BUTTON_LEFT, true)
	var f: InputFrame = _frame(0.1)
	assert_bool(f.confirm or f.dash or f.interact or f.menu_up or f.attack).is_false()
	_tap("KeyQ")
	assert_bool(_frame(0.1).weapon_switch).is_true()


func test_req_ctl_015_guard_ends_after_025s() -> void:
	_in.start_guard()
	_frame(0.1)
	_frame(0.1)
	_frame(0.06)
	_tap("Enter")
	assert_bool(_frame(0.016).confirm).is_true()


func test_p_ctl_03_no_attack_during_guard() -> void:
	_in.start_guard()
	var elapsed: float = 0.0
	while elapsed < 0.25 - 0.000001:
		_hold("KeyJ")
		_in.mouse_button(MOUSE_BUTTON_LEFT, true)
		var f: InputFrame = _frame(0.016)
		elapsed += 0.016
		if elapsed < 0.25:
			assert_bool(f.attack_allowed).is_false()
