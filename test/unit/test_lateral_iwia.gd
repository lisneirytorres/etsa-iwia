extends GdUnitTestSuite
## Pelea lateral con Iwia: daño, fases, furia, elección de ataques, espera, muerte y la
## señal `completada` (REQ-IWI-010 a 016, 024, 030; P-IWI-01, 04, 05).

const ESCENA: String = "res://src/nodes/lateral/pelea_iwia.tscn"
const DT: float = 1.0 / 60.0


func _pelea(run: RunState = null) -> PeleaIwia:
	var p: PeleaIwia = auto_free((load(ESCENA) as PackedScene).instantiate())
	add_child(p)
	var rng := GameRng.new()
	rng.set_seed(11)
	var r: RunState = run if run != null else RunState.new_run()
	r.crit = 0.0
	p.preparar(r, GameEvents.new(), rng, false)
	return p


## Iwia quieto y vulnerable, sin atacar.
func _quieto(p: PeleaIwia) -> void:
	p.iwia.inv = 0.0
	p.iwia.st = "idle"
	p.iwia.t = 0.0
	p.iwia.dur = 999.0


func _pasos(p: PeleaIwia, n: int) -> void:
	for i: int in n:
		p.paso(DT, InputFrame.new())


func test_invulnerable_al_empezar() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.golpear(100, 0, 0, false, true)
	assert_float(p.iwia.hp).is_equal(8000.0)
	assert_str(p.iwia.st).is_equal("roar")


func test_aturdido_recibe_13_por_dardo_de_10_y_carga_1_69() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.aturdido = 2.0
	p.iwia.golpear(10, 200, 140, false, true)
	assert_float(p.iwia.hp).is_equal(8000.0 - 13)
	assert_float(p.soplo.carga).is_equal_approx(1.69, 0.0001)
	assert_int(p.racha).is_equal(1)


func _dardo_en(p: PeleaIwia, pos: Vector2) -> void:
	var d := LateralDatos.Dardo.new()
	d.x = pos.x
	d.y = pos.y
	d.vx = 0.01
	p.etsa.dardos.append(d)


func test_dardo_en_la_cabeza_vale_1_5_y_en_el_cuerpo_1() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	_dardo_en(p, p.iwia.cabeza())
	p.paso(DT, InputFrame.new())
	assert_float(p.iwia.hp).is_equal(8000.0 - 15)
	p.racha = 0
	_dardo_en(p, p.iwia.cuerpo())
	p.paso(DT, InputFrame.new())
	assert_float(p.iwia.hp).is_equal(8000.0 - 25)


func test_fase_2_justo_al_50_por_ciento() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.hp = 4001.0
	p.iwia.golpear(10, 200, 140, false)
	assert_int(p.iwia.fase).is_equal(2)
	assert_float(p.iwia.hp).is_equal(4000.0)
	assert_str(p.iwia.st).is_equal("roar")
	assert_float(p.iwia.objetivo).is_equal(270.0)
	assert_float(p.iwia.inv).is_equal(1.6)
	assert_bool(p.dialogo_abierto()).is_true()
	assert_str(p.dlg_lineas[0]["t"] as String).is_equal(
		"¡Esas aves eran MÍAS! ¡Las devoraré otra vez!"
	)
	p.iwia.golpear(500, 200, 140, false)
	assert_float(p.iwia.hp).is_equal(4000.0)


func test_el_dialogo_de_fase_2_detiene_el_mundo_y_avanza_solo() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.hp = 4001.0
	p.iwia.golpear(10, 200, 140, false)
	var x0: float = p.etsa.x
	var f := InputFrame.new()
	f.move = Vector2(1, 0)
	p.paso(DT, f)
	assert_float(p.etsa.x).is_equal(x0)
	for i: int in 60 * 10:
		p.paso(DT, InputFrame.new())
		if not p.dialogo_abierto():
			break
	assert_bool(p.dialogo_abierto()).is_false()
	assert_str(p.aviso).is_equal(
		"¡Sigue en pie! Cuidado con el barrido, su aliento y los espíritus"
	)


func test_furia_una_vez_bajo_el_25_por_ciento_con_cadena() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.fase = 2
	p.iwia.hp = 2001.0
	p.iwia.golpear(10, 200, 140, false)
	assert_bool(p.iwia.furia).is_true()
	assert_str(p.aviso).is_equal("¡Iwia se enfurece! Ataques en cadena: mira las señales")
	var cadena: Array = []
	for i: int in 4:
		cadena.append(p.iwia.elegir_ataque())
	assert_array(cadena).is_equal(["slam", "throw", "sweep", "orbs"])
	p.iwia.inv = 0.0
	p.iwia.golpear(10, 200, 140, false)
	assert_array(p.iwia.cola).is_empty()


func test_primer_ataque_siempre_es_el_golpe() -> void:
	var p: PeleaIwia = _pelea()
	assert_str(p.iwia.elegir_ataque()).is_equal("slam")


func test_fase_1_alterna_golpe_y_rocas() -> void:
	var p: PeleaIwia = _pelea()
	var prev: String = p.iwia.elegir_ataque()
	for i: int in 200:
		var a: String = p.iwia.elegir_ataque()
		assert_bool(a in ["slam", "throw"]).is_true()
		assert_str(a).is_not_equal(prev)
		prev = a


func test_fase_2_nunca_repite_en_1000_elecciones() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.fase = 2
	var vistos: Dictionary = {}
	var prev: String = p.iwia.elegir_ataque()
	for i: int in 1000:
		var a: String = p.iwia.elegir_ataque()
		assert_str(a).is_not_equal(prev)
		vistos[a] = true
		prev = a
	assert_int(vistos.size()).is_equal(6)


func test_prepara_con_el_tiempo_de_la_tabla_por_fase() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.dur = 0.0
	p.iwia.ultimo = "throw"
	p.iwia.cola.assign(["sweep"])
	p.iwia.fase = 2
	p.paso(DT, InputFrame.new())
	assert_str(p.iwia.st).is_equal("wind")
	assert_str(p.iwia.ataque).is_equal("sweep")
	assert_float(p.iwia.dur).is_equal_approx(0.9 * 0.78, 0.0001)


func test_cada_4_ataques_en_fase_1_retrocede() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.st = "atk"
	p.iwia.ataque = "throw"
	p.iwia.dur = 0.0
	p.iwia.cuenta = 3
	p.paso(DT, InputFrame.new())
	assert_str(p.iwia.st).is_equal("idle")
	assert_float(p.iwia.objetivo).is_equal(270.0)
	assert_float(p.iwia.dur).is_equal_approx(1.15 + 0.7, 0.0001)
	var textos: Array[String] = []
	for f: LateralDatos.Flotante in p.efectos.flos:
		textos.append(f.s)
	assert_array(textos).contains(["Iwia retrocede"])
	_pasos(p, 60)
	assert_float(p.iwia.pos).is_equal_approx(270.0, 0.5)


func test_muere_se_hunde_y_completada_a_los_3_s_una_vez() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	var veces: Array[int] = [0]
	p.completada.connect(func() -> void: veces[0] += 1)
	p.iwia.hp = 5.0
	p.iwia.golpear(10, 200, 140, false)
	assert_str(p.iwia.st).is_equal("dead")
	assert_float(p.iwia.hp).is_equal(0.0)
	_pasos(p, 170)
	assert_int(veces[0]).is_equal(0)
	_pasos(p, 30)
	assert_int(veces[0]).is_equal(1)
	_pasos(p, 60)
	assert_int(veces[0]).is_equal(1)
	p.iwia.golpear(10, 200, 140, false)
	assert_float(p.iwia.hp).is_equal(0.0)
