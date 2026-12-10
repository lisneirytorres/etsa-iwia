class_name PixelSpriteBuilder
extends RefCounted
## Personajes leídos de sus escenas en res://assets/personajes/ (REQ-TEC-025), más whiteOf()
## (L318). Cada escena tiene un nodo raíz en los pies y un hijo "Sprite" (AnimatedSprite2D).
## Del Sprite, el juego usa sprite_frames (los cuadros), position, scale, offset y modulate.
## La posición del personaje, el ritmo de las animaciones y el orden de dibujo siguen en el
## código. Se leen una vez y quedan en caché (plan §2.1-7).

const ETSA := "res://assets/personajes/etsa/etsa.tscn"
const DOVE := "res://assets/personajes/paloma/paloma.tscn"
const IWIA := "res://assets/personajes/iwia/iwia.tscn"

## El juego pide los cuadros de Etsa por número: 0 quieto, 1-4 de lado, 5-8 hacia abajo.
const ETSA_ANIMS: Array[Array] = [["quieto_lado", 1], ["caminar_lado", 4], ["caminar_abajo", 4]]
## El juego recorre la paloma con DOVE_CYCLE = [0, 1, 0, 2].
const DOVE_COUNT := 3

static var _cache: Dictionary = {}


## Cómo se dibuja un personaje según el nodo Sprite de su escena:
## {"frames": SpriteFrames, "position": Vector2, "scale": Vector2, "offset": Vector2,
##  "modulate": Color, "centered": bool}.
static func look(scene_path: String) -> Dictionary:
	var key: String = "look:" + scene_path
	if not _cache.has(key):
		var root: Node = (load(scene_path) as PackedScene).instantiate()
		var spr: AnimatedSprite2D = root.get_node("Sprite") as AnimatedSprite2D
		assert(spr != null, "%s necesita un hijo 'Sprite' (AnimatedSprite2D)" % scene_path)
		_cache[key] = {
			"frames": spr.sprite_frames,
			"position": spr.position,
			"scale": spr.scale,
			"offset": spr.offset,
			"modulate": spr.modulate * spr.self_modulate,
			"centered": spr.centered,
		}
		root.free()
	return _cache[key]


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
static func _anim(scene_path: String, anim: String, count: int) -> Array[Image]:
	var key: String = scene_path + ":" + anim
	if not _cache.has(key):
		var sf: SpriteFrames = look(scene_path)["frames"]
		var out: Array[Image] = []
		for i: int in sf.get_frame_count(anim):
			var img: Image = sf.get_frame_texture(anim, i).get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			out.append(img)
		assert(not out.is_empty(), "La animación '%s' de %s no tiene cuadros" % [anim, scene_path])
		assert(
			count <= 0 or out.size() == count,
			"La animación '%s' de %s debe tener %d cuadros" % [anim, scene_path, count]
		)
		_cache[key] = out
	return _cache[key]


## Todos los cuadros de una animación de cualquier escena con nodo Sprite (por ejemplo,
## los elementos del escenario de SceneryArt).
static func frames_of(scene_path: String, anim: String) -> Array[Image]:
	return _anim(scene_path, anim, 0)
