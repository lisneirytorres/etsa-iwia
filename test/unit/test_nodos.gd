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


func _nivel(con_enemigos: bool) -> NivelPrueba:
	var escena: PackedScene = load("res://src/nodes/nivel_prueba.tscn")
	var nivel: NivelPrueba = auto_free(escena.instantiate()) as NivelPrueba
	nivel.con_enemigos = con_enemigos
	add_child(nivel)
	return nivel


func test_nivel_coloca_a_etsa_y_los_enemigos_de_la_etapa() -> void:
	var nivel: NivelPrueba = _nivel(true)
	assert_vector(nivel.etsa.position).is_equal(nivel.layout.player_start)
	assert_object(nivel.etsa.terreno).is_not_null()
	var n0: int = Stages.LCF[Stages.LIST[nivel.etapa]["id"]]["n0"]
	assert_int(get_tree().get_nodes_in_group("enemigos").size()).is_equal(n0)
	remove_child(nivel)


func _sombra_quieta(nivel: NivelPrueba, lugar: Vector2) -> EnemigoBody:
	var datos := Enemy.make("sombra", lugar, nivel.etapa, 0, nivel.rng)
	datos.stun = 99.0
	var limites := Rect2(0, 0, 9999, 9999)
	return nivel.agregar_enemigo(datos, nivel.etsa.run, 0, nivel.etsa.terreno, limites)


func test_dardos_hieren_y_matan_a_una_sombra() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var etsa: EtsaBody = nivel.etsa
	var sombra: EnemigoBody = _sombra_quieta(nivel, etsa.position + Vector2(40, 0))
	var vida: float = sombra.datos.hp
	etsa.atacar(Vector2.RIGHT)
	for i: int in 20:
		await get_tree().physics_frame
	assert_float(sombra.datos.hp).is_less(vida)
	assert_int(etsa.municion).is_equal(etsa.run.ammo_max - 1)
	for k: int in 3:
		etsa.atacar(Vector2.RIGHT)
		for i: int in 20:
			await get_tree().physics_frame
	assert_bool(is_instance_valid(sombra)).is_false()
	remove_child(nivel)


func test_nanki_golpea_de_frente() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var etsa: EtsaBody = nivel.etsa
	var sombra: EnemigoBody = _sombra_quieta(nivel, etsa.position + Vector2(18, 0))
	etsa.arma = 1
	var vida: float = sombra.datos.hp
	etsa.atacar(Vector2.RIGHT)
	assert_float(sombra.datos.hp).is_less(vida)
	remove_child(nivel)


func test_dano_invulnerabilidad_y_escudo() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var etsa: EtsaBody = nivel.etsa
	var vida: float = etsa.run.hp
	assert_bool(etsa.recibir_dano(10.0, etsa.position + Vector2.RIGHT)).is_true()
	assert_float(etsa.run.hp).is_equal(vida - 10.0)
	# Invulnerable justo después del golpe.
	assert_bool(etsa.recibir_dano(10.0, etsa.position + Vector2.RIGHT)).is_false()
	for i: int in 50:
		await get_tree().physics_frame
	# Con el Tantar de frente, un golpe de 10 queda en 1,5: se absorbe.
	etsa.facing = Vector2.RIGHT
	etsa.escudo = true
	vida = etsa.run.hp
	assert_bool(etsa.recibir_dano(10.0, etsa.position + Vector2.RIGHT * 20)).is_false()
	assert_float(etsa.run.hp).is_equal(vida)
	remove_child(nivel)
