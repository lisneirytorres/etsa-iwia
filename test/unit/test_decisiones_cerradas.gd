extends GdUnitTestSuite
## Decisiones de Luis cerradas el 2026-12-11 (pendientes 05 a 11): "Elegir sección" de
## depuración, título de release, pie de los códices, reposo del mouse, paso 6 del tutorial
## e inicio limpio de etapa con la subida pendiente.
## REQ-FLU-003, REQ-FLU-025, REQ-UI-016, REQ-UI-023, REQ-CTL-003, REQ-CTL-004,
## REQ-TUT-016, REQ-TUT-017, REQ-FLU-009.

const DT: float = 1.0 / 60.0

var _rng := GameRng.new()
var _ev: GameEvents


func _indice(id: String) -> int:
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			return k
	return -1


func _flujo(release: bool = false) -> GameFlow:
	_ev = GameEvents.new()
	_rng.set_seed(5)
	var flow := GameFlow.new(_ev, _rng, release)
	flow.run = RunState.new_run()
	return flow


func _toca(r: Rect2, g: RecordingGfx, c: Color) -> bool:
	for d: Dictionary in g.of("rect"):
		if d["color"] == c and Rect2(d["at"] as Vector2, d["size"] as Vector2) == r:
			return true
	return false


func test_elegir_seccion_de_depuracion() -> void:
	var flow: GameFlow = _flujo()
	flow.scene = "select"
	flow.menu_sel = 2
	var g := RecordingGfx.new()
	g.begin()
	var btns: Array[Dictionary] = MenuView.draw_select(g, flow, false)
	assert_bool(_toca(Rect2(0, 0, 320, 180), g, Color("#0e0a08"))).is_true()
	assert_bool(g.has_text("Elegir sección")).is_true()
	assert_int(btns.size()).is_equal(13)
	assert_bool(g.has_text(Stages.LIST[0]["n"] as String)).is_true()
	assert_bool(g.has_text(Stages.LIST[12]["n"] as String)).is_true()
	var franja := Color(181 / 255.0, 32 / 255.0, 28 / 255.0, 0.4)
	assert_bool(_toca(Rect2(10, 20 + 2 * 11 - 1, 300, 11), g, franja)).is_true()
	(
		assert_bool(g.has_text("Enter: jugar desde ahí (con progreso simulado) · Esc: volver"))
		. is_true()
	)
	g.begin()
	MenuView.draw_select(g, flow, true)
	assert_bool(g.has_text("Toca una sección para jugarla (con progreso simulado)")).is_true()
	# ↑ desde la primera da la vuelta a la última; Esc vuelve con la opción del equipo marcada.
	flow.menu_sel = 0
	var f := InputFrame.new()
	f.menu_up = true
	flow.update(DT, f)
	assert_int(flow.menu_sel).is_equal(12)
	f = InputFrame.new()
	f.escape = true
	flow.update(DT, f)
	assert_str(flow.scene).is_equal("title")
	assert_str(flow.title_options()[flow.menu_sel]).is_equal("Elegir sección (para el equipo)")


func test_elegir_la_pelea_con_iwia_la_empieza() -> void:
	var flow: GameFlow = _flujo()
	flow.scene = "select"
	var i: int = _indice("boss")
	if i < 0:
		for k: int in Stages.LIST.size():
			if Stages.LIST[k]["k"] == "boss":
				i = k
	flow.menu_sel = i
	var f := InputFrame.new()
	f.enter = true
	flow.update(DT, f)
	assert_str(flow.scene).is_equal("side")
	assert_int(flow.stage_index).is_equal(i)


func test_titulo_del_build_de_release() -> void:
	var flow: GameFlow = _flujo(true)
	assert_array(flow.title_options()).contains_exactly(
		["Jugar", "Controles", "Leyenda e invención"]
	)
	var g := RecordingGfx.new()
	g.begin()
	MenuView.draw_title(g, 1, flow, false)
	assert_bool(g.has_text("Elegir sección (para el equipo)")).is_false()
	var marco: bool = false
	for d: Dictionary in g.calls:
		marco = marco or (d["at"] as Vector2).is_equal_approx(Vector2(78, 76))
	assert_bool(marco).is_true()
	# La navegación recorre solo las 3 opciones.
	var f := InputFrame.new()
	f.menu_up = true
	flow.update(DT, f)
	assert_int(flow.menu_sel).is_equal(2)
	# Si se llegara a "Elegir sección" en release, vuelve al título.
	flow.scene = "select"
	flow.update(DT, InputFrame.new())
	assert_str(flow.scene).is_equal("title")


func test_pie_del_codice_segun_su_clave() -> void:
	for k: String in ["corteza", "cueva", "cascada", "aves"]:
		assert_str(OverlayView.pie_codice(k)).is_equal("Creado para el juego.")
	for k: String in ["tantar", "nanki", "flechas", "chonta", "tzantza", "paloma"]:
		assert_str(OverlayView.pie_codice(k)).is_equal("Basado en relatos de la tradición shuar.")


func test_pie_del_codice_en_cualquier_etapa() -> void:
	for id: String in ["b1", "a1"]:
		var flow: GameFlow = _flujo()
		flow.stage_index = _indice(id)
		flow.overlay = "codex"
		for k: String in ["corteza", "nanki"]:
			flow.codex_k = k
			var g := RecordingGfx.new()
			g.begin()
			OverlayView.draw(g, flow, false)
			assert_bool(g.has_text(OverlayView.pie_codice(k))).is_true()
			(
				assert_bool(
					g.has_text("Fuente: material del equipo. Verifícalo con fuentes shuar.")
				)
				. is_false()
			)


func test_el_mouse_quieto_2_s_vuelve_a_la_punteria_automatica() -> void:
	var router := InputRouter.new()
	router.mouse_motion(Vector2(300, 90))
	var f: InputFrame
	for k: int in 114:
		f = router.build_frame(DT)
	assert_float(f.mouse_used).is_greater(0.0)
	for k: int in 8:
		f = router.build_frame(DT)
	assert_float(f.mouse_used).is_less_equal(0.0)
	# Con Etsa en movimiento también vence el reposo.
	router.mouse_motion(Vector2(300, 90))
	router.key_event("KeyD", true, false)
	for k: int in 122:
		f = router.build_frame(DT)
	assert_float(f.mouse_used).is_less_equal(0.0)


func test_punteria_automatica_y_vuelta_al_cursor() -> void:
	var i: int = _indice("b1")
	var n: Nivel = Nivel.crear(i, GameFlow.preset(i), GameEvents.new(), _rng, false)
	add_child(n)
	auto_free(n)
	for e: EnemigoBody in n.enemigos():
		e.global_position = n.etsa.global_position + Vector2(2000, 2000)
	n.etsa.facing = Vector2.RIGHT
	n.etsa.entrada = InputFrame.new()
	assert_vector(n.etsa.apuntar()).is_equal(Vector2.RIGHT)
	var sombra: EnemigoBody = n.enemigos()[0]
	sombra.global_position = n.etsa.global_position + Vector2(-100, 0)
	assert_float(n.etsa.apuntar().x).is_less(-0.9)
	# Al volver a mover el mouse, apunta al cursor (a la derecha de Etsa en pantalla).
	var f := InputFrame.new()
	f.mouse_used = 2.0
	var xf: Transform2D = n.etsa.get_canvas_transform()
	f.mouse_pos = xf * (n.etsa.global_position + Vector2(80, -10))
	n.etsa.entrada = f
	assert_float(n.etsa.apuntar().x).is_greater(0.9)


func test_paso_6_sin_comer_llena_la_vida_al_entrar_al_nivel_1() -> void:
	var flow: GameFlow = _flujo()
	flow.run.hp = 70.0
	flow.run.flags.append("tutFull")
	flow.go_stage(_indice("b1"))
	assert_float(flow.run.hp).is_equal(flow.run.max_hp)
	assert_bool(flow.run.flags.has("tutFull")).is_false()


func test_inicio_limpio_de_etapa() -> void:
	var flow: GameFlow = _flujo()
	flow.overlay = "pause"
	flow.codex_q.append("nanki")
	flow.progression.pending = 1
	flow.go_stage(_indice("b2"))
	assert_str(flow.overlay).is_equal("")
	assert_object(flow.dialog).is_null()
	assert_array(flow.codex_q).is_empty()
	assert_int(flow.progression.pending).is_equal(1)


func test_subida_pendiente_se_elige_al_entrar_al_campamento() -> void:
	var flow: GameFlow = _flujo()
	flow.progression.pending = 1
	flow.camp.open(_indice("b1"), flow.run)
	flow.scene = "camp"
	flow.update(DT, InputFrame.new())
	assert_str(flow.overlay).is_equal("lvlup")
	assert_int(flow.progression.options.size()).is_greater(0)
	var f := InputFrame.new()
	f.digit = 1
	flow.update(DT, f)
	assert_str(flow.overlay).is_equal("")
	assert_int(flow.progression.pending).is_equal(0)
	assert_str(flow.scene).is_equal("camp")


func test_subida_pendiente_sin_campamento_antes_del_combate() -> void:
	var flow: GameFlow = _flujo()
	flow.progression.pending = 1
	flow.go_stage(_indice("b2"))
	var juega: bool = flow.update(DT, InputFrame.new())
	assert_bool(juega).is_false()
	assert_str(flow.overlay).is_equal("lvlup")
