# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Port de pruebas/cine_test.js (verificar26 de DURACIONES.md) sobre la escena real: sin
## auto-avance, Enter completa y luego avanza, Retroceso vuelve, Tab salta; y La verdad
## llega a la 4.1 solo con Enter, entregando el amuleto.

const MAIN: String = "res://src/scenes/main.tscn"
const FRAME: float = 1.0 / 60.0

var _g: Node
var _h: Object
var _router: InputRouter


func before_test() -> void:
	_g = (load(MAIN) as PackedScene).instantiate()
	_g.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_g)
	auto_free(_g)
	_h = _g.get_node("DebugHooks")
	_router = _g.get("router")


func _run(sec: float) -> void:
	for i: int in int(sec / FRAME):
		_g.call("_physics_process", FRAME)


func _press(code: String) -> void:
	_router.key_event(code, true, false)
	_run(FRAME * 2)
	_router.key_event(code, false, false)
	_run(0.1)


func _cine() -> Dictionary:
	return _h.call("cine_st")


func test_nightmare_controls_without_auto_advance() -> void:
	_h.call("go", 0)
	_run(0.3)
	_press("Enter")
	assert_int(_cine()["lineI"] as int).is_equal(0)
	_press("Enter")
	assert_int(_cine()["lineI"] as int).is_equal(1)
	_press("Backspace")
	assert_int(_cine()["lineI"] as int).is_equal(0)
	# Sin auto-avance: ni tras retroceder ni tras 8 s sin tocar nada.
	_run(3.5)
	assert_int(_cine()["lineI"] as int).is_equal(0)
	_run(8.0)
	assert_int(_cine()["lineI"] as int).is_equal(0)
	_press("Tab")
	var st: Dictionary = _h.call("state")
	assert_str(st["scene"] as String).is_equal("top")
	assert_int(st["stageI"] as int).is_equal(1)


func test_the_truth_reaches_the_4_1_with_enter_only(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_h.call("go", 2)
	_run(0.5)
	var presses: int = 0
	while (_h.call("state") as Dictionary)["stageI"] == 2 and presses < 200:
		_press("Enter")
		_run(0.3)
		presses += 1
	var st: Dictionary = _h.call("state")
	assert_int(st["stageI"] as int).is_equal(3)
	assert_bool((_g.get("flow") as GameFlow).run.has_amulet()).is_true()
