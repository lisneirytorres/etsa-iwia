extends GdUnitTestSuite
## REQ-TEC-048 (DOD-12): en una copia de data/ se cambian personajes, textos, escenas,
## mapas y obstáculos; el juego los toma y los scripts de lógica no cambian (suma SHA256 de
## src/ antes y después). REQ-ALC-010; REQ-TEC-041 a 046 y 048.

const COPIA: String = "user://datos_editables/"

var _nl: Dictionary
var _list: Array
var _credits: Array


func before_test() -> void:
	_nl = Stages.NL
	_list = Stages.LIST
	_credits = Texts.CREDITS


func after_test() -> void:
	Datos.reiniciar()
	Personajes.recargar()
	Stages.NL = _nl
	Stages.LIST = _list
	Texts.CREDITS = _credits


func _sumas() -> Dictionary:
	var s: Dictionary = {}
	var pila: Array[String] = ["res://src/"]
	while not pila.is_empty():
		var dir: String = pila.pop_back()
		for d: String in DirAccess.get_directories_at(dir):
			pila.append(dir + d + "/")
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".gd"):
				s[dir + f] = FileAccess.get_sha256(dir + f)
	return s


## Copia data/ y aplica cambio(nombre, datos) a cada archivo.
func _copiar(cambio: Callable) -> void:
	DirAccess.make_dir_recursive_absolute(COPIA)
	for f: String in DirAccess.get_files_at("res://data/"):
		if f.ends_with(".json"):
			var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + f))
			cambio.call(f.get_basename(), d)
			var out := FileAccess.open(COPIA + f, FileAccess.WRITE)
			out.store_string(JSON.stringify(d))
			out.close()
	Datos.reiniciar(COPIA)
	Personajes.recargar()
	Stages.NL = Datos.valor("etapas", "NL", {})
	Stages.LIST = Datos.valor("etapas", "LIST", [])
	Texts.CREDITS = Datos.valor("textos", "CREDITS", [])


func _cambios(nombre: String, d: Dictionary) -> void:
	if nombre == "etapas":
		(d["LIST"] as Array)[3]["n"] = "Nivel editado"
		var b1: Dictionary = (d["NL"] as Dictionary)["b1"]
		var filas: Array = b1["map"]
		var fila: String = filas[5]
		filas[5] = fila.substr(0, 10) + "X" + fila.substr(11)
		(b1["g"] as Array).append(
			{"n": "Grupo agregado", "o": 4, "r": [3, 4, 8, 12], "w": 3, "mix": ["sombra"]}
		)
	if nombre == "textos":
		(d["TITLE_OPTS"] as Array)[0] = "Jugar editado"
		var cr: Array = d["CREDITS"]
		cr[cr.find("Gracias por jugar")] = "Gracias por jugar (editado)"
	if nombre == "personajes":
		d["ETSA"]["vida"] = 150
		d["OBSTACULOS"]["espinas_dano"] = 10


func _nivel(id: String) -> Nivel:
	var i: int = -1
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			i = k
	var run: RunState = RunState.new_run()
	var rng := GameRng.new()
	rng.set_seed(1)
	var n: Nivel = Nivel.crear(i, run, GameEvents.new(), rng, false)
	add_child(n)
	auto_free(n)
	return n


func test_req_tec_048_cambiar_datos_no_cambia_la_logica() -> void:
	var antes: Dictionary = _sumas()
	assert_int(antes.size()).is_greater(50)
	_copiar(_cambios)
	assert_array(Datos.errores).is_empty()
	# Escena (etapa) y texto de menú.
	assert_str(Stages.LIST[3]["n"] as String).is_equal("Nivel editado")
	var opts: Array = Datos.valor("textos", "TITLE_OPTS", [])
	assert_str(opts[0] as String).is_equal("Jugar editado")
	# Diálogos y textos: los créditos.
	assert_bool(Texts.CREDITS.has("Gracias por jugar (editado)")).is_true()
	# Personaje: la vida de Etsa.
	assert_float(RunState.new_run().max_hp).is_equal(150.0)
	# Mapa: la casilla editada es tierra (X = 19).
	assert_int(MapaTexto.generar("b1", 0).mapa.tile(10, 5)).is_equal(19)
	assert_dict(_sumas()).is_equal(antes)


func test_espinas_editadas_quitan_10() -> void:
	_copiar(_cambios)
	var n: Nivel = _nivel("a1")
	n.etsa.escudo_plumas = 0
	for y: int in n.mapa.height:
		for x: int in n.mapa.width:
			if n.mapa.tile(x, y) == 20 and n.etsa.inv <= 0:
				n.etsa.global_position = MapaTexto.centro(Vector2i(x, y))
				var hp: float = n.run.hp
				n.paso(1.0 / 60.0, InputFrame.new())
				assert_float(hp - n.run.hp).is_equal(10.0)
				return
	fail("sin espinas del suelo")


func test_grupo_agregado_aparece_en_el_nivel_1() -> void:
	_copiar(_cambios)
	var n: Nivel = _nivel("b1")
	var hay: bool = false
	for t: String in n.plan:
		hay = hay or t.contains("Grupo agregado")
	assert_bool(hay).is_true()
	var dentro: int = 0
	for e: EnemigoBody in n.enemigos():
		var c := Vector2i(floori(e.global_position.x / 16), floori(e.global_position.y / 16))
		if c.x >= 3 and c.x <= 8 and c.y >= 4 and c.y <= 12:
			dentro += 1
	assert_int(dentro).is_greater(0)
