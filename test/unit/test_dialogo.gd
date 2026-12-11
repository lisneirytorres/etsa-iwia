extends GdUnitTestSuite
## Diálogo dentro del juego con opciones (openDlg L873, updDlg L3846, dlgBox L3826).
## REQ-UI-014, REQ-UI-025 a 029.

const DT: float = 1.0 / 60.0

var _ev: GameEvents
var _flow: GameFlow
var _ended: int = 0
var _events: Array[String] = []


func before_test() -> void:
	_ev = GameEvents.new()
	var rng := GameRng.new()
	rng.set_seed(2)
	_flow = GameFlow.new(_ev, rng, false)
	_flow.player = Player.new()
	_flow.run = GameFlow.preset(3)
	_flow.go_stage(3)
	_ended = 0
	_events.clear()
	_ev.event.connect(func(kind: String, _a: Array) -> void: _events.append(kind))


func _frame(field: String = "", value: Variant = true) -> InputFrame:
	var f := InputFrame.new()
	if not field.is_empty():
		f.set(field, value)
	return f


func _lines() -> Array:
	return [
		{"w": "G", "t": "Etsa... Iwia me lastimó el ala."},
		{"w": "E", "t": "Te ayudo."},
		{"w": "G", "t": "¿Me ayudarás?", "ch": ["Darle un chontaduro", "Preguntar", "Seguir"]},
		{"w": "N", "t": "Fin."},
	]


func _on_choice(c: int) -> Array:
	return [{"w": "G", "t": "Elegiste %d." % c}]


func _dlg(auto: bool = false) -> Dialogo:
	return Dialogo.new(_lines(), func() -> void: _ended += 1, _on_choice, auto)


func test_types_at_45_chars_per_second() -> void:
	var d := _dlg()
	d.step(10.0 / 45.0, _frame())
	assert_int(d.chars()).is_equal(10)
	assert_bool(d.full()).is_false()
	d.step(1.0, _frame())
	assert_bool(d.full()).is_true()


func test_shift_reads_three_times_faster() -> void:
	var d := _dlg()
	d.step(10.0 / 45.0, _frame("fast"))
	assert_int(d.chars()).is_equal(30)


func test_confirm_completes_then_advances() -> void:
	var d := _dlg()
	d.step(DT, _frame("confirm"))
	assert_bool(d.full()).is_true()
	assert_int(d.i).is_equal(0)
	d.step(DT, _frame("click"))
	assert_int(d.i).is_equal(1)
	assert_float(d.t).is_equal(0.0)


func test_backspace_goes_back_but_not_past_lk() -> void:
	var d := _dlg()
	d.step(DT, _frame("confirm"))
	d.step(DT, _frame("confirm"))
	assert_int(d.i).is_equal(1)
	d.step(DT, _frame("back"))
	assert_int(d.i).is_equal(0)
	assert_bool(d.full()).is_true()
	d.step(DT, _frame("back"))
	assert_int(d.i).is_equal(0)
	# Tras elegir, la línea con opciones queda bloqueada (lk).
	d.step(DT, _frame("skip"))
	d.step(DT, _frame("digit", 2))
	assert_int(d.lk).is_equal(2)
	assert_int(d.i).is_equal(3)
	d.step(DT, _frame("back"))
	assert_int(d.i).is_equal(3)


func test_tab_jumps_to_the_line_with_choices_or_closes() -> void:
	var d := _dlg()
	d.step(DT, _frame("skip"))
	assert_int(d.i).is_equal(2)
	assert_bool(d.full()).is_true()
	d.step(DT, _frame("digit", 1))
	assert_int(d.i).is_equal(3)
	d.step(DT, _frame("skip"))
	assert_bool(d.closed).is_true()


func test_choice_by_digit_inserts_lines() -> void:
	var d := _dlg()
	d.step(DT, _frame("skip"))
	d.step(DT, _frame("digit", 3))
	assert_int(d.sel).is_equal(0)
	assert_int(d.i).is_equal(3)
	assert_str(d.line()["t"] as String).is_equal("Elegiste 2.")
	assert_int(d.lines.size()).is_equal(5)
	assert_str((d.lines[4] as Dictionary)["t"] as String).is_equal("Fin.")


func test_choice_by_arrows_and_confirm() -> void:
	var d := _dlg()
	d.step(DT, _frame("skip"))
	d.step(DT, _frame("menu_up"))
	assert_int(d.sel).is_equal(2)
	d.step(DT, _frame("menu_down"))
	d.step(DT, _frame("menu_down"))
	assert_int(d.sel).is_equal(1)
	d.step(DT, _frame("enter"))
	assert_str(d.line()["t"] as String).is_equal("Elegiste 1.")


func test_choice_by_click_needs_a_button() -> void:
	var d := _dlg()
	d.step(DT, _frame("skip"))
	var f := _frame("click")
	f.confirm = true
	d.step(DT, f)
	assert_int(d.i).is_equal(2)
	f = _frame("click")
	f.confirm = true
	f.button = 1
	d.step(DT, f)
	assert_str(d.line()["t"] as String).is_equal("Elegiste 1.")


func test_choices_wait_until_the_line_is_full() -> void:
	var d := _dlg()
	d.step(DT, _frame("confirm"))
	d.step(DT, _frame("confirm"))
	d.step(DT, _frame("confirm"))
	d.step(DT, _frame("confirm"))
	assert_int(d.i).is_equal(2)
	d.step(DT, _frame("digit", 1))
	assert_int(d.i).is_equal(2)
	d.step(DT, _frame("confirm"))
	assert_bool(d.full()).is_true()
	d.step(DT, _frame("digit", 1))
	assert_int(d.i).is_equal(3)


func test_auto_advances_1_8_s_after_full() -> void:
	var d := _dlg(true)
	var tf: float = (_lines()[0]["t"] as String).length() / 45.0
	d.step(tf + 1.7, _frame())
	assert_int(d.i).is_equal(0)
	d.step(0.2, _frame())
	assert_int(d.i).is_equal(1)
	var n := _dlg()
	n.step(tf + 5.0, _frame())
	assert_int(n.i).is_equal(0)


func test_flow_dialog_blocks_world_and_closes_with_kh_guard_and_end() -> void:
	_flow.run.flags.erase("kh")
	_flow.open_dialog([{"w": "E", "t": "Hola."}], func() -> void: _ended += 1)
	assert_str(_flow.overlay).is_equal("dialog")
	assert_bool(_flow.update(DT, _frame())).is_false()
	_flow.update(DT, _frame("confirm"))
	assert_str(_flow.overlay).is_equal("dialog")
	_flow.update(DT, _frame("confirm"))
	assert_str(_flow.overlay).is_equal("")
	assert_object(_flow.dialog).is_null()
	assert_int(_ended).is_equal(1)
	assert_bool(_flow.run.flags.has("kh")).is_true()
	assert_bool(_events.has("guard")).is_true()
	assert_bool(_flow.update(DT, _frame())).is_true()


func test_flow_on_choice_and_chained_dialog_from_on_end() -> void:
	var picked: Array[int] = []
	var choice := func(c: int) -> Array:
		picked.append(c)
		return []
	var chain := func() -> void:
		_flow.open_dialog([{"w": "N", "t": "Otra."}], func() -> void: _ended += 1)
	_flow.open_dialog([{"w": "A", "t": "¿Qué buscas?", "ch": ["a", "b"]}], chain, choice)
	# Tab no hace nada si la línea actual ya es la de opciones (aún sin completar).
	_flow.update(DT, _frame("skip"))
	assert_bool(_flow.dialog.full()).is_false()
	_flow.update(DT, _frame("confirm"))
	_flow.update(DT, _frame("digit", 2))
	assert_array(picked).contains_exactly([1])
	assert_str(_flow.overlay).is_equal("dialog")
	assert_str(_flow.dialog.line()["t"] as String).is_equal("Otra.")
	_flow.update(DT, _frame("skip"))
	assert_int(_ended).is_equal(1)
	assert_str(_flow.overlay).is_equal("")


func test_flow_dialog_comes_before_queued_codex_and_level_up() -> void:
	_flow.codex("chonta")
	_flow.progression.pending = 1
	_flow.open_dialog([{"w": "E", "t": "Hola."}], func() -> void: pass)
	assert_bool(_flow.update(DT, _frame("pause"))).is_false()
	assert_str(_flow.overlay).is_equal("dialog")
	_flow.update(DT, _frame("skip"))
	assert_str(_flow.overlay).is_equal("")
	_flow.update(DT, _frame())
	assert_str(_flow.overlay).is_equal("codex")


func test_render_text_portrait_and_choice_buttons() -> void:
	var g := RecordingGfx.new()
	for touch: bool in [false, true]:
		_flow.run.flags.erase("kh")
		_flow.open_dialog(_lines(), func() -> void: pass, _on_choice)
		g.begin()
		OverlayView.draw(g, _flow, touch)
		assert_bool(g.has_text("Garza")).is_true()
		(
			assert_bool(
				g.has_text(
					TextVariant.pick("Shift »  Retroceso ◂  Tab saltar", "Toca para avanzar", touch)
				)
			)
			. is_true()
		)
		assert_int(g.btns.size()).is_equal(0)
		assert_int(g.depth).is_equal(0)
		_flow.update(DT, _frame("skip"))
		g.begin()
		OverlayView.draw(g, _flow, touch)
		assert_bool(g.has_text("¿Me ayudarás?")).is_true()
		assert_bool(g.has_text("▸ 1. Darle un chontaduro")).is_true()
		assert_bool(g.has_text("  3. Seguir")).is_true()
		assert_int(g.btns.size()).is_equal(3)
		var hit: int = g.button_at((g.btns[1]["rect"] as Rect2).get_center())
		assert_int(hit).is_equal(1)
		_flow.dialog = null
		_flow.overlay = ""


func test_render_enemy_tag_and_kh_hides_help() -> void:
	var g := RecordingGfx.new()
	_flow.run.flags.append("kh")
	_flow.open_dialog([{"w": "J", "t": "Crrrc..."}], func() -> void: pass)
	g.begin()
	OverlayView.draw(g, _flow, false)
	assert_bool(g.has_text("Emboscado de corteza")).is_true()
	assert_bool(g.has_text("Enemigo")).is_true()
	assert_bool(g.has_text("Shift »  Retroceso ◂  Tab saltar")).is_false()


func test_req_ui_014_corteza_portrait_draws_inside_40px() -> void:
	var g := RecordingGfx.new()
	g.begin()
	Sprites.portrait(g, "J", 100, 50, 0.5)
	assert_int(g.calls.size()).is_greater(30)
	for c: Dictionary in g.calls:
		var at: Vector2 = c["at"]
		assert_bool(Rect2(99, 49, 42, 42).has_point(at)).is_true()
