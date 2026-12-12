extends GdUnitTestSuite
## Reglas de la fase final con el nivel con nodos: guardián, enemigos de la Amazonía Alta y
## élite, garza y altar con opciones, cosechar con G y revivir con R.
## REQ-ENE-018, 019, 021, 022; REQ-OBJ-019 a 023; REQ-CTL-027 y 028.

const DT: float = 1.0 / 60.0

var _rng := GameRng.new()


func _indice(id: String) -> int:
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			return k
	return -1


func _nivel(id: String, con_flujo: bool = false) -> Nivel:
	var i: int = _indice(id)
	_rng.set_seed(21)
	var ev := GameEvents.new()
	var n: Nivel = Nivel.crear(i, GameFlow.preset(i), ev, _rng, false)
	if con_flujo:
		n.flow = GameFlow.new(ev, _rng, false)
		n.flow.run = n.run
	add_child(n)
	auto_free(n)
	n.etsa.escudo_plumas = 0
	return n


func _cuerpo(n: Nivel, e: Enemy) -> EnemigoBody:
	for b: EnemigoBody in n.enemigos():
		if b.datos == e:
			return b
	return null


func test_guardian_avisa_y_carga_a_170() -> void:
	var n: Nivel = _nivel("a1")
	var g: EnemigoBody = _cuerpo(n, n.agregar_enemigo("guardian", Vector2(400, 300), -1))
	n.etsa.global_position = g.global_position + Vector2(70, 0)
	g.datos.cd = 0.0
	g._physics_process(DT)
	assert_str(g.datos.st).is_equal("w")
	for k: int in 50:
		g._physics_process(DT)
	assert_str(g.datos.st).is_equal("c")
	assert_float(g.velocity.length()).is_equal_approx(170.0, 0.5)


func test_guardian_expuesto_recibe_1_5_veces() -> void:
	var n: Nivel = _nivel("a1")
	var g: EnemigoBody = _cuerpo(n, n.agregar_enemigo("guardian", Vector2(400, 300), -1))
	n.run.crit = 0.0
	n.etsa.racha = 0
	var hp: float = g.datos.hp
	g.recibir_golpe(10.0, Vector2.ZERO, "b")
	var normal: float = hp - g.datos.hp
	g.datos.st = "r"
	hp = g.datos.hp
	g.recibir_golpe(10.0, Vector2.ZERO, "b")
	assert_float(hp - g.datos.hp).is_equal(roundf(normal * 1.5))


func test_sombra_de_la_amazonia_alta() -> void:
	_rng.set_seed(1)
	var vistas: int = 0
	for k: int in 200:
		var e: Enemy = Enemy.make("sombra", Vector2.ZERO, _indice("a1"), 1, _rng)
		var esperada: float = 72.384 if e.elite else 45.24
		assert_float(e.hp).is_equal_approx(esperada, 0.01)
		assert_float(e.spd).is_equal_approx(34.5, 0.001)
		vistas += 1 if e.elite else 0
	assert_int(vistas).is_greater(0)


func test_elites_del_nivel_6_son_cerca_del_30_por_ciento() -> void:
	_rng.set_seed(2)
	var elites: int = 0
	for k: int in 1000:
		elites += 1 if Enemy.make("sombra", Vector2.ZERO, _indice("a2"), 1, _rng).elite else 0
	assert_int(elites).is_between(250, 350)


func test_garza_dialogo_y_chontaduro() -> void:
	var n: Nivel = _nivel("b2", true)
	n.run.cht = 1
	var garza: Npc = null
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		if (nodo as Npc).tipo == "garza":
			garza = nodo
	assert_object(garza).is_not_null()
	n.usar(garza)
	var d: Dialogo = n.flow.dialog
	assert_str(d.lines[0]["t"] as String).is_equal(
		"Etsa... Iwia me lastimó el ala. Llevo días sin comer."
	)
	assert_int((d.lines[1]["ch"] as Array).size()).is_equal(3)
	var plumas: int = get_tree().get_nodes_in_group("plumas").size()
	var resp: Array = d.on_choice.call(0)
	assert_int(n.run.cht).is_equal(0)
	assert_int(get_tree().get_nodes_in_group("plumas").size()).is_equal(plumas + 1)
	assert_str(resp[1]["t"] as String).is_equal("Ganaste 30 de EXP y una pluma extra.")
	resp = d.on_choice.call(0)
	assert_str(resp[0]["t"] as String).is_equal(
		"No tienes chontaduros... Cosecha en las palmeras de chonta con G. Igual, gracias."
	)
	resp = d.on_choice.call(1)
	assert_str(resp[1]["t"] as String).is_equal(
		"Mientras más aves revivas, más te ayudarán contra él."
	)


func test_altar_opciones() -> void:
	var n: Nivel = _nivel("a1", true)
	var altar: Npc = null
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		if (nodo as Npc).tipo == "altar":
			altar = nodo
	assert_object(altar).is_not_null()
	n.usar(altar)
	var d: Dialogo = n.flow.dialog
	assert_str(d.lines[1]["t"] as String).is_equal("¿Qué buscas aquí, joven?")
	assert_int((d.lines[1]["ch"] as Array).size()).is_equal(3)
	var cht: int = n.run.cht
	var antes: int = n.enemigos().size()
	d.on_choice.call(1)
	assert_int(n.run.cht).is_equal(cht + 4)
	assert_int(n.enemigos().size()).is_equal(antes + 4)
	var vida: float = n.run.max_hp
	d.on_choice.call(0)
	assert_float(n.run.max_hp).is_equal(vida + 20.0)
	d.on_end.call()
	assert_bool(n.flow.codex_q.has("tzantza") or n.run.flags.has("cx_tzantza")).is_true()


func test_g_cosecha_la_palmera() -> void:
	var n: Nivel = _nivel("b1")
	var p: Palmera = get_tree().get_nodes_in_group("palmeras")[0]
	n.etsa.global_position = p.global_position + Vector2(0, Mechanisms.PALM_FOOT_Y)
	var cht: int = n.run.cht
	var f := InputFrame.new()
	f.harvest = true
	n.paso(DT, f)
	assert_int(n.run.cht).is_equal(cht + 2)


func test_mantener_r_revive_el_ave() -> void:
	var n: Nivel = _nivel("b1")
	var p: Pluma = n.plumas_requeridas()[0]
	n.etsa.global_position = p.global_position
	var f := InputFrame.new()
	f.blow = true
	n.etsa.entrada = f
	# La pluma ve a Etsa con overlaps_body: hacen falta los pasos de física del motor.
	for k: int in roundi(1.4 / DT):
		await get_tree().physics_frame
	assert_bool(p.hecha).is_true()
