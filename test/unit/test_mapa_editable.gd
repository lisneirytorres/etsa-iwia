# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Versión con nodos: mapa editable en el editor (Terreno pintable y Obstaculos que se mueven).

const ESCENA_NIVEL: String = "res://src/nodes/nivel_prueba.tscn"


func test_terreno_tiene_paredes_agua_y_barro() -> void:
	var mapa := TileMapData.new(3, 1)
	mapa.set_tile(0, 0, 3)
	mapa.set_tile(1, 0, 2)
	mapa.set_tile(2, 0, 10)
	var capa: TileMapLayer = auto_free(Terreno.crear(mapa))
	var pared: TileData = capa.get_cell_tile_data(Vector2i(0, 0))
	assert_int(pared.get_collision_polygons_count(0)).is_equal(1)
	assert_float(capa.get_cell_tile_data(Vector2i(1, 0)).get_custom_data("velocidad")).is_equal(
		Player.WATER_SPEED_MULT
	)
	assert_float(capa.get_cell_tile_data(Vector2i(2, 0)).get_custom_data("velocidad")).is_equal(
		Player.MUD_SPEED_MULT
	)
	# Fuera del mapa todo es pared, como en TileMapData.
	assert_object(capa.get_cell_tile_data(Vector2i(-1, 0))).is_not_null()
	assert_object(capa.get_cell_tile_data(Vector2i(3, 0))).is_not_null()


func test_el_terreno_guardado_es_el_mapa_de_la_etapa_e_invisible_en_el_juego(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	add_child(nivel)
	var id: String = nivel.layout.stage_id
	var generado: TileMapData = LevelLayout.build(id, nivel.run, null).map
	assert_int(nivel.terreno.ancho).is_equal(generado.width)
	assert_int(nivel.terreno.alto).is_equal(generado.height)
	assert_array(Array(nivel.layout.map.tiles)).is_equal(Array(generado.tiles))
	assert_bool(nivel.terreno.visible).is_false()
	assert_bool(nivel.obstaculos.visible).is_false()
	remove_child(nivel)


## Nivel sin agregar al árbol, para cambiar la escena antes de que empiece.
func _nivel_sin_empezar() -> NivelPrueba:
	var escena: PackedScene = load(ESCENA_NIVEL)
	var nivel: NivelPrueba = auto_free(escena.instantiate()) as NivelPrueba
	nivel.con_enemigos = false
	nivel.con_pantallas = false
	return nivel


## Primera casilla de pasto sin ningún obstáculo encima.
func _celda_libre(nivel: NivelPrueba) -> Vector2i:
	var terreno: Terreno = nivel.get_node("Terreno")
	var ocupadas: Array[Vector2i] = []
	for o: Node in nivel.get_node("Obstaculos").get_children():
		ocupadas.append((o as Obstaculo).casilla())
	for y: int in terreno.alto:
		for x: int in terreno.ancho:
			var c := Vector2i(x, y)
			if terreno.tipo_en(c) == 0 and not ocupadas.has(c):
				return c
	return Vector2i(-1, -1)


func test_pintar_una_casilla_en_la_escena_cambia_el_mapa_del_juego(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var celda: Vector2i = _celda_libre(nivel)
	(nivel.get_node("Terreno") as Terreno).poner(celda, 4)
	add_child(nivel)
	assert_int(nivel.layout.map.tile(celda.x, celda.y)).is_equal(4)
	assert_bool(Proyectil.es_pared(nivel.terreno, Obstaculo.centro(celda))).is_true()
	remove_child(nivel)


func test_mover_un_arbol_en_la_escena_lo_mueve_en_el_juego(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var arbol: Obstaculo = nivel.get_node("Obstaculos/Arbol")
	var antes: Vector2i = arbol.casilla()
	var despues: Vector2i = _celda_libre(nivel)
	# Sin pegar al centro de la casilla: el juego usa la casilla que tiene debajo.
	arbol.position = Obstaculo.centro(despues) + Vector2(5, -3)
	arbol.variante = 2
	add_child(nivel)
	assert_int(nivel.layout.map.tile(despues.x, despues.y)).is_equal(3)
	assert_int(nivel.layout.map.tile(antes.x, antes.y)).is_equal(0)
	assert_bool(Proyectil.es_pared(nivel.terreno, Obstaculo.centro(despues))).is_true()
	assert_bool(Proyectil.es_pared(nivel.terreno, Obstaculo.centro(antes))).is_false()
	var id: int = despues.y * nivel.layout.map.width + despues.x
	var copa: Array = nivel.pintor.cans.filter(func(c: Dictionary) -> bool: return c["id"] == id)
	assert_int(copa.size()).is_equal(1)
	assert_int(copa[0]["v"] as int).is_equal(2)
	remove_child(nivel)


func test_las_espinas_que_abre_el_ojo_son_las_del_nodo_espinas(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var espinas: Obstaculo = nivel.get_node("Obstaculos/Espinas")
	add_child(nivel)
	var c: Vector2i = espinas.casilla()
	var id: int = c.y * nivel.layout.map.width + c.x
	assert_array(Array(nivel.layout.gen.sealed_gates)).is_equal([id])
	remove_child(nivel)


func test_generar_mapa_nuevo_cambia_el_mapa_y_el_juego_lo_usa(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var terreno: Terreno = nivel.get_node("Terreno")
	var original: PackedByteArray = terreno.leer().tiles
	terreno.semilla_mapa = 25
	terreno.generar_mapa_nuevo()
	assert_int(terreno.semilla_usada).is_equal(25)
	add_child(nivel)
	var nuevo := LevelLayout.build(nivel.layout.stage_id, nivel.run, null, 25)
	assert_array(Array(nivel.layout.map.tiles)).is_equal(Array(nuevo.map.tiles))
	assert_array(Array(nivel.layout.map.tiles)).is_not_equal(Array(original))
	assert_int(nivel.get_node("Obstaculos").get_child_count()).is_greater(0)
	assert_array(nivel.layout.feathers).is_equal(nuevo.feathers)
	assert_int(nivel.rio.get_child_count()).is_equal(nuevo.logs.size())
	remove_child(nivel)


func test_volver_al_mapa_original(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var terreno: Terreno = nivel.get_node("Terreno")
	terreno.semilla_mapa = 7
	terreno.generar_mapa_nuevo()
	terreno.volver_al_mapa_original()
	assert_int(terreno.semilla_usada).is_equal(-1)
	add_child(nivel)
	var original := LevelLayout.build(nivel.layout.stage_id, nivel.run, null)
	assert_array(Array(nivel.layout.map.tiles)).is_equal(Array(original.map.tiles))
	remove_child(nivel)


func test_varios_mapas_nuevos_se_pueden_jugar(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	for semilla: int in [1, 2, 3, 500, 99999]:
		var nivel: NivelPrueba = _nivel_sin_empezar()
		nivel.con_enemigos = true
		var terreno: Terreno = nivel.get_node("Terreno")
		terreno.semilla_mapa = semilla
		terreno.generar_mapa_nuevo()
		add_child(nivel)
		(
			assert_bool(nivel.layout.map.solid_at(nivel.etsa.position.x, nivel.etsa.position.y))
			. is_false()
		)
		assert_int(get_tree().get_nodes_in_group("plumas").size()).is_equal(2)
		remove_child(nivel)
