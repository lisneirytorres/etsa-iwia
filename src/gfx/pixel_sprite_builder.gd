class_name PixelSpriteBuilder
extends RefCounted
## Sprites cargados desde los SpriteFrames de res://assets/sprites/ (REQ-TEC-025),
## más whiteOf() (L318).
## Cada SpriteFrames agrupa los PNG de un personaje en animaciones que se pueden editar
## en Godot. La velocidad (speed) del SpriteFrames solo se usa en la vista previa: el
## juego marca el ritmo desde el código. Se cargan una vez y quedan en caché (plan §2.1-7).

const ETSA := "res://assets/sprites/etsa.tres"
const DOVE := "res://assets/sprites/paloma.tres"
const IWIA := "res://assets/sprites/iwia.tres"

## El juego pide los cuadros de Etsa por número: 0 quieto, 1-4 de lado, 5-8 hacia abajo.
const ETSA_ANIMS: Array[Array] = [["quieto_lado", 1], ["caminar_lado", 4], ["caminar_abajo", 4]]
## El juego recorre la paloma con DOVE_CYCLE = [0, 1, 0, 2].
const DOVE_COUNT := 3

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
	if not _cache.has("etsa"):
		var out: Array[Image] = []
		for entry: Array in ETSA_ANIMS:
			out.append_array(_anim(ETSA, entry[0] as String, entry[1] as int))
		_cache["etsa"] = out
	return _cache["etsa"]


static func etsa_white_frames() -> Array[Image]:
	if not _cache.has("etsa_white"):
		var out: Array[Image] = []
		for f: Image in etsa_frames():
			out.append(white_of(f))
		_cache["etsa_white"] = out
	return _cache["etsa_white"]


## Yápankam con collar o sin él (L399).
static func dove_frames(with_collar: bool) -> Array[Image]:
	return _anim(DOVE, "con_collar" if with_collar else "sin_collar", DOVE_COUNT)


## Iwia v16 (46 x 53): "idle" o "walk"; el juego admite cualquier número de cuadros.
static func iwia16_frames(anim: String) -> Array[Image]:
	return _anim(IWIA, anim, 0)


## Cuadros de una animación como Image RGBA8. `count` > 0 exige ese número exacto.
static func _anim(path: String, anim: String, count: int) -> Array[Image]:
	var key: String = path + ":" + anim
	if not _cache.has(key):
		var sf: SpriteFrames = load(path) as SpriteFrames
		var out: Array[Image] = []
		for i: int in sf.get_frame_count(anim):
			var img: Image = sf.get_frame_texture(anim, i).get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			out.append(img)
		assert(not out.is_empty(), "La animación '%s' de %s no tiene cuadros" % [anim, path])
		assert(
			count <= 0 or out.size() == count,
			"La animación '%s' de %s debe tener %d cuadros" % [anim, path, count]
		)
		_cache[key] = out
	return _cache[key]
