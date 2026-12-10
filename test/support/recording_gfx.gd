# gdlint: disable=max-public-methods,function-arguments-number
class_name RecordingGfx
extends Gfx
## Gfx de prueba: no dibuja; guarda cada primitiva con su posición ya transformada.
## Sirve para probar las vistas de src/render/ sin un CanvasItem en _draw().

## [{"op": String, "at": Vector2, "size": Vector2, "color": Color, "alpha": float}]
var calls: Array[Dictionary] = []
var depth: int = 0
## Textos dibujados en este cuadro (además de su imagen).
var texts: PackedStringArray = PackedStringArray()
var max_depth: int = 0


func _init() -> void:
	super(null)


func _rec(op: String, at: Vector2, size: Vector2, c: Color) -> void:
	calls.append({"op": op, "at": _xf * at, "size": size, "color": c, "alpha": global_alpha})


func begin() -> void:
	calls.clear()
	texts.clear()
	btns.clear()
	fill_style = Color.BLACK
	stroke_style = Color.BLACK
	line_width = 1.0
	global_alpha = 1.0
	_xf = Transform2D.IDENTITY
	_stack.clear()
	depth = 0


func save() -> void:
	_stack.append({"xf": _xf, "fill": fill_style, "stroke": stroke_style, "alpha": global_alpha})
	depth += 1
	max_depth = maxi(max_depth, depth)


func restore() -> void:
	if _stack.is_empty():
		return
	var s: Dictionary = _stack.pop_back()
	_xf = s["xf"]
	fill_style = s["fill"]
	stroke_style = s["stroke"]
	global_alpha = s["alpha"]
	depth -= 1


func translate(x: float, y: float) -> void:
	_xf = _xf * Transform2D(0.0, Vector2(x, y))


func rotate(a: float) -> void:
	_xf = _xf * Transform2D(a, Vector2.ZERO)


func scale(sx: float, sy: float) -> void:
	_xf = _xf * Transform2D(0.0, Vector2(sx, sy), 0.0, Vector2.ZERO)


func fill_rect(x: float, y: float, w: float, h: float) -> void:
	_rec("rect", Vector2(x, y), Vector2(w, h), fill_style)


func clear(c: Color = Color.BLACK) -> void:
	_rec("clear", Vector2.ZERO, Vector2(W, H), c)


func ell(x: float, y: float, rx: float, ry: float) -> void:
	_rec("ell", Vector2(x, y), Vector2(rx, ry), fill_style)


func tri(a: float, b: float, c: float, d: float, e: float, f: float) -> void:
	_rec("tri", Vector2(a, b), Vector2(c - a, d - b) + Vector2(e, f) * 0.0, fill_style)


func fill_poly(pts: PackedVector2Array) -> void:
	_rec("poly", pts[0] if pts.size() > 0 else Vector2.ZERO, Vector2(pts.size(), 0), fill_style)


func line(x0: float, y0: float, x1: float, y1: float) -> void:
	_rec("line", Vector2(x0, y0), Vector2(x1 - x0, y1 - y0), stroke_style)


func stroke_poly(pts: PackedVector2Array, _closed: bool) -> void:
	_rec("stroke", pts[0] if pts.size() > 0 else Vector2.ZERO, Vector2(pts.size(), 0), stroke_style)


func stroke_rect(x: float, y: float, w: float, h: float) -> void:
	_rec("stroke_rect", Vector2(x, y), Vector2(w, h), stroke_style)


func image(img: Image, x: float, y: float) -> void:
	_rec("image", Vector2(x, y), Vector2(img.get_size()), Color.WHITE)


func image_scaled(img: Image, x: float, y: float, w: float, h: float) -> void:
	_rec("image", Vector2(x, y), Vector2(w, h), Color.WHITE)
	assert(img != null)


## Las imágenes de región y teñidas guardan su tamaño en pantalla (con la escala actual):
## los personajes se escalan con la escala de su nodo Sprite.
func image_region(img: Image, _src: Rect2, dst: Rect2) -> void:
	_rec("image", dst.position, _xf.basis_xform(dst.size).abs(), Color.WHITE)
	assert(img != null)


func image_tinted(img: Image, dst: Rect2, mod: Color) -> void:
	_rec("image", dst.position, _xf.basis_xform(dst.size).abs(), mod)
	assert(img != null)


func image_part(img: Image, _src: Rect2, dst: Rect2, mod: Color) -> void:
	_rec("image", dst.position, _xf.basis_xform(dst.size).abs(), mod)
	assert(img != null)


func vgradient(r: Rect2, _gy0: float, _gy1: float, c0: Color, _c1: Color) -> void:
	_rec("gradient", r.position, r.size, c0)


## Llamadas de un tipo.
func of(op: String) -> Array[Dictionary]:
	return calls.filter(func(c: Dictionary) -> bool: return c["op"] == op)


func tx(s: String, x: float, y: float, c: Color, sz: int, al: int, n: int = -1) -> int:
	if not s.is_empty():
		texts.append(s)
	return super(s, x, y, c, sz, al, n)


func has_text(s: String) -> bool:
	return texts.has(s)
