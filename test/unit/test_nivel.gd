extends GdUnitTestSuite
## Nivel genérico con nodos (fase final, iteraciones 2-3): se arma desde los datos,
## reparte los enemigos, cierra y abre las emboscadas y abre la salida.

var _ev: GameEvents


func _nivel(i: int) -> Nivel:
	_ev = GameEvents.new()
	var rng := GameRng.new()
	rng.set_seed(7)
	var n: Nivel = Nivel.crear(i, GameFlow.preset(i), _ev, rng, false)
	add_child(n)
	auto_free(n)
	return n


func _indice(id: String) -> int:
	for i: int in Stages.LIST.size():
		if Stages.LIST[i]["id"] == id:
			return i
	return -1


func _pasos(n: Nivel, seg: float) -> void:
	var f := InputFrame.new()
	for k: int in roundi(seg * 60):
		n.paso(1.0 / 60.0, f)


func test_los_seis_mapas_se_arman_y_avanzan() -> void:
	for id: String in ["b1", "b2", "b3", "mini", "a1", "a2"]:
		var n: Nivel = _nivel(_indice(id))
		assert_int(n.mapa.width).is_equal(Stages.LCF[id]["w"] as int)
		assert_object(n.etsa).is_not_null()
		_pasos(n, 1.0)
		assert_bool(n.run.hp > 0).override_failure_message(id).is_true()
		n.queue_free()


func test_b1_reparte_la_cantidad_de_enemigos() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	var esperados: int = floori(Stages.CANT["nivel1"] as float)
	var e: Dictionary = n.estado()
	assert_int(e["n"] as int).is_equal(esperados)
	# Los grupos ya esperan; la oleada de la emboscada espera a que Etsa entre.
	var oleada: int = ((e["ambs"] as Array)[0] as Dictionary)["cnt"][0]
	assert_int(n.enemigos().size() + oleada).is_less_equal(esperados)
	assert_int(oleada).is_greater(0)


func test_emboscada_cierra_y_abre_al_vencer() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	var a: Dictionary = n.ambs[0]
	var r: Array = a["d"]["r"]
	n.etsa.global_position = MapaTexto.centro(Vector2i(r[0] as int, r[1] as int))
	n.etsa.global_position = MapaTexto.centro(
		Vector2i(((r[0] as int) + (r[2] as int)) / 2, ((r[1] as int) + (r[3] as int)) / 2)
	)
	n.paso(1.0 / 60.0, InputFrame.new())
	assert_int(a["st"] as int).is_equal(1)
	var puerta: Array = (a["d"]["gates"] as Array)[0]
	assert_int(n.mapa.tile(puerta[0] as int, puerta[1] as int)).is_equal(14)
	_pasos(n, 2.0)
	for e: EnemigoBody in n.enemigos():
		e.morir()
	_pasos(n, 0.1)
	assert_int(a["st"] as int).is_equal(2)
	assert_int(n.mapa.tile(puerta[0] as int, puerta[1] as int)).is_not_equal(14)


func test_salida_se_abre_con_plumas_y_emboscadas() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	for a: Dictionary in n.ambs:
		a["st"] = 2
	for p: Pluma in n.plumas_requeridas():
		p.revivir()
	n.paso(1.0 / 60.0, InputFrame.new())
	assert_bool(n.salida.abierta).is_true()
	assert_str(n.etiqueta()[0] as String).is_equal("¡A la salida!")


func test_etiqueta_falta_emboscada() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	for p: Pluma in n.plumas_requeridas():
		p.revivir()
	assert_str(n.etiqueta()[0] as String).is_equal("Falta una emboscada")


func test_mini_jefe_cierra_la_arena_y_la_jaula_abre_la_salida() -> void:
	var n: Nivel = _nivel(_indice("mini"))
	assert_int(n.ambs[0]["st"] as int).is_equal(1)
	var jefe: EnemigoBody = null
	for e: EnemigoBody in n.enemigos():
		if e.datos.kind == "jaguar":
			jefe = e
	assert_object(jefe).is_not_null()
	assert_float(jefe.datos.max_hp).is_equal(1500.0)
	jefe.morir()
	assert_bool(n.jefe_muerto).is_true()
	n.etsa.global_position = n.jaula["pos"]
	var f := InputFrame.new()
	f.open = true
	n.paso(1.0 / 60.0, f)
	n.paso(1.0 / 60.0, InputFrame.new())
	assert_bool(n.jaula["abierta"] as bool).is_true()
	assert_bool(n.salida.abierta).is_true()


func test_agua_arrastra_a_etsa_al_ultimo_lugar_seguro() -> void:
	var n: Nivel = _nivel(_indice("b2"))
	var agua: Vector2i = Vector2i(-1, -1)
	for y: int in n.mapa.height:
		for x: int in n.mapa.width:
			if n.mapa.tile(x, y) == 8 and agua.x < 0:
				agua = Vector2i(x, y)
	assert_int(agua.x).is_greater_equal(0)
	# Sin el escudo de plumas del guacamayo (pararía el daño).
	n.etsa.escudo_plumas = 0
	var seguro: Vector2 = n.etsa.global_position
	var hp: float = n.run.hp
	n.etsa.global_position = MapaTexto.centro(agua)
	_pasos(n, 0.3)
	assert_vector(n.etsa.global_position).is_equal(seguro)
	assert_float(n.run.hp).is_less(hp)


func test_racha_sube_el_critico_y_se_pierde_al_recibir_dano() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	var base: float = n.etsa.prob_critico()
	for k: int in 12:
		n.etsa.racha_sube()
	assert_int(n.etsa.racha).is_equal(10)
	assert_float(n.etsa.prob_critico()).is_equal_approx(minf(0.6, base + 0.3), 0.001)
	assert_float(n.etsa.mult_critico()).is_equal_approx(3.0, 0.001)
	n.etsa.recibir_dano(5.0, n.etsa.global_position + Vector2(10, 0))
	assert_int(n.etsa.racha).is_equal(0)


func test_dash_requiere_ermitano() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	var f := InputFrame.new()
	f.dash = true
	n.paso(1.0 / 60.0, f)
	assert_str(n.aviso).contains("Aún no tienes dash")
	n.run.grant_bird("ermitano")
	n.etsa.empezar_dash(Vector2.RIGHT)
	assert_float(n.etsa.dash).is_greater(0.0)
	assert_bool(n.etsa.recibir_dano(10.0, Vector2.ZERO)).is_false()
