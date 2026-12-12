extends GdUnitTestSuite
## Recorrido de punta a punta de la fase final con el juego real (main.tscn): desde el
## título hasta los créditos, pasando por las 13 etapas. El bot pulsa teclas por el
## InputRouter para menús, cinemáticas, diálogos y campamentos; en los niveles hace
## trampa (revive las plumas, vence a los enemigos, abre la jaula) y camina a la salida;
## en la pelea con Iwia le quita la vida. Lo que se prueba es el flujo entre etapas
## (REQ-ALC-001; REQ-FLU-027 y 030).

const MAIN: String = "res://src/scenes/main.tscn"
const FRAME: float = 1.0 / 60.0
const MAX_SEGUNDOS: float = 900.0

var _g: Node
var _flow: GameFlow
var _router: InputRouter


func before_test() -> void:
	_g = (load(MAIN) as PackedScene).instantiate()
	_g.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_g)
	auto_free(_g)
	(_g.get("rng") as GameRng).set_seed(3)
	_flow = _g.get("flow")
	_router = _g.get("router")


func _tap(code: String) -> void:
	_router.key_event(code, true, false)
	_router.key_event(code, false, false)


func _bot(t: int) -> void:
	_flow.run.hp = _flow.run.max_hp
	# Cada 6 cuadros: así los flancos de las teclas no se pisan con la guarda.
	if t % 6 != 0:
		return
	if _flow.overlay != "":
		match _flow.overlay:
			"lvlup":
				_tap("Digit1")
			"dialog":
				_tap("Tab")
				_tap("Digit1")
			"pause":
				_tap("Escape")
			_:
				_tap("Enter")
		return
	match _flow.scene:
		"title", "camp", "info":
			_tap("Enter")
		"cine":
			_tap("Tab")
		"top":
			_nivel()
		"side":
			var p: PeleaIwia = _g.get("pelea")
			if p != null and p.iwia.hp > 0:
				p.iwia.golpear(5000.0, 0, 0, false)
			_tap("Enter")


func _nivel() -> void:
	var w: StageWorld = _g.get("world")
	if w != null:
		_tap("Tab")
		return
	var n: Nivel = _g.get("nivel")
	if n == null or not n.is_inside_tree():
		return
	for e: EnemigoBody in n.enemigos():
		e.morir()
	for p: Pluma in n.plumas_requeridas():
		if not p.hecha:
			p.revivir()
	for a: Dictionary in n.ambs:
		if a["st"] == 0:
			a["st"] = 1
	if not n.jaula.is_empty() and n.jefe_muerto:
		n.jaula["pedida"] = true
	if n.salida.abierta:
		n.etsa.global_position = n.salida.global_position


func test_de_punta_a_punta_hasta_los_creditos() -> void:
	var vistas: Array[String] = []
	var campamentos: int = 0
	var antes: String = ""
	var t: int = 0
	while _flow.scene != "credits" and t < MAX_SEGUNDOS * 60:
		_bot(t)
		_g.call("_physics_process", FRAME)
		if _flow.scene == "camp" and antes != "camp":
			campamentos += 1
		antes = _flow.scene
		if _flow.scene not in ["title", "select", "info"]:
			var id: String = Stages.LIST[_flow.stage_index]["id"]
			if not vistas.has(id):
				vistas.append(id)
		# complete_stage del nivel con nodos va diferido.
		if t % 30 == 0:
			await get_tree().process_frame
		t += 1
	assert_str(_flow.scene).override_failure_message("vistas: %s" % [vistas]).is_equal("credits")
	var todas: Array[String] = []
	for st: Dictionary in Stages.LIST:
		todas.append(st["id"] as String)
	assert_array(vistas).is_equal(todas)
	# Un campamento tras b1, b2, b3, el mini jefe y a1; tras a2 puede no haberlo (REQ-CAM-013).
	assert_int(campamentos).is_greater_equal(5)
	# Pasa la guarda de 0,25 s que deja la cinemática del final.
	for k: int in 30:
		_g.call("_physics_process", FRAME)
	_router.key_event("Enter", true, false)
	_router.key_event("Enter", false, false)
	_g.call("_physics_process", FRAME)
	assert_str(_flow.scene).is_equal("title")
