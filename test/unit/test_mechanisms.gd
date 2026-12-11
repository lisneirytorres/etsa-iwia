# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-OBJ-001 a 003, 005, 006, 008 a 011, 016 y 017; P-OBJ-01 a 04.

const Fx := preload("res://test/support/sim_fixtures.gd")
const SEALED := "Sellado por espinas de Iwia: dispara al ojo de piedra con la cerbatana"

var _run: RunState
var _ev: GameEvents
var _rng: GameRng
var _lay: LevelLayout
var _m: Mechanisms
var _p: Player


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()
	_rng = GameRng.new()
	_rng.set_seed(5)
	_lay = LevelLayout.build("b1", _run, null)
	_m = Mechanisms.new(_lay, _ev, _rng)
	_p = Fx.player_at(0, 0)


func _npc(k: String) -> Dictionary:
	for n: Dictionary in _m.npcs:
		if n["k"] == k:
			return n
	return {}


func test_req_obj_001_p_obj_02_drops() -> void:
	for i: int in 200:
		_m.on_enemy_killed(Enemy.make("sombra", Vector2(i, 0), 1, 0, _rng), "tut")
	assert_int(_m.picks.size()).is_equal(0)
	for i: int in 200:
		_m.on_enemy_killed(Enemy.make("sombra", Vector2(i, 0), 3, 0, _rng), "b1")
	assert_int(_m.picks.size()).is_between(20, 60)


func test_req_obj_002_pick_up() -> void:
	_m.drop_at(Vector2(105, 100))
	_p.pos = Vector2(100, 100)
	_m.step(0.016, _p, _run)
	assert_int(_run.cht).is_equal(1)
	assert_float(_m.cht_show).is_equal(3.0)
	assert_int(_m.picks.size()).is_equal(0)
	assert_bool(_ev.has("tone", [880.0, 0.08, "sine"])).is_true()
	assert_bool(_ev.has("codex", ["chonta"])).is_true()


func test_req_obj_003_drop_expires_after_20s() -> void:
	_m.drop_at(Vector2(500, 100))
	_p.pos = Vector2(100, 100)
	for i: int in 19:
		_m.step(1.0, _p, _run)
	assert_int(_m.picks.size()).is_equal(1)
	_m.step(1.0, _p, _run)
	assert_int(_m.picks.size()).is_equal(0)


func test_req_obj_005_p_obj_03_harvest_palm_once() -> void:
	assert_int(_m.palms.size()).is_greater(0)
	var palm: Dictionary = _m.palms[0]
	_p.pos = (palm["pos"] as Vector2) + Vector2(0, 12)
	_m.interact(_p, _run, false)
	assert_int(_run.cht).is_equal(0)
	_m.interact(_p, _run, false, true)
	assert_int(_run.cht).is_equal(2)
	assert_bool(_ev.has("float_text", ["+2 chontaduro", Color("#ff8a4a")])).is_true()
	assert_bool(_ev.has("tone", [700.0, 0.1, "sine"])).is_true()
	_m.interact(_p, _run, false, true)
	assert_int(_run.cht).is_equal(2)


func test_req_obj_006_p_obj_01_eat() -> void:
	_m.eat(_p, _run, false)
	(
		assert_bool(
			_ev.has("say", ["No tienes chontaduros. Cosecha en las palmeras de chonta (E)", 2.4])
		)
		. is_true()
	)
	assert_int(_run.cht).is_equal(0)
	_run.cht = 2
	_m.eat(_p, _run, false)
	assert_bool(_ev.has("say", ["Ya tienes la vida llena", 1.4])).is_true()
	_run.hp = 50.0
	_m.eat(_p, _run, false)
	assert_float(_run.hp).is_equal(80.0)
	assert_int(_run.cht).is_equal(1)
	assert_float(_m.eat_cd).is_equal(1.0)
	assert_bool(_ev.has("tone", [660.0, 0.1, "sine"])).is_true()
	_m.eat(_p, _run, false)
	assert_int(_run.cht).is_equal(1)


func test_req_obj_006_touch_message() -> void:
	_m.eat(_p, _run, true)
	(
		assert_bool(
			_ev.has(
				"say", ["No tienes chontaduros. Cosecha en las palmeras de chonta (toca Hablar)"]
			)
		)
		. is_true()
	)


func test_req_obj_009_chest_hidden_until_near(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var chest: Dictionary = _npc("cofre")
	assert_bool(_m.chest_seen).is_false()
	_p.pos = (chest["pos"] as Vector2) + Vector2(0, 49)
	_m.step(0.016, _p, _run)
	assert_bool(_m.chest_seen).is_false()
	_p.pos = (chest["pos"] as Vector2) + Vector2(0, 40)
	_m.step(0.016, _p, _run)
	assert_bool(_m.chest_seen).is_true()


func test_req_obj_010_p_obj_04_sealed_chest(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var chest: Dictionary = _npc("cofre")
	_p.pos = chest["pos"]
	_m.interact(_p, _run, false)
	assert_bool(_ev.has("say", [SEALED, 3.0])).is_true()
	assert_int(_run.cht).is_equal(0)
	assert_bool(chest["done"]).is_false()
	_ev.clear()
	_m.arena_active = true
	_m.interact(_p, _run, false)
	assert_int(_ev.count("say")).is_equal(0)


func test_req_obj_016_eye_opens_thorns_and_011_chest(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_m.hit_eye()
	assert_bool(_m.eye_on).is_true()
	for i: int in _lay.gen.sealed_gates:
		assert_int(_lay.map.tiles[i]).is_equal(1)
	assert_bool(_ev.has("burst", [16, Color("#7cff7a")])).is_true()
	assert_bool(_ev.has("shake", [3.0])).is_true()
	(
		assert_bool(
			_ev.has(
				"say", ["¡Le diste al ojo de piedra! Las espinas del paso secreto se abrieron", 3.0]
			)
		)
		. is_true()
	)
	var chest: Dictionary = _npc("cofre")
	_p.pos = chest["pos"]
	_m.interact(_p, _run, false)
	assert_int(_run.cht).is_equal(3)
	assert_float(_m.cht_show).is_equal(4.0)
	assert_bool(_ev.has("exp", [25])).is_true()
	assert_bool(_ev.has("say", ["¡Cofre secreto! +3 chontaduros y 25 EXP", 2.6])).is_true()
	assert_bool(_ev.has("tone", [523.0, 0.12, "triangle"])).is_true()
	assert_bool(chest["done"]).is_true()
	assert_bool(_m.chest_seen).is_true()


func test_req_obj_016_dart_hits_eye_through_combat() -> void:
	var c := Combat.new(_ev, _rng)
	var map: TileMapData = Fx.open_map()
	c.eye_index = 2 * map.width + 5
	c.eye_hit.connect(_m.hit_eye)
	var p: Player = Fx.player_at(88, 120)
	c.attack(p, _run, [], 0.0, Vector2.UP)
	for i: int in 30:
		c.step_projectiles(0.01, p, _run, [], map, "b1")
	assert_bool(_m.eye_on).is_true()
	assert_int(c.projectiles.size()).is_equal(0)


func test_req_obj_017_lever_opens_shortcut(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var lever: Dictionary = _npc("palanca")
	_p.pos = lever["pos"]
	_m.interact(_p, _run, false)
	assert_bool(lever["done"]).is_true()
	for i: int in _lay.gen.shortcut_gates:
		assert_int(_lay.map.tiles[i]).is_equal(12)
	assert_bool(_ev.has("say", ["¡Bajaste el puente! Ahora hay un atajo de vuelta", 3.0])).is_true()
	assert_bool(_ev.has("shake", [5.0])).is_true()


func test_req_obj_008_hint_order(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_p.pos = (_npc("palanca")["pos"] as Vector2)
	assert_str(_m.hint(_p, [], false)).is_equal("E: mover la palanca")
	assert_str(_m.hint(_p, [], true)).is_equal("Toca Hablar: mover la palanca")
	_p.pos = (_npc("cofre")["pos"] as Vector2)
	assert_str(_m.hint(_p, [], false)).is_equal("E: abrir cofre")
	var feather: Array[Dictionary] = [{"pos": Vector2(1000, 1000), "done": false}]
	_p.pos = Vector2(1005, 1000)
	assert_str(_m.hint(_p, feather, false)).is_equal("Mantén E: soplar")
	_p.blowing = true
	assert_str(_m.hint(_p, feather, false)).is_equal("Soplando...")
	assert_str(_m.hint(_p, feather, true)).is_equal("Soplando...")
	_p.blowing = false
	assert_str(_m.hint(_p, feather, true)).is_equal("Mantén Soplar")
	_p.pos = (_m.palms[0]["pos"] as Vector2) + Vector2(0, 12)
	assert_str(_m.hint(_p, [], false)).is_equal("E: cosechar chontaduro")
	_p.pos = _lay.eye_pos + Vector2(0, 60)
	assert_str(_m.hint(_p, [], false)).is_equal("Dispara al ojo de piedra (clic o J)")
	assert_str(_m.hint(_p, [], true)).is_equal("Toca Atacar mirando al ojo de piedra")
	_m.hit_eye()
	assert_str(_m.hint(_p, [], false)).is_equal("")
