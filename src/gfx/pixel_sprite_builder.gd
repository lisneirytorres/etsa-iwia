class_name PixelSpriteBuilder
extends RefCounted
## Sprites construidos desde cadenas de píxeles (REQ-TEC-025): port de spr() y whiteOf()
## (L314-L318). Se generan una vez y quedan en caché (plan §2.1-7).

static var _cache: Dictionary = {}


## spr(): cada letra con color en la paleta pinta un píxel; el resto es transparente.
static func build(rows: PackedStringArray, palette: Dictionary) -> Image:
	var img: Image = Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var hex: String = palette.get(row[x], "")
			if not hex.is_empty():
				img.set_pixel(x, y, Color(hex))
	return img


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
	return _frames("etsa", SpriteData.EF, SpriteData.EPAL)


static func etsa_white_frames() -> Array[Image]:
	if not _cache.has("etsa_white"):
		var out: Array[Image] = []
		for f: Image in etsa_frames():
			out.append(white_of(f))
		_cache["etsa_white"] = out
	return _cache["etsa_white"]


## Yápankam con collar (DPAL) o sin él (DPALB: y/c -> w, Y/C -> l), L399.
static func dove_frames(with_collar: bool) -> Array[Image]:
	if with_collar:
		return _frames("dove", SpriteData.DOVE, SpriteData.DPAL)
	var pal: Dictionary = SpriteData.DPAL.duplicate()
	pal["y"] = SpriteData.DPAL["w"]
	pal["Y"] = SpriteData.DPAL["l"]
	pal["c"] = SpriteData.DPAL["w"]
	pal["C"] = SpriteData.DPAL["l"]
	return _frames("dove_b", SpriteData.DOVE, pal)


## Iwia v16 (46 x 53): "idle" (2 cuadros) o "walk" (4 cuadros).
static func iwia16_frames(anim: String) -> Array[Image]:
	return _frames("iw16_" + anim, SpriteData.IW16_DAT[anim] as Array, SpriteData.IW16_PAL)


static func _frames(key: String, data: Array, palette: Dictionary) -> Array[Image]:
	if not _cache.has(key):
		var out: Array[Image] = []
		for s: String in data:
			out.append(build(s.split("|"), palette))
		_cache[key] = out
	return _cache[key]
