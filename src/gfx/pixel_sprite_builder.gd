class_name PixelSpriteBuilder
extends RefCounted
## Sprites cargados desde PNG en res://assets/sprites/ (REQ-TEC-025), más whiteOf() (L318).
## Cada animación es una serie <nombre>_00.png, <nombre>_01.png, ... sin huecos.
## Se cargan una vez y quedan en caché (plan §2.1-7).

const SPRITE_DIR := "res://assets/sprites"

static var _cache: Dictionary = {}


## whiteOf(): silueta blanca con el mismo alfa.
static func white_of(src: Image) -> Image:
	var img: Image = Image.create_empty(
		src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8
	)
	for y: int in src.get_height():
		for x: int in src.get_width():
			var a: float = src.get_pixel(x, y).a
			if a > 0.0:
				img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return img


## Etsa: 0 quieto, 1-4 caminar de lado, 5-8 caminar hacia abajo.
static func etsa_frames() -> Array[Image]:
	return _frames("etsa")


static func etsa_white_frames() -> Array[Image]:
	if not _cache.has("etsa_white"):
		var out: Array[Image] = []
		for f: Image in etsa_frames():
			out.append(white_of(f))
		_cache["etsa_white"] = out
	return _cache["etsa_white"]


## Yápankam con collar o sin él (L399).
static func dove_frames(with_collar: bool) -> Array[Image]:
	return _frames("paloma_collar" if with_collar else "paloma_sin_collar")


## Iwia v16 (46 x 53): "idle" (2 cuadros) o "walk" (4 cuadros).
static func iwia16_frames(anim: String) -> Array[Image]:
	return _frames("iwia_" + anim)


static func _frames(sprite_name: String) -> Array[Image]:
	if not _cache.has(sprite_name):
		var out: Array[Image] = []
		var path: String = _frame_path(sprite_name, 0)
		while ResourceLoader.exists(path):
			var img: Image = (load(path) as Texture2D).get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			out.append(img)
			path = _frame_path(sprite_name, out.size())
		assert(not out.is_empty(), "Faltan los PNG de '%s' en %s" % [sprite_name, SPRITE_DIR])
		_cache[sprite_name] = out
	return _cache[sprite_name]


static func _frame_path(sprite_name: String, i: int) -> String:
	return "%s/%s_%02d.png" % [SPRITE_DIR, sprite_name, i]
