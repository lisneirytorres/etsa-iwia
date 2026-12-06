extends GdUnitTestSuite
## REQ-UI-018 a 022; P-UI-03. Orden de capas, pausa, "Mis aves" y derrota.

var _ev: GameEvents
var _flow: GameFlow


func before_test() -> void:
	_ev = GameEvents.new()
	var rng := GameRng.new()
	rng.set_seed(2)
	_flow = GameFlow.new(_ev, rng, false)
	_flow.player = Player.new()
	_flow.run = GameFlow.preset(3)
	_flow.go_stage(3)


func _step(field: String = "", value: Variant = true, dt: float = 0.016) -> bool:
	var f := InputFrame.new()
	if not field.is_empty():
		f.set(field, value)
	return _flow.update(dt, f)


func test_req_ui_018_world_runs_when_nothing_open() -> void:
	assert_bool(_step()).is_true()


func test_req_ui_018_p_ui_03_order() -> void:
	_flow.codex("chonta")
	_flow.progression.pending = 1
	assert_bool(_step()).is_false()
	assert_str(_flow.overlay).is_equal("codex")
	assert_str(_flow.codex_k).is_equal("chonta")
	assert_bool(_step()).is_false()
	_step("confirm")
	assert_str(_flow.overlay).is_equal("")
	assert_bool(_step()).is_false()
	assert_str(_flow.overlay).is_equal("lvlup")
	_step("digit", 2)
	assert_str(_flow.overlay).is_equal("")
	assert_int(_flow.progression.pending).is_equal(0)
	# La mejora "poison" abre el códice de las flechas; se cierra antes de seguir.
	if _flow.codex_q.size() > 0:
		_step()
		_step("confirm")
	assert_bool(_step()).is_true()


func test_req_ui_018_pause_before_codex() -> void:
	_flow.codex("chonta")
	_step("pause")
	assert_str(_flow.overlay).is_equal("pause")


func test_req_ui_020_pause_navigation() -> void:
	_step("pause")
	assert_int(_flow.menu_sel).is_equal(0)
	_step("menu_left")
	assert_int(_flow.menu_sel).is_equal(5)
	_step("menu_right")
	assert_int(_flow.menu_sel).is_equal(0)
	_step("menu_down")
	assert_int(_flow.menu_sel).is_equal(5)
	_step("menu_up")
	assert_int(_flow.menu_sel).is_equal(0)
	_step("pause")
	assert_str(_flow.overlay).is_equal("")


func test_req_ui_021_pause_actions() -> void:
	_step("pause")
	_flow.run.cht = 99
	_flow.menu_sel = 1
	_step("enter")
	assert_int(_flow.run.cht).is_equal(3)
	assert_str(_flow.overlay).is_equal("")
	_step("pause")
	_flow.menu_sel = 3
	_step("enter")
	assert_bool(_flow.muted).is_true()
	_flow.menu_sel = 2
	_step("enter")
	assert_int(_ev.count("fullscreen")).is_equal(1)
	_flow.menu_sel = 5
	_step("enter")
	assert_str(_flow.overlay).is_equal("aves")
	_step("menu_right")
	assert_int(_flow.av_page).is_equal(1)
	_step("menu_left")
	assert_int(_flow.av_page).is_equal(0)
	_step("back")
	assert_str(_flow.overlay).is_equal("pause")
	assert_int(_flow.menu_sel).is_equal(5)
	_flow.menu_sel = 4
	_step("enter")
	assert_str(_flow.scene).is_equal("title")
	assert_int(_flow.menu_sel).is_equal(0)
	assert_str(_flow.overlay).is_equal("")


func test_req_ui_019_pause_button() -> void:
	_step("button", GameFlow.PAUSE_BUTTON)
	assert_str(_flow.overlay).is_equal("pause")


func test_req_ui_022_defeat() -> void:
	_flow.run.cht = 50
	_flow.run.hp = 0.0
	assert_bool(_step()).is_false()
	assert_str(_flow.overlay).is_equal("dead")
	assert_bool(_ev.has("tone", [110.0, 1.0, "sawtooth"])).is_true()
	_step("enter")
	assert_str(_flow.overlay).is_equal("dead")
	for i: int in 40:
		_step()
	_step("enter")
	assert_str(_flow.overlay).is_equal("")
	assert_int(_flow.run.cht).is_equal(3)
	assert_float(_flow.run.hp).is_equal(104.0)


func test_req_ui_022_defeat_escape_to_title() -> void:
	_flow.run.hp = 0.0
	_step()
	_step("escape")
	assert_str(_flow.scene).is_equal("title")


func test_mute_key_anywhere() -> void:
	_step("mute")
	assert_bool(_flow.muted).is_true()
	_flow.scene = "title"
	_step("mute")
	assert_bool(_flow.muted).is_false()
