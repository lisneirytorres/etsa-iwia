extends GdUnitTestSuite
## REQ-TEC-020 y P-TEC-03: partículas (≤ 400) y textos flotantes (≤ 60).


func _rng() -> GameRng:
	var rng := GameRng.new()
	rng.set_seed(5)
	return rng


func test_req_tec_020_particles_capped_at_400() -> void:
	var pool := ParticlePool.new()
	for i: int in 1000:
		pool.spawn(Vector2.ZERO, Vector2(10.0, -5.0), 0.5, Color.WHITE, 1, 0.0)
	assert_int(pool.count).is_equal(400)


func test_req_tec_020_floats_capped_at_60() -> void:
	var pool := FloatTextPool.new(_rng())
	for i: int in 200:
		pool.spawn(10.0, 10.0, "12", Color.WHITE)
	assert_int(pool.count).is_equal(60)


func test_req_tec_020_float_lives_08s_and_rises_18px_per_s() -> void:
	var pool := FloatTextPool.new(_rng())
	pool.spawn(50.0, 100.0, "5", Color.RED)
	pool.step(0.5)
	assert_int(pool.count).is_equal(1)
	assert_float(pool.get_y(0)).is_equal_approx(91.0, 0.0001)
	pool.step(0.31)
	assert_int(pool.count).is_equal(0)


func test_req_tec_020_float_x_jitter_within_3px() -> void:
	var pool := FloatTextPool.new(_rng())
	for i: int in 60:
		pool.spawn(100.0, 0.0, "x", Color.WHITE)
	for i: int in pool.count:
		assert_bool(absf(pool.get_x(i) - 100.0) <= 3.0).is_true()


func test_req_tec_020_float_fades_in_last_04s() -> void:
	var pool := FloatTextPool.new(_rng())
	pool.spawn(0.0, 0.0, "x", Color.WHITE)
	assert_float(pool.get_alpha(0)).is_equal(1.0)
	pool.step(0.6)
	assert_float(pool.get_alpha(0)).is_equal_approx(0.5, 0.0001)


func test_req_tec_020_particle_moves_and_dies() -> void:
	var pool := ParticlePool.new()
	pool.spawn(Vector2.ZERO, Vector2(60.0, 0.0), 0.3, Color.WHITE, 2, 0.0)
	pool.step(1.0 / 60.0)
	assert_float(pool.get_position(0).x).is_equal_approx(1.0, 0.0001)
	assert_float(pool.get_alpha(0)).is_less(1.0)
	pool.step(0.05)
	pool.step(0.05)
	pool.step(0.05)
	pool.step(0.05)
	pool.step(0.05)
	pool.step(0.05)
	assert_int(pool.count).is_equal(0)


func test_p_tec_03_caps_hold_under_random_load() -> void:
	var rng := _rng()
	var parts := ParticlePool.new()
	var floats := FloatTextPool.new(rng)
	for frame: int in 600:
		for i: int in rng.randi_range(0, 30):
			parts.spawn(Vector2.ZERO, Vector2.ONE, rng.randf_range(0.3, 0.7), Color.WHITE, 1, 0.0)
		for i: int in rng.randi_range(0, 5):
			floats.spawn(0.0, 0.0, "1", Color.WHITE)
		parts.step(0.016)
		floats.step(0.016)
		assert_bool(parts.count <= 400 and floats.count <= 60).is_true()
