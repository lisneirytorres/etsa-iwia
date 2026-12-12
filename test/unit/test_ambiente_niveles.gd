extends GdUnitTestSuite
## drawAmb(): 12 hojas que caen en la Amazonía Baja y 14 motas de polvo en la Alta.
## REQ-NIV-019 y REQ-DER-007.

const HOJAS: Array[Color] = [Color("#c8a040"), Color("#6aa83a"), Color("#4a8a30")]


func _dibujar(mech: String, t: float) -> RecordingGfx:
	var g := RecordingGfx.new()
	g.begin()
	NivelHud.ambiente(g, mech, t)
	return g


func test_hojas_en_la_amazonia_baja() -> void:
	for mech: String in ["puente", "dash", "embosc", "corteza"]:
		var g: RecordingGfx = _dibujar(mech, 3.7)
		var hojas: Array = g.calls.filter(
			func(c: Dictionary) -> bool: return HOJAS.has(c["color"] as Color)
		)
		assert_int(hojas.size()).is_equal(12)
		for c: Dictionary in hojas:
			var s: Vector2 = c["size"]
			assert_bool(s == Vector2(4, 2) or s == Vector2(2, 4)).is_true()


func test_las_hojas_bajan() -> void:
	var a: RecordingGfx = _dibujar("puente", 1.0)
	var b: RecordingGfx = _dibujar("puente", 1.2)
	var bajan: int = 0
	for i: int in a.calls.size():
		if (b.calls[i]["at"] as Vector2).y > (a.calls[i]["at"] as Vector2).y:
			bajan += 1
	assert_int(bajan).is_greater(a.calls.size() / 2)


func test_polvo_en_la_amazonia_alta() -> void:
	for mech: String in ["derrumbe", "mega"]:
		var g: RecordingGfx = _dibujar(mech, 2.0)
		assert_int(g.calls.size()).is_equal(14)
		for c: Dictionary in g.calls:
			assert_vector(c["size"] as Vector2).is_equal(Vector2(1, 1))


func test_sin_ambiente_en_otros_lugares() -> void:
	assert_int(_dibujar("", 1.0).calls.size()).is_equal(0)
