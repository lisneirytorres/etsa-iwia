extends GdUnitTestSuite
## REQ-FLU-001 a 009 y 025; P-FLU-01, 02, 04 y 05.

var _ev: GameEvents
var _flow: GameFlow


func before_test() -> void:
	_ev = GameEvents.new()
	var rng := GameRng.new()
	rng.set_seed(1)
	_flow = GameFlow.new(_ev, rng, false)
	_flow.player = Player.new()


func _f() -> InputFrame:
	return InputFrame.new()


func _press(field: String, value: Variant = true) -> void:
	var f := _f()
	f.set(field, value)
	_flow.update(0.016, f)


func test_req_flu_025_p_flu_05_release_title() -> void:
	var rel := GameFlow.new(_ev, GameRng.new(), true)
	assert_array(rel.title_options()).contains_exactly(
		["Jugar", "Controles", "Leyenda e invención"]
	)
	for i: int in 3:
		var f := InputFrame.new()
		f.menu_down = true
		rel.update(0.016, f)
		var c := InputFrame.new()
		c.enter = true
		rel.update(0.016, c)
		assert_str(rel.scene).is_not_equal("select")
		rel.scene = "title"


func test_req_flu_001_debug_title_has_section_select() -> void:
	assert_array(_flow.title_options()).contains_exactly(
		["Jugar", "Elegir sección (para el equipo)", "Controles", "Leyenda e invención"]
	)


func test_req_flu_002_navigate_and_play() -> void:
	_press("menu_up")
	assert_int(_flow.menu_sel).is_equal(3)
	_press("menu_down")
	assert_int(_flow.menu_sel).is_equal(0)
	_press("enter")
	assert_str(_flow.scene).is_equal("cine")
	assert_int(_flow.stage_index).is_equal(0)
	assert_bool(_flow.checkpoint.equals(_flow.run)).is_true()


func test_req_flu_005_007_info_pages_return_to_their_option() -> void:
	_flow.menu_sel = 2
	_press("space")
	assert_str(_flow.scene).is_equal("info")
	assert_int(_flow.info_page).is_equal(0)
	_press("escape")
	assert_str(_flow.scene).is_equal("title")
	assert_int(_flow.menu_sel).is_equal(2)
	_flow.menu_sel = 3
	_press("enter")
	assert_int(_flow.info_page).is_equal(1)
	_press("click")
	assert_int(_flow.menu_sel).is_equal(3)


func test_req_flu_003_004_section_select_presets() -> void:
	_flow.menu_sel = 1
	_press("enter")
	assert_str(_flow.scene).is_equal("select")
	_flow.menu_sel = 5
	_press("enter")
	assert_str(_flow.scene).is_equal("select")
	_flow.menu_sel = 3
	_press("enter")
	assert_str(_flow.scene).is_equal("top")
	var r: RunState = _flow.run
	assert_int(r.level).is_equal(2)
	assert_float(r.max_hp).is_equal(104.0)
	assert_float(r.hp).is_equal(104.0)
	assert_int(r.cht).is_equal(3)
	assert_int(r.revived).is_equal(1)
	assert_bool(r.seen.has("nanki") and r.seen.has("tantar")).is_true()
	assert_bool(r.has_amulet()).is_true()
	assert_int(r.dove).is_equal(3)


func test_req_flu_004_preset_first_stages() -> void:
	for i: int in 2:
		var r: RunState = GameFlow.preset(i)
		assert_int(r.level).is_equal(1)
		assert_float(r.hp).is_equal(100.0)
		assert_int(r.cht).is_equal(2)
	var c3: RunState = GameFlow.preset(2)
	assert_bool(c3.has_amulet()).is_false()
	assert_int(c3.level).is_equal(2)


func test_req_flu_003_escape_back_to_title() -> void:
	_flow.menu_sel = 1
	_press("enter")
	_press("escape")
	assert_str(_flow.scene).is_equal("title")
	assert_int(_flow.menu_sel).is_equal(1)


func test_req_flu_008_p_flu_02_restart_restores_checkpoint() -> void:
	_flow.run = GameFlow.preset(3)
	_flow.go_stage(3)
	var saved: RunState = _flow.run.snapshot()
	_flow.run.cht += 5
	_flow.run.exp += 20
	_flow.run.birds.append("tucan")
	_flow.restart_stage()
	assert_bool(_flow.run.equals(saved)).is_true()
	assert_int(_flow.stage_index).is_equal(3)


func test_req_flu_009_p_flu_04_clean_start_keeps_pending() -> void:
	_flow.run = GameFlow.preset(3)
	_flow.overlay = "pause"
	_flow.codex_q.append("chonta")
	_flow.progression.pending = 2
	_flow.codex_later.append("nanki")
	_flow.go_stage(2)
	assert_str(_flow.overlay).is_equal("")
	assert_int(_flow.codex_q.size()).is_equal(0)
	assert_int(_flow.progression.pending).is_equal(2)
	assert_int(_flow.codex_later.size()).is_equal(1)
	_flow.go_stage(3)
	assert_array(_flow.codex_q).contains_exactly(["nanki"])
	assert_int(_flow.codex_later.size()).is_equal(0)


func test_codex_once_and_deferred_in_tutorial() -> void:
	_flow.go_stage(3)
	_flow.codex("chonta")
	_flow.codex("chonta")
	assert_array(_flow.codex_q).contains_exactly(["chonta"])
	_flow.go_stage(1)
	_flow.codex("nanki")
	assert_int(_flow.codex_q.size()).is_equal(0)
	assert_array(_flow.codex_later).contains_exactly(["nanki"])


func test_codex_events_feed_the_queue() -> void:
	_flow.go_stage(3)
	_ev.emit_event("codex", ["flechas"])
	assert_array(_flow.codex_q).contains_exactly(["flechas"])


func test_p_flu_01_stage_order() -> void:
	_press("enter")
	var order: Array[String] = []
	for i: int in 3:
		order.append(Stages.LIST[_flow.stage_index]["id"])
		_flow.complete_stage()
	order.append(Stages.LIST[_flow.stage_index]["id"])
	assert_array(order).contains_exactly(["c1", "tut", "c3", "b1"])
	assert_str(_flow.scene).is_equal("top")


func test_complete_tutorial_marks_chonta() -> void:
	_flow.go_stage(1)
	_flow.codex("chonta")
	_flow.complete_stage()
	assert_bool(_flow.run.seen.has("chonta")).is_true()
	assert_bool(_flow.codex_later.has("chonta")).is_false()


func test_complete_b1_opens_camp_and_continues_to_4_2() -> void:
	_flow.run = GameFlow.preset(3)
	_flow.go_stage(3)
	_flow.complete_stage()
	assert_str(_flow.scene).is_equal("camp")
	assert_int(_flow.camp.next_stage).is_equal(4)


## La entrega llega hasta la 4.1: "Continuar ▸ 4.2" muestra "Próximamente" sin cargar la 4.2.
func test_after_4_1_continue_shows_coming_soon() -> void:
	var started: Array[int] = []
	_flow.stage_started.connect(func(i: int) -> void: started.append(i))
	_flow.go_stage(GameFlow.SELECTABLE_STAGES)
	assert_str(_flow.scene).is_equal("soon")
	assert_array(started).is_empty()
	assert_int(_flow.stage_index).is_less(GameFlow.SELECTABLE_STAGES)


func test_coming_soon_returns_to_title_after_a_pause() -> void:
	_flow.go_stage(GameFlow.SELECTABLE_STAGES)
	_press("enter")
	assert_str(_flow.scene).is_equal("soon")
	_flow.s_t = GameFlow.SOON_INPUT_DELAY
	_press("click")
	assert_str(_flow.scene).is_equal("title")
	assert_int(_flow.menu_sel).is_equal(0)


func test_stages_up_to_4_1_still_start() -> void:
	_flow.go_stage(GameFlow.SELECTABLE_STAGES - 1)
	assert_str(_flow.scene).is_equal("top")
	assert_int(_flow.stage_index).is_equal(GameFlow.SELECTABLE_STAGES - 1)


func test_exp_events_feed_progression() -> void:
	_flow.go_stage(3)
	_ev.emit_event("exp", [60])
	assert_int(_flow.run.level).is_equal(2)
	assert_int(_flow.progression.pending).is_equal(1)


func test_cinematic_runs_inside_the_flow() -> void:
	_press("enter")
	assert_object(_flow.cinematic).is_not_null()
	_press("skip")
	assert_int(_flow.stage_index).is_equal(1)
	assert_str(_flow.scene).is_equal("top")
	assert_object(_flow.cinematic).is_null()
	assert_int(_ev.count("guard")).is_equal(1)
	_flow.go_stage(2)
	_press("skip")
	assert_bool(_flow.run.has_amulet()).is_true()
	assert_int(_flow.stage_index).is_equal(3)
