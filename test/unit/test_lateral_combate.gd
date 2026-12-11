extends GdUnitTestSuite
## Pelea lateral con Iwia: daño a Etsa, racha, Soplo del Sol, ataques de Iwia, aves y
## Yápankam (REQ-IWI-012, 013, 018 a 023, 026 a 028; REQ-CMB-022 a 025; P-IWI-03).

const ESCENA: String = "res://src/nodes/lateral/pelea_iwia.tscn"
const DT: float = 1.0 / 60.0
const GR: float = 160.0


func _pelea(run: RunState = null) -> PeleaIwia:
	var p: PeleaIwia = auto_free((load(ESCENA) as PackedScene).instantiate())
	add_child(p)
	var rng := GameRng.new()
	rng.set_seed(5)
	var r: RunState = run if run != null else RunState.new_run()
	r.crit = 0.0
	p.preparar(r, GameEvents.new(), rng, false)
	return p


func _quieto(p: PeleaIwia) -> void:
	p.iwia.inv = 0.0
	p.iwia.st = "idle"
	p.iwia.t = 0.0
	p.iwia.dur = 999.0


func _pasos(p: PeleaIwia, n: int) -> void:
	for i: int in n:
		p.paso(DT, InputFrame.new())


func test_herida_baja_vida_reinicia_racha_e_invulnera() -> void:
	var p: PeleaIwia = _pelea()
	p.racha = 4
	assert_bool(p.herir(16)).is_true()
	assert_float(p.run.hp).is_equal(84.0)
	assert_int(p.racha).is_equal(0)
	assert_float(p.etsa.inv).is_equal(0.9)
	assert_bool(p.herir(16)).is_false()
	assert_float(p.run.hp).is_equal(84.0)


func test_mirlo_reduce_la_onda_de_16_a_12() -> void:
	var run := RunState.new_run()
	run.grant_bird("mirlo")
	var p: PeleaIwia = _pelea(run)
	p.herir(16)
	assert_float(p.run.hp).is_equal(88.0)


func test_pluma_del_guacamayo_absorbe_el_golpe() -> void:
	var run := RunState.new_run()
	run.grant_bird("guacamayo")
	var p: PeleaIwia = _pelea(run)
	assert_int(p.etsa.sh3).is_equal(3)
	assert_bool(p.herir(16)).is_false()
	assert_int(p.etsa.sh3).is_equal(2)
	assert_float(p.run.hp).is_equal(100.0)


func test_vida_cero_queda_en_cero_y_pide_derrota() -> void:
	var p: PeleaIwia = _pelea()
	p.run.hp = 10.0
	p.herir(16)
	assert_float(p.run.hp).is_equal(0.0)
	assert_bool(p.ev.has("defeat", [])).is_true()


func test_racha_sube_con_golpes_de_etsa_y_tope_10() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	for i: int in 12:
		p.iwia.golpear(1, 200, 140, false, true)
	assert_int(p.racha).is_equal(10)
	p.iwia.golpear(1, 200, 140, false, false)
	assert_int(p.racha).is_equal(10)
	assert_bool(p.run.flags.has("tipRacha")).is_true()


func test_onda_del_golpe_hiere_16_en_el_suelo() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.ataque = "slam"
	p.iwia.disparar()
	assert_int(p.peligros.ondas.size()).is_equal(1)
	assert_float(p.peligros.ondas[0].vx).is_equal(-175.0)
	_pasos(p, 70)
	assert_float(p.run.hp).is_equal(84.0)


func test_onda_se_esquiva_saltando() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.ataque = "slam"
	p.iwia.disparar()
	for i: int in 70:
		var f := InputFrame.new()
		var s: LateralDatos.Onda = p.peligros.ondas[0] if not p.peligros.ondas.is_empty() else null
		f.jump = s != null and s.x - p.etsa.x < 30 and p.etsa.gr
		p.paso(DT, f)
	assert_float(p.run.hp).is_equal(100.0)


func test_fase_2_suma_otra_onda_lenta() -> void:
	var p: PeleaIwia = _pelea()
	p.iwia.fase = 2
	p.iwia.ataque = "slam"
	p.iwia.disparar()
	var vs: Array = []
	for s: LateralDatos.Onda in p.peligros.ondas:
		vs.append(s.vx)
	assert_array(vs).is_equal([-200.0, -95.0])


func test_rocas_una_por_fase_con_marca_donde_caen() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.ataque = "throw"
	p.iwia.disparar()
	assert_int(p.peligros.rocks.size()).is_equal(1)
	assert_int(p.peligros.marks.size()).is_equal(1)
	assert_float(absf(p.peligros.marks[0].x - p.etsa.x)).is_less_equal(14.0)
	p.iwia.fase = 2
	p.iwia.disparar()
	assert_int(p.peligros.rocks.size()).is_equal(3)


## Roca que llega de frente (desde la derecha) a la altura del pecho de Etsa.
func _roca_de_frente(p: PeleaIwia) -> void:
	_quieto(p)
	var r := LateralDatos.Roca.new()
	r.x = p.etsa.x + 30
	r.y = p.etsa.y - 20
	r.vx = -200
	p.peligros.rocks.append(r)


func test_tantar_hacia_la_roca_la_bloquea() -> void:
	var p: PeleaIwia = _pelea()
	_roca_de_frente(p)
	var f := InputFrame.new()
	f.shield = true
	for i: int in 20:
		p.paso(DT, f)
	assert_float(p.run.hp).is_equal(100.0)
	assert_int(p.peligros.rocks.size()).is_equal(0)


func test_roca_sin_tantar_hiere_16() -> void:
	var p: PeleaIwia = _pelea()
	_roca_de_frente(p)
	_pasos(p, 20)
	assert_float(p.run.hp).is_equal(84.0)


func test_barrido_hiere_20_en_el_suelo() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.ataque = "sweep"
	p.iwia.disparar()
	_pasos(p, 40)
	assert_float(p.run.hp).is_equal(80.0)


func test_espiritu_se_deshace_con_2_dardos_y_carga_3() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.peligros.espiritu(0)
	var o: LateralDatos.Espiritu = p.peligros.orbs[0]
	o.x = 120.0
	o.y = 60.0
	for k: int in 2:
		var d := LateralDatos.Dardo.new()
		d.x = o.x
		d.y = o.y
		d.vx = 0.01
		p.etsa.dardos.append(d)
		p.paso(DT, InputFrame.new())
	assert_int(p.peligros.orbs.size()).is_equal(0)
	assert_float(p.soplo.carga).is_equal(3.0)


func test_aliento_jala_y_hiere_18_cerca_de_la_boca() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.iwia.ataque = "inhale"
	p.iwia.disparar()
	p.etsa.x = 150.0
	var x_antes: float = p.etsa.x
	p.paso(DT, InputFrame.new())
	assert_float(p.etsa.x).is_greater(x_antes)
	_pasos(p, 40)
	assert_float(p.run.hp).is_equal(82.0)


func test_escombros_marcan_y_caen() -> void:
	var p: PeleaIwia = _pelea()
	p.peligros.marcar_escombros(5, 0.8)
	assert_int(p.peligros.marks.size()).is_equal(6)
	_quieto(p)
	p.iwia.ataque = "debris"
	p.iwia.disparar()
	p.paso(DT, InputFrame.new())
	assert_int(p.peligros.marks.size()).is_equal(0)
	assert_int(p.peligros.falls.size()).is_equal(6)


func test_soplo_listo_avisa_y_x_aturde_con_20_golpes() -> void:
	var p: PeleaIwia = _pelea()
	_quieto(p)
	p.soplo.carga = 99.9
	p.iwia.golpear(10, 200, 140, false)
	assert_bool(p.soplo.listo).is_true()
	assert_str(p.aviso).is_equal("¡El SOPLO DEL SOL está listo! Presiona X")
	var hp0: float = p.iwia.hp
	var f := InputFrame.new()
	f.sun = true
	# dt de 0,05 s: el golpe cada 0,1 s cae justo cada 2 cuadros (con 1/60 s el redondeo
	# del flotante deja 7 cuadros por golpe y salen 17 o 18, igual que en la Page).
	p.paso(0.05, f)
	assert_bool(p.soplo.listo).is_false()
	assert_float(p.soplo.carga).is_less_equal(100.0)
	assert_float(p.iwia.aturdido).is_greater(2.9)
	for i: int in 50:
		p.paso(0.05, InputFrame.new())
	# Cada golpe vale redondeo(9 × 1,3) = 12 mientras Iwia está aturdido.
	var n: int = roundi((hp0 - p.iwia.hp) / 12.0)
	assert_int(n).is_between(19, 21)


func test_soplo_sin_carga_explica_como_cargarlo() -> void:
	var p: PeleaIwia = _pelea()
	var f := InputFrame.new()
	f.sun = true
	p.paso(DT, f)
	assert_str(p.aviso).is_equal("El Soplo del Sol se carga al golpear a Iwia")


func test_halcon_ayuda_a_los_4_s_en_fase_1() -> void:
	var run := RunState.new_run()
	run.grant_bird("halcon")
	var p: PeleaIwia = _pelea(run)
	p.etsa.inv = 999.0
	_pasos(p, 241)
	assert_int(p.aliados.asts.size()).is_equal(1)
	assert_str(p.aliados.asts[0].sp).is_equal("halcon")
	assert_str(p.aviso).is_equal("¡Tus aves pelean contigo!")
	var hp0: float = p.iwia.hp
	_pasos(p, 60)
	assert_float(p.iwia.hp).is_less(hp0)


func test_yapankam_cura_aturde_y_limpia_peligros() -> void:
	var run := RunState.new_run()
	run.flags.append("amuleto")
	run.dove = 1
	run.hp = 30.0
	var p: PeleaIwia = _pelea(run)
	_quieto(p)
	p.iwia.ataque = "slam"
	p.iwia.disparar()
	p.peligros.espiritu(0)
	var f := InputFrame.new()
	f.call_dove = true
	p.paso(DT, f)
	assert_float(p.run.hp).is_equal(80.0)
	assert_int(p.run.dove).is_equal(0)
	assert_float(p.iwia.aturdido).is_greater(2.9)
	assert_int(p.peligros.ondas.size() + p.peligros.orbs.size()).is_equal(0)
	assert_str(p.aviso).is_equal("Yápankam te ayudó. Ya no te quedan llamadas.")


func test_dibuja_cada_estado_sin_errores() -> void:
	var run := GameFlow.preset(11)
	var p: PeleaIwia = _pelea(run)
	_quieto(p)
	for atk: String in ["slam", "throw", "sweep", "debris", "inhale", "orbs"]:
		p.iwia.cola.assign([atk])
		p.iwia.dur = 0.0
		for i: int in 20:
			var f := InputFrame.new()
			f.attack = true
			f.shield = i % 2 == 0
			p.paso(DT, f)
		await get_tree().process_frame
	p.iwia.inv = 0.0
	p.iwia.hp = 4001.0
	p.iwia.golpear(10, 200, 140, false)
	p.paso(DT, InputFrame.new())
	await get_tree().process_frame
	assert_bool(p.dialogo_abierto()).is_true()
	p.dlg_lineas.clear()
	p.iwia.hp = 1.0
	p.iwia.inv = 0.0
	p.iwia.golpear(10, 200, 140, false)
	_pasos(p, 30)
	await get_tree().process_frame
	assert_str(p.iwia.st).is_equal("dead")
