class_name TouchControls
extends CanvasLayer
## Controles táctiles fuera del SubViewport del juego (REQ-CTL-017…024, REQ-TEC-007).
## Port de tPress(), tMove(), tRelease(), drawTouch(), hl() y hlB/hlT (L577, L3697-L3770).
## Recibe InputEventScreenTouch/ScreenDrag (multitáctil por índice) y alimenta un
## InputRouter con los mismos códigos de tecla que el prototipo.

signal touch_mode_changed(on: bool)

const HL_DEFAULT: float = 3.5
const COLOR_IDLE: Color = Color("#100a08")
const COLOR_PRESSED: Color = Color("#b5201c")
const COLOR_GOLD: Color = Color("#ffd21a")
const COLOR_RIM: Color = Color("#8a5a2a")
const COLOR_LABEL: Color = Color("#f4ead8")
const COLOR_MOVE: Color = Color("#c9b48c")
const COLOR_ROTATE_BG: Color = Color("#0e0a08")
const COLOR_ROTATE_TITLE: Color = Color("#ffd27a")
const COLOR_ARROW_EDGE: Color = Color("#100a08")
const ARROW: PackedVector2Array = [
	Vector2(0, 0),
	Vector2(-14, -9),
	Vector2(-14, -4),
	Vector2(-26, -4),
	Vector2(-26, 4),
	Vector2(-14, 4),
	Vector2(-14, 9)
]

var router: InputRouter
var layout: TouchLayout = TouchLayout.new()
## Botón pedido por el último aviso (hlB) y su tiempo restante (hlT).
var hl_b: String = ""
var hl_t: float = 0.0
## Paso del tutorial (-1 fuera del tutorial).
var tut_step: int = -1
## Soplo del Sol listo (resalta el botón "x" en la vista lateral).
var sun_ready: bool = false
## Con false, css_size e insets los fija quien usa el nodo (pruebas).
var auto_metrics: bool = true

## id de botón -> {"p": índice del dedo, "k": código de tecla}.
var _down: Dictionary = {}
var _joy_on: bool = false
var _joy_id: int = -1
var _joy_base: Vector2 = Vector2.ZERO
var _joy_tilt: Vector2 = Vector2.ZERO
var _canvas: Control


func _ready() -> void:
	layer = 10
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_canvas.draw.connect(_on_draw)
	add_child(_canvas)
	layout.coarse = DisplayServer.is_touchscreen_available() and not _fine_pointer()
	set_touch_on(layout.coarse)


static func _fine_pointer() -> bool:
	return not (
		OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	)


## Activa o apaga el modo táctil (REQ-CTL-017).
func set_touch_on(on: bool) -> void:
	if layout.touch_on == on:
		return
	layout.touch_on = on
	touch_mode_changed.emit(on)
	if _canvas != null:
		_canvas.queue_redraw()


func is_touch_on() -> bool:
	return layout.touch_on


## vertical(): mientras sea true el juego no avanza (REQ-TEC-007).
func is_vertical() -> bool:
	return layout.vertical()


## Estado del juego que decide qué botones hay (touchNeed / touchUI).
func sync(
	scene: String,
	overlay: String,
	stage_id: String,
	has_dash: bool,
	has_amulet: bool,
	manual_reload: bool
) -> void:
	layout.scene = scene
	layout.overlay = overlay
	layout.stage_id = stage_id
	layout.has_dash = has_dash
	layout.has_amulet = has_amulet
	layout.manual_reload = manual_reload


## hl(id, d): resalta un botón d segundos (sayB() lo llama en táctil).
func hl(id: String, d: float = HL_DEFAULT) -> void:
	hl_b = id
	hl_t = d


## Un cuadro: medidas de la ventana, tiempo del resaltado y redibujo.
func step(dt: float) -> void:
	hl_t -= dt
	_refresh_metrics()
	if not layout.play_t() and _joy_on:
		_release_joystick()
	if _canvas != null:
		_canvas.queue_redraw()


func _refresh_metrics() -> void:
	var vp: Viewport = get_viewport()
	if vp == null or not auto_metrics:
		return
	layout.dpr = pixel_ratio(OS.has_feature("web"), DisplayServer.screen_get_scale())
	layout.css_size = vp.get_visible_rect().size / layout.dpr
	# En la web, la pantalla completa menos el lienzo son las barras del navegador, que ya
	# quedan fuera del lienzo; sin viewport-fit=cover la página no llega a la muesca.
	if OS.has_feature("web"):
		layout.insets = {"l": 0.0, "t": 0.0, "r": 0.0, "b": 0.0}
	elif OS.has_feature("mobile"):
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var scr: Vector2i = DisplayServer.screen_get_size()
		layout.insets = {
			"l": maxf(0.0, safe.position.x) / layout.dpr,
			"t": maxf(0.0, safe.position.y) / layout.dpr,
			"r": maxf(0.0, scr.x - safe.end.x) / layout.dpr,
			"b": maxf(0.0, scr.y - safe.end.y) / layout.dpr
		}


## dpr del prototipo (window.devicePixelRatio). En la web la ventana de Godot mide en px
## físicos y screen_get_scale() da el devicePixelRatio; fuera de la web se deja en 1.
static func pixel_ratio(is_web: bool, screen_scale: float) -> float:
	return maxf(1.0, screen_scale) if is_web else 1.0


## Rectángulo del juego en px de la ventana (para colocar el SubViewport).
func game_rect() -> Rect2:
	_refresh_metrics()
	return layout.game_rect()


# ---------------------------------------------------------------- entrada
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		if t.pressed:
			_press(t.index, t.position / layout.dpr)
		else:
			_release(t.index)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event
		_move(d.index, d.position / layout.dpr)
		get_viewport().set_input_as_handled()
	elif (
		layout.touch_on
		and event is InputEventMouse
		and event.device == InputEvent.DEVICE_ID_EMULATION
	):
		# El ratón emulado desde el toque no debe contar como clic de escritorio.
		get_viewport().set_input_as_handled()


## tPress(): botón, joystick o toque normal como clic (REQ-CTL-023).
func _press(index: int, css: Vector2) -> void:
	set_touch_on(true)
	_refresh_metrics()
	if layout.vertical() or router == null:
		return
	var b: Dictionary = layout.hit(css)
	if not b.is_empty():
		var k: String = b["k"]
		_down[b["id"]] = {"p": index, "k": k}
		router.key_event(k, true, false)
		return
	if layout.in_joystick_zone(css) and not _joy_on:
		_joy_on = true
		_joy_id = index
		_joy_base = css
		_joy_tilt = Vector2.ZERO
		router.set_joystick(true, Vector2.ZERO)
		return
	router.touch_click(layout.to_game(css))


func _move(index: int, css: Vector2) -> void:
	if not _joy_on or index != _joy_id:
		return
	var r: Dictionary = TouchLayout.joystick_drag(_joy_base, css, layout.ui()["jr"] as float)
	_joy_base = r["base"]
	_joy_tilt = r["tilt"]
	if router != null:
		router.set_joystick(true, _joy_tilt)


func _release(index: int) -> void:
	if _joy_on and index == _joy_id:
		_release_joystick()
	for id: String in _down.keys():
		var d: Dictionary = _down[id]
		if d["p"] == index:
			if router != null:
				router.key_event(d["k"] as String, false, false)
			_down.erase(id)


func _release_joystick() -> void:
	_joy_on = false
	_joy_id = -1
	_joy_tilt = Vector2.ZERO
	if router != null:
		router.set_joystick(false, Vector2.ZERO)


## Suelta todo (pérdida de foco).
func release_all() -> void:
	for index: int in range(-1, 16):
		_release(index)
	_release_joystick()


# ---------------------------------------------------------------- dibujo
func _on_draw() -> void:
	if not layout.touch_on:
		return
	var c: Control = _canvas
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(layout.dpr, layout.dpr))
	var u: Dictionary = layout.ui()
	var now: float = Time.get_ticks_msec() / 1000.0
	if layout.vertical():
		_draw_rotate_hint(u, now)
		return
	var jr: float = u["jr"]
	var jbase := Vector2(u["jx"] as float, u["jy"] as float)
	if _joy_on:
		jbase = _joy_base
	if layout.play_t():
		_ring(jbase, jr, false, false)
		var kn: float = maxf(8.0, jr * 0.42)
		var ka: float = 0.95 if _joy_on else 0.6
		var kp: Vector2 = jbase + _joy_tilt * jr
		c.draw_circle(kp, kn, _alpha(COLOR_PRESSED, ka))
		c.draw_arc(kp, kn, 0.0, TAU, 32, _alpha(COLOR_GOLD, ka), 2.0)
		if not _joy_on:
			_label(
				["Mover"],
				jbase + Vector2(0, jr * 0.55),
				COLOR_MOVE,
				Vector2(jr * 1.5, maxf(10, jr * 0.35))
			)
	var hid: String = layout.highlight_id(tut_step, hl_b, hl_t)
	if not hid.is_empty():
		_draw_highlight(hid, u, jbase, now)
	for b: Dictionary in u["buttons"] as Array:
		var id: String = b["id"]
		var p := Vector2(b["x"] as float, b["y"] as float)
		var r: float = b["r"]
		_ring(p, r, _down.has(id), (id == "x" and sun_ready) or id == hid)
		var pad: float = maxf(4.0, r * 0.28)
		_label(
			(b["l"] as String).split("\n"), p, COLOR_LABEL, Vector2((r - pad) * 2, (r - pad) * 2)
		)


static func _alpha(col: Color, a: float) -> Color:
	return Color(col.r, col.g, col.b, a)


func _ring(p: Vector2, r: float, on: bool, hot: bool) -> void:
	var c: Control = _canvas
	var base_a: float = 0.85 if on else 0.5
	c.draw_circle(p, r, _alpha(COLOR_PRESSED if on else COLOR_IDLE, base_a))
	c.draw_arc(
		p, r, 0.0, TAU, 48, _alpha(COLOR_GOLD if hot else COLOR_RIM, base_a), 3.0 if hot else 2.0
	)
	var a2: float = 1.0 if on else 0.75
	var n: int = maxi(6, roundi(r / 5.0)) * 2
	var dd: float = maxf(1.2, minf(2.2, r / 18.0))
	var rr: float = r - minf(5.0, r * 0.22)
	for i: int in n:
		var a: float = float(i) / n * TAU
		var q: Vector2 = p + Vector2(cos(a), sin(a)) * rr
		var col: Color = COLOR_PRESSED if i % 2 else COLOR_GOLD
		c.draw_colored_polygon(
			PackedVector2Array(
				[q + Vector2(0, -dd), q + Vector2(dd, 0), q + Vector2(0, dd), q + Vector2(-dd, 0)]
			),
			_alpha(col, a2)
		)


## labFit(): líneas de texto de píxel escaladas para caber en max_size.
func _label(lines: PackedStringArray, center: Vector2, col: Color, max_size: Vector2) -> void:
	var imgs: Array[Image] = []
	var tw0: float = 1.0
	var th0: float = 0.0
	for i: int in lines.size():
		var im: Image = PixelFont.render(lines[i], col, 8)
		imgs.append(im)
		tw0 = maxf(tw0, im.get_width())
		th0 += im.get_height() + (2 if i > 0 else 0)
	var q: float = minf(1.0, minf(max_size.x / tw0, max_size.y / maxf(1.0, th0)))
	var yy: float = center.y - th0 * q / 2.0
	for im: Image in imgs:
		var w2: float = im.get_width() * q
		var h2: float = im.get_height() * q
		var x: float = roundf((center.x - w2 / 2.0) * layout.dpr) / layout.dpr
		_canvas.draw_texture_rect(
			Gfx.texture_of(im), Rect2(x, roundf(yy * layout.dpr) / layout.dpr, w2, h2), false
		)
		yy += h2 + 2 * q


func _draw_highlight(hid: String, u: Dictionary, jbase: Vector2, now: float) -> void:
	var pu: float = 0.5 + 0.5 * sin(now * 7.0)
	var hp := Vector2(-1, 0)
	var hr: float = 0.0
	if hid == "joy" and layout.play_t():
		hp = jbase
		hr = u["jr"]
	else:
		for b: Dictionary in u["buttons"] as Array:
			if b["id"] == hid:
				hp = Vector2(b["x"] as float, b["y"] as float)
				hr = b["r"]
	if hp.x < 0:
		return
	var c: Control = _canvas
	c.draw_arc(
		hp, hr + 5 + pu * 7, 0.0, TAU, 48, Color(1.0, 230.0 / 255, 90.0 / 255, 0.5 + pu * 0.5), 3.0
	)
	var right: bool = hp.x < layout.css_size.x / 2.0
	var d0: float = hr + 16 + pu * 8
	var a: float = -0.785 if right else -2.36
	var tip: Vector2 = hp + Vector2(cos(a), sin(a)) * d0
	var xf := Transform2D(a + PI, tip)
	var pts := PackedVector2Array()
	for v: Vector2 in ARROW:
		pts.append(xf * v)
	c.draw_colored_polygon(pts, COLOR_GOLD)
	var edge := pts.duplicate()
	edge.append(pts[0])
	c.draw_polyline(edge, COLOR_ARROW_EDGE, 2.0)


func _draw_rotate_hint(u: Dictionary, now: float) -> void:
	var c: Control = _canvas
	c.draw_rect(Rect2(Vector2.ZERO, layout.css_size), COLOR_ROTATE_BG)
	var center := Vector2(
		((u["x0"] as float) + (u["x1"] as float)) / 2.0,
		((u["y0"] as float) + (u["y1"] as float)) / 2.0
	)
	var rot: float = -PI / 2.0 if sin(now * 2.0) > 0 else 0.0
	c.draw_set_transform(
		center * layout.dpr + Vector2(0, -50 * layout.dpr), rot, Vector2(layout.dpr, layout.dpr)
	)
	c.draw_rect(Rect2(-16, -28, 32, 56), COLOR_GOLD, false, 3.0)
	c.draw_rect(Rect2(-4, 20, 8, 3), COLOR_PRESSED)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(layout.dpr, layout.dpr))
	var w: float = (u["x1"] as float) - (u["x0"] as float)
	_label(["Gira tu celular"], center + Vector2(0, 16), COLOR_ROTATE_TITLE, Vector2(w, 28))
	_label(["El juego se juega en horizontal"], center + Vector2(0, 46), COLOR_MOVE, Vector2(w, 22))
