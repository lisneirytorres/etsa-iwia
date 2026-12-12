extends GdUnitTestSuite
## Movimiento y pantallas de la fase final con el bucle de física del motor: dash, espinas
## del suelo, troncos bajos, indicador de racha y créditos.
## REQ-JUG-019 a 021; REQ-UI-024; REQ-FLU-028 y 029; REQ-TEC-037.

var _rng := GameRng.new()


func _nivel(id: String) -> Nivel:
	var i: int = -1
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			i = k
	_rng.set_seed(5)
	var run: RunState = GameFlow.preset(i)
	for sp: String in ["vencejo", "hoacin"]:
		run.birds.erase(sp)
	run.grant_bird("ermitano")
	var n: Nivel = Nivel.crear(i, run, GameEvents.new(), _rng, false)
	add_child(n)
	auto_free(n)
	for e: EnemigoBody in n.enemigos():
		e.morir()
	n.etsa.escudo_plumas = 0
	n.etsa.entrada = InputFrame.new()
	return n


func _fisica(seg: float) -> void:
	for k: int in roundi(seg * 60):
		await get_tree().physics_frame


func _libre(n: Nivel, c: Vector2i) -> bool:
	return n.mapa.tile(c.x, c.y) in [0, 1, 2, 5, 7]


func test_dash_avanza_40_px_y_espera() -> void:
	var n: Nivel = _nivel("b1")
	var c: Vector2i = Vector2i(-1, -1)
	for y: int in n.mapa.height:
		for x: int in n.mapa.width - 4:
			if (
				c.x < 0
				and range(0, 4).all(func(k: int) -> bool: return _libre(n, Vector2i(x + k, y)))
			):
				c = Vector2i(x, y)
	n.etsa.global_position = MapaTexto.centro(c)
	await _fisica(0.1)
	var x0: float = n.etsa.global_position.x
	n.etsa.empezar_dash(Vector2.RIGHT)
	await _fisica(0.3)
	assert_float(n.etsa.global_position.x - x0).is_between(36.0, 48.0)
	assert_float(n.etsa.dash_espera()).is_equal_approx(0.595, 0.001)


func test_espinas_del_suelo_frenan_al_75() -> void:
	var n: Nivel = _nivel("a1")
	var c: Vector2i = Vector2i(-1, -1)
	for y: int in n.mapa.height:
		for x: int in n.mapa.width:
			if c.x < 0 and n.mapa.tile(x, y) == 20:
				c = Vector2i(x, y)
	n.etsa.global_position = MapaTexto.centro(c)
	n.etsa.inv = 99.0
	await _fisica(0.05)
	assert_float(n.etsa.multiplicador_terreno()).is_equal(0.75)
	assert_float(Player.BASE_SPEED * n.etsa.multiplicador_terreno()).is_equal(54.0)


func test_dash_atraviesa_un_tronco_bajo() -> void:
	var n: Nivel = _nivel("b3")
	var c: Vector2i = Vector2i(-1, -1)
	for y: int in n.mapa.height:
		for x: int in range(3, n.mapa.width - 3):
			var ok: bool = (
				n.mapa.tile(x, y) == 21
				and _libre(n, Vector2i(x - 2, y))
				and _libre(n, Vector2i(x - 1, y))
				and _libre(n, Vector2i(x + 1, y))
				and _libre(n, Vector2i(x + 2, y))
			)
			if c.x < 0 and ok:
				c = Vector2i(x, y)
	assert_int(c.x).override_failure_message("sin tronco bajo libre a los lados").is_greater(0)
	n.etsa.global_position = MapaTexto.centro(c - Vector2i(1, 0)) - Vector2(4, 0)
	n.etsa.inv = 99.0
	await _fisica(0.1)
	n.etsa.empezar_dash(Vector2.RIGHT)
	await _fisica(0.4)
	assert_int(n.casilla_en(n.etsa.global_position)).is_not_equal(21)
	assert_float(n.etsa.global_position.x).is_greater(MapaTexto.centro(c).x)


func test_indicador_de_racha() -> void:
	var n: Nivel = _nivel("b1")
	n.run.crit = 0.05
	n.etsa.racha_sube()
	n.etsa.racha_sube()
	var g := RecordingGfx.new()
	g.begin()
	var flow := GameFlow.new(n.ev, _rng, false)
	flow.run = n.run
	flow.scene = "top"
	NivelHud.draw(g, n, flow, false, Vector2.ZERO, 0.0)
	assert_bool(g.has_text("Racha 2 · crít 11%")).is_true()


func test_creditos_textos_y_salida() -> void:
	var flow := GameFlow.new(GameEvents.new(), _rng, false)
	flow.scene = "credits"
	flow.s_t = 60.0
	var g := RecordingGfx.new()
	g.begin()
	MenuView.draw_credits(g, 1, flow, false)
	var fin: bool = false
	for t: String in g.texts:
		fin = fin or t.begins_with("Tu tiempo: ")
	assert_bool(fin).is_true()
	assert_bool(Texts.CREDITS.has("Gracias por jugar")).is_true()
	flow.s_t = 1.0
	var f := InputFrame.new()
	f.click = true
	flow.update(1.0 / 60.0, f)
	assert_str(flow.scene).is_equal("credits")
	f = InputFrame.new()
	f.enter = true
	flow.update(1.0 / 60.0, f)
	assert_str(flow.scene).is_equal("title")
	assert_int(flow.menu_sel).is_equal(0)


func test_pasos_sobre_hojas_cada_0_3_s() -> void:
	var n: Nivel = _nivel("b1")
	n.etsa.global_position = MapaTexto.centro(Vector2i(3, 8))
	n.etsa.inv = 99.0
	var f := InputFrame.new()
	f.move = Vector2.DOWN
	n.etsa.entrada = f
	var antes: int = n.etsa.pasos_sonados
	await _fisica(3.0)
	assert_int(n.etsa.pasos_sonados - antes).is_between(9, 11)
	n.etsa.entrada = InputFrame.new()
	await _fisica(0.1)
	antes = n.etsa.pasos_sonados
	n.etsa.empezar_dash(Vector2.RIGHT)
	await _fisica(0.15)
	assert_int(n.etsa.pasos_sonados).is_equal(antes)
