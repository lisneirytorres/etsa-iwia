extends GdUnitTestSuite
## El juego (main.tscn) usa las piezas de la fase final: el nivel con nodos en los niveles
## de datos y el mini jefe, y la pelea lateral con Iwia en la etapa "boss".
## REQ-FLU-030 (avance entre etapas).

const MAIN: String = "res://src/scenes/main.tscn"
const FRAME: float = 1.0 / 60.0

var _g: Node
var _h: Object
var _flow: GameFlow


func before_test() -> void:
	_g = (load(MAIN) as PackedScene).instantiate()
	_g.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_g)
	auto_free(_g)
	(_g.get("rng") as GameRng).set_seed(5)
	_h = _g.get_node("DebugHooks")
	_flow = _g.get("flow")


func _run(sec: float) -> void:
	for i: int in maxi(1, int(sec / FRAME)):
		_g.call("_physics_process", FRAME)


func _indice(id: String) -> int:
	for i: int in Stages.LIST.size():
		if Stages.LIST[i]["id"] == id:
			return i
	return -1


func test_niveles_de_datos_usan_el_nivel_con_nodos() -> void:
	for id: String in ["b1", "b2", "b3", "mini", "a1", "a2"]:
		_h.call("go", _indice(id))
		_run(0.5)
		var n: Nivel = _g.get("nivel")
		assert_object(n).override_failure_message(id).is_not_null()
		assert_str(n.id).is_equal(id)
		assert_object(_g.get("world")).is_null()


func test_tutorial_sigue_con_la_simulacion() -> void:
	_h.call("go", _indice("tut"))
	_run(0.2)
	assert_object(_g.get("world")).is_not_null()
	assert_object(_g.get("nivel")).is_null()


func test_boss_usa_la_pelea_lateral() -> void:
	_h.call("go", _indice("boss"))
	_run(1.0)
	assert_str(_flow.scene).is_equal("side")
	var p: PeleaIwia = _g.get("pelea")
	assert_object(p).is_not_null()
	assert_float(p.estado()["iw_hp"] as float).is_greater(0.0)


func test_completar_un_nivel_lleva_al_campamento_o_al_siguiente() -> void:
	_h.call("go", _indice("b1"))
	_run(0.2)
	var n: Nivel = _g.get("nivel")
	n.completada.emit()
	# complete_stage va diferido: corre al terminar el cuadro.
	await get_tree().process_frame
	_run(0.1)
	assert_bool(_flow.scene == "camp" or _flow.stage_index == _indice("b2")).is_true()
	assert_object(_g.get("nivel") as Nivel).is_null()


func test_pausa_congela_el_nivel() -> void:
	_h.call("go", _indice("b1"))
	_run(0.2)
	_flow.codex_q.clear()
	_flow.overlay = "pause"
	_run(0.1)
	var n: Nivel = _g.get("nivel")
	assert_int(n.process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
