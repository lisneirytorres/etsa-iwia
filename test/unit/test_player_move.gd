extends GdUnitTestSuite
## REQ-JUG-002 a 007 y 015; P-JUG-02 y P-JUG-06.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _map: TileMapData


func before_test() -> void:
	_run = RunState.new_run()
	_map = Fx.open_map()


func _walk(p: Player, f: InputFrame, seconds: float) -> void:
	var t: float = 0.0
	while t < seconds - 0.000001:
		p.step(f, 0.05, _map, _run, Vector2.ZERO)
		t += 0.05


func test_req_jug_002_base_speed_72() -> void:
	var p: Player = Fx.player_at(40, 40)
	_walk(p, Fx.frame_moving(Vector2.RIGHT), 1.0)
	assert_float(p.pos.x).is_equal_approx(112.0, 0.0001)


func test_req_jug_003_shield_halves_speed() -> void:
	var p: Player = Fx.player_at(40, 40)
	var f: InputFrame = Fx.frame_moving(Vector2.RIGHT)
	f.shield = true
	_walk(p, f, 1.0)
	assert_float(p.pos.x).is_equal_approx(76.0, 0.0001)


func test_req_jug_004_no_movement_while_blowing() -> void:
	var p: Player = Fx.player_at(40, 40)
	p.blowing = true
	_walk(p, Fx.frame_moving(Vector2.RIGHT), 0.5)
	assert_float(p.pos.x).is_equal(40.0)


func test_req_jug_005_solid_tiles_block() -> void:
	for t: int in [3, 4, 6, 14, 15, 17]:
		_map.set_tile(5, 2, t)
		var p: Player = Fx.player_at(70, 40)
		_walk(p, Fx.frame_moving(Vector2.RIGHT), 1.0)
		assert_float(p.pos.x).is_less_equal(80.0 - 4.0)
		_map.set_tile(5, 2, 0)


func test_req_jug_005_slides_along_walls() -> void:
	for y: int in _map.height:
		_map.set_tile(5, y, 3)
	var p: Player = Fx.player_at(70, 40)
	_walk(p, Fx.frame_moving(Vector2(1, 1)), 0.5)
	assert_float(p.pos.x).is_less_equal(76.0)
	assert_float(p.pos.y).is_greater(40.0)


func test_req_jug_005_out_of_map_is_solid() -> void:
	var p: Player = Fx.player_at(6, 40)
	_walk(p, Fx.frame_moving(Vector2.LEFT), 1.0)
	assert_float(p.pos.x).is_greater_equal(4.0)


func test_p_jug_02_feet_never_inside_solid() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i: int in 40:
		_map.set_tile(rng.randi_range(0, 19), rng.randi_range(0, 11), 3)
	_map.set_tile(5, 5, 0)
	var p: Player = Fx.player_at(88, 88)
	for i: int in 2000:
		var dir := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1))
		p.step(Fx.frame_moving(dir), rng.randf_range(0.0, 0.05), _map, _run, Vector2.ZERO)
		assert_bool(_map.solid_at(p.pos.x, p.pos.y)).is_false()


func test_req_jug_006_faces_move_direction_and_keeps_it() -> void:
	var p: Player = Fx.player_at(40, 40)
	p.step(Fx.frame_moving(Vector2.LEFT), 0.05, _map, _run, Vector2.ZERO)
	assert_vector(p.facing).is_equal(Vector2.LEFT)
	p.step(Fx.frame_idle(), 0.05, _map, _run, Vector2.ZERO)
	assert_vector(p.facing).is_equal(Vector2.LEFT)


func test_req_ctl_002_faces_cursor_when_mouse_used() -> void:
	var p: Player = Fx.player_at(40, 52)
	var f: InputFrame = Fx.frame_idle()
	f.mouse_used = 3.0
	f.mouse_pos = Vector2(40, 0)
	p.step(f, 0.05, _map, _run, Vector2(0, 0))
	assert_float(p.facing.y).is_equal_approx(-1.0, 0.0001)


func test_req_jug_007_walk_frames_at_8fps() -> void:
	var p: Player = Fx.player_at(40, 40)
	p.step(Fx.frame_moving(Vector2.RIGHT), 0.05, _map, _run, Vector2.ZERO)
	assert_vector(p.etsa_frame()).is_equal(Vector2i(1, 0))
	p.step(Fx.frame_moving(Vector2.RIGHT), 0.1, _map, _run, Vector2.ZERO)
	assert_vector(p.etsa_frame()).is_equal(Vector2i(2, 0))
	p.step(Fx.frame_moving(Vector2.LEFT), 0.01, _map, _run, Vector2.ZERO)
	assert_int(p.etsa_frame().y).is_equal(1)
	p.step(Fx.frame_moving(Vector2.DOWN), 0.01, _map, _run, Vector2.ZERO)
	assert_int(p.etsa_frame().x).is_between(5, 8)


func test_req_jug_007_idle_frames_and_bob() -> void:
	var p: Player = Fx.player_at(40, 40)
	p.step(Fx.frame_idle(), 0.1, _map, _run, Vector2.ZERO)
	assert_vector(p.etsa_frame()).is_equal(Vector2i(0, 0))
	assert_int(p.bob()).is_equal(0)
	p.step(Fx.frame_idle(), 0.45, _map, _run, Vector2.ZERO)
	assert_int(p.bob()).is_equal(1)
	p.facing = Vector2.DOWN
	assert_vector(p.etsa_frame()).is_equal(Vector2i(5, 0))


func test_req_jug_015_stamina_drains_and_recovers() -> void:
	var p: Player = Fx.player_at(40, 40)
	var f: InputFrame = Fx.frame_idle()
	f.shield = true
	_walk(p, f, 1.0)
	assert_float(p.stamina).is_equal_approx(90.0, 0.001)
	_walk(p, Fx.frame_idle(), 0.25)
	assert_float(p.stamina).is_equal_approx(97.0, 0.001)
	_walk(p, Fx.frame_idle(), 1.0)
	assert_float(p.stamina).is_equal(100.0)


func test_req_jug_015_shield_drops_at_4_or_less() -> void:
	var p: Player = Fx.player_at(40, 40)
	p.stamina = 4.0
	var f: InputFrame = Fx.frame_idle()
	f.shield = true
	p.step(f, 0.05, _map, _run, Vector2.ZERO)
	assert_bool(p.shield_up).is_false()


func test_p_jug_06_stamina_in_bounds() -> void:
	var p: Player = Fx.player_at(40, 40)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i: int in 3000:
		var f: InputFrame = Fx.frame_idle()
		f.shield = rng.randf() < 0.7
		p.step(f, rng.randf_range(0.0, 0.05), _map, _run, Vector2.ZERO)
		assert_bool(p.stamina >= 0.0 and p.stamina <= 100.0).is_true()
