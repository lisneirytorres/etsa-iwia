extends GdUnitTestSuite
## Dones de las aves en el nivel con nodos (grant L586, hurtP, updTop, revive en updNew).
## REQ-AVE-021, 022, 024 a 027 y 030.

var _rng := GameRng.new()


func _nivel(id: String, aves: Array[String], quitar: Array[String] = []) -> Nivel:
	var i: int = -1
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			i = k
	var run: RunState = GameFlow.preset(i)
	for sp: String in quitar:
		run.birds.erase(sp)
	for sp: String in aves:
		run.grant_bird(sp)
	_rng.set_seed(9)
	var n: Nivel = Nivel.crear(i, run, GameEvents.new(), _rng, false)
	add_child(n)
	auto_free(n)
	return n


func _pluma(n: Nivel, sp: String) -> Pluma:
	for p: Pluma in n.plumas_requeridas():
		if p.especie == sp:
			return p
	return null


func test_ermitano_da_el_dash_al_revivir() -> void:
	var n: Nivel = _nivel("b2", [], ["ermitano"])
	var p: Pluma = _pluma(n, "ermitano")
	assert_object(p).is_not_null()
	p.revivir()
	assert_bool(n.run.has_bird("ermitano")).is_true()
	assert_str(n.aviso).starts_with("¡El ermitaño te dio el DASH ya mismo!")
	n.etsa.empezar_dash(Vector2.RIGHT)
	assert_float(n.etsa.dash).is_greater(0.0)


func test_carpintero_da_velocidad_de_ataque_al_revivir() -> void:
	var n: Nivel = _nivel("b3", [], ["carpintero"])
	var p: Pluma = _pluma(n, "carpintero")
	assert_object(p).is_not_null()
	p.revivir()
	assert_bool(n.run.has_bird("carpintero")).is_true()
	assert_str(n.aviso).is_equal("¡El carpintero te da velocidad de ataque ya mismo!")


func test_guacamayo_escudo_de_3_plumas() -> void:
	var n: Nivel = _nivel("b2", ["guacamayo"])
	assert_int(n.etsa.escudo_plumas).is_equal(3)
	var hp: float = n.run.hp
	assert_bool(n.etsa.recibir_dano(10.0, n.etsa.global_position + Vector2(8, 0))).is_false()
	assert_float(n.run.hp).is_equal(hp)
	assert_int(n.etsa.escudo_plumas).is_equal(2)


func test_mirlo_reduce_el_dano_al_75_por_ciento() -> void:
	var n: Nivel = _nivel("b2", ["mirlo"])
	n.etsa.escudo_plumas = 0
	var hp: float = n.run.hp
	n.etsa.recibir_dano(8.0, n.etsa.global_position + Vector2(8, 0))
	assert_float(hp - n.run.hp).is_equal(6.0)


func test_vencejo_y_hoacin_suben_la_velocidad() -> void:
	var run := RunState.new()
	assert_float(Player.speed_mult(run)).is_equal(1.0)
	run.grant_bird("vencejo")
	run.grant_bird("hoacin")
	assert_float(Player.BASE_SPEED * Player.speed_mult(run)).is_equal_approx(93.31, 0.01)


func test_tucan_suma_un_cuarto_de_dano() -> void:
	var run := RunState.new()
	var antes: float = run.dmg
	run.grant_bird("tucan")
	assert_float(run.dmg - antes).is_equal_approx(0.25, 0.0001)


func test_hoacin_frena_a_los_enemigos_cercanos() -> void:
	var lento: float = _paso_de_sombra(true)
	var normal: float = _paso_de_sombra(false)
	assert_float(lento / normal).is_equal_approx(0.6, 0.02)


func _paso_de_sombra(hoacin: bool) -> float:
	var con: Array[String] = ["hoacin"]
	var sin: Array[String] = []
	var n: Nivel = _nivel("a1", con if hoacin else sin, sin if hoacin else con)
	for e: EnemigoBody in n.enemigos():
		e.morir()
	var en: Vector2 = n.etsa.global_position + Vector2(50, 0)
	var datos: Enemy = n.agregar_enemigo("sombra", en, -1)
	var s: EnemigoBody = null
	for e: EnemigoBody in n.enemigos():
		if e.datos == datos:
			s = e
	s._physics_process(1.0 / 60.0)
	var d: float = s.global_position.distance_to(en)
	n.queue_free()
	return d
