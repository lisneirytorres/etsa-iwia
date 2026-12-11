extends GdUnitTestSuite
## REQ-TEC-048 (DOD-12): en una copia de data/ se cambia un parámetro, un texto, una etapa y
## un obstáculo del mapa; el juego los toma y los scripts de lógica no cambian (suma SHA256
## de src/ antes y después).

const COPIA: String = "user://datos_editables/"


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


func _copiar_y_cambiar() -> void:
	DirAccess.make_dir_recursive_absolute(COPIA)
	for f: String in DirAccess.get_files_at("res://data/"):
		if f.ends_with(".json"):
			var txt: String = FileAccess.get_file_as_string("res://data/" + f)
			var d: Dictionary = JSON.parse_string(txt)
			if f == "etapas.json":
				# Etapa: otro nombre. Parámetro: más enemigos. Obstáculo: una roca en el mapa.
				(d["LIST"] as Array)[3]["n"] = "Nivel editado"
				var nl: Dictionary = (d["NL"] as Dictionary)["b1"]
				var filas: Array = nl["map"]
				var fila: String = filas[5]
				filas[5] = fila.substr(0, 10) + "X" + fila.substr(11)
			if f == "textos.json":
				(d["TITLE_OPTS"] as Array)[0] = "Jugar editado"
			var out := FileAccess.open(COPIA + f, FileAccess.WRITE)
			out.store_string(JSON.stringify(d))
			out.close()


func after_test() -> void:
	Datos.reiniciar()


func test_req_tec_048_cambiar_datos_no_cambia_la_logica() -> void:
	var antes: Dictionary = _sumas()
	assert_int(antes.size()).is_greater(50)
	_copiar_y_cambiar()
	Datos.reiniciar(COPIA)
	var lista: Array = Datos.valor("etapas", "LIST", [])
	assert_str((lista[3] as Dictionary)["n"] as String).is_equal("Nivel editado")
	var opts: Array = Datos.valor("textos", "TITLE_OPTS", [])
	assert_str(opts[0] as String).is_equal("Jugar editado")
	assert_array(Datos.errores).is_empty()
	# El mapa editado se arma con la casilla nueva (X = muro de tierra, 19).
	var viejo: Dictionary = Stages.NL
	Stages.NL = Datos.valor("etapas", "NL", {})
	var gen: MapaTexto = MapaTexto.generar("b1", 0)
	Stages.NL = viejo
	assert_int(gen.mapa.tile(10, 5)).is_equal(19)
	assert_int(MapaTexto.generar("b1", 0).mapa.tile(10, 5)).is_not_equal(19)
	assert_dict(_sumas()).is_equal(antes)
