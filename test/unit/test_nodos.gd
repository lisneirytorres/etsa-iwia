extends GdUnitTestSuite
## Versión con nodos, fase 1: nivel de prueba con TileMapLayer y Etsa como CharacterBody2D.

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


func test_el_terreno_guardado_es_el_mapa_de_la_etapa_e_invisible_en_el_juego() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var id: String = nivel.layout.stage_id
	var generado: TileMapData = LevelLayout.build(id, nivel.run, null).map
	assert_int(nivel.terreno.ancho).is_equal(generado.width)
	assert_int(nivel.terreno.alto).is_equal(generado.height)
	assert_array(Array(nivel.layout.map.tiles)).is_equal(Array(generado.tiles))
	assert_bool(nivel.terreno.visible).is_false()
	remove_child(nivel)


func test_pintar_una_casilla_en_la_escena_cambia_el_mapa_del_juego() -> void:
	var escena: PackedScene = load(ESCENA_NIVEL)
	var nivel: NivelPrueba = auto_free(escena.instantiate()) as NivelPrueba
	nivel.con_enemigos = false
	nivel.con_pantallas = false
	var terreno: Terreno = nivel.get_node("Terreno")
	var celda := Vector2i(-1, -1)
	for y: int in terreno.alto:
		for x: int in terreno.ancho:
			if celda.x < 0 and terreno.tipo_en(Vector2i(x, y)) == 0:
				celda = Vector2i(x, y)
	terreno.poner(celda, 4)
	add_child(nivel)
	assert_int(nivel.layout.map.tile(celda.x, celda.y)).is_equal(4)
	var centro := Vector2(celda * TileMapData.TS) + Vector2(8, 8)
	assert_bool(Proyectil.es_pared(nivel.terreno, centro)).is_true()
	remove_child(nivel)


func test_etsa_es_un_character_body_con_colision_y_sprite() -> void:
	var etsa: Node = auto_free((load(PixelSpriteBuilder.ETSA) as PackedScene).instantiate())
	assert_object(etsa).is_instanceof(EtsaBody)
	assert_object(etsa.get_node("Sprite")).is_instanceof(AnimatedSprite2D)
	var forma: Shape2D = (etsa.get_node("Colision") as CollisionShape2D).shape
	assert_vector((forma as RectangleShape2D).size).is_equal(
		Vector2(Player.FEET_RADIUS * 2, Player.FEET_RADIUS * 2)
	)


func _nivel(con_enemigos: bool, con_pantallas: bool = false) -> NivelPrueba:
	var escena: PackedScene = load(ESCENA_NIVEL)
	var nivel: NivelPrueba = auto_free(escena.instantiate()) as NivelPrueba
	nivel.con_enemigos = con_enemigos
	nivel.con_pantallas = con_pantallas
	add_child(nivel)
	return nivel


func test_nivel_coloca_a_etsa_y_los_enemigos_de_la_etapa() -> void:
	var nivel: NivelPrueba = _nivel(true)
	assert_vector(nivel.etsa.position).is_equal(nivel.layout.player_start)
	assert_object(nivel.etsa.terreno).is_not_null()
	var n0: int = Stages.LCF[Stages.LIST[nivel.etapa]["id"]]["n0"]
	var lazos: int = Stages.LZ.get(nivel.layout.stage_id, 0) * nivel.layout.feathers.size()
	assert_int(get_tree().get_nodes_in_group("enemigos").size()).is_equal(n0 + lazos)
	remove_child(nivel)


func _sombra_quieta(nivel: NivelPrueba, lugar: Vector2) -> EnemigoBody:
	var datos := Enemy.make("sombra", lugar, nivel.etapa, 0, nivel.rng)
	datos.stun = 99.0
	return nivel.agregar_enemigo(datos)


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


func _cuadros(n: int) -> void:
	for i: int in n:
		await get_tree().physics_frame


func test_caer_al_rio_quita_vida_y_vuelve_a_la_orilla() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var etsa: EtsaBody = nivel.etsa
	for t: Node in nivel.rio.get_children():
		(t as Node2D).position.y = 99999.0
	var vida: float = etsa.run.hp
	var orilla: Vector2 = nivel.rio.last_safe
	etsa.global_position = Vector2(20 * 16 + 8, 3 * 16 + 8)
	await _cuadros(30)
	var dano: float = maxf(5.0, GameRng.js_round(etsa.run.max_hp * 0.06))
	assert_float(etsa.run.hp).is_equal(vida - dano)
	assert_vector(etsa.global_position).is_equal(orilla)
	remove_child(nivel)


func test_un_tronco_lleva_a_etsa() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var tronco: Tronco = nivel.rio.get_child(0) as Tronco
	tronco.position.y = 60.0
	nivel.etsa.global_position = tronco.global_position + Vector2(0, 10)
	var y0: float = nivel.etsa.global_position.y
	await _cuadros(20)
	assert_float(nivel.etsa.global_position.y).is_greater(y0)
	assert_bool(nivel.rio.en_tronco).is_true()
	remove_child(nivel)


func test_soplar_las_plumas_abre_la_salida_y_termina_la_etapa() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var plumas: Array[Node] = get_tree().get_nodes_in_group("plumas")
	assert_int(plumas.size()).is_equal(nivel.layout.feathers.size())
	var revividas: int = nivel.run.revived
	var pluma: Pluma = plumas[0] as Pluma
	pluma.soplar(0.6)
	assert_bool(pluma.hecha).is_false()
	pluma.soplar(0.6)
	assert_bool(pluma.hecha).is_true()
	assert_bool(nivel.salida.abierta).is_false()
	for p: Node in plumas:
		(p as Pluma).revivir()
	assert_bool(nivel.salida.abierta).is_true()
	# La última pluma de la 4.1 cuenta un ave más (Stages.CUTF), como el juego.
	var extra: int = Stages.CUTF.get(nivel.layout.stage_id, 0)
	assert_int(nivel.run.revived).is_equal(revividas + plumas.size() + extra)
	nivel.etsa.global_position = nivel.salida.global_position
	await _cuadros(5)
	assert_bool(nivel.superada).is_true()
	remove_child(nivel)


func test_ojo_de_piedra_abre_el_cofre_sellado() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var cofre: Npc = null
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		if (n as Npc).tipo == "cofre":
			cofre = n as Npc
	nivel.usar(cofre)
	assert_bool(cofre.hecho).is_false()
	var puerta: int = nivel.layout.gen.sealed_gates[0]
	var ancho: int = nivel.layout.map.width
	var celda := Vector2i(puerta % ancho, puerta / ancho)
	assert_int(nivel.terreno.tipo_en(celda)).is_equal(14)
	assert_bool(Ojo.golpear_en(get_tree(), nivel.ojo.celda)).is_true()
	assert_int(nivel.terreno.tipo_en(celda)).is_equal(nivel.layout.gen.sealed_open_tile)
	assert_int(nivel.terreno.get_cell_tile_data(celda).get_collision_polygons_count(0)).is_equal(0)
	var cht: int = nivel.run.cht
	nivel.usar(cofre)
	assert_bool(cofre.hecho).is_true()
	assert_int(nivel.run.cht).is_equal(cht + Mechanisms.CHEST_CHT)
	remove_child(nivel)


func test_palanca_baja_el_puente() -> void:
	var nivel: NivelPrueba = _nivel(false)
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		if (n as Npc).tipo == "palanca":
			nivel.usar(n as Npc)
	for i: int in nivel.layout.gen.shortcut_gates:
		assert_int(nivel.layout.map.tiles[i]).is_equal(nivel.layout.gen.shortcut_open_tile)
	remove_child(nivel)


func test_copa_se_transparenta_con_etsa_debajo() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var copa: Sprite2D = null
	for c: Node in nivel.copas.get_children():
		if c is Sprite2D:
			copa = c as Sprite2D
			break
	nivel.etsa.set_physics_process(false)
	nivel.etsa.global_position = copa.position + Vector2(0, 4)
	nivel.copas._process(0.0)
	assert_float(copa.modulate.a).is_equal_approx(Copas.ALFA_ENCIMA, 0.01)
	assert_bool(nivel.copas.tapada).is_true()
	remove_child(nivel)


func test_lazo_persigue_de_mas_lejos_si_etsa_sopla() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var etsa: EtsaBody = nivel.etsa
	var datos := Enemy.make("lazo", etsa.position + Vector2(100, 0), nivel.etapa, 0, nivel.rng)
	datos.anchor = datos.pos
	datos.cd = 0.0
	var lazo: EnemigoBody = nivel.agregar_enemigo(datos)
	lazo._lazo(100.0, Vector2.LEFT, false)
	assert_bool(lazo.datos.st == "c").is_false()
	lazo._lazo(100.0, Vector2.LEFT, true)
	assert_bool(lazo.datos.st == "c").is_true()
	remove_child(nivel)


func test_emboscada_cierra_con_espinas_y_se_abre_al_vencer() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var emb: Emboscada = nivel.emboscada
	assert_int(emb.estado).is_equal(0)
	nivel.etsa.global_position = emb.position
	await _cuadros(3)
	assert_int(emb.estado).is_equal(1)
	assert_int(nivel.layout.map.tiles[emb._casillas[0]]).is_equal(14)
	await _cuadros(90)
	var oleada: Array[Node] = get_tree().get_nodes_in_group("enemigos")
	assert_int(oleada.size()).is_equal(2)
	for e: Node in oleada:
		(e as EnemigoBody).recibir_golpe(9999.0, Vector2.ZERO)
	await _cuadros(3)
	assert_int(emb.estado).is_equal(2)
	assert_int(nivel.layout.map.tiles[emb._casillas[0]]).is_not_equal(14)
	remove_child(nivel)


func test_soplar_con_e_y_comer_con_r() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var etsa: EtsaBody = nivel.etsa
	nivel.run.cht = 1
	nivel.run.hp = 50.0
	assert_bool(etsa.comer()).is_true()
	assert_float(nivel.run.hp).is_equal(50.0 + Mechanisms.EAT_HEAL)
	assert_int(nivel.run.cht).is_equal(0)
	assert_bool(etsa.comer()).is_false()
	remove_child(nivel)


func test_la_paloma_cura_abre_camino_y_gasta_una_llamada() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var llamadas: int = nivel.run.dove
	nivel.run.hp = 40.0
	LlamadaPaloma.llamar(nivel)
	assert_int(nivel.run.dove).is_equal(llamadas - 1)
	assert_float(nivel.run.hp).is_greater(40.0)
	assert_int(nivel.camino.size()).is_greater(0)
	assert_float(nivel.paloma_t).is_equal(BirdSystem.DOVE_REVEAL)
	remove_child(nivel)


func test_revivir_da_experiencia_y_suena() -> void:
	var nivel: NivelPrueba = _nivel(false)
	var exp_antes: int = nivel.run.exp
	var tonos: Array[String] = []
	nivel.efectos.ev.event.connect(func(t: String, _a: Array) -> void: tonos.append(t))
	(get_tree().get_nodes_in_group("plumas")[0] as Pluma).revivir()
	assert_int(nivel.run.exp).is_greater(exp_antes)
	assert_bool(tonos.has("tone")).is_true()
	remove_child(nivel)


func test_una_capa_del_flujo_pausa_el_mundo() -> void:
	var nivel: NivelPrueba = _nivel(false, true)
	# Al empezar se abre el códice de la paloma: el mundo se detiene.
	await _cuadros(3)
	assert_str(nivel.flow.overlay).is_equal("codex")
	assert_bool(nivel.mundo_activo).is_false()
	nivel.flow.overlay = ""
	await _cuadros(3)
	assert_bool(nivel.mundo_activo).is_true()
	remove_child(nivel)
