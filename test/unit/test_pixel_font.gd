extends GdUnitTestSuite
## REQ-TEC-011 (fuente y escalas), REQ-TEC-012 (sustitución NFD) y REQ-TEC-013 (ajuste).

const GoldenData := preload("res://test/support/golden_data.gd")
const SHADOW: Color = Color("#120a06")

var _gfx: Dictionary = {}


func before() -> void:
	_gfx = GoldenData.load_json("gfx_ref.json")


func _assert_text_image(key: String, color: Color) -> void:
	var ref: Dictionary = _gfx["text"][key]
	var parts: PackedStringArray = key.split("|")
	var img: Image = PixelFont.render(parts[0], color, int(parts[1]))
	assert_int(img.get_width()).is_equal(int(ref["w"] as float))
	assert_int(img.get_height()).is_equal(int(ref["h"] as float))
	var mismatches: int = 0
	var rows: Array = ref["rows"]
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var px: Color = img.get_pixel(x, y)
			var want: String = row[x]
			var ok: bool = (
				(want == "." and px.a == 0.0)
				or (want == "s" and px.is_equal_approx(SHADOW))
				or (want == "c" and px.is_equal_approx(color))
			)
			if not ok:
				mismatches += 1
	assert_int(mismatches).is_equal(0)


func test_req_tec_011_scale_by_requested_size() -> void:
	assert_int(PixelFont.scale_for(8)).is_equal(1)
	assert_int(PixelFont.scale_for(12)).is_equal(1)
	assert_int(PixelFont.scale_for(13)).is_equal(2)
	assert_int(PixelFont.scale_for(25)).is_equal(2)
	assert_int(PixelFont.scale_for(26)).is_equal(4)
	assert_int(PixelFont.scale_for(30)).is_equal(4)


func test_req_tec_011_widths_match_prototype() -> void:
	var widths: Dictionary = _gfx["widths"]
	for key: String in widths:
		var parts: PackedStringArray = key.split("|")
		assert_int(PixelFont.text_width(parts[0], int(parts[1]))).is_equal(
			int(widths[key] as float)
		)


func test_req_tec_011_title_etsa_4x_with_shadow() -> void:
	_assert_text_image("ETSA|30", Color("#ffd27a"))


func test_req_tec_011_accented_text_matches() -> void:
	_assert_text_image("Río crecido|8", Color.WHITE)
	_assert_text_image("Yápankam ¿Qué?|14", Color.WHITE)


func test_req_tec_012_missing_glyph_uses_nfd_base_or_question() -> void:
	_assert_text_image("àẞ€|8", Color.WHITE)
	assert_int(PixelFont.glyph_width("à")).is_equal(PixelFont.glyph_width("a"))
	assert_int(PixelFont.glyph_width("€")).is_equal(PixelFont.glyph_width("?"))


func test_req_tec_013_wrap_never_exceeds_width_nor_cuts_words() -> void:
	var tip: String = Stages.LV["b1"]["tk"]
	var lines: PackedStringArray = PixelFont.wrap(tip, 290, 8)
	assert_int(lines.size()).is_less_equal(2)
	for line: String in lines:
		assert_int(PixelFont.text_width(line, 8)).is_less_equal(290)
	assert_str(" ".join(lines)).is_equal(tip)


func test_req_tec_013_single_long_word_stays_whole() -> void:
	var lines: PackedStringArray = PixelFont.wrap("Supercalifragilístico corto", 20, 8)
	assert_str(lines[0]).is_equal("Supercalifragilístico")
	assert_str(lines[1]).is_equal("corto")


func test_render_is_cached() -> void:
	var a: Image = PixelFont.render("Hola", Color.WHITE, 8)
	var b: Image = PixelFont.render("Hola", Color.WHITE, 8)
	assert_bool(a == b).is_true()
