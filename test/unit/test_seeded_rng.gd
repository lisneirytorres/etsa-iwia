extends GdUnitTestSuite
## REQ-TEC-021 (port de sr()/mulberry32) y P-TEC-04.

const GoldenData := preload("res://test/support/golden_data.gd")


func test_req_tec_021_matches_prototype_sequence() -> void:
	var golden: Dictionary = GoldenData.load_json("rng_vectors.json")
	assert_int(golden.size()).is_greater(0)
	for seed_key: String in golden:
		var rng := SeededRng.new(int(seed_key))
		var expected_values: Array = golden[seed_key]
		for expected: float in expected_values:
			assert_float(rng.next_float()).is_equal_approx(expected, 1e-12)


func test_req_tec_021_reseed_restarts_sequence() -> void:
	var rng := SeededRng.new(3)
	var first: float = rng.next_float()
	rng.next_float()
	rng.reseed(3)
	assert_float(rng.next_float()).is_equal(first)


func test_req_tec_021_range_helper_matches_sra() -> void:
	var a := SeededRng.new(11)
	var b := SeededRng.new(11)
	var r: float = b.next_float()
	assert_float(a.next_range(2.0, 6.0)).is_equal_approx(2.0 + r * 4.0, 1e-12)


func test_p_tec_04_same_seed_same_sequence() -> void:
	var a := SeededRng.new(3)
	var b := SeededRng.new(3)
	for i: int in 1000:
		assert_float(a.next_float()).is_equal(b.next_float())


func test_p_tec_04_values_in_unit_interval() -> void:
	var rng := SeededRng.new(78)
	for i: int in 5000:
		var v: float = rng.next_float()
		assert_bool(v >= 0.0 and v < 1.0).is_true()


func test_game_rng_helpers_follow_the_seed() -> void:
	var a := GameRng.new()
	var b := GameRng.new()
	a.set_seed(4)
	b.set_seed(4)
	for i: int in 50:
		assert_float(a.randf_range(-3.0, 9.0)).is_equal(b.randf_range(-3.0, 9.0))
		assert_int(a.pick_index(7)).is_equal(b.pick_index(7))
	a.set_seed(4)
	var first: float = a.randf()
	a.set_seed(4)
	a.randf_range(0.0, 1.0)
	assert_float(a.randf()).is_not_equal(first)
