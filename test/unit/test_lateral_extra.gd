extends GdUnitTestSuite
## Pelea lateral con Iwia: inicio, puntería con teclado, Nanki, recarga sola, contacto,
## aviso del barrido, HUD del Soplo del Sol y duración del aviso de inicio.
## REQ-IWI-001, 007, 008, 009, 017, 025, 033 y 034.

const ESCENA: String = "res://src/nodes/lateral/pelea_iwia.tscn"
const DT: float = 1.0 / 60.0
const GR: float = LateralDatos.GR


func _pelea() -> PeleaIwia:
	var p: PeleaIwia = auto_free((load(ESCENA) as PackedScene).instantiate())
	add_child(p)
	var rng := GameRng.new()
	rng.set_seed(11)
	var r: RunState = RunState.new_run()
	r.crit = 0.0
	p.preparar(r, GameEvents.new(), rng, false)
	return p


func test_inicio_de_la_pelea() -> void:
	var p: PeleaIwia = _pelea()
	assert_float(p.etsa.x).is_equal(50.0)
	assert_float(p.etsa.y).is_equal(GR)
	assert_bool(p.etsa.gr).is_true()
	assert_float(p.etsa.fx).is_equal(1.0)
	assert_int(p.etsa.ammo).is_equal(p.run.ammo_max)
	assert_float(p.etsa.sta).is_equal(100.0)
	assert_str(p.iwia.st).is_equal("roar")
	assert_str(p.aviso).is_equal("¡Salta las ondas (W/Espacio) y dispara a la cabeza!")


func test_aviso_de_inicio_dura_3_5_s() -> void:
	var p: PeleaIwia = _pelea()
	for k: int in 180:
		p.paso(DT, InputFrame.new())
	assert_float(p.aviso_t).is_greater(0.0)
	for k: int in 40:
		p.paso(DT, InputFrame.new())
	assert_float(p.aviso_t).is_less_equal(0.0)


func test_con_teclado_apunta_adelante_y_un_poco_arriba() -> void:
	var p: PeleaIwia = _pelea()
	var a: Vector2 = p.apuntar()
	assert_float(a.x).is_greater(0.9)
	assert_float(a.y).is_between(-0.3, -0.1)
	p.etsa.fx = -1.0
	assert_float(p.apuntar().x).is_less(-0.9)


func test_nanki_pegada_a_iwia_hiere_y_rompe_rocas() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.inv = 0.0
	p.iwia.st = "idle"
	p.etsa.x = p.iwia.pie() - 70
	p.etsa.wpn = 1
	var roca := LateralDatos.Roca.new()
	roca.x = p.etsa.x + 10
	roca.y = p.etsa.y - 16
	p.peligros.rocks.append(roca)
	var hp: float = p.iwia.hp
	p.etsa.atacar()
	assert_float(p.iwia.hp).is_less(hp)
	assert_float(roca.y).is_equal(999.0)


func test_recarga_sola_a_los_0_8_s_y_luego_cada_0_5() -> void:
	var p: PeleaIwia = _pelea()
	var f := InputFrame.new()
	p.etsa.ammo = 1
	p.etsa.atacar()
	assert_int(p.etsa.ammo).is_equal(0)
	for k: int in 47:
		p.etsa.antes(DT, f)
	assert_int(p.etsa.ammo).is_equal(0)
	for k: int in 2:
		p.etsa.antes(DT, f)
	assert_int(p.etsa.ammo).is_equal(1)
	for k: int in 31:
		p.etsa.antes(DT, f)
	assert_int(p.etsa.ammo).is_equal(2)


func test_contacto_con_iwia_quita_14_y_empuja() -> void:
	var p: PeleaIwia = _pelea()
	p.etsa.sh3 = 0
	p.etsa.inv = 0.0
	p.etsa.x = p.iwia.pie() - 60
	var x0: float = p.etsa.x
	var hp: float = p.run.hp
	p._contacto()
	assert_float(hp - p.run.hp).is_equal(14.0)
	assert_float(p.etsa.x).is_equal(x0 - 24)


func test_aviso_del_barrido() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.st = "wind"
	p.iwia.ataque = "sweep"
	p.iwia.t = 0.1
	p.iwia.dur = 1.0
	var g := RecordingGfx.new()
	g.begin()
	p.iwia._avisos(g)
	assert_bool(g.has_text("¡A LA RAMA ALTA O DASH!")).is_true()


func test_hud_del_soplo_listo() -> void:
	var p: PeleaIwia = _pelea()
	p.soplo.carga = 100.0
	p.soplo.listo = true
	var g := RecordingGfx.new()
	g.begin()
	p.hud._soplo(g)
	assert_bool(g.has_text("SOPLO DEL SOL: ¡X!")).is_true()
