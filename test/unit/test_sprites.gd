extends GdUnitTestSuite
## REQ-TEC-025: sprites de Etsa, Yápankam e Iwia v16 desde PNG (assets/sprites/).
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


func test_req_tec_025_iwia16_frames_46x53() -> void:
	_assert_animation(PixelSpriteBuilder.iwia16_frames("idle"), 2, Vector2i(46, 53))
	_assert_animation(PixelSpriteBuilder.iwia16_frames("walk"), 4, Vector2i(46, 53))


func test_white_silhouette_keeps_alpha() -> void:
	var src: Image = PixelSpriteBuilder.etsa_frames()[0]
	var white: Image = PixelSpriteBuilder.etsa_white_frames()[0]
	for y: int in src.get_height():
		for x: int in src.get_width():
			var a: float = src.get_pixel(x, y).a
			assert_float(white.get_pixel(x, y).a).is_equal(a)
			if a > 0.0:
				assert_bool(white.get_pixel(x, y).is_equal_approx(Color.WHITE)).is_true()
