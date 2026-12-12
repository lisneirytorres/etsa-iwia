extends GdUnitTestSuite
## Aves, plumas y objetos de los niveles como sprites editables (assets/personajes/aves/ y
## assets/objetos/).

const OBJETOS: Dictionary = {
	SceneryArt.COFRE: ["cerrado", "abierto"],
	SceneryArt.PALANCA: ["apagada", "activada"],
	SceneryArt.ALTAR: ["quieto"],
	SceneryArt.JAULA_PERICO: ["cerrada", "rota"],
	SceneryArt.JAULA_AVES: ["cerrada", "abierta"],
	SceneryArt.PALMERA: ["baja", "baja_fruto", "alta", "alta_fruto"],
	SceneryArt.CHONTADURO: ["quieto"],
	SceneryArt.DERRUMBE: ["roca"],
	SceneryArt.NANKI: ["arriba", "lateral"],
	SceneryArt.ESCUDO: ["quieto"],
	SceneryArt.RIO:
	[
		"tronco_punta",
		"tronco_cuerpo",
		"tronco_fin",
		"canoa_proa",
		"canoa_cuerpo",
		"canoa_banco",
		"canoa_popa",
	],
}


func after_test() -> void:
	Sprites.dove_collar = false


func _especies() -> Array:
	var sps: Array = Birds.SPL.duplicate()
	sps.append_array(["perico", "paloma"])
	return sps


func _tiene(escena: String, anim: String) -> bool:
	var sf: SpriteFrames = PixelSpriteBuilder.look(escena)["frames"]
	return sf.has_animation(anim) and sf.get_frame_count(anim) > 0


func test_cada_ave_tiene_sus_alas_y_su_pluma() -> void:
	for sp: String in _especies():
		(
			assert_bool(_tiene(BirdsDraw.escena(sp), "alas_abajo"))
			. override_failure_message(sp)
			. is_true()
		)
		assert_bool(_tiene(BirdsDraw.escena(sp), "alas_arriba")).is_true()
		assert_bool(_tiene(BirdsDraw.escena_pluma(sp), "quieta")).is_true()
	assert_bool(_tiene(BirdsDraw.escena("garza"), "quieta")).is_true()
	assert_bool(_tiene(BirdsDraw.escena("paloma"), "alas_arriba_collar")).is_true()


func test_cada_objeto_tiene_sus_estados() -> void:
	for escena: String in OBJETOS:
		for anim: String in OBJETOS[escena]:
			(
				assert_bool(_tiene(escena, anim))
				. override_failure_message(escena + " " + anim)
				. is_true()
			)


func test_el_aleteo_y_el_collar_eligen_la_animacion() -> void:
	assert_str(BirdsDraw.animacion("tucan", 1.0)).is_equal("alas_arriba")
	assert_str(BirdsDraw.animacion("tucan", -1.0)).is_equal("alas_abajo")
	assert_str(BirdsDraw.animacion("garza", 1.0)).is_equal("quieta")
	Sprites.dove_collar = true
	assert_str(BirdsDraw.animacion("paloma", 1.0)).is_equal("alas_arriba_collar")


func test_una_especie_sin_carpeta_usa_el_perico() -> void:
	assert_str(BirdsDraw.escena("ave_nueva")).is_equal(BirdsDraw.escena("perico"))


func test_ave_y_silueta_se_dibujan_con_su_sprite() -> void:
	var g := RecordingGfx.new()
	g.begin()
	BirdsDraw.bird(g, Vector2(40, 40), "guacamayo", 1.0, false, 1)
	BirdsDraw.bird_sil(g, Vector2(80, 40), "guacamayo")
	var imgs: Array[Dictionary] = g.of("image")
	assert_int(imgs.size()).is_equal(2)
	assert_int(g.of("rect").size()).is_equal(0)
	var lk: Dictionary = PixelSpriteBuilder.look(BirdsDraw.escena("guacamayo"))
	assert_vector(imgs[0]["at"] as Vector2).is_equal(Vector2(40, 40) + (lk["offset"] as Vector2))


func test_la_silueta_es_de_un_solo_color() -> void:
	var src: Image = SceneryArt.frame(BirdsDraw.escena("tucan"), "alas_abajo", 0.0)
	var g := RecordingGfx.new()
	g.begin()
	BirdsDraw.bird_sil(g, Vector2.ZERO, "tucan")
	var sil: Image = BirdsDraw._siluetas[src.get_instance_id()]
	for y: int in sil.get_height():
		for x: int in sil.get_width():
			var c: Color = sil.get_pixel(x, y)
			if c.a > 0.0:
				assert_object(c).is_equal(BirdsDraw.SIL_COLOR)


func test_cofre_y_palmera_del_nivel_usan_su_sprite() -> void:
	var g := RecordingGfx.new()
	g.begin()
	ActorsDraw.npc(g, {"k": "cofre", "done": true}, Vector2(50, 50), 0.0, true)
	ActorsDraw.palm(g, 100, 42, true, 0)
	assert_int(g.of("image").size()).is_equal(2)
	assert_int(g.of("rect").size()).is_equal(0)


## Las piezas del tronco cubren justo su alto: punta, cuerpo repetido y fin.
func test_el_tronco_apila_sus_piezas_hasta_su_alto() -> void:
	var g := RecordingGfx.new()
	g.begin()
	ActorsDraw.river_log(g, 50, 10, 38, false)
	var filas: float = 0.0
	var fondo: float = 0.0
	for c: Dictionary in g.of("image"):
		filas += (c["size"] as Vector2).y
		fondo = maxf(fondo, (c["at"] as Vector2).y + (c["size"] as Vector2).y)
	assert_float(filas).is_equal(38.0)
	assert_float(fondo).is_equal(48.0)
	assert_int(g.of("rect").size()).is_equal(0)


func test_la_canoa_lleva_el_banco_en_la_mitad() -> void:
	var g := RecordingGfx.new()
	g.begin()
	ActorsDraw.river_log(g, 50, 10, 38, true)
	var banco: Dictionary = g.of("image")[-1]
	assert_float((banco["at"] as Vector2).y).is_equal(29.0)
