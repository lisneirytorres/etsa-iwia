extends GdUnitTestSuite
## REQ-TEC-010: temblor de ±s px por eje que baja 25 por segundo.


func _make_shake() -> ScreenShake:
	var rng := GameRng.new()
	rng.set_seed(77)
	return ScreenShake.new(rng)


func test_req_tec_010_hurt_shake_ends_after_016s() -> void:
	var shake := _make_shake()
	shake.add(4.0)
	shake.step(0.16)
	assert_float(shake.intensity).is_equal(0.0)
	assert_vector(shake.offset()).is_equal(Vector2i.ZERO)


func test_req_tec_010_decays_25_per_second() -> void:
	var shake := _make_shake()
	shake.add(6.0)
	shake.step(0.1)
	assert_float(shake.intensity).is_equal_approx(3.5, 0.000001)


func test_req_tec_010_keeps_largest_value() -> void:
	var shake := _make_shake()
	shake.add(6.0)
	shake.add(2.0)
	assert_float(shake.intensity).is_equal(6.0)


func test_req_tec_010_offset_is_integer_within_range() -> void:
	var shake := _make_shake()
	shake.add(4.0)
	for i: int in 500:
		var o: Vector2i = shake.offset()
		assert_bool(absi(o.x) <= 4 and absi(o.y) <= 4).is_true()


func test_req_tec_010_offset_varies() -> void:
	var shake := _make_shake()
	shake.add(10.0)
	var seen: Dictionary = {}
	for i: int in 200:
		seen[shake.offset()] = true
	assert_int(seen.size()).is_greater(10)
