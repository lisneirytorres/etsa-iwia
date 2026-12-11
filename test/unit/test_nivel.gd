extends GdUnitTestSuite
## Nivel genérico con nodos (fase final, iteraciones 2-3): se arma desde los datos,
## reparte los enemigos, cierra y abre las emboscadas y abre la salida.
## REQ-NIV-001, 002, 005, 007, 008, 010 a 014; REQ-EMB-002; REQ-DER-003; REQ-MEG-002, 003, 005;
## REQ-MJF-002, 003, 015, 017; REQ-CMB-022, 024; REQ-CTL-012, 026, 029; REQ-DSH-006;
## REQ-EMB-004; REQ-DER-006; REQ-MEG-004.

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


func _buscar(n: Nivel, casilla: int) -> Vector2i:
	for y: int in n.mapa.height:
		for x: int in n.mapa.width:
			if n.mapa.tile(x, y) == casilla:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _entrar(n: Nivel, a: Dictionary) -> void:
	var r: Array = a["d"]["r"]
	n.etsa.global_position = MapaTexto.centro(
		Vector2i(((r[0] as int) + (r[2] as int)) / 2, ((r[1] as int) + (r[3] as int)) / 2)
	)
	n.paso(1.0 / 60.0, InputFrame.new())


func test_entrada_cartel_y_mensaje() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	_pasos(n, 0.1)
	assert_str(n.cartel).is_equal("AMAZONÍA BAJA")
	assert_str(n.aviso).ends_with(" · C: recargar")
	var alta: Nivel = _nivel(_indice("a1"))
	_pasos(alta, 0.1)
	assert_str(alta.cartel).is_equal("AMAZONÍA ALTA")


func test_espinas_del_suelo_hieren() -> void:
	var n: Nivel = _nivel(_indice("a1"))
	var c: Vector2i = _buscar(n, 20)
	assert_int(c.x).is_greater_equal(0)
	n.etsa.escudo_plumas = 0
	var hp: float = n.run.hp
	n.etsa.global_position = MapaTexto.centro(c)
	n.paso(1.0 / 60.0, InputFrame.new())
	assert_float(n.run.hp).is_less(hp)


func test_derrumbe_cierra_con_tierra_y_hace_caer_bloques() -> void:
	var n: Nivel = _nivel(_indice("a1"))
	var a: Dictionary = {}
	for x: Dictionary in n.ambs:
		if (x["d"] as Dictionary).get("slide", false):
			a = x
			break
	assert_bool(a.is_empty()).is_false()
	n.etsa.escudo_plumas = 0
	_entrar(n, a)
	assert_int(a["st"] as int).is_equal(1)
	assert_str(n.aviso).starts_with("¡Derrumbe!")
	var puerta: Array = (a["d"]["gates"] as Array)[0]
	assert_int(n.mapa.tile(puerta[0] as int, puerta[1] as int)).is_equal(19)
	_pasos(n, 3.5)
	assert_int((a["chunks"] as PackedInt32Array).size()).is_greater(0)


func test_gran_emboscada_trae_segunda_oleada() -> void:
	var n: Nivel = _nivel(_indice("b3"))
	var a: Dictionary = {}
	for x: Dictionary in n.ambs:
		if ((x["d"] as Dictionary)["waves"] as Array).size() > 1:
			a = x
	assert_bool(a.is_empty()).is_false()
	n.etsa.escudo_plumas = 0
	_entrar(n, a)
	_pasos(n, 2.0)
	for e: EnemigoBody in n.enemigos():
		e.morir()
	_pasos(n, 1.4)
	assert_int(a["wave"] as int).is_equal(2)
	assert_int(a["st"] as int).is_equal(1)
	assert_str(n.aviso).starts_with("¡Segunda oleada!")


func test_meganivel_subregion_se_despeja() -> void:
	var n: Nivel = _nivel(_indice("a2"))
	assert_int(n.ambs.size()).is_equal(4)
	var a: Dictionary = n.ambs[1]
	n.etsa.escudo_plumas = 0
	_entrar(n, a)
	assert_int(a["st"] as int).is_equal(1)
	assert_str(n.etiqueta()[0] as String).starts_with("Subregión 2/4")
	for e: Enemy in a["ents"]:
		e.dead = true
	for e: EnemigoBody in n.enemigos():
		if (a["ents"] as Array).has(e.datos):
			e.morir()
	_pasos(n, 0.1)
	assert_int(a["st"] as int).is_equal(2)


func test_tecla_equivocada_da_un_consejo() -> void:
	var n: Nivel = _nivel(_indice("b1"))
	var palmeras: Array[Node] = n.get_tree().get_nodes_in_group("palmeras")
	assert_bool(palmeras.is_empty()).is_false()
	n.etsa.global_position = (palmeras[0] as Node2D).global_position + Vector2(0, 14)
	_pasos(n, 3.5)
	assert_object(n._palmera_cerca()).is_not_null()
	var f := InputFrame.new()
	f.interact = true
	n.paso(1.0 / 60.0, f)
	assert_str(n.aviso).is_equal("E es para hablar. Para cosechar, pulsa G")


func test_salidas_de_los_niveles_en_su_casilla() -> void:
	var salidas: Dictionary = {"b2": Vector2i(41, 29), "b3": Vector2i(6, 3), "a1": Vector2i(63, 9)}
	for id: String in salidas:
		var n: Nivel = _nivel(_indice(id))
		assert_vector(n.salida.global_position).override_failure_message(id).is_equal(
			MapaTexto.centro(salidas[id] as Vector2i)
		)
		n.paso(1.0 / 60.0, InputFrame.new())
		assert_bool(n.salida.abierta).is_false()
		for a: Dictionary in n.ambs:
			a["st"] = 2
		for p: Pluma in n.plumas_requeridas():
			p.revivir()
		n.paso(1.0 / 60.0, InputFrame.new())
		assert_bool(n.salida.abierta).override_failure_message(id).is_true()
		n.queue_free()


func test_ultima_subregion_abre_la_salida() -> void:
	var n: Nivel = _nivel(_indice("a2"))
	for p: Pluma in n.plumas_requeridas():
		p.revivir()
	for k: int in 3:
		n.ambs[k]["st"] = 2
	var a: Dictionary = n.ambs[3]
	n.etsa.escudo_plumas = 0
	_entrar(n, a)
	for e: EnemigoBody in n.enemigos():
		e.morir()
	_pasos(n, 0.1)
	assert_int(a["st"] as int).is_equal(2)
	assert_str(n.aviso).is_equal("¡Despejaste las 4 subregiones! Ve a la salida")
	_pasos(n, 1.5)
	assert_bool(n.salida.abierta).is_true()
