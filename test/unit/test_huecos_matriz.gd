extends GdUnitTestSuite
## Los últimos requisitos sin prueba de la matriz de la fase final: dones al terminar la
## etapa, registro del reparto, dibujo de la salida, barra del mini jefe, espineros entre
## subregiones, estrellas de Iwia aturdido y barra de Iwia.
## REQ-AVE-023, REQ-NIV-004, REQ-NIV-017, REQ-MJF-014, REQ-MEG-006, REQ-IWI-029, REQ-IWI-032.

const DT: float = 1.0 / 60.0
const ESCENA_PELEA: String = "res://src/nodes/lateral/pelea_iwia.tscn"
const ORO: Color = Color("#ffd21a")

var _rng := GameRng.new()
var _ev: GameEvents


func _indice(id: String) -> int:
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			return k
	return -1


func _nivel(id: String, run: RunState = null) -> Nivel:
	var i: int = _indice(id)
	_rng.set_seed(13)
	_ev = GameEvents.new()
	var n: Nivel = Nivel.crear(i, run if run != null else GameFlow.preset(i), _ev, _rng, false)
	add_child(n)
	auto_free(n)
	n.etsa.escudo_plumas = 0
	return n


func _pelea() -> PeleaIwia:
	var p: PeleaIwia = auto_free((load(ESCENA_PELEA) as PackedScene).instantiate())
	add_child(p)
	_rng.set_seed(11)
	p.preparar(RunState.new_run(), GameEvents.new(), _rng, false)
	return p


func _rects(g: RecordingGfx, c: Color) -> Array[Dictionary]:
	return g.of("rect").filter(func(d: Dictionary) -> bool: return d["color"] == c)


func _tono(f: float) -> bool:
	for e: Array in _ev.log:
		if e[0] == "tone" and is_equal_approx((e[1] as Array)[0] as float, f):
			return true
	return false


func test_dones_al_terminar_la_etapa() -> void:
	var run: RunState = GameFlow.preset(_indice("b1"))
	var n: Nivel = _nivel("b1", run)
	var hecho: Array[bool] = [false]
	n.completada.connect(func() -> void: hecho[0] = true)
	n._al_salir()
	assert_bool(hecho[0]).is_true()
	var camp := Camp.new(GameEvents.new())
	camp.open(_indice("b1"), run)
	assert_array(camp.new_birds).contains_exactly(["mirlo", "guacamayo"])
	assert_bool(run.has_bird("mirlo") and run.has_bird("guacamayo")).is_true()
	# Desde el Nivel 2 Etsa tiene el escudo del guacamayo.
	var n2: Nivel = Nivel.crear(_indice("b2"), run, GameEvents.new(), _rng, false)
	add_child(n2)
	auto_free(n2)
	assert_int(n2.etsa.escudo_plumas).is_greater(0)


func test_registro_del_reparto() -> void:
	var n: Nivel = _nivel("b1")
	assert_str(n.registro[0]).is_equal(
		"Ok, este nivel tiene 12 enemigos, los ubico de acuerdo a esto"
	)
	var lineas: PackedStringArray = n.registro[1].split("\n")
	assert_str(lineas[0]).is_equal("[Amazonía Baja · Nivel 1] cantidad_enemigos.nivel1 = 12")
	assert_int(lineas.size()).is_equal(n.plan.size() + 1)
	var total: int = 0
	for k: int in range(1, lineas.size()):
		assert_str(lineas[k]).starts_with("- ")
		var cuenta: String = lineas[k].split(": ")[1].split(" ")[0]
		total += cuenta.to_int()
	assert_int(total).is_equal(12)
	var emb: Array = Array(lineas).filter(
		func(l: String) -> bool:
			return l.ends_with("(salen al entrar y las espinas cierran la sala)")
	)
	assert_array(emb).is_not_empty()


func test_registro_del_mini_jefe() -> void:
	var n: Nivel = _nivel("mini")
	assert_str(n.registro[1]).contains(
		"- Emboscado de corteza (mini jefe): 1, arriba al centro de la arena"
	)


func test_dibujo_de_la_salida() -> void:
	var n: Nivel = _nivel("b1")
	var g := RecordingGfx.new()
	g.begin()
	n.salida.dibujar(g)
	var ovalo: Dictionary = g.of("ell")[0]
	assert_vector(ovalo["size"] as Vector2).is_equal(Vector2(14, 7))
	var c: Color = ovalo["color"]
	assert_float(c.a).is_between(0.15 - 0.001, 0.35 + 0.001)
	assert_bool(c.is_equal_approx(Color(1, 220 / 255.0, 120 / 255.0, c.a))).is_true()
	assert_bool(g.of("stroke")[0]["color"] == ORO).is_true()
	assert_bool(g.has_text("Salida")).is_true()


func test_llegar_a_la_salida_abierta_suena_y_termina() -> void:
	var n: Nivel = _nivel("b1")
	var hecho: Array[bool] = [false]
	n.completada.connect(func() -> void: hecho[0] = true)
	n.etsa.global_position = n.salida.global_position + Vector2(20, 0)
	n._teclas(InputFrame.new())
	assert_bool(hecho[0]).is_false()
	n._abrir_salida(0.0)
	n.etsa.global_position = n.salida.global_position + Vector2(10, 0)
	n._teclas(InputFrame.new())
	assert_bool(hecho[0]).is_true()
	assert_bool(_tono(523.0) and _tono(784.0)).is_true()


func test_salida_del_mini_jefe_espera_la_jaula() -> void:
	var n: Nivel = _nivel("mini")
	for e: EnemigoBody in n.enemigos():
		e.recibir_golpe(99999.0, Vector2.ZERO, "b")
	for k: int in 30:
		n.paso(DT, InputFrame.new())
	assert_bool(n.jefe_muerto).is_true()
	assert_bool(n.salida.abierta).is_false()
	n._abrir_jaula()
	assert_bool(n.salida.abierta).is_true()


func test_barra_del_mini_jefe() -> void:
	var n: Nivel = _nivel("mini")
	var jefe: EnemigoBody = null
	for e: EnemigoBody in n.enemigos():
		if e.datos.kind == "jaguar":
			jefe = e
	assert_float(jefe.datos.max_hp).is_equal(1500.0)
	jefe.datos.hp = 750.0
	var g := RecordingGfx.new()
	g.begin()
	NivelHud._arriba(g, n)
	var fondo: Array[Dictionary] = _rects(g, Color("#200606"))
	assert_vector(fondo[0]["at"] as Vector2).is_equal(Vector2(64, 9))
	assert_vector(fondo[0]["size"] as Vector2).is_equal(Vector2(192, 4))
	var roja: Array[Dictionary] = _rects(g, Color("#a01818"))
	assert_vector(roja[0]["size"] as Vector2).is_equal(Vector2(96, 4))
	assert_bool(g.has_text("EMBOSCADO DE CORTEZA")).is_true()
	jefe.datos.dead = true
	jefe.datos.hp = 0.0
	g.begin()
	for e: EnemigoBody in n.enemigos():
		if e.datos.kind == "jaguar":
			e.queue_free()
	await get_tree().process_frame
	NivelHud._arriba(g, n)
	assert_bool(g.has_text("EMBOSCADO DE CORTEZA")).is_false()


func test_espineros_entre_subregiones() -> void:
	var n: Nivel = _nivel("a2")
	var w: int = n.mapa.width
	var h: int = n.mapa.height
	var con_tierra := Vector2i(-1, -1)
	var sin_tierra := Vector2i(-1, -1)
	var zona_con: int = -1
	var zona_sin: int = -1
	for y: int in range(2, h - 2):
		for x: int in range(2, w - 2):
			if n.mapa.tile(x, y) == 19:
				continue
			var hay: bool = false
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					hay = hay or n.mapa.tile(x + dx, y + dy) == 19
			var z: int = MapaTexto.zona_de(x, y, w, h)
			if z < 0:
				continue
			if hay and con_tierra.x < 0:
				con_tierra = Vector2i(x, y)
				zona_con = z
			if not hay and sin_tierra.x < 0 and z == zona_con:
				sin_tierra = Vector2i(x, y)
				zona_sin = z
	assert_int(con_tierra.x).is_greater(-1)
	assert_int(sin_tierra.x).is_greater(-1)
	var e := Enemy.new()
	e.zone = zona_con
	n.etsa.global_position = MapaTexto.centro(con_tierra)
	assert_int(n.puede_disparar(e)).is_equal(1)
	e.zone = (zona_con + 2) % 4
	assert_int(n.puede_disparar(e)).is_equal(0)
	e.zone = (zona_con + 1) % 4
	assert_int(n.puede_disparar(e)).is_equal(2)
	n.etsa.global_position = MapaTexto.centro(sin_tierra)
	e.zone = (zona_sin + 1) % 4
	assert_int(n.puede_disparar(e)).is_equal(0)
	e.zone = -1
	assert_int(n.puede_disparar(e)).is_equal(1)


func _estrellas(p: PeleaIwia) -> int:
	var g := RecordingGfx.new()
	p.iwia._g = g
	p.iwia._draw()
	return (
		g
		. of("rect")
		. filter(
			func(d: Dictionary) -> bool: return d["color"] == ORO and d["size"] == Vector2(2, 2)
		)
		. size()
	)


func test_iwia_aturdido_tiene_estrellas_3_s() -> void:
	var p: PeleaIwia = _pelea()
	assert_int(_estrellas(p)).is_equal(0)
	p.iwia.aturdir(3.0)
	assert_int(_estrellas(p)).is_equal(4)
	for k: int in 170:
		p.paso(DT, InputFrame.new())
	assert_int(_estrellas(p)).is_equal(4)
	for k: int in 20:
		p.paso(DT, InputFrame.new())
	assert_int(_estrellas(p)).is_equal(0)


func _barra(p: PeleaIwia) -> RecordingGfx:
	var g := RecordingGfx.new()
	g.begin()
	p.hud._barra_iwia(g)
	return g


func test_barra_de_iwia_fase_1() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.hp = p.iwia.hp_max * 0.75
	var g: RecordingGfx = _barra(p)
	var roja: Array[Dictionary] = _rects(g, Color("#a01818"))
	assert_vector(roja[0]["at"] as Vector2).is_equal(Vector2(48, 10))
	assert_vector(roja[0]["size"] as Vector2).is_equal(Vector2(112, 4))
	assert_bool(g.has_text("IWIA")).is_true()


func test_barra_de_iwia_fase_2_se_llena_en_1_2_s() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.fase = 2
	p.iwia.hp = p.iwia.hp_max * 0.5
	p.iwia.barra2_t = 0.6
	var g: RecordingGfx = _barra(p)
	var morada: Array[Dictionary] = _rects(g, Color("#c02ad8"))
	assert_float((morada[0]["size"] as Vector2).x).is_equal_approx(112.0, 1.0)
	assert_array(_rects(g, Color("#f0a0ff"))).is_not_empty()
	var bordes: int = 0
	for k: int in 4:
		p.s_t = k / 24.0
		g = _barra(p)
		if not _rects(g, Color.WHITE).is_empty():
			bordes += 1
	assert_int(bordes).is_between(1, 3)
	p.iwia.barra2_t = 0.0
	g = _barra(p)
	assert_vector(_rects(g, Color("#c02ad8"))[0]["size"] as Vector2).is_equal(Vector2(224, 4))
	assert_array(_rects(g, Color.WHITE)).is_empty()
	assert_array(_rects(g, Color("#5a1030"))).is_not_empty()
