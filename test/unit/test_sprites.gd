extends GdUnitTestSuite
## REQ-TEC-025: sprites de Etsa, Yápankam e Iwia v16 desde PNG (assets/sprites/).
## Los PNG se comparan píxel por píxel con el golden sacado del prototipo (gfx_ref.json).

const GoldenData := preload("res://test/support/golden_data.gd")

var _gfx: Dictionary = {}


func before() -> void:
	_gfx = GoldenData.load_json("gfx_ref.json")


func _assert_sprite(img: Image, key: String) -> void:
	var ref: Dictionary = _gfx["sprites"][key]
	assert_int(img.get_width()).is_equal(int(ref["w"] as float))
	assert_int(img.get_height()).is_equal(int(ref["h"] as float))
	var mismatches: int = 0
	var rows: Array = ref["rows"]
	for y: int in rows.size():
		var cells: PackedStringArray = (rows[y] as String).split(",")
		for x: int in cells.size():
			var px: Color = img.get_pixel(x, y)
			if cells[x] == ".":
				if px.a != 0.0:
					mismatches += 1
			elif not px.is_equal_approx(Color(cells[x])):
				mismatches += 1
	assert_int(mismatches).is_equal(0)


func test_req_tec_025_etsa_has_9_frames_23x32() -> void:
	var frames: Array[Image] = PixelSpriteBuilder.etsa_frames()
	assert_int(frames.size()).is_equal(9)
	for f: Image in frames:
		assert_vector(Vector2i(f.get_width(), f.get_height())).is_equal(Vector2i(23, 32))


func test_req_tec_025_etsa_frame_0_pixel_exact() -> void:
	_assert_sprite(PixelSpriteBuilder.etsa_frames()[0], "etsa0")
	_assert_sprite(PixelSpriteBuilder.etsa_frames()[8], "etsa8")


func test_req_tec_025_dove_with_and_without_collar() -> void:
	assert_int(PixelSpriteBuilder.dove_frames(true).size()).is_equal(3)
	_assert_sprite(PixelSpriteBuilder.dove_frames(true)[0], "dove0")
	_assert_sprite(PixelSpriteBuilder.dove_frames(false)[0], "dove0_collarless")


func test_req_tec_025_iwia16_frames() -> void:
	assert_int(PixelSpriteBuilder.iwia16_frames("idle").size()).is_equal(2)
	assert_int(PixelSpriteBuilder.iwia16_frames("walk").size()).is_equal(4)
	_assert_sprite(PixelSpriteBuilder.iwia16_frames("idle")[0], "iw16_idle0")
	_assert_sprite(PixelSpriteBuilder.iwia16_frames("walk")[3], "iw16_walk3")


func test_white_silhouette_keeps_alpha() -> void:
	var src: Image = PixelSpriteBuilder.etsa_frames()[0]
	var white: Image = PixelSpriteBuilder.etsa_white_frames()[0]
	for y: int in src.get_height():
		for x: int in src.get_width():
			var a: float = src.get_pixel(x, y).a
			assert_float(white.get_pixel(x, y).a).is_equal(a)
			if a > 0.0:
				assert_bool(white.get_pixel(x, y).is_equal_approx(Color.WHITE)).is_true()
