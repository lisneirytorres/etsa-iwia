extends GdUnitTestSuite
## DOD-02 (fase final): corrida al azar en cada nivel de datos, el mini jefe y la pelea con
## Iwia, sin trampas. Teclas al azar con semilla; al morir se vuelve a empezar el nivel.
## En cada cuadro: vida acotada, Etsa dentro del mapa y el flujo en una escena conocida.

const MAIN: String = "res://src/scenes/main.tscn"
const FRAME: float = 1.0 / 60.0
const SEGUNDOS: float = 120.0
const TECLAS: Array[String] = [
	"KeyW",
	"KeyA",
	"KeyS",
	"KeyD",
	"KeyJ",
	"KeyE",
	"KeyF",
	"KeyG",
	"KeyR",
	"KeyZ",
	"KeyK",
	"KeyQ",
	"KeyC",
	"KeyV",
	"KeyX",
	"Space",
	"ShiftLeft",
]
const ESCENAS: Array[String] = ["top", "side", "camp", "cine", "title", "credits"]

var _g: Node
var _h: Object
var _flow: GameFlow
var _router: InputRouter


func before_test() -> void:
	_g = (load(MAIN) as PackedScene).instantiate()
	add_child(_g)
	auto_free(_g)
	_h = _g.get_node("DebugHooks")
	_flow = _g.get("flow")
	_router = _g.get("router")


func after_test() -> void:
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = 8


func _indice(id: String) -> int:
	for i: int in Stages.LIST.size():
		if Stages.LIST[i]["id"] == id:
			return i
	return -1


func _corrida(id: String, semilla: int) -> Array[String]:
	(_g.get("rng") as GameRng).set_seed(semilla)
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	# El juego corre con el bucle real del motor (los cuerpos con nodos solo se mueven
	# así), 8 veces más rápido: 480 pasos por segundo de 1/480 s × 8 = 1/60 s cada uno.
	Engine.time_scale = 8.0
	Engine.physics_ticks_per_second = 480
	Engine.max_physics_steps_per_frame = 64
	var i: int = _indice(id)
	_h.call("go", i)
	var malos: Array[String] = []
	var apretadas: Dictionary = {}
	var muertes: int = 0
	var t: float = 0.0
	var vida_min: float = INF
	var recorrido: float = 0.0
	var antes: Vector2 = Vector2.INF
	while t < SEGUNDOS and malos.is_empty():
		if rng.randf() < 0.2:
			var k: String = TECLAS[rng.randi() % TECLAS.size()]
			var abajo: bool = not apretadas.get(k, false)
			apretadas[k] = abajo
			_router.key_event(k, abajo, false)
		match _flow.overlay:
			"":
				pass
			"lvlup":
				_router.key_event("Digit1", true, false)
			"dead":
				muertes += 1
				_h.call("go", i)
			"dialog":
				_router.key_event("Enter", true, false)
				_router.key_event("Enter", false, false)
			_:
				_flow.overlay = ""
				_flow.codex_q.clear()
		if _flow.stage_index != i:
			# Terminó el nivel por azar: se vuelve a empezar.
			_h.call("go", i)
		await get_tree().physics_frame
		t += FRAME
		if not ESCENAS.has(_flow.scene):
			malos.append("escena %s" % _flow.scene)
		if _flow.run.hp < 0 or _flow.run.hp > _flow.run.max_hp:
			malos.append("vida %f" % _flow.run.hp)
		var n: Nivel = _g.get("nivel")
		if n != null and n.is_inside_tree() and n.etsa != null:
			vida_min = minf(vida_min, _flow.run.hp)
			if antes != Vector2.INF:
				recorrido += minf(antes.distance_to(n.etsa.global_position), 20.0)
			antes = n.etsa.global_position
			var tam := Vector2(n.mapa.width, n.mapa.height) * TileMapData.TS
			if not Rect2(Vector2.ZERO, tam).grow(1).has_point(n.etsa.global_position):
				malos.append("Etsa fuera del mapa %s" % n.etsa.global_position)
		var p: PeleaIwia = _g.get("pelea")
		if p != null and p.is_inside_tree():
			var e: Dictionary = p.estado()
			if not is_finite(e["etsa_x"] as float) or not is_finite(e["iw_hp"] as float):
				malos.append("pelea: valores no finitos")
	print(
		(
			"azar %s: %.0f s, %d muertes, vida mín %.0f, recorrido %.0f px"
			% [id, t, muertes, vida_min, recorrido]
		)
	)
	return malos


func test_corrida_al_azar_por_nivel(
	id: String,
	semilla: int,
	_test_parameters := [
		["b1", 11],
		["b2", 12],
		["b3", 13],
		["mini", 14],
		["a1", 15],
		["a2", 16],
		["boss", 17],
	]
) -> void:
	var malos: Array[String] = await _corrida(id, semilla)
	assert_array(malos).is_empty()
