# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-AVE-001 a 009, 011 a 013, 015, 017 y 020; P-AVE-01 a 07.

const Fx := preload("res://test/support/sim_fixtures.gd")

var _run: RunState
var _ev: GameEvents
var _rng: GameRng
var _lay: LevelLayout
var _b: BirdSystem
var _p: Player


func before_test() -> void:
	_run = RunState.new_run()
	_run.crit = 0.0
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(7)
	_lay = LevelLayout.build("b1", _run, null)
	_b = BirdSystem.new(_lay, _ev, _rng)
	_p = Fx.player_at(0, 0)


func _blow(f: Dictionary, seconds: float) -> void:
	_p.pos = (f["pos"] as Vector2) + Vector2(4, 0)
	for i: int in roundi(seconds / 0.05):
		_b.step(0.05, _p, _run, true)


func test_req_ave_001_p_ave_01_two_mandatory_feathers(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	assert_int(_b.feathers.size()).is_equal(2)
	assert_str(_b.feathers[0]["sp"]).is_equal("guacamayo")
	assert_str(_b.feathers[1]["sp"]).is_equal("mirlo")
	for f: Dictionary in _b.feathers:
		assert_bool(f["opt"]).is_false()


func test_req_ave_003_004_p_ave_02_blow_and_decay() -> void:
	var f: Dictionary = _b.feathers[0]
	_blow(f, 0.6)
	assert_float(f["prog"]).is_equal_approx(0.5, 0.001)
	assert_bool(_p.blowing).is_true()
	for i: int in 4:
		_b.step(0.05, _p, _run, false)
	assert_bool(_p.blowing).is_false()
	assert_float(f["prog"]).is_equal_approx(0.3, 0.001)
	for i: int in 20:
		_b.step(0.05, _p, _run, false)
	assert_float(f["prog"]).is_equal(0.0)


func test_req_ave_003_no_blow_while_dashing_or_far() -> void:
	var f: Dictionary = _b.feathers[0]
	_p.dash = 1.0
	_blow(f, 0.3)
	assert_float(f["prog"]).is_equal(0.0)
	_p.dash = 0.0
	_p.pos = (f["pos"] as Vector2) + Vector2(15, 0)
	_b.step(0.05, _p, _run, true)
	assert_float(f["prog"]).is_equal(0.0)


func test_req_ave_005_006_revive_new_species(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var f: Dictionary = _b.feathers[0]
	_blow(f, 1.25)
	assert_bool(f["done"]).is_true()
	assert_int(_run.revived).is_equal(1)
	assert_bool(_ev.has("exp", [20])).is_true()
	assert_bool(_ev.has("shake", [3.0])).is_true()
	assert_bool(_ev.has("tone", [900.0, 0.18, "sawtooth"])).is_true()
	assert_bool(_ev.has("tone", [Tuning.PEN[1] * 2.0, 0.6, "sine"])).is_true()
	var ab: Dictionary = Birds.AB["guacamayo"]
	var msg: String = "¡%s revivió! Al final del nivel te dará: %s" % [ab["n"], ab["a"]]
	assert_bool(_ev.has("say", [msg, Tuning.NEW_SPECIES_TOAST_SECONDS])).is_true()
	assert_bool(_b.exit_open).is_false()


func test_p_ave_03_revived_feather_gives_nothing_more() -> void:
	var f: Dictionary = _b.feathers[0]
	_blow(f, 1.25)
	var exp_events: int = _ev.count("exp")
	_blow(f, 2.0)
	assert_int(_ev.count("exp")).is_equal(exp_events)
	assert_int(_run.revived).is_equal(1)


func test_req_ave_007_008_p_ave_04_last_feather_bonus_and_exit() -> void:
	_blow(_b.feathers[0], 1.25)
	assert_bool(_b.exit_open).is_false()
	_blow(_b.feathers[1], 1.25)
	assert_int(_run.revived).is_equal(3)
	assert_int(_ev.count("exp")).is_equal(3)
	assert_bool(_b.exit_open).is_true()
	var msg := "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
	assert_bool(_ev.has("say", [msg])).is_false()
	for i: int in 25:
		_b.step(0.05, _p, _run, false)
	assert_bool(_ev.has("say", [msg, 3.2])).is_true()


func test_req_ave_006_other_messages(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_run.grant_bird("guacamayo")
	_blow(_b.feathers[0], 1.25)
	assert_bool(_ev.has("say", ["¡Un guacamayo azul y amarillo vuelve a volar!", 2.0])).is_true()
	_b.feathers.append(
		{"pos": Vector2(2000, 2000), "sp": "perico", "done": false, "prog": 0.0, "opt": true}
	)
	_blow(_b.feathers[2], 1.25)
	assert_bool(_ev.has("say", ["¡Un perico vuelve a volar!", 2.0])).is_true()


func test_req_ave_009_songs() -> void:
	BirdSystem.chirp(_ev, "mirlo")
	assert_bool(_ev.has("tone", [1600.0, 0.1, "sine"])).is_true()
	assert_bool(_ev.has("tone", [1900.0, 0.12, "sine"])).is_true()
	assert_bool(_ev.has("tone", [1500.0, 0.14, "sine"])).is_true()
	_ev.clear()
	BirdSystem.chirp(_ev, "paloma", 0.5)
	assert_bool(_ev.has("tone", [520.0, 0.2, "sine", 0.03, -80.0, 0.5])).is_true()
	assert_bool(_ev.has("tone", [480.0, 0.3, "sine", 0.03, -60.0, 0.75])).is_true()


func _dove_ctx() -> Dictionary:
	var c := Combat.new(_ev, _rng)
	var m := Mechanisms.new(_lay, _ev, _rng)
	return {"combat": c, "mech": m}


func test_req_ave_011_p_ave_05_no_amulet_or_no_calls() -> void:
	var ctx: Dictionary = _dove_ctx()
	_b.call_dove(_p, _run, [], ctx["combat"] as Combat, ctx["mech"] as Mechanisms)
	assert_bool(_ev.has("say", ["Aún no tienes el amuleto de Yápankam", 1.8])).is_true()
	assert_int(_run.dove).is_equal(0)
	_run.flags.append("amuleto")
	_b.call_dove(_p, _run, [], ctx["combat"] as Combat, ctx["mech"] as Mechanisms)
	assert_bool(_ev.has("say", ["Ya llamaste a Yápankam tres veces", 2.0])).is_true()
	assert_int(_run.dove).is_equal(0)
	assert_float(_b.reveal_t).is_equal(0.0)


func test_req_ave_012_013_p_ave_06_dove_helps(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var ctx: Dictionary = _dove_ctx()
	var c: Combat = ctx["combat"]
	var m: Mechanisms = ctx["mech"]
	_run.flags.append("amuleto")
	_run.dove = 3
	_run.hp = 50.0
	_p.pos = _lay.player_start
	var lazo: Enemy = Enemy.make("lazo", _p.pos + Vector2(200, 0), 3, 0, _rng)
	var near: Enemy = Enemy.make("guardian", _p.pos + Vector2(100, 0), 3, 0, _rng)
	var far: Enemy = Enemy.make("sombra", _p.pos + Vector2(200, 0), 3, 0, _rng)
	var foe := Projectile.new()
	foe.foe = true
	foe.life = 2.0
	var mine := Projectile.new()
	mine.life = 2.0
	c.projectiles.append(foe)
	c.projectiles.append(mine)
	var enemies: Array[Enemy] = [lazo, near, far]
	_b.call_dove(_p, _run, enemies, c, m)
	assert_int(_run.dove).is_equal(2)
	assert_float(_run.hp).is_equal(90.0)
	assert_bool(lazo.dead).is_true()
	assert_float(near.stun).is_equal(4.0)
	assert_float(near.hp).is_equal(near.max_hp - 60.0)
	assert_float(far.hp).is_equal(far.max_hp)
	assert_int(c.projectiles.size()).is_equal(1)
	assert_bool(c.projectiles[0].foe).is_false()
	assert_float(_b.reveal_t).is_equal(12.0)
	assert_bool(m.chest_seen).is_true()
	assert_bool(_ev.has("shake", [6.0])).is_true()
	assert_bool(_ev.has("tone", [523.0, 0.6, "triangle"])).is_true()
	assert_bool(_ev.has("tone", [659.0, 0.6, "triangle"])).is_true()
	assert_bool(_ev.has("tone", [784.0, 0.9, "triangle"])).is_true()
	assert_bool(_ev.has("say", ["Yápankam te ayudó. Te quedan 2 llamadas.", 3.0])).is_true()
	_b.call_dove(_p, _run, [], c, m)
	assert_bool(_ev.has("say", ["Yápankam te ayudó. Te queda 1 llamada.", 3.0])).is_true()
	_b.call_dove(_p, _run, [], c, m)
	assert_bool(_ev.has("say", ["Yápankam te ayudó. Ya no te quedan llamadas.", 3.0])).is_true()
	_b.call_dove(_p, _run, [], c, m)
	assert_int(_run.dove).is_equal(0)


func test_req_ave_015_p_ave_07_path_never_opens_thorns_or_eye() -> void:
	var ctx: Dictionary = _dove_ctx()
	_run.flags.append("amuleto")
	_run.dove = 3
	_p.pos = _lay.player_start
	var before: PackedByteArray = _lay.map.tiles.duplicate()
	var target: Vector2 = _b.feathers[0]["pos"]
	var mid: Vector2i = Vector2i(((_p.pos + target) / 2.0 / TileMapData.TS).floor())
	var mi: int = mid.y * _lay.map.width + mid.x
	_lay.map.tiles[mi] = 14
	before[mi] = 14
	_b.call_dove(_p, _run, [], ctx["combat"] as Combat, ctx["mech"] as Mechanisms)
	assert_int(_b.trail.size()).is_greater(0)
	var opened: int = 0
	for i: int in before.size():
		if before[i] != _lay.map.tiles[i]:
			opened += 1
			assert_bool(TileMapData.is_solid_tile(before[i])).is_true()
			assert_int(before[i]).is_not_equal(14)
			assert_int(before[i]).is_not_equal(15)
			assert_int(_lay.map.tiles[i]).is_equal(1)
		if before[i] == 14 or before[i] == 15:
			assert_int(_lay.map.tiles[i]).is_equal(before[i])
	assert_int(opened).is_greater(0)


func test_req_ave_017_bird_count() -> void:
	assert_int(BirdSystem.count(_run)).is_equal(0)
	_run.grant_bird("guacamayo")
	_run.grant_bird("mirlo")
	_run.flags.append("amuleto")
	assert_int(BirdSystem.count(_run)).is_equal(3)


func test_req_ave_020_codex_on_entering_b1() -> void:
	_b.begin_stage(_run)
	assert_int(_ev.count("codex")).is_equal(0)
	_run.flags.append("amuleto")
	_run.grant_bird("perico")
	_b.begin_stage(_run)
	assert_bool(_ev.has("codex", ["paloma"])).is_true()
	assert_bool(_ev.has("codex", ["aves"])).is_true()


func test_guacamayo_feather_shield_absorbs_and_regens() -> void:
	_run.grant_bird("guacamayo")
	_p.reset_feather_shield(_run)
	assert_int(_p.feather_shield).is_equal(3)
	assert_bool(_p.hurt(10.0, Vector2.ZERO, _run, "b1", _ev)).is_false()
	assert_float(_run.hp).is_equal(100.0)
	assert_int(_p.feather_shield).is_equal(2)
	assert_float(_p.inv).is_equal(0.6)
	assert_bool(_ev.has("float_text", ["Escudo 2", Color("#8ac8ff")])).is_true()
	for i: int in 250:
		_p.step_feather_shield(0.05, _run, _ev)
	assert_int(_p.feather_shield).is_equal(3)


func test_no_feather_shield_without_guacamayo() -> void:
	_p.reset_feather_shield(_run)
	assert_int(_p.feather_shield).is_equal(0)
	assert_bool(_p.hurt(10.0, Vector2.ZERO, _run, "b1", _ev)).is_true()
