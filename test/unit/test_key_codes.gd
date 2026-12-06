extends GdUnitTestSuite
## Traducción de teclas de Godot a los códigos del prototipo.


func _key(k: Key, location: KeyLocation = KEY_LOCATION_UNSPECIFIED) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.location = location
	e.pressed = true
	return e


func test_letters_arrows_and_named_keys() -> void:
	assert_str(KeyCodes.from_event(_key(KEY_W))).is_equal("KeyW")
	assert_str(KeyCodes.from_event(_key(KEY_K))).is_equal("KeyK")
	assert_str(KeyCodes.from_event(_key(KEY_LEFT))).is_equal("ArrowLeft")
	assert_str(KeyCodes.from_event(_key(KEY_ESCAPE))).is_equal("Escape")
	assert_str(KeyCodes.from_event(_key(KEY_KP_ENTER))).is_equal("NumpadEnter")


func test_shift_side() -> void:
	assert_str(KeyCodes.from_event(_key(KEY_SHIFT, KEY_LOCATION_LEFT))).is_equal("ShiftLeft")
	assert_str(KeyCodes.from_event(_key(KEY_SHIFT, KEY_LOCATION_RIGHT))).is_equal("ShiftRight")


func test_feed_routes_key_echo_and_wheel() -> void:
	var router := InputRouter.new()
	var e: InputEventKey = _key(KEY_Q)
	e.echo = true
	KeyCodes.feed(router, e)
	assert_bool(router.build_frame(0.016).weapon_switch).is_false()
	router.end_frame()
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	KeyCodes.feed(router, wheel)
	assert_bool(router.build_frame(0.016).weapon_switch).is_true()
