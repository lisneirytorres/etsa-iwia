# gdlint: disable=unused-argument
extends GdUnitTestSuite
## StageWorld: orden de updTop y unión de las piezas (iteración 16).

var _ev: GameEvents
var _rng: GameRng


func before_test() -> void:
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(16)


func _world(i: int, run: RunState = null) -> StageWorld:
	return StageWorld.create(i, run if run != null else GameFlow.preset(i), _ev, _rng, false)


func _f(field: String = "", value: Variant = true) -> InputFrame:
	var f := InputFrame.new()
	if not field.is_empty():
		f.set(field, value)
	return f


func test_tutorial_world_starts_like_load_level() -> void:
	var w: StageWorld = _world(1)
	assert_object(w.tutorial).is_not_null()
	assert_vector(w.player.pos).is_equal(w.lay.player_start)
	assert_int(w.player.ammo).is_equal(w.run.ammo_max)
	assert_str(w.say_text).is_equal("Sigue a la paloma blanca")
	assert_float(w.cam.x).is_greater_equal(0.0)
	w.dispose()


func test_moving_right_moves_etsa_and_time() -> void:
	var w: StageWorld = _world(1)
	var x0: float = w.player.pos.x
	for i: int in 20:
		w.step(0.05, _f("move", Vector2.RIGHT))
	assert_float(w.player.pos.x).is_greater(x0 + 50.0)
	assert_float(w.run.time).is_equal_approx(1.0, 0.001)
	w.dispose()


func test_skip_tutorial_completes() -> void:
	var w: StageWorld = _world(1)
	var hits: Array[int] = [0]
	w.completed.connect(func() -> void: hits[0] += 1)
	w.step(0.05, _f("skip"))
	assert_bool(w.done).is_true()
	assert_int(hits[0]).is_equal(1)
	w.step(0.05, _f())
	assert_int(hits[0]).is_equal(1)
	w.dispose()


func test_weapon_switch_reaches_tutorial() -> void:
	var w: StageWorld = _world(1)
	w.step(0.05, _f("weapon_switch"))
	assert_int(w.player.weapon).is_equal(1)
	assert_bool(w.tutorial.swapped).is_true()
	w.dispose()


func test_river_level_intro_and_exit(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	assert_str(w.big_card).is_equal("AMAZONÍA BAJA")
	assert_bool(w.say_text.begins_with("Baja: Río crecido — sopla")).is_true()
	assert_bool(w.exit_open()).is_false()
	for f: Dictionary in w.birds.feathers:
		w.birds.revive(f, w.player, w.run)
	assert_bool(w.exit_open()).is_true()
	w.player.pos = w.lay.exit_pos
	w.step(0.016, _f())
	assert_bool(w.done).is_true()
	assert_bool(_ev.has("tone", [784.0, 0.4, "triangle"])).is_true()
	w.dispose()


func test_attack_shoots_a_dart(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	var ammo: int = w.player.ammo
	w.step(0.016, _f("attack"))
	assert_int(w.player.ammo).is_equal(ammo - 1)
	assert_int(w.combat.projectiles.size()).is_equal(1)
	w.dispose()


func test_dash_hint_outside_the_tutorial(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	w.step(0.016, _f("dash"))
	assert_str(w.say_text).is_equal(StageWorld.DASH_HINT)
	w.dispose()


func test_events_feed_particles_and_texts(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	_ev.burst(8, Color.WHITE, Vector2(50, 50), 40.0)
	_ev.float_text("+1", Color.WHITE, Vector2(10, 10))
	_ev.shake(4.0)
	assert_int(w.particles.count).is_equal(8)
	assert_int(w.floats.count).is_equal(1)
	assert_float(w.shake.intensity).is_greater(0.0)
	w.dispose()
	_ev.burst(8, Color.WHITE, Vector2(50, 50), 40.0)
	assert_int(w.particles.count).is_equal(8)


func test_camera_follows_and_clamps(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _world(3)
	w.player.pos = Vector2(10, 10)
	for i: int in 60:
		w.step(0.05, _f())
	assert_vector(w.cam).is_equal_approx(Vector2.ZERO, Vector2(0.5, 0.5))
	w.dispose()
