extends GdUnitTestSuite
## Mini jefe Emboscado de corteza (updEnt L1907-L1935, breakTree L1843): acecho, elección de
## ataque, lengua, embestida contra un árbol, zarzas, camuflaje y recuperación.
## REQ-MJF-001, 005 a 012.

const DT: float = 1.0 / 60.0

var _n: Nivel
var _j: EnemigoBody


func before_test() -> void:
	var rng := GameRng.new()
	rng.set_seed(3)
	var i: int = -1
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == "mini":
			i = k
	_n = Nivel.crear(i, GameFlow.preset(i), GameEvents.new(), rng, false)
	add_child(_n)
	auto_free(_n)
	for e: EnemigoBody in _n.enemigos():
		if e.datos.kind == "jaguar":
			_j = e
		else:
			e.morir()
	_n.etsa.escudo_plumas = 0


func _pasos(seg: float) -> void:
	for k: int in roundi(seg / DT):
		_j._physics_process(DT)


func test_mapa_del_mini_jefe() -> void:
	assert_int(_n.mapa.width).is_equal(Stages.LCF["mini"]["w"] as int)
	assert_object(_j).is_not_null()


func test_eleccion_de_ataque_en_proporcion() -> void:
	var cuenta: Dictionary = {"tw": 0, "lw": 0, "bw": 0, "camo": 0}
	var total: int = 10000
	_j.nivel = null
	for k: int in total:
		_j._corteza_elige(Vector2.RIGHT, false, null)
		cuenta[_j.datos.st] += 1
	assert_float(cuenta["tw"] / float(total)).is_between(0.265, 0.295)
	assert_float(cuenta["lw"] / float(total)).is_between(0.255, 0.285)
	assert_float(cuenta["bw"] / float(total)).is_between(0.235, 0.265)
	assert_float(cuenta["camo"] / float(total)).is_between(0.185, 0.215)


func test_acecha_en_circulo_a_80_px() -> void:
	_j.global_position = MapaTexto.centro(Vector2i(8, 10))
	_n.etsa.global_position = MapaTexto.centro(Vector2i(14, 12))
	_j.datos.st = "stalk"
	_j.datos.cd = 99.0
	var antes: Vector2 = _j.global_position - _n.etsa.global_position
	_pasos(2.0)
	var ahora: Vector2 = _j.global_position - _n.etsa.global_position
	assert_float(ahora.length()).is_between(60.0, 100.0)
	assert_float(absf(antes.angle_to(ahora))).is_greater(0.3)


func test_lengua_quita_16() -> void:
	_j.global_position = MapaTexto.centro(Vector2i(8, 11))
	_n.etsa.global_position = _j.global_position + Vector2(60, -2)
	_j.datos.st = "tw"
	_j.datos.t = 0.7
	_j.datos.aim = Vector2.RIGHT
	_j.datos.cd = 99.0
	var hp: float = _n.run.hp
	_pasos(0.5)
	# 16 de daño; el mirlo (si ya lo rescató) lo reduce.
	var mult: float = Player.MIRLO_DAMAGE_MULT if _n.run.has_bird("mirlo") else 1.0
	assert_float(hp - _n.run.hp).is_equal_approx(16.0 * mult, 0.01)
	assert_str(_j.datos.st).is_equal("rec")


func test_embestida_choca_aturde_y_rompe_un_arbol() -> void:
	var arbol: Vector2i = Vector2i(-1, -1)
	for y: int in range(7, 17):
		for x: int in range(3, 25):
			if _n.mapa.tile(x, y) == 3 and arbol.x < 0:
				arbol = Vector2i(x, y)
	assert_int(arbol.x).is_greater_equal(0)
	_j.datos.aim = Vector2.RIGHT
	_j.global_position = MapaTexto.centro(arbol) - Vector2(14, 0)
	_j._choque_de_embestida()
	assert_float(_j.datos.stun).is_equal(1.0)
	assert_str(_j.datos.st).is_equal("rec")
	assert_int(_n.mapa.tile(arbol.x, arbol.y)).is_equal(0)


func test_zarzas_en_fase_2_son_dos_anillos_de_12() -> void:
	_j.datos.hp = _j.datos.max_hp * 0.4
	_j.global_position = MapaTexto.centro(Vector2i(8, 11))
	_n.etsa.global_position = MapaTexto.centro(Vector2i(20, 14))
	var antes: int = _n.proyectiles.get_child_count()
	_j.datos.st = "bw"
	_j.datos.t = 0.81
	_j.datos.cd = 99.0
	_j._physics_process(DT)
	assert_int(_n.proyectiles.get_child_count() - antes).is_equal(12)
	_pasos(0.4)
	assert_int(_n.proyectiles.get_child_count() - antes).is_equal(24)
	assert_str(_j.datos.st).is_equal("rec")


func test_camuflaje_al_llegar_prepara_una_embestida() -> void:
	_j.global_position = MapaTexto.centro(Vector2i(8, 11))
	_n.etsa.global_position = MapaTexto.centro(Vector2i(20, 14))
	_j.datos.st = "camo"
	_j.datos.t = 0.0
	_j.datos.camo_to = _j.global_position
	_j._physics_process(DT)
	assert_str(_j.datos.st).is_equal("lw")
	var u: Vector2 = (_n.etsa.global_position - _j.global_position).normalized()
	assert_float(_j.datos.aim.dot(u)).is_greater(0.99)


func test_recuperacion_vuelve_al_acecho() -> void:
	_j.datos.st = "rec"
	_j.datos.t = 0.6
	_j._physics_process(DT)
	assert_str(_j.datos.st).is_equal("stalk")
	assert_float(_j.datos.cd).is_between(1.4 - DT, 2.0)
