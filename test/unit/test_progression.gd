extends GdUnitTestSuite
## REQ-CAM-001 a 003, 005 y 006; P-CAM-01 y P-CAM-02.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _ev: GameEvents
var _rng: GameRng
var _pr: Progression
var _p: Player


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(3)
	_pr = Progression.new(_ev, _rng)
	_p = Fx.player_at(0, 0)


func test_req_cam_001_exp_needed() -> void:
	assert_int(Progression.next_exp(_run)).is_equal(52)
	_run.level = 4
	assert_int(Progression.next_exp(_run)).is_equal(118)


func test_req_cam_002_level_up() -> void:
	_run.hp = 50.0
	_pr.gain_exp(_run, 60)
	assert_int(_run.level).is_equal(2)
	assert_int(_run.exp).is_equal(8)
	assert_float(_run.max_hp).is_equal(104.0)
	assert_float(_run.hp).is_equal(65.0)
	assert_int(_pr.pending).is_equal(1)
	_pr.gain_exp(_run, 74 + 96)
	assert_int(_run.level).is_equal(4)
	assert_int(_pr.pending).is_equal(3)


func test_req_cam_002_heal_capped() -> void:
	_pr.gain_exp(_run, 52)
	assert_float(_run.hp).is_equal(104.0)


func test_p_cam_01_exp_bounds() -> void:
	for i: int in 300:
		_pr.gain_exp(_run, _rng.randi_range(0, 90))
		assert_bool(_run.exp >= 0 and _run.exp < Progression.next_exp(_run)).is_true()


func test_req_cam_003_options() -> void:
	_pr.pending = 1
	_pr.open_level_up(_run)
	assert_bool(_pr.is_open).is_true()
	assert_int(_pr.options.size()).is_equal(3)
	var seen: Dictionary = {}
	for id: String in _pr.options:
		seen[id] = true
	assert_int(seen.size()).is_equal(3)
	assert_bool(_ev.has("tone", [523.0, 0.15, "triangle"])).is_true()
	assert_bool(_ev.has("tone", [784.0, 0.25, "triangle"])).is_true()


func test_req_cam_003_excluded_perks() -> void:
	for i: int in 200:
		_pr.open_level_up(_run)
		assert_bool(_pr.options.has("dash")).is_false()
		assert_bool(_pr.options.has("bird")).is_false()
	_run.grant_bird("ermitano")
	_run.grant_bird("halcon")
	var got: Dictionary = {}
	for i: int in 200:
		_pr.open_level_up(_run)
		for id: String in _pr.options:
			got[id] = true
	assert_bool(got.has("dash") and got.has("bird")).is_true()


func test_p_cam_02_maxed_perks_never_offered() -> void:
	for p: Dictionary in Perks.LIST:
		_run.pk[p["id"]] = p["max"]
	_run.pk["hp"] = 0
	_run.pk["crit"] = 4
	_pr.open_level_up(_run)
	assert_array(_pr.options).contains_exactly_in_any_order(["hp", "crit"])


func test_req_cam_005_choose() -> void:
	_pr.pending = 2
	_pr.open_level_up(_run)
	var id: String = _pr.options[1]
	_pr.choose(1, _run, _p)
	assert_int(_run.pk[id] as int).is_equal(1)
	assert_int(_pr.pending).is_equal(1)
	assert_bool(_pr.is_open).is_false()
	assert_bool(_ev.has("tone", [784.0, 0.2, "triangle"])).is_true()
	assert_bool(_ev.has("say", [Progression.perk_name(id) + " ✓", 1.6])).is_true()


func test_req_cam_006_perk_effects() -> void:
	_p.ammo = 8
	for id: String in Perks.LIST.map(func(p: Dictionary) -> String: return p["id"]):
		Progression.apply_perk(id, _run, _p, _ev)
	assert_float(_run.max_hp).is_equal(120.0)
	assert_float(_run.hp).is_equal(120.0)
	assert_float(_run.dmg).is_equal_approx(1.12, 0.0001)
	assert_float(_run.crit).is_equal_approx(0.14, 0.0001)
	assert_int(_run.pierce).is_equal(1)
	assert_int(_run.poison).is_equal(1)
	assert_bool(_ev.has("codex", ["flechas"])).is_true()
	assert_int(_run.bleed).is_equal(1)
	assert_int(_run.burn).is_equal(1)
	assert_int(_run.ammo_max).is_equal(11)
	assert_int(_p.ammo).is_equal(11)
	assert_float(_run.dash_mul).is_equal_approx(0.8, 0.0001)
	assert_float(_run.bird_dmg).is_equal_approx(1.5, 0.0001)
	assert_float(_run.shield).is_equal_approx(1.6, 0.0001)
	for p: Dictionary in Perks.LIST:
		assert_int(_run.pk[p["id"]] as int).is_equal(1)
