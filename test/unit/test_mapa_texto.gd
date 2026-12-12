extends GdUnitTestSuite
## Golden de los 6 mapas de texto contra la referencia de edits51 (REQ-NIV-001, P-NIV-01) y
## el reparto de enemigos con el mayor resto (nlSplit). Mapa, inicio y salida de cada nivel:
## REQ-RIO-020, REQ-DSH-001, REQ-EMB-001, REQ-MJF-001, REQ-DER-001 y REQ-MEG-001.

const REFERENCIA: String = "res://recursos/prototipo/referencia/referencia_mapas.json"
const NIVELES: Array[String] = ["b1", "b2", "b3", "mini", "a1", "a2"]

static var _ref: Dictionary = {}


func _referencia(id: String) -> Dictionary:
	if _ref.is_empty():
		var texto: String = FileAccess.get_file_as_string(REFERENCIA)
		_ref = (JSON.parse_string(texto) as Dictionary)["stages"]
	return _ref[id]


func _reg(id: String) -> int:
	for st: Dictionary in Stages.LIST:
		if st["id"] == id:
			return st.get("reg", 0)
	return 0


func test_req_niv_001_maps_match_the_page() -> void:
	for id: String in NIVELES:
		var m: MapaTexto = MapaTexto.generar(id, _reg(id))
		var ref: Dictionary = _referencia(id)["map"]
		assert_int(m.mapa.width).is_equal(ref["MW"] as int)
		assert_int(m.mapa.height).is_equal(ref["MH"] as int)
		var esperado: Array = ref["M"]
		var distintas: Array[int] = []
		for i: int in esperado.size():
			if m.mapa.tiles[i] != (esperado[i] as int):
				distintas.append(i)
		# El mini jefe empieza con la puerta de la arena cerrada (closeAmb al cargar).
		if id == "mini":
			for i: int in distintas:
				assert_int(esperado[i] as int).is_equal(14)
		else:
			assert_array(distintas).is_empty()


func test_start_exit_and_feathers() -> void:
	for id: String in NIVELES:
		var m: MapaTexto = MapaTexto.generar(id, _reg(id))
		var ref: Dictionary = _referencia(id)
		var p: Dictionary = ref["P"]
		assert_vector(MapaTexto.centro(m.inicio)).is_equal(
			Vector2(p["x"] as float, p["y"] as float)
		)
		var ex: Array = ref["map"]["ex"]
		assert_vector(MapaTexto.centro(m.salida)).is_equal(Vector2(ex[0] as float, ex[1] as float))
	assert_int(MapaTexto.generar("b1", 0).plumas.size()).is_equal(2)
	assert_int(MapaTexto.generar("b3", 0).plumas.size()).is_equal(1)
	assert_int(MapaTexto.generar("a2", 1).plumas.size()).is_equal(0)
	var altar: Array[Dictionary] = MapaTexto.generar("a1", 1).marcas.filter(
		func(d: Dictionary) -> bool: return d["c"] == "A"
	)
	assert_int(altar.size()).is_equal(1)


func test_nl_split_largest_remainder() -> void:
	assert_array(MapaTexto.repartir(12, [3, 4, 5])).is_equal([3, 4, 5])
	assert_array(MapaTexto.repartir(10, [3, 4, 5])).is_equal([3, 3, 4])
	assert_array(MapaTexto.repartir(14, [5, 2, 7])).is_equal([5, 2, 7])
	assert_array(MapaTexto.repartir(16, [4, 6, 6])).is_equal([4, 6, 6])
	assert_array(MapaTexto.repartir(3, [1, 1, 1, 1])).is_equal([1, 1, 1, 0])
	assert_array(MapaTexto.repartir(0, [3, 4])).is_equal([0, 0])


func test_zone_of_the_meganivel() -> void:
	assert_int(MapaTexto.zona_de(3, 21, 44, 44)).is_equal(0)
	assert_int(MapaTexto.zona_de(21, 40, 44, 44)).is_equal(1)
	assert_int(MapaTexto.zona_de(40, 21, 44, 44)).is_equal(2)
	assert_int(MapaTexto.zona_de(21, 3, 44, 44)).is_equal(3)
