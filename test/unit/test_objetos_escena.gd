# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Versión con nodos: Etsa, plumas, salida, ojo de piedra, cofre, palanca, emboscada y
## enemigos del comienzo salen de la escena (se mueven en el editor).

const ESCENA_NIVEL: String = "res://src/nodes/nivel_prueba.tscn"


func _nivel_sin_empezar() -> NivelPrueba:
	var nivel: NivelPrueba = auto_free((load(ESCENA_NIVEL) as PackedScene).instantiate())
	nivel.con_enemigos = false
	nivel.con_pantallas = false
	return nivel


func test_los_objetos_guardados_estan_donde_los_pone_el_generador(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	add_child(nivel)
	var gen := LevelLayout.build(nivel.layout.stage_id, nivel.run, null)
	var lay: LevelLayout = nivel.layout
	assert_vector(lay.player_start).is_equal(gen.player_start)
	assert_array(lay.feathers).is_equal(gen.feathers)
	assert_vector(lay.exit_pos).is_equal(gen.exit_pos)
	assert_int(lay.eye_index).is_equal(gen.eye_index)
	assert_array(lay.npcs).is_equal(gen.npcs)
	assert_vector(lay.arena_pos).is_equal(gen.arena_pos)
	assert_float(lay.arena_radius).is_equal(gen.arena_radius)
	assert_int(lay.arena_state).is_equal(gen.arena_state)
	assert_array(Array(lay.map.tiles)).is_equal(Array(gen.map.tiles))
	remove_child(nivel)


func test_mover_etsa_y_una_pluma_en_la_escena(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	nivel.con_enemigos = true
	var pluma: Pluma = nivel.get_node("Objetos/Pluma")
	pluma.position += Vector2(16, 0)
	var etsa: Node2D = nivel.get_node("Actores/Etsa")
	etsa.position += Vector2(0, 16)
	var inicio: Vector2 = etsa.position
	add_child(nivel)
	assert_vector(nivel.etsa.position).is_equal(inicio)
	assert_vector(nivel.layout.player_start).is_equal(inicio)
	assert_vector(nivel.layout.feathers[0]["pos"] as Vector2).is_equal(pluma.position)
	# Los lazo cuidan la pluma donde esté ahora.
	var cerca: int = 0
	for nodo: Node in get_tree().get_nodes_in_group("enemigos"):
		var e: EnemigoBody = nodo as EnemigoBody
		if e.datos.kind == "lazo" and e.datos.anchor.distance_to(pluma.position) < 30:
			cerca += 1
	assert_int(cerca).is_equal(Stages.LZ[nivel.layout.stage_id] as int)
	remove_child(nivel)


func test_mover_el_ojo_de_piedra_mueve_su_roca(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var ojo: Ojo = nivel.get_node("Objetos/Ojo")
	var antes := Vector2i((ojo.position / TileMapData.TS).floor())
	var despues := antes + Vector2i(0, 1)
	ojo.position = Obstaculo.centro(despues)
	add_child(nivel)
	var mapa: TileMapData = nivel.layout.map
	assert_int(mapa.tile(despues.x, despues.y)).is_equal(MapaEscena.OJO)
	assert_int(mapa.tile(antes.x, antes.y)).is_not_equal(MapaEscena.OJO)
	assert_bool(Proyectil.es_pared(nivel.terreno, Obstaculo.centro(despues))).is_true()
	assert_bool(Ojo.golpear_en(get_tree(), despues)).is_true()
	assert_bool(ojo.activo).is_true()
	remove_child(nivel)


func test_los_enemigos_del_comienzo_salen_de_inicio_enemigo(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	nivel.con_enemigos = true
	var inicio: InicioEnemigo = nivel.get_node("Enemigos/InicioEnemigo")
	inicio.tipo = "murci"
	var lugar: Vector2 = inicio.position
	add_child(nivel)
	var hallado: bool = false
	for nodo: Node in get_tree().get_nodes_in_group("enemigos"):
		var e: EnemigoBody = nodo as EnemigoBody
		hallado = hallado or (e.datos.kind == "murci" and e.datos.pos.distance_to(lugar) < 1)
	assert_bool(hallado).is_true()
	remove_child(nivel)


func test_los_obstaculos_se_dibujan_con_sprites_para_elegirlos_con_un_clic() -> void:
	var arbol: Obstaculo = auto_free(
		(load("res://assets/nivel/arbol.tscn") as PackedScene).instantiate()
	)
	arbol.variante = 2
	var tronco: Sprite2D = arbol.get_node("Casilla")
	assert_object(tronco.region_rect).is_equal(Rect2(3 * TileMapData.TS, 0, 16, 16))
	var copa: Sprite2D = arbol.get_node("Copa")
	assert_str(copa.texture.resource_path).is_equal(Obstaculo.COPA_PNG % 2)


func test_los_troncos_guardados_son_los_del_generador(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	add_child(nivel)
	var gen := LevelLayout.build(nivel.layout.stage_id, nivel.run, null)
	var troncos: Array[Node] = nivel.rio.get_children()
	assert_int(troncos.size()).is_equal(gen.logs.size())
	for i: int in gen.logs.size():
		var t: Tronco = troncos[i] as Tronco
		var lg: Dictionary = gen.logs[i]
		assert_vector(t.position).is_equal(Vector2(lg["x"] as float, lg["y"] as float))
		assert_float(t.velocidad).is_equal(lg["vy"] as float)
		assert_bool(t.canoa).is_equal(lg["c"] as bool)
	remove_child(nivel)


func test_un_tronco_movido_baja_desde_su_lugar_con_su_velocidad(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var tronco: Tronco = nivel.get_node("Rio/Tronco")
	tronco.position.y = 60.0
	tronco.velocidad = 30.0
	add_child(nivel)
	for i: int in 10:
		await get_tree().physics_frame
	# 10 cuadros de física a 60 por segundo = 1/6 s: 30 px/s * 1/6 s = 5 px.
	assert_float(tronco.position.y).is_equal_approx(65.0, 0.6)
	remove_child(nivel)


func test_las_zonas_con_nombre_salen_de_la_escena(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var nivel: NivelPrueba = _nivel_sin_empezar()
	var zona: ZonaNombre = nivel.get_node("Zonas").get_child(0)
	zona.nombre = "Zona de prueba"
	zona.position = (nivel.get_node("Actores/Etsa") as Node2D).position
	add_child(nivel)
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert_str(nivel.zona_nombre).is_equal("Zona de prueba")
	remove_child(nivel)
