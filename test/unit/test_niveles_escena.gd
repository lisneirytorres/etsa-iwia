extends GdUnitTestSuite
## Niveles de la fase final como escenas editables (assets/niveles/): el suelo es un
## Terreno pintado con paletas PNG, las marcas se mueven a mano y el juego lee la escena.

const IDS: Array[String] = ["b1", "b2", "b3", "mini", "a1", "a2"]


func _indice(id: String) -> int:
	for i: int in Stages.LIST.size():
		if Stages.LIST[i]["id"] == id:
			return i
	return -1


func _nivel(id: String) -> Nivel:
	var rng := GameRng.new()
	rng.set_seed(7)
	var i: int = _indice(id)
	var n: Nivel = Nivel.crear(i, GameFlow.preset(i), GameEvents.new(), rng, false)
	add_child(n)
	auto_free(n)
	return n


func test_cada_escena_tiene_el_mapa_de_texto() -> void:
	for id: String in IDS:
		var escena: MapaNivel = auto_free(MapaNivel.cargar(id))
		var leido: MapaTexto = escena.leer()
		var texto: MapaTexto = MapaTexto.generar(id, HorneadoNivel.region_de(id))
		assert_array(Array(leido.mapa.tiles)).override_failure_message(id).is_equal(
			Array(texto.mapa.tiles)
		)
		assert_vector(Vector2(leido.inicio)).is_equal(Vector2(texto.inicio))
		assert_vector(Vector2(leido.salida)).is_equal(Vector2(texto.salida))
		assert_array(leido.plumas).is_equal(texto.plumas)
		assert_array(leido.marcas).contains_exactly_in_any_order(texto.marcas)


func test_lo_pintado_a_mano_llega_al_juego() -> void:
	var escena: MapaNivel = auto_free(MapaNivel.cargar("b1"))
	escena.terreno().poner(Vector2i(10, 5), 19)
	var pluma: MarcaNivel = escena.get_node("Marcas/Pluma1")
	pluma.position = MapaTexto.centro(Vector2i(12, 6))
	var leido: MapaTexto = escena.leer()
	assert_int(leido.mapa.tile(10, 5)).is_equal(19)
	assert_vector(Vector2(leido.plumas[0])).is_equal(Vector2(12, 6))


func test_el_suelo_se_ve_y_usa_la_paleta_de_su_region() -> void:
	for id: String in ["b1", "a1"]:
		var n: Nivel = _nivel(id)
		var reg: int = HorneadoNivel.region_de(id)
		assert_bool(n.terreno.visible).is_true()
		assert_str(n.terreno.tile_set.resource_path).is_equal(HorneadoNivel.ruta_tile_set(reg))
		assert_object(n.get_node_or_null("Fondo")).is_null()


func test_la_fila_del_arbol_elige_su_copa() -> void:
	var n: Nivel = _nivel("b1")
	for copa: Node in n.copas.get_children():
		var s: Sprite2D = copa as Sprite2D
		if s == null or not copa.has_meta("casilla"):
			continue
		var id: int = copa.get_meta("casilla")
		var celda := Vector2i(id % n.mapa.width, id / n.mapa.width)
		var v: int = n.terreno.fila_en(celda) % HorneadoNivel.COPAS
		assert_str(s.texture.resource_path).is_equal(HorneadoNivel.ruta_copa(0, v))
		return
	fail("sin copas en el Nivel 1")


func test_las_casillas_que_cambian_se_repintan() -> void:
	var n: Nivel = _nivel("a1")
	var c := Vector2i(10, 8)
	n.mapa.set_tile(c.x, c.y, 19)
	n.repintar(PackedInt32Array([c.y * n.mapa.width + c.x]))
	assert_int(n.terreno.tipo_en(c)).is_equal(19)
	assert_object(n.mini_img.get_pixel(c.x, c.y)).is_equal(Color(MapPainter.mini_color(19, 1)))


func test_las_paletas_son_png_editables() -> void:
	for reg: int in 2:
		var t: Texture2D = load(HorneadoNivel.ruta_paleta(reg))
		assert_int(t.get_width()).is_equal(Terreno.TIPOS * TileMapData.TS)
		assert_int(t.get_height()).is_equal(Terreno.FILAS * TileMapData.TS)
		for v: int in HorneadoNivel.COPAS:
			assert_bool(ResourceLoader.exists(HorneadoNivel.ruta_copa(reg, v))).is_true()
