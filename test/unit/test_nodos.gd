extends GdUnitTestSuite
## Versión con nodos, fase 1: nivel de prueba con TileMapLayer y Etsa como CharacterBody2D.


func test_terreno_tiene_paredes_agua_y_barro() -> void:
	var mapa := TileMapData.new(3, 1)
	mapa.set_tile(0, 0, 3)
	mapa.set_tile(1, 0, 2)
	mapa.set_tile(2, 0, 10)
	var capa: TileMapLayer = auto_free(NivelPrueba.crear_terreno(mapa))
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


func test_etsa_es_un_character_body_con_colision_y_sprite() -> void:
	var etsa: Node = auto_free((load(PixelSpriteBuilder.ETSA) as PackedScene).instantiate())
	assert_object(etsa).is_instanceof(EtsaBody)
	assert_object(etsa.get_node("Sprite")).is_instanceof(AnimatedSprite2D)
	var forma: Shape2D = (etsa.get_node("Colision") as CollisionShape2D).shape
	assert_vector((forma as RectangleShape2D).size).is_equal(
		Vector2(Player.FEET_RADIUS * 2, Player.FEET_RADIUS * 2)
	)


func test_nivel_coloca_a_etsa_en_la_salida() -> void:
	var escena: PackedScene = load("res://src/nodes/nivel_prueba.tscn")
	var nivel: NivelPrueba = auto_free(escena.instantiate()) as NivelPrueba
	add_child(nivel)
	assert_vector(nivel.etsa.position).is_equal(nivel.layout.player_start)
	assert_object(nivel.etsa.terreno).is_not_null()
	remove_child(nivel)
