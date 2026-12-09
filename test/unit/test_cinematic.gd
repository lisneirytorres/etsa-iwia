extends GdUnitTestSuite
## REQ-FLU-010 a 016 y 021 a 024; P-FLU-03; OBS-01; cineTo del prototipo.

var _run: RunState
var _ev: GameEvents


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()


func _cine(id: String) -> Cinematic:
	return Cinematic.new(id, _run, _ev)


func _f(field: String = "", value: Variant = true) -> InputFrame:
	var f := InputFrame.new()
	if not field.is_empty():
		f.set(field, value)
	return f


func test_obs_01_truth_ends_at_shot_4_without_card() -> void:
	var c3: Cinematic = _cine("c3")
	assert_int(c3.shots.size()).is_equal(5)
	for sh: Dictionary in c3.shots:
		assert_bool(sh.has("card")).is_false()
	assert_bool((_cine("c1").shots.back() as Dictionary).has("card")).is_true()


func test_req_flu_011_typing_and_confirm() -> void:
	var c: Cinematic = _cine("c1")
	c.step(0.1, _f())
	assert_int(c.visible_chars()).is_equal(4)
	c.step(0.1, _f("fast"))
	assert_int(c.visible_chars()).is_equal(floori((0.1 + 0.1 * 3.0) * 45.0))
	c.step(0.01, _f("confirm"))
	assert_bool(c.line_full()).is_true()
	assert_int(c.line_i).is_equal(0)
	c.step(0.01, _f("click"))
	assert_int(c.line_i).is_equal(1)
	for i: int in 400:
		c.step(0.05, _f())
	assert_int(c.line_i).is_equal(1)
	assert_int(c.shot_i).is_equal(0)


func test_req_flu_012_back() -> void:
	var c: Cinematic = _cine("c1")
	c.cine_to(1, 0)
	c.step(0.01, _f("back"))
	assert_int(c.shot_i).is_equal(0)
	assert_int(c.line_i).is_equal((c.shots[0]["L"] as Array).size() - 1)
	assert_bool(c.line_full()).is_true()
	assert_bool(_ev.has("tone", [330.0, 0.04, "square"])).is_true()
	c.step(0.01, _f("back"))
	assert_int(c.line_i).is_equal((c.shots[0]["L"] as Array).size() - 2)


func test_req_flu_014_card_advances_by_time_or_confirm() -> void:
	var c: Cinematic = _cine("c1")
	var last: int = c.shots.size() - 1
	c.cine_to(last, 0)
	c.shot_t = 0.0
	c.step(0.3, _f("confirm"))
	assert_bool(c.finished).is_false()
	c.step(0.4, _f("confirm"))
	assert_bool(c.finished).is_true()
	var d: Cinematic = _cine("c1")
	d.cine_to(last, 0)
	d.shot_t = 0.0
	var dur: float = d.shots[last].get("dur", 3.0)
	for i: int in roundi(dur / 0.05) + 2:
		d.step(0.05, _f())
	assert_bool(d.finished).is_true()


func test_req_flu_010_p_flu_03_one_line_and_end() -> void:
	var c: Cinematic = _cine("c3")
	var seen: Dictionary = {}
	var guard: int = 0
	while not c.finished and guard < 200:
		assert_bool(c.current_line().has("t")).is_true()
		seen["%d:%d" % [c.shot_i, c.line_i]] = true
		c.step(0.01, _f("confirm"))
		guard += 1
	assert_bool(c.finished).is_true()
	assert_int(seen.size()).is_equal(12)


func test_req_flu_013_skip_gives_amulet_in_truth() -> void:
	var c: Cinematic = _cine("c3")
	c.step(0.01, _f("skip"))
	assert_bool(c.finished).is_true()
	assert_bool(_run.has_amulet()).is_true()
	assert_int(_run.dove).is_equal(3)
	var r2 := RunState.new_run()
	var c1 := Cinematic.new("c1", r2, _ev)
	c1.step(0.01, _f("skip"))
	assert_bool(c1.finished).is_true()
	assert_bool(r2.has_amulet()).is_false()


func test_req_flu_016_dove_line_sings() -> void:
	var c: Cinematic = _cine("c3")
	c.step(0.01, _f())
	assert_bool(_ev.has("tone", [520.0, 0.2, "sine"])).is_true()


func test_req_flu_021_amulet_flight() -> void:
	var c: Cinematic = _cine("c3")
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	c.cine_to(p.x, p.y)
	assert_bool(c.dove_collar()).is_true()
	for i: int in 9:
		c.step(0.05, _f())
	assert_bool(c.dove_collar()).is_false()
	assert_bool(_run.has_amulet()).is_false()
	for i: int in 32:
		c.step(0.05, _f())
	assert_bool(_run.has_amulet()).is_true()
	assert_int(_run.dove).is_equal(3)
	assert_float(c.amu_flash).is_greater(0.0)
	assert_bool(_ev.has("tone", [784.0, 0.08, "sine"])).is_true()
	assert_bool(_ev.has("tone", [1318.0, 0.12, "triangle"])).is_true()


func test_req_flu_022_confirm_during_flight() -> void:
	var c: Cinematic = _cine("c3")
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	c.cine_to(p.x, p.y)
	c.step(0.5, _f())
	c.step(0.01, _f("confirm"))
	assert_bool(_run.has_amulet()).is_true()
	assert_int(c.line_i).is_equal(p.y + 1)


func test_req_flu_023_024_back_around_the_amulet() -> void:
	var c: Cinematic = _cine("c3")
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	c.cine_to(p.x, p.y - 1)
	assert_bool(_run.has_amulet()).is_false()
	assert_float(c.amu_fly).is_equal(-1.0)
	assert_bool(c.dove_collar()).is_true()
	c.cine_to(p.x, p.y + 1)
	assert_bool(_run.has_amulet()).is_true()
	assert_bool(c.dove_collar()).is_false()
	assert_int(_ev.count("tone")).is_equal(0)
	c.step(0.01, _f("back"))
	assert_int(c.line_i).is_equal(p.y)
	assert_float(c.amu_fly).is_equal(2.0)
	assert_bool(_run.has_amulet()).is_true()


## Red de seguridad para editar diálogos: los textos de Texts.CINE se pueden cambiar
## (ya no se comparan con el prototipo), pero cada línea debe seguir siendo válida.
func test_cine_dialogue_lines_are_well_formed() -> void:
	for id: String in Texts.CINE:
		for sh: Dictionary in Texts.CINE[id] as Array:
			for ln: Dictionary in sh.get("L", []) as Array:
				var where: String = "%s: %s" % [id, str(ln)]
				(
					assert_bool(Texts.WHO.has(ln.get("w", "")))
					. override_failure_message("quien habla no existe en Texts.WHO → " + where)
					. is_true()
				)
				(
					assert_bool((ln.get("t", "") as String).strip_edges().is_empty())
					. override_failure_message("línea sin texto → " + where)
					. is_false()
				)


## La verdad (c3) debe tener una sola línea "amu": true, con una línea antes y otra después
## en el mismo plano (las pruebas del amuleto avanzan y retroceden alrededor de ella).
func test_c3_has_exactly_one_amulet_line() -> void:
	var c: Cinematic = _cine("c3")
	var count: int = 0
	for sh: Dictionary in c.shots:
		for ln: Dictionary in sh.get("L", []) as Array:
			count += 1 if Cinematic.is_amu(ln) else 0
	assert_int(count).is_equal(1)
	var p: Vector2i = Cinematic.amu_line_pos(c.shots)
	assert_int(p.y).is_greater(0)
	assert_int(p.y).is_less((c.shots[p.x]["L"] as Array).size() - 1)
