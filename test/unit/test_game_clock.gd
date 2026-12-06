extends GdUnitTestSuite
## REQ-TEC-008 (paso acotado), REQ-TEC-009 (hit-stop) y P-TEC-02.


func test_req_tec_008_dt_is_clamped_to_50ms() -> void:
	var clock := GameClock.new()
	assert_float(clock.consume(2.0)).is_equal_approx(0.05, 0.000001)


func test_req_tec_008_negative_delta_is_zero() -> void:
	var clock := GameClock.new()
	assert_float(clock.consume(-0.3)).is_equal(0.0)


func test_req_tec_008_small_delta_passes_through() -> void:
	var clock := GameClock.new()
	assert_float(clock.consume(0.016)).is_equal_approx(0.016, 0.000001)


func test_req_tec_009_hit_stop_keeps_largest_pending_value() -> void:
	var clock := GameClock.new()
	clock.request_hit_stop(GameClock.HIT_STOP_NANKI)
	clock.request_hit_stop(GameClock.HIT_STOP_CRIT)
	clock.request_hit_stop(GameClock.HIT_STOP_HURT)
	assert_float(clock.consume(0.016)).is_equal(0.0)
	assert_float(clock.hit_stop_left).is_equal_approx(0.034, 0.000001)


func test_req_tec_009_nanki_freezes_035_then_resumes() -> void:
	var clock := GameClock.new()
	clock.request_hit_stop(GameClock.HIT_STOP_NANKI)
	assert_float(clock.consume(0.02)).is_equal(0.0)
	assert_float(clock.consume(0.02)).is_equal(0.0)
	assert_bool(clock.is_frozen()).is_false()
	assert_float(clock.consume(0.02)).is_equal_approx(0.02, 0.000001)


func test_req_tec_009_values_match_spec() -> void:
	assert_float(GameClock.HIT_STOP_CRIT).is_equal(0.05)
	assert_float(GameClock.HIT_STOP_NANKI).is_equal(0.035)
	assert_float(GameClock.HIT_STOP_HURT).is_equal(0.04)
	assert_float(GameClock.HIT_STOP_PARRY).is_equal(0.05)


func test_p_tec_02_dt_always_in_range() -> void:
	var clock := GameClock.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for i: int in 2000:
		if rng.randf() < 0.05:
			clock.request_hit_stop(rng.randf_range(0.0, 0.06))
		var dt: float = clock.consume(rng.randf_range(-1.0, 3.0))
		assert_bool(dt >= 0.0 and dt <= GameClock.MAX_DT).is_true()
