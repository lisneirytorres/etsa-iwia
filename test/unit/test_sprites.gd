extends GdUnitTestSuite
## REQ-TEC-025: sprites de Etsa, Yápankam e Iwia v16 desde los SpriteFrames de assets/sprites/.
## No se comparan píxel por píxel con el prototipo: los PNG se pueden redibujar.
## Se comprueba lo que el juego necesita: cuántos cuadros hay, su tamaño, que no
## estén vacíos y que tengan fondo transparente.


## Todos los cuadros miden `size` (si se da) o lo mismo que el primero.
func _assert_animation(frames: Array[Image], count: int, size: Vector2i = Vector2i.ZERO) -> void:
	assert_int(frames.size()).is_equal(count)
	var expected: Vector2i = size if size != Vector2i.ZERO else frames[0].get_size()
	for f: Image in frames:
		assert_vector(f.get_size()).is_equal(expected)
		assert_bool(f.is_invisible()).is_false()
		assert_bool(_has_transparency(f)).is_true()


func _has_transparency(img: Image) -> bool:
	for y: int in img.get_height():
		for x: int in img.get_width():
			if img.get_pixel(x, y).a == 0.0:
				return true
	return false


func test_req_tec_025_etsa_has_9_frames_23x32() -> void:
	_assert_animation(PixelSpriteBuilder.etsa_frames(), 9, Vector2i(23, 32))


func test_req_tec_025_dove_with_and_without_collar() -> void:
	var with_collar: Array[Image] = PixelSpriteBuilder.dove_frames(true)
	var without: Array[Image] = PixelSpriteBuilder.dove_frames(false)
	_assert_animation(with_collar, 3)
	_assert_animation(without, 3, with_collar[0].get_size())


## Iwia admite cualquier número de cuadros: el juego los recorre en bucle.
func test_req_tec_025_iwia16_frames_46x53() -> void:
	for anim: String in ["idle", "walk"]:
		var frames: Array[Image] = PixelSpriteBuilder.iwia16_frames(anim)
		assert_int(frames.size()).is_greater(0)
		_assert_animation(frames, frames.size(), Vector2i(46, 53))


## Los SpriteFrames de cada escena tienen las animaciones que el juego pide.
func test_req_tec_025_spriteframes_animations() -> void:
	var etsa: SpriteFrames = PixelSpriteBuilder.look(PixelSpriteBuilder.ETSA)["frames"]
	for entry: Array in PixelSpriteBuilder.ETSA_ANIMS:
		assert_int(etsa.get_frame_count(entry[0] as String)).is_equal(entry[1] as int)
	var dove: SpriteFrames = PixelSpriteBuilder.look(PixelSpriteBuilder.DOVE)["frames"]
	for anim: String in ["con_collar", "sin_collar"]:
		assert_int(dove.get_frame_count(anim)).is_equal(PixelSpriteBuilder.DOVE_COUNT)
	var iwia: SpriteFrames = PixelSpriteBuilder.look(PixelSpriteBuilder.IWIA)["frames"]
	assert_bool(iwia.has_animation("idle") and iwia.has_animation("walk")).is_true()


## Cambiar el nodo Sprite de Etsa (offset, escala, tinte) cambia cómo la dibuja el juego,
## y el collar se mueve con ella.
func test_node_changes_reach_the_game() -> void:
	var key: String = "look:" + PixelSpriteBuilder.ETSA
	var saved: Dictionary = PixelSpriteBuilder.look(PixelSpriteBuilder.ETSA)
	var amu: bool = Sprites.amu_worn
	Sprites.amu_worn = true
	var before: Array[Dictionary] = _draw_etsa()
	var edited: Dictionary = saved.duplicate()
	edited["offset"] = Sprites.ETSA_ANCHOR + Vector2(5, 0)
	edited["modulate"] = Color(1, 0.5, 0.5)
	PixelSpriteBuilder._cache[key] = edited
	var after: Array[Dictionary] = _draw_etsa()
	PixelSpriteBuilder._cache[key] = saved
	Sprites.amu_worn = amu
	assert_int(after.size()).is_equal(before.size())
	for i: int in before.size():
		var moved: Vector2 = (after[i]["at"] as Vector2) - (before[i]["at"] as Vector2)
		assert_vector(moved).is_equal(Vector2(5, 0))
	assert_bool((after[0]["color"] as Color).is_equal_approx(Color(1, 0.5, 0.5))).is_true()


func _draw_etsa() -> Array[Dictionary]:
	var g := RecordingGfx.new()
	g.begin()
	Sprites.draw_etsa(g, Vector2(100, 80), 0, false, false)
	return g.calls.duplicate()


func test_white_silhouette_keeps_alpha() -> void:
	var src: Image = PixelSpriteBuilder.etsa_frames()[0]
	var white: Image = PixelSpriteBuilder.etsa_white_frames()[0]
	for y: int in src.get_height():
		for x: int in src.get_width():
			var a: float = src.get_pixel(x, y).a
			assert_float(white.get_pixel(x, y).a).is_equal(a)
			if a > 0.0:
				assert_bool(white.get_pixel(x, y).is_equal_approx(Color.WHITE)).is_true()
