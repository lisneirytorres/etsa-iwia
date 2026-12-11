extends GdUnitTestSuite
## Pelea lateral con Iwia: física de Etsa (REQ-IWI-003 a 006, P-IWI-02). Iwia queda
## aturdido para que sus ataques no estorben.

const ESCENA: String = "res://src/nodes/lateral/pelea_iwia.tscn"
const DT: float = 1.0 / 60.0
const GR: float = 160.0
## x sin plataforma encima (entre la de 14-72 y la de 84-142).
const X_LIBRE: float = 78.0


func _pelea(run: RunState = null) -> PeleaIwia:
	var p: PeleaIwia = auto_free((load(ESCENA) as PackedScene).instantiate())
	add_child(p)
	var rng := GameRng.new()
	rng.set_seed(7)
	p.preparar(run if run != null else RunState.new_run(), GameEvents.new(), rng, false)
	p.iwia.aturdido = 999.0
	return p


func _f(mx: float = 0.0, salto: bool = false) -> InputFrame:
	var f := InputFrame.new()
	f.move = Vector2(mx, 0)
	f.jump = salto
	return f


func _pasos(p: PeleaIwia, n: int, f: InputFrame = null) -> void:
	for i: int in n:
		p.paso(DT, f if f != null else _f())


func test_estado_inicial_y_ganchos() -> void:
	var p: PeleaIwia = _pelea()
	var e: Dictionary = p.estado()
	for k: String in ["iw_hp", "iw_max", "fase", "ataque", "etsa_x", "etsa_y", "en_suelo"]:
		assert_bool(e.has(k)).is_true()
	assert_float(e["etsa_x"] as float).is_equal(50.0)
	assert_float(e["etsa_y"] as float).is_equal(GR)
	assert_bool(e["en_suelo"] as bool).is_true()
	assert_float(e["iw_hp"] as float).is_equal(8000.0)
	assert_str(p.aviso).is_equal("¡Salta las ondas (W/Espacio) y dispara a la cabeza!")


func test_corre_92_px_en_un_segundo() -> void:
	var p: PeleaIwia = _pelea()
	_pasos(p, 60, _f(1))
	assert_float(p.etsa.x).is_equal_approx(142.0, 0.01)


func test_salto_sube_unos_46_px_y_vuelve_al_suelo() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.x = X_LIBRE
	p.paso(DT, _f(0, true))
	assert_bool(p.etsa.gr).is_false()
	var tope: float = GR
	for i: int in 60:
		p.paso(DT, _f())
		tope = minf(tope, p.etsa.y)
	assert_float(GR - tope).is_between(43.0, 48.0)
	assert_float(p.etsa.y).is_equal(GR)
	assert_bool(p.etsa.gr).is_true()


func test_nunca_atraviesa_el_suelo() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.x = X_LIBRE
	p.etsa.y = 0.0
	p.etsa.gr = false
	for i: int in 120:
		p.paso(DT, _f())
		assert_float(p.etsa.y).is_less_equal(GR)
	assert_float(p.etsa.y).is_equal(GR)


func test_x_queda_entre_10_y_pie_menos_50() -> void:
	var p: PeleaIwia = _pelea()
	_pasos(p, 120, _f(-1))
	assert_float(p.etsa.x).is_equal(10.0)
	for i: int in 240:
		p.paso(DT, _f(1))
		assert_float(p.etsa.x).is_less_equal(p.iwia.pie() - 50)


## Etsa parada en la orilla derecha de la plataforma (84, 102, 58).
func _en_orilla(p: PeleaIwia) -> void:
	p.etsa.x = 144.0
	p.etsa.y = 102.0
	p.etsa.gr = true
	p.etsa.vy = 0.0
	p.paso(DT, _f())
	assert_float(p.etsa.y).is_equal(102.0)


func _salir_de_la_orilla(p: PeleaIwia) -> void:
	for i: int in 30:
		p.paso(DT, _f(1))
		if not p.etsa.gr:
			return
	fail("no salió de la plataforma")


func test_coyote_permite_saltar_justo_despues_de_caer() -> void:
	var p: PeleaIwia = _pelea()
	_en_orilla(p)
	_salir_de_la_orilla(p)
	p.paso(DT, _f(0))
	p.paso(DT, _f(0, true))
	assert_float(p.etsa.vy).is_less(-200.0)


func test_sin_coyote_tras_0_15_s_no_salta() -> void:
	var p: PeleaIwia = _pelea()
	_en_orilla(p)
	_salir_de_la_orilla(p)
	_pasos(p, 9)
	p.paso(DT, _f(0, true))
	assert_float(p.etsa.vy).is_greater(0.0)


func test_bufer_de_salto_salta_al_aterrizar() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.y = GR - 6
	p.etsa.vy = 120.0
	p.etsa.gr = false
	p.paso(DT, _f(0, true))
	var min_vy: float = 999.0
	for i: int in 8:
		p.paso(DT, _f())
		min_vy = minf(min_vy, p.etsa.vy)
	assert_float(min_vy).is_less(-200.0)
	assert_float(p.etsa.y).is_less(GR)


func test_bufer_vence_a_los_0_12_s() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.x = X_LIBRE
	p.etsa.y = GR - 60
	p.etsa.vy = 0.0
	p.etsa.gr = false
	p.paso(DT, _f(0, true))
	_pasos(p, 40)
	assert_float(p.etsa.y).is_equal(GR)
	assert_float(p.etsa.vy).is_equal(0.0)


func test_plataforma_de_un_sentido_se_cruza_desde_abajo_y_sostiene() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.x = 40.0
	p.paso(DT, _f(0, true))
	var paso_por_encima: bool = false
	for i: int in 60:
		p.paso(DT, _f())
		paso_por_encima = paso_por_encima or p.etsa.y < 128.0
	assert_bool(paso_por_encima).is_true()
	assert_float(p.etsa.y).is_equal(128.0)
	assert_bool(p.etsa.gr).is_true()


func test_mantener_abajo_atraviesa_la_plataforma() -> void:
	var p: PeleaIwia = _pelea()
	_en_orilla(p)
	p.etsa.x = 110.0
	var f := _f()
	f.down = true
	_pasos(p, 40, f)
	assert_float(p.etsa.y).is_equal(GR)


func test_dash_con_ermitano_avanza_unos_42_px_e_invulnerable() -> void:
	var run := RunState.new_run()
	run.grant_bird("ermitano")
	var p: PeleaIwia = _pelea(run)
	var x0: float = p.etsa.x
	var f := _f()
	f.dash_shift = true
	p.paso(DT, f)
	assert_float(p.etsa.inv).is_greater(0.0)
	_pasos(p, 9)
	assert_float(p.etsa.x - x0).is_between(38.0, 47.0)


func test_sin_ermitano_no_hay_dash_y_espacio_no_es_dash() -> void:
	var p: PeleaIwia = _pelea()
	var f := _f()
	f.dash_shift = true
	f.dash = true
	p.paso(DT, f)
	assert_float(p.etsa.dash).is_less_equal(0.0)
	assert_float(p.etsa.x).is_equal(50.0)


func test_apuntado_con_teclado_derecha_y_algo_arriba() -> void:
	var p: PeleaIwia = _pelea()
	assert_vector(p.apuntar()).is_equal(Vector2(0.97, -0.24))
	var f := _f()
	f.attack = true
	p.paso(DT, f)
	assert_int(p.etsa.dardos.size()).is_equal(1)
	assert_float(p.etsa.dardos[0].vx).is_greater(0.0)
	assert_float(p.etsa.dardos[0].vy).is_less(0.0)


func test_recarga_primer_dardo_a_los_0_8_s_y_c_llena() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.ammo = 1
	var f := _f()
	f.attack = true
	p.paso(DT, f)
	assert_int(p.etsa.ammo).is_equal(0)
	_pasos(p, 45)
	assert_int(p.etsa.ammo).is_equal(0)
	_pasos(p, 6)
	assert_int(p.etsa.ammo).is_equal(1)
	p.paso(DT, InputFrame.new(true))
	assert_int(p.etsa.ammo).is_equal(p.run.ammo_max)
