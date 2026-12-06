extends GdUnitTestSuite
## REQ-JUG-001, REQ-JUG-014 (instantánea), P-JUG-05 y P-JUG-07.


func test_req_jug_001_new_run_values() -> void:
	var r: RunState = RunState.new_run()
	assert_int(r.level).is_equal(1)
	assert_int(r.exp).is_equal(0)
	assert_float(r.hp).is_equal(100.0)
	assert_float(r.max_hp).is_equal(100.0)
	assert_int(r.cht).is_equal(0)
	assert_int(r.ammo_max).is_equal(8)
	assert_float(r.crit).is_equal(0.08)
	assert_float(r.dmg).is_equal(1.0)
	assert_array(r.birds).is_empty()
	assert_bool(r.has_amulet()).is_false()
	assert_int(r.dove).is_equal(0)


func test_p_jug_05_snapshot_restore_is_exact() -> void:
	var r: RunState = RunState.new_run()
	r.birds.append("guacamayo")
	r.flags.append("amuleto")
	r.pk["hp"] = 2
	var snap: RunState = r.snapshot()
	r.hp = 3.0
	r.birds.append("mirlo")
	r.pk["hp"] = 5
	r.flags.clear()
	r.level = 4
	var restored: RunState = snap.snapshot()
	assert_bool(restored.equals(snap)).is_true()
	assert_bool(restored.equals(r)).is_false()
	assert_array(restored.birds).is_equal(["guacamayo"])
	assert_int(restored.pk["hp"]).is_equal(2)
	assert_bool(restored.has_amulet()).is_true()


func test_p_jug_05_snapshot_is_deep_copy() -> void:
	var r: RunState = RunState.new_run()
	var snap: RunState = r.snapshot()
	r.birds.append("x")
	r.seen.append("y")
	assert_array(snap.birds).is_empty()
	assert_array(snap.seen).is_empty()


func test_p_jug_07_time_never_decreases() -> void:
	var r: RunState = RunState.new_run()
	r.add_time(1.5)
	r.add_time(-3.0)
	assert_float(r.time).is_equal(1.5)


func test_has_bird() -> void:
	var r: RunState = RunState.new_run()
	r.grant_bird("tucan")
	r.grant_bird("tucan")
	assert_bool(r.has_bird("tucan")).is_true()
	assert_int(r.birds.size()).is_equal(1)
	# grant(): el tucán suma 25 % de daño una sola vez (L586).
	assert_float(r.dmg).is_equal_approx(1.25, 0.000001)
