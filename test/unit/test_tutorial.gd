extends GdUnitTestSuite
## REQ-TUT-002 a 017; P-TUT-01 a 04.

var _ev: GameEvents
var _run: RunState
var _lay: LevelLayout
var _w: EnemyWorld
var _en: Enemies
var _mech: Mechanisms
var _birds: BirdSystem
var _tut: Tutorial
var _p: Player


func before_test() -> void:
	_ev = GameEvents.new()
	var rng := GameRng.new()
	rng.set_seed(15)
	_run = RunState.new_run()
	_lay = LevelLayout.build("tut", _run, null)
	_p = Player.new()
	_p.pos = _lay.player_start
	_w = EnemyWorld.new()
	_w.player = _p
	_w.run = _run
	_w.map = _lay.map
	_w.ev = _ev
	_w.rng = rng
	_w.combat = Combat.new(_ev, rng)
	_w.stage_id = "tut"
	_w.stage_index = 1
	_en = Enemies.new(_w)
	_en.begin_level(_lay)
	_mech = Mechanisms.new(_lay, _ev, rng)
	_birds = BirdSystem.new(_lay, _ev, rng)
	_tut = Tutorial.new(_lay, _ev, _en, _birds, _mech, _w.combat)
	_tut.begin(_p, _run)


func _run_for(seconds: float) -> void:
	for i: int in roundi(seconds / 0.05):
		_tut.step(0.05, _p, _run)


func _alive() -> int:
	return _en.list.filter(func(e: Enemy) -> bool: return not e.dead).size()


func test_req_tut_002_start() -> void:
	assert_int(_tut.step_i).is_equal(0)
	assert_int(_p.weapon).is_equal(0)
	assert_vector(_tut.dove_pos).is_equal(_p.pos + Vector2(60, -20))
	assert_bool(_ev.has("say", ["Sigue a la paloma blanca", 2.0])).is_true()


func test_req_tut_004_005_p_tut_03_step1_min_and_wait() -> void:
	_p.pos += Vector2(60, 0)
	_run_for(5.0)
	assert_int(_tut.pending).is_equal(-1)
	_run_for(1.1)
	assert_int(_tut.pending).is_equal(1)
	assert_bool(_ev.has("float_text", ["¡Bien hecho!", Color("#7cff7a")])).is_true()
	assert_bool(_ev.has("tone", [660.0, 0.07, "triangle"])).is_true()
	assert_bool(_ev.has("tone", [990.0, 0.1, "triangle"])).is_true()
	assert_bool(_ev.has("burst", [8, Color("#fff6c8")])).is_true()
	assert_int(_tut.step_i).is_equal(0)
	_run_for(1.7)
	assert_int(_tut.step_i).is_equal(0)
	_run_for(0.2)
	assert_int(_tut.step_i).is_equal(1)


func test_req_tut_004_late_completion() -> void:
	_run_for(13.1)
	assert_int(_tut.pending).is_equal(1)
	assert_bool(_ev.has("float_text", ["¡Sigamos!", Color("#9ad0ff")])).is_true()


func test_req_tut_006_step2_practice_shadow() -> void:
	_tut.go_step(1)
	assert_int(_alive()).is_equal(1)
	var e: Enemy = _en.list[0]
	assert_float(e.hp).is_equal(4.0)
	assert_float(e.spd).is_equal(0.0)
	assert_vector(e.pos).is_equal(_p.pos + Vector2(70, 0))
	_w.combat.kill(e, _run)
	_run_for(6.1)
	assert_int(_tut.pending).is_equal(2)


func test_req_tut_006_spawns_behind_near_the_end() -> void:
	_p.pos.x = 23 * 16
	_tut.go_step(1)
	assert_float(_en.list[0].pos.x).is_equal(_p.pos.x - 70.0)


func test_req_tut_007_step3_needs_nanki() -> void:
	_tut.go_step(2)
	assert_vector(_en.list[0].pos).is_equal(_p.pos + Vector2(50, 0))
	_w.combat.kill(_en.list[0], _run)
	_run_for(6.6)
	assert_int(_tut.pending).is_equal(-1)
	assert_bool(_ev.has("say", ["Primero cambia al Nanki", 1.5])).is_true()
	assert_int(_alive()).is_equal(1)
	_w.combat.switch_weapon(_p)
	_tut.on_weapon_switch(_p.weapon)
	for e: Enemy in _en.list:
		_w.combat.kill(e, _run)
	_run_for(0.1)
	assert_int(_tut.pending).is_equal(3)


func test_req_tut_008_step4_thornbush_and_block() -> void:
	_tut.go_step(3)
	var e: Enemy = _en.list[0]
	assert_str(e.kind).is_equal("espinero")
	assert_float(e.hp).is_equal(999.0)
	assert_float(e.cd).is_equal(0.5)
	assert_bool(_ev.has("codex", ["tantar"])).is_true()
	_w.combat.blocks += 1
	_run_for(6.6)
	assert_int(_tut.pending).is_equal(4)
	assert_bool(e.dead).is_true()


func test_req_tut_009_step5_feather_revives_when_late() -> void:
	_tut.go_step(4)
	var f: Dictionary = _birds.feathers.back()
	assert_str(f["sp"]).is_equal("perico")
	assert_vector(f["pos"]).is_equal(_p.pos + Vector2(36, 0))
	_run_for(14.1)
	assert_bool(f["done"]).is_true()
	assert_int(_tut.pending).is_equal(5)


func test_req_tut_010_016_p_tut_04_step6_eat_to_finish() -> void:
	_tut.go_step(5)
	assert_float(_run.hp).is_equal(70.0)
	assert_int(_mech.picks.size()).is_equal(1)
	assert_vector(_mech.picks[0]["pos"]).is_equal(_p.pos + Vector2(70, 0))
	assert_int(_mech.tut_palm_id).is_greater_equal(0)
	assert_int(_lay.map.tiles[_mech.tut_palm_id]).is_equal(6)
	_p.pos = _mech.picks[0]["pos"]
	_mech.step(0.05, _p, _run)
	assert_int(_run.cht).is_equal(1)
	_run_for(7.0)
	assert_int(_tut.pending).is_equal(-1)
	_tut.on_ate()
	_run_for(0.05)
	assert_int(_tut.pending).is_equal(6)
	assert_int(_mech.picks.size()).is_equal(0)


func test_req_tut_017_step6_timeout() -> void:
	_tut.go_step(5)
	_run_for(13.1)
	assert_int(_tut.pending).is_equal(6)
	assert_int(_mech.picks.size()).is_equal(0)
	# La vida se llena al entrar al Nivel 1 (GameFlow.start_stage lee la marca).
	assert_bool(_run.flags.has("tutFull")).is_true()


## Comer antes del tiempo mínimo del paso no lo completa hasta que pasa ese mínimo.
func test_req_tut_016_eating_waits_for_the_step_minimum() -> void:
	_tut.go_step(5)
	_tut.on_ate()
	_run_for(0.05)
	assert_int(_tut.pending).is_equal(-1)
	_run_for(Tuning.TUT_MIN[5] as float)
	assert_int(_tut.pending).is_equal(6)
	assert_bool(_run.flags.has("tutFull")).is_false()


func test_req_tut_011_step7_talk_to_the_dove() -> void:
	_tut.go_step(6)
	var pal: Dictionary = _mech.npcs.back()
	assert_str(pal["k"]).is_equal("paloma")
	assert_vector(pal["pos"]).is_equal(Vector2(352, _p.pos.y))
	_p.pos = pal["pos"]
	_mech.interact(_p, _run, false)
	assert_bool(_tut.completed).is_true()


func test_req_tut_011_step7_timeout() -> void:
	_tut.go_step(6)
	_run_for(16.1)
	assert_bool(_tut.completed).is_true()


func test_req_tut_012_dove_guide() -> void:
	_run_for(3.0)
	assert_vector(_tut.dove_pos).is_equal_approx(_p.pos + Vector2(50, -22), Vector2(0.5, 0.5))
	_tut.go_step(6)
	_run_for(3.0)
	assert_vector(_tut.dove_pos).is_equal_approx(Vector2(352, _p.pos.y - 14), Vector2(0.5, 0.5))


func test_req_tut_013_skip() -> void:
	_tut.go_step(4)
	_mech.drop_at(Vector2(100, 100))
	_run.hp = 30.0
	_tut.skip(_p, _run)
	assert_float(_run.hp).is_equal(_run.max_hp)
	assert_int(_mech.picks.size()).is_equal(0)
	for f: Dictionary in _birds.feathers:
		assert_bool(f["done"]).is_true()
	assert_bool(_ev.has("codex", ["nanki"])).is_true()
	assert_bool(_ev.has("codex", ["tantar"])).is_true()
	assert_bool(_ev.has("say", ["Tutorial saltado", 1.5])).is_true()
	assert_bool(_tut.completed).is_true()


func test_p_tut_02_no_damage() -> void:
	for i: int in 20:
		_p.inv = 0.0
		_p.hurt(30.0, _p.pos, _run, "tut", _ev)
	assert_float(_run.hp).is_equal(100.0)


func test_req_tut_003_panel() -> void:
	_tut.go_step(1)
	assert_str(_tut.panel_text(false)).is_equal(Texts.TUT[1])
	assert_str(_tut.panel_footer(false)).is_equal("Paso 2/7  ·  Tab: saltar tutorial")
	assert_str(_tut.panel_footer(true)).is_equal("Paso 2/7  ·  Botón: Saltar tutorial")
	assert_float(_tut.bar_fraction()).is_equal(1.0)
	_run_for(7.0)
	assert_float(_tut.bar_fraction()).is_equal_approx(1.0 - 7.0 / 14.0, 0.01)
	_w.combat.kill(_en.list[0], _run)
	_run_for(0.05)
	assert_str(_tut.panel_text(false)).is_equal("¡Bien! Siguiente paso...")
