# gdlint: disable=max-public-methods,function-arguments-number
class_name Gfx
extends RefCounted
## Lienzo del prototipo sobre un CanvasItem (REQ-TEC-001/003): port de ell(), tri(),
## rect(), tx() y del estado de CanvasRenderingContext2D que usa el .tsx (fillStyle,
## strokeStyle, lineWidth, globalAlpha, save/restore, translate/rotate/scale).
## Todas las llamadas se hacen dentro de _draw() del nodo dueño, a 320 x 180.

const W: int = 320
const H: int = 180
const ELLIPSE_SEGMENTS: int = 24

static var _textures: Dictionary = {}
static var _colors: Dictionary = {}

var fill_style: Color = Color.BLACK
var stroke_style: Color = Color.BLACK
var line_width: float = 1.0
var global_alpha: float = 1.0
## Zonas clicables del cuadro (btns del prototipo): {"rect": Rect2, "id": int}.
var btns: Array[Dictionary] = []

var _ci: CanvasItem
var _xf: Transform2D = Transform2D.IDENTITY
var _stack: Array[Dictionary] = []


func _init(ci: CanvasItem) -> void:
	_ci = ci


## Empieza un cuadro: limpia el estado como un contexto nuevo.
func begin() -> void:
	fill_style = Color.BLACK
	stroke_style = Color.BLACK
	line_width = 1.0
	global_alpha = 1.0
	_xf = Transform2D.IDENTITY
	_stack.clear()
	btns.clear()
	_ci.draw_set_transform_matrix(_xf)


## Math.round() de JavaScript (a la mitad redondea hacia +infinito).
static func r0(v: float) -> float:
	return floorf(v + 0.5)


## Color CSS: "#rgb", "#rrggbb" o "rgba(r,g,b,a)"/"rgb(r,g,b)". Con caché.
static func css(s: String) -> Color:
	if _colors.has(s):
		return _colors[s]
	var c: Color
	if s.begins_with("rgb"):
		var inner: String = s.substr(s.find("(") + 1, s.rfind(")") - s.find("(") - 1)
		var p: PackedStringArray = inner.split(",")
		var a: float = (p[3].strip_edges().to_float()) if p.size() > 3 else 1.0
		c = Color(
			p[0].strip_edges().to_float() / 255.0,
			p[1].strip_edges().to_float() / 255.0,
			p[2].strip_edges().to_float() / 255.0,
			clampf(a, 0.0, 1.0)
		)
	else:
		c = Color(s)
	if _colors.size() < 4096:
		_colors[s] = c
	return c


## rgba() con canales 0-255 y alfa 0-1.
static func rgba(r: float, g: float, b: float, a: float) -> Color:
	return Color(r / 255.0, g / 255.0, b / 255.0, clampf(a, 0.0, 1.0))


func _a(c: Color) -> Color:
	return Color(c.r, c.g, c.b, c.a * global_alpha)


# ---------------------------------------------------------------- estado
func save() -> void:
	_stack.append(
		{
			"xf": _xf,
			"fill": fill_style,
			"stroke": stroke_style,
			"lw": line_width,
			"alpha": global_alpha
		}
	)


func restore() -> void:
	if _stack.is_empty():
		return
	var s: Dictionary = _stack.pop_back()
	_xf = s["xf"]
	fill_style = s["fill"]
	stroke_style = s["stroke"]
	line_width = s["lw"]
	global_alpha = s["alpha"]
	_ci.draw_set_transform_matrix(_xf)


func translate(x: float, y: float) -> void:
	_xf = _xf * Transform2D(0.0, Vector2(x, y))
	_ci.draw_set_transform_matrix(_xf)


func rotate(a: float) -> void:
	_xf = _xf * Transform2D(a, Vector2.ZERO)
	_ci.draw_set_transform_matrix(_xf)


func scale(sx: float, sy: float) -> void:
	_xf = _xf * Transform2D(0.0, Vector2(sx, sy), 0.0, Vector2.ZERO)
	_ci.draw_set_transform_matrix(_xf)


# ---------------------------------------------------------------- relleno
## rect(x, y, w, h, c): fillRect con coordenadas redondeadas.
func rect(x: float, y: float, w: float, h: float, c: Color) -> void:
	fill_style = c
	fill_rect(r0(x), r0(y), r0(w), r0(h))


## fillRect() con el fillStyle actual (sin redondeo, como el canvas).
func fill_rect(x: float, y: float, w: float, h: float) -> void:
	if w == 0 or h == 0:
		return
	var r := Rect2(x, y, w, h).abs()
	_ci.draw_rect(r, _a(fill_style))


func clear(c: Color = Color.BLACK) -> void:
	save()
	_xf = Transform2D.IDENTITY
	_ci.draw_set_transform_matrix(_xf)
	_ci.draw_rect(Rect2(0, 0, W, H), c)
	restore()


static func _ellipse_points(x: float, y: float, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(ELLIPSE_SEGMENTS)
	for i: int in ELLIPSE_SEGMENTS:
		var t: float = TAU * i / ELLIPSE_SEGMENTS
		pts[i] = Vector2(x + cos(t) * rx, y + sin(t) * ry)
	return pts


## ell(x, y, rx, ry): elipse rellena con el fillStyle actual.
func ell(x: float, y: float, rx: float, ry: float) -> void:
	_ci.draw_colored_polygon(_ellipse_points(x, y, maxf(0.5, rx), maxf(0.5, ry)), _a(fill_style))


## tri(): triángulo relleno con el fillStyle actual.
func tri(a: float, b: float, c: float, d: float, e: float, f: float) -> void:
	var pts := PackedVector2Array([Vector2(a, b), Vector2(c, d), Vector2(e, f)])
	if absf((c - a) * (f - b) - (e - a) * (d - b)) < 0.0001:
		return
	_ci.draw_colored_polygon(pts, _a(fill_style))


func fill_poly(pts: PackedVector2Array) -> void:
	if pts.size() >= 3:
		_ci.draw_colored_polygon(pts, _a(fill_style))


## Sector circular (arc + lineTo al centro + fill).
func fill_arc(x: float, y: float, r: float, a0: float, a1: float) -> void:
	var pts := PackedVector2Array([Vector2(x, y)])
	var n: int = maxi(4, ceili(absf(a1 - a0) / TAU * ELLIPSE_SEGMENTS))
	for i: int in n + 1:
		var t: float = a0 + (a1 - a0) * i / n
		pts.append(Vector2(x + cos(t) * r, y + sin(t) * r))
	fill_poly(pts)


# ---------------------------------------------------------------- trazo
func line(x0: float, y0: float, x1: float, y1: float) -> void:
	_ci.draw_line(Vector2(x0, y0), Vector2(x1, y1), _a(stroke_style), line_width)


func stroke_poly(pts: PackedVector2Array, closed: bool) -> void:
	if closed and pts.size() > 0:
		pts = pts.duplicate()
		pts.append(pts[0])
	if pts.size() >= 2:
		_ci.draw_polyline(pts, _a(stroke_style), line_width)


func stroke_ellipse(x: float, y: float, rx: float, ry: float) -> void:
	stroke_poly(_ellipse_points(x, y, maxf(0.5, rx), maxf(0.5, ry)), true)


func stroke_arc(x: float, y: float, r: float, a0: float, a1: float) -> void:
	var n: int = maxi(4, ceili(absf(a1 - a0) / TAU * ELLIPSE_SEGMENTS))
	var pts := PackedVector2Array()
	for i: int in n + 1:
		var t: float = a0 + (a1 - a0) * i / n
		pts.append(Vector2(x + cos(t) * r, y + sin(t) * r))
	stroke_poly(pts, false)


func stroke_rect(x: float, y: float, w: float, h: float) -> void:
	_ci.draw_rect(Rect2(x, y, w, h), _a(stroke_style), false, line_width)


# ---------------------------------------------------------------- imágenes
static func texture_of(img: Image) -> ImageTexture:
	var id: int = img.get_instance_id()
	if _textures.has(id):
		return _textures[id]
	if _textures.size() > 2000:
		_textures.clear()
	var t: ImageTexture = ImageTexture.create_from_image(img)
	_textures[id] = t
	return t


## Olvida la textura de una imagen que cambió (mapa repintado).
static func refresh(img: Image) -> void:
	var id: int = img.get_instance_id()
	if _textures.has(id):
		(_textures[id] as ImageTexture).update(img)


func image(img: Image, x: float, y: float) -> void:
	_ci.draw_texture(texture_of(img), Vector2(x, y), Color(1, 1, 1, global_alpha))


func image_scaled(img: Image, x: float, y: float, w: float, h: float) -> void:
	_ci.draw_texture_rect(texture_of(img), Rect2(x, y, w, h), false, Color(1, 1, 1, global_alpha))


func image_region(img: Image, src: Rect2, dst: Rect2) -> void:
	_ci.draw_texture_rect_region(texture_of(img), dst, src, Color(1, 1, 1, global_alpha))


## Imagen entera en `dst`, teñida con `mod` (el modulate de un nodo).
func image_tinted(img: Image, dst: Rect2, mod: Color) -> void:
	var c: Color = Color(mod.r, mod.g, mod.b, mod.a * global_alpha)
	_ci.draw_texture_rect_region(texture_of(img), dst, Rect2(Vector2.ZERO, img.get_size()), c)


## La parte `src` de una imagen en `dst`, teñida con `mod`.
func image_part(img: Image, src: Rect2, dst: Rect2, mod: Color) -> void:
	var c: Color = Color(mod.r, mod.g, mod.b, mod.a * global_alpha)
	_ci.draw_texture_rect_region(texture_of(img), dst, src, c)


# ---------------------------------------------------------------- texto
## tx(s, x, y, c, sz, al, n): al 0 izquierda, 1 centro, 2 derecha; n letras visibles.
## Devuelve el ancho de la imagen del texto.
func tx(s: String, x: float, y: float, c: Color, sz: int, al: int, n: int = -1) -> int:
	if s.is_empty():
		return 0
	var img: Image = PixelFont.render(s, c, sz)
	var w: int = img.get_width()
	var sc: int = PixelFont.scale_for(sz)
	var bx: float = x - w / 2.0 if al == 1 else (x - w if al == 2 else x)
	var px: float = r0(bx)
	var py: float = r0(y) + 1 - 2 * sc
	if n >= 0 and n < s.length():
		var sw: int = PixelFont.text_width(s.substr(0, maxi(0, n)), sz) + 1
		if sw > 1:
			var cw: int = mini(sw, w)
			image_region(
				img, Rect2(0, 0, cw, img.get_height()), Rect2(px, py, cw, img.get_height())
			)
	else:
		image(img, px, py)
	return w


static func tw(s: String, sz: int) -> int:
	return PixelFont.text_width(s, sz)


static func wrap(s: String, mw: int, sz: int) -> PackedStringArray:
	return PixelFont.wrap(s, mw, sz)


# ---------------------------------------------------------------- degradado
## createLinearGradient(0, gy0, 0, gy1) + fillRect(x, y, w, h): degradado vertical de c0 a
## c1 entre gy0 y gy1; fuera de ese tramo se extiende el color del extremo, como el canvas.
func vgradient(r: Rect2, gy0: float, gy1: float, c0: Color, c1: Color) -> void:
	var y0: float = r.position.y
	var y1: float = r.end.y
	var x0: float = r.position.x
	var x1: float = r.end.x
	var cuts: Array[float] = [y0]
	for v: float in [gy0, gy1]:
		if v > y0 and v < y1:
			cuts.append(v)
	cuts.append(y1)
	for i: int in cuts.size() - 1:
		var a: float = cuts[i]
		var b: float = cuts[i + 1]
		var ca: Color = _a(_grad_at(a, gy0, gy1, c0, c1))
		var cb: Color = _a(_grad_at(b, gy0, gy1, c0, c1))
		var pts := PackedVector2Array(
			[Vector2(x0, a), Vector2(x1, a), Vector2(x1, b), Vector2(x0, b)]
		)
		_ci.draw_polygon(pts, PackedColorArray([ca, ca, cb, cb]))


static func _grad_at(y: float, gy0: float, gy1: float, c0: Color, c1: Color) -> Color:
	if gy1 == gy0:
		return c1
	return c0.lerp(c1, clampf((y - gy0) / (gy1 - gy0), 0.0, 1.0))


## Número de un dato del .tsx (int o float en un Variant) como float.
static func num(v: Variant) -> float:
	if v is int:
		return float(v as int)
	if v is bool:
		return 1.0 if (v as bool) else 0.0
	return v as float


## btns.push({x, y, w, h, id}).
func button(x: float, y: float, w: float, h: float, id: int) -> void:
	btns.append({"rect": Rect2(x, y, w, h), "id": id})


## Id del botón bajo un punto del juego (o -1).
func button_at(p: Vector2) -> int:
	var found: int = -1
	for b: Dictionary in btns:
		if (b["rect"] as Rect2).has_point(p):
			found = b["id"]
	return found
