class_name PixelFont
extends RefCounted
## Fuente de píxeles del prototipo (REQ-TEC-011/012/013): glifos GLY de 5x7 con
## descendentes y tildes, escala entera 1/2/4 y sombra #120a06 a +1 px.
## Port de glyph(), fsc(), tw(), timg() y wrapT() (L282-L313).

const SHADOW_COLOR: Color = Color("#120a06")
const GLYPH_ROWS: int = 11
const BASELINE_PAD: int = 2
const CACHE_LIMIT: int = 900

## ch -> {"w": int, "px": PackedInt32Array [x0, y0, x1, y1, ...]}
static var _glyphs: Dictionary = {}
static var _images: Dictionary = {}


## fsc(): tamaño pedido -> escala entera.
static func scale_for(size: int) -> int:
	if size >= 26:
		return 4
	if size >= 13:
		return 2
	return 1


static func glyph_width(ch: String) -> int:
	return _glyph(ch)["w"] as int


## tw(): ancho en píxeles internos de un texto.
static func text_width(text: String, size: int) -> int:
	var sc: int = scale_for(size)
	var w: int = 0
	for i: int in text.length():
		w += (glyph_width(text[i]) + 1) * sc
	return maxi(0, w - sc)


## timg(): imagen del texto con su sombra, guardada en caché.
static func render(text: String, color: Color, size: int) -> Image:
	var key: String = "%d|%s|%s" % [size, color.to_html(), text]
	if _images.has(key):
		return _images[key]
	if _images.size() > CACHE_LIMIT:
		_images.clear()
	var sc: int = scale_for(size)
	var img: Image = Image.create_empty(
		text_width(text, size) + 1, GLYPH_ROWS * sc + 1, false, Image.FORMAT_RGBA8
	)
	_paint(img, text, sc, SHADOW_COLOR, 1)
	_paint(img, text, sc, color, 0)
	_images[key] = img
	return img


## wrapT(): parte por espacios sin cortar palabras.
static func wrap(text: String, max_width: int, size: int) -> PackedStringArray:
	var out := PackedStringArray()
	var line: String = ""
	for word: String in text.split(" ", true):
		var candidate: String = (line + " " + word) if not line.is_empty() else word
		if text_width(candidate, size) > max_width and not line.is_empty():
			out.append(line)
			line = word
		else:
			line = candidate
	if not line.is_empty():
		out.append(line)
	return out


static func _paint(img: Image, text: String, sc: int, color: Color, offset: int) -> void:
	var x: int = 0
	for i: int in text.length():
		var g: Dictionary = _glyph(text[i])
		var px: PackedInt32Array = g["px"]
		for j: int in range(0, px.size(), 2):
			var rect := Rect2i(
				x + px[j] * sc + offset, (px[j + 1] + BASELINE_PAD) * sc + offset, sc, sc
			)
			img.fill_rect(rect.intersection(Rect2i(Vector2i.ZERO, img.get_size())), color)
		x += ((g["w"] as int) + 1) * sc


## glyph(): glifo propio, o el de la letra base (NFD), o "?".
static func _glyph(ch: String) -> Dictionary:
	if _glyphs.has(ch):
		return _glyphs[ch]
	var source: String = ch
	if not GlyphData.GLY.has(source):
		source = GlyphData.NFD_BASE.get(ch, "?")
		if not GlyphData.GLY.has(source):
			source = "?"
	var entry: Array = GlyphData.GLY[source]
	var y_offset: int = entry[0]
	var rows: PackedStringArray = (entry[1] as String).split("/")
	var px := PackedInt32Array()
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			if row[x] == "#":
				px.append(x)
				px.append(y + y_offset)
	var parsed: Dictionary = {"w": rows[0].length(), "px": px}
	_glyphs[ch] = parsed
	return parsed
