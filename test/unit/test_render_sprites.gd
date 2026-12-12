extends GdUnitTestSuite
## Sprites, aves y escenarios (src/render): port de L319-L472, L1526-L1615, L3155.

var _g: RecordingGfx


func before_test() -> void:
	_g = RecordingGfx.new()
	_g.begin()
	Sprites.amu_worn = false
	Sprites.dove_collar = true
	Sprites.amu_flash = 0.0
	Sprites.top_scene = false


func test_tx_alignment_matches_the_prototype() -> void:
	var w: int = Gfx.tw("Hola", 8) + 1
	_g.tx("Hola", 100, 50, Color.WHITE, 8, 0)
	_g.tx("Hola", 100, 50, Color.WHITE, 8, 1)
	_g.tx("Hola", 100, 50, Color.WHITE, 8, 2)
	_g.tx("Hola", 100, 50, Color.WHITE, 14, 1)
	var im: Array[Dictionary] = _g.of("image")
	assert_vector(im[0]["at"] as Vector2).is_equal(Vector2(100, 49))
	assert_vector(im[1]["at"] as Vector2).is_equal(Vector2(Gfx.r0(100 - w / 2.0), 49))
	assert_vector(im[2]["at"] as Vector2).is_equal(Vector2(100 - w, 49))
	var w2: int = Gfx.tw("Hola", 14) + 1
	assert_vector(im[3]["at"] as Vector2).is_equal(Vector2(Gfx.r0(100 - w2 / 2.0), 47))


func test_tx_partial_letters_use_a_region() -> void:
	_g.tx("Hola mundo", 10, 10, Color.WHITE, 8, 0, 3)
	var im: Array[Dictionary] = _g.of("image")
	assert_int(im.size()).is_equal(1)
	assert_float((im[0]["size"] as Vector2).x).is_equal(float(Gfx.tw("Hol", 8) + 1))


func test_etsa_amu_local() -> void:
	assert_dict(Sprites.etsa_amu_local(0, false)).is_equal({"mode": "side", "px": -4, "py": -11})
	assert_dict(Sprites.etsa_amu_local(2, false)).is_equal({"mode": "side", "px": -4, "py": -10})
	assert_dict(Sprites.etsa_amu_local(5, false)).is_equal({"mode": "front", "px": -1, "py": -13})
	assert_dict(Sprites.etsa_amu_local(6, true)).is_equal({"mode": "back", "px": -1, "py": -16})


func test_draw_etsa_places_the_sprite_and_collar() -> void:
	Sprites.draw_etsa(_g, Vector2(100.4, 120.6), 0, false, false)
	assert_vector(_g.of("image")[0]["at"] as Vector2).is_equal(Vector2(89, 90))
	assert_int(_g.of("rect").size()).is_equal(0)
	_g.begin()
	Sprites.draw_etsa(_g, Vector2(100, 120), 0, true, false)
	assert_vector(_g.of("image")[0]["at"] as Vector2).is_equal(Vector2(111, 89))
	_g.begin()
	Sprites.amu_worn = true
	Sprites.draw_etsa(_g, Vector2(100, 120), 5, false, false)
	assert_int(_g.of("rect").size()).is_greater(10)
	_g.begin()
	Sprites.top_scene = true
	Sprites.draw_etsa(_g, Vector2(100, 120), 5, false, false)
	assert_int(_g.of("rect").size()).is_equal(0)
	assert_int(_g.depth).is_equal(0)


func test_pendant_pixels() -> void:
	Sprites.draw_pendant(_g, Vector2(50, 50), 1, 0.0, false)
	assert_int(_g.of("rect").size()).is_equal(11)
	_g.begin()
	Sprites.draw_pendant(_g, Vector2(50, 50), 2, 1.0, true)
	var r: Array[Dictionary] = _g.of("rect")
	assert_int(r.size()).is_equal(4 + 25)
	assert_vector(r[4]["at"] as Vector2).is_equal(Vector2(50, 44))
	assert_vector(r[4]["size"] as Vector2).is_equal(Vector2(2, 2))


func test_frame_box_background_and_corners() -> void:
	Sprites.frame_box(_g, 10, 20, 40, 30)
	var r: Array[Dictionary] = _g.of("rect")
	assert_vector(r[0]["at"] as Vector2).is_equal(Vector2(10, 20))
	assert_vector(r[0]["size"] as Vector2).is_equal(Vector2(40, 30))
	assert_bool((r[0]["color"] as Color).is_equal_approx(Sprites.C_FRAME_BG)).is_true()
	var stars: int = (
		r.filter(func(c: Dictionary) -> bool: return c["color"] == Sprites.C_FRAME_STAR).size()
	)
	assert_int(stars).is_equal(8)


func test_birds_of_every_species() -> void:
	for k: String in Birds.BC.keys():
		_g.begin()
		BirdsDraw.bird(_g, Vector2(40, 40), k, 1.0, false, 1.0)
		BirdsDraw.bird_sil(_g, Vector2(40, 40), k)
		BirdsDraw.feather_ico(_g, Vector2(40, 40), k, 0.3)
		# Ave, silueta y pluma: una imagen cada una (sprites de assets/personajes/aves/).
		assert_int(_g.of("image").size()).is_equal(3)
		assert_int(_g.depth).is_equal(0)


func test_bird_silhouette_is_one_color() -> void:
	BirdsDraw.bird_sil(_g, Vector2(40, 40), "guacamayo")
	var src: Image = SceneryArt.frame(BirdsDraw.escena("guacamayo"), "alas_abajo", 0.0)
	var sil: Image = BirdsDraw._siluetas[src.get_instance_id()]
	for y: int in sil.get_height():
		for x: int in sil.get_width():
			if sil.get_pixel(x, y).a > 0.0:
				assert_bool(sil.get_pixel(x, y) == BirdsDraw.SIL_COLOR).is_true()


func test_dove_collar_follows_the_flag() -> void:
	assert_str(BirdsDraw.animacion("paloma", 1.0)).is_equal("alas_arriba_collar")
	Sprites.dove_collar = false
	assert_str(BirdsDraw.animacion("paloma", 1.0)).is_equal("alas_arriba")


func test_dove_big_and_iwia16() -> void:
	Sprites.dove_big(_g, Vector2(236, 86), 1.3, true, true)
	assert_vector(_g.of("image")[0]["size"] as Vector2).is_not_equal(Vector2.ZERO)
	_g.begin()
	Sprites.draw_iwia16(_g, Vector2(252, 126), 0.0)
	var im: Dictionary = _g.of("image")[0]
	assert_vector(im["size"] as Vector2).is_equal(Vector2(92, 106))
	assert_vector(im["at"] as Vector2).is_equal(Vector2(252 - 46, 126 - 105))
	assert_int(Sprites.iwia16_frame("walk", 1.0 / 7.0).get_width()).is_equal(46)


func test_portraits() -> void:
	for k: String in ["E", "I", "IE", "Y", "Q", "G", "A", "J", "N"]:
		_g.begin()
		Sprites.portrait(_g, k, 200, 100, 0.7)
		assert_vector(_g.calls[0]["size"] as Vector2).is_equal(Vector2(40, 40))
	_g.begin()
	Sprites.amu_worn = true
	Sprites.portrait(_g, "E", 200, 100, 0.0)
	for c: Dictionary in _g.of("rect"):
		var at: Vector2 = c["at"]
		assert_bool(Rect2(200, 100, 40, 40).has_point(at)).is_true()


func test_weapon_icons() -> void:
	Sprites.w_icon(_g, 0, 20, 20)
	assert_int(_g.of("rect").size()).is_equal(3)
	Sprites.w_icon(_g, 1, 20, 20)
	assert_int(_g.of("rect").size()).is_equal(7)
	assert_int(_g.depth).is_equal(0)


func test_scenery_variants() -> void:
	for o: Dictionary in [
		MenuView.TITLE_SC,
		MenuView.CREDITS_SC,
		{"sat": 0, "dark": 0.15, "birds": 0, "huts": 3, "fire": true, "sky": 0, "ruin": true}
	]:
		for layer: String in ["all", "back", "front"]:
			_g.begin()
			Scenery.scenery(_g, o, 3.7, layer)
			assert_int(_g.calls.size()).is_greater(0)
	_g.begin()
	Scenery.jea_in(_g, 1.0)
	assert_int(_g.of("gradient").size()).is_equal(1)
	_g.begin()
	Scenery.jea_in_cine(_g, 1.0)
	# El interior de las cinemáticas es una imagen de 320 x 180 (assets/escenario/interior).
	assert_vector(_g.of("image")[0]["size"] as Vector2).is_equal(Vector2(320, 180))


func test_scenery_is_deterministic() -> void:
	Scenery.scenery(_g, MenuView.TITLE_SC, 2.0)
	var a: Array[Dictionary] = _g.calls.duplicate()
	_g.begin()
	Scenery.scenery(_g, MenuView.TITLE_SC, 2.0)
	assert_int(_g.calls.size()).is_equal(a.size())
	for i: int in a.size():
		assert_vector(_g.calls[i]["at"] as Vector2).is_equal(a[i]["at"] as Vector2)


func test_saturation_and_dark() -> void:
	assert_float(Scenery.saturation({"sat": 0.7})).is_equal(0.7)
	assert_float(Scenery.saturation({})).is_equal(1.0)
	Scenery.scenery_dark(_g, {"dark": 0.0})
	assert_int(_g.calls.size()).is_equal(0)
	Scenery.scenery_dark(_g, {"dark": 0.35})
	assert_float((_g.calls[0]["color"] as Color).a).is_equal_approx(0.35, 0.001)
