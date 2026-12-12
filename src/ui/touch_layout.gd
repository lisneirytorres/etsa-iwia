class_name TouchLayout
extends RefCounted
## Cálculo puro de la caja del juego y de los controles táctiles, en px CSS de pantalla.
## Port de vertical(), playT(), touchNeed(), useTouchGutters(), touchUI(), rightSafe(),
## isTight() y resize() (L3613-L3697, L3786-L3818). REQ-TEC-003…007, REQ-CTL-017…024.

const W: int = 320
const H: int = 180
## Diámetro mínimo de botón (TMIN, REQ-CTL-020).
const TMIN: float = 44.0
const MARGIN: float = 6.0
const GAP_GAME: float = 6.0
const HIT_RADIUS_MULT: float = 1.2
const JOY_ZONE_FRACTION: float = 0.45
const TIGHT_HEIGHT: float = 400.0
const INNER_MIN: float = 80.0
## Separación entre los bordes de dos botones de la columna derecha, en px CSS (un dedo
## en un celular mide unos 40 px; con menos de 10 px se aplasta el botón de al lado).
const GAP_BTN: float = 12.0
## Radio máximo de los botones de la columna derecha.
const R_MAX: float = 26.0
## Atacar es un poco más grande, pero sin comerse más de 4 px de la separación.
const ATK_EXTRA: float = 4.0
## Radio del botón Saltar tutorial, arriba de la columna derecha.
const SKIP_R: float = 24.0

## Tamaño visible en px CSS (ancho, alto).
var css_size: Vector2 = Vector2(1280, 720)
## Relación de píxeles físicos por px CSS (devicePixelRatio).
var dpr: float = 1.0
## Márgenes seguros en px CSS: {"l", "r", "t", "b"}.
var insets: Dictionary = {"l": 0.0, "r": 0.0, "t": 0.0, "b": 0.0}
## Puntero grueso o pantalla sin puntero fino (matchMedia de isTight()).
var coarse: bool = false
var touch_on: bool = false
## Estado del juego que decide los botones.
var scene: String = "title"
var overlay: String = ""
var stage_id: String = ""
var has_dash: bool = false
var has_amulet: bool = false
var manual_reload: bool = false


func _ins(k: String) -> float:
	return insets.get(k, 0.0) as float


## vertical(): táctil con el alto mayor que el ancho (REQ-TEC-007).
func vertical() -> bool:
	return touch_on and css_size.y > css_size.x


## playT(): se juega (vista desde arriba o lateral) sin capa abierta.
func play_t() -> bool:
	return (scene == "top" or scene == "side") and overlay == ""


## touchNeed(): canaletas izquierda y derecha (REQ-TEC-006).
static func touch_need(css_w: float) -> Vector2:
	return Vector2(maxf(88.0, minf(120.0, css_w * 0.14)), maxf(100.0, minf(128.0, css_w * 0.14)))


static func right_safe(css_w: float) -> float:
	return maxf(48.0, css_w * 0.06)


## isTight(): táctil, puntero grueso o poca altura en horizontal.
func is_tight() -> bool:
	if coarse or touch_on:
		return true
	return css_size.y < TIGHT_HEIGHT and css_size.x >= css_size.y


func use_gutters() -> bool:
	return (is_tight() or touch_on) and css_size.x >= css_size.y


## resize(): {"k": escala, "ox", "oy": origen en px físicos, "cw", "ch": lienzo físico}.
func scale_box() -> Dictionary:
	var tight: bool = is_tight()
	var cw: float = maxf(W, floorf(css_size.x * dpr))
	var ch: float = maxf(H, floorf(css_size.y * dpr))
	var gut: bool = use_gutters()
	var need: Vector2 = touch_need(css_size.x) if gut else Vector2.ZERO
	if gut:
		# La canaleta derecha crece si los botones no caben sin taparse.
		need.y = maxf(need.y, _plan()["w"] as float + GAP_GAME + MARGIN)
	var rs: float = right_safe(css_size.x) if gut else 0.0
	var inner_w: float = maxf(INNER_MIN, css_size.x - _ins("l") - _ins("r") - rs - need.x - need.y)
	var inner_h: float = maxf(INNER_MIN, css_size.y - _ins("t") - _ins("b"))
	var fit: float = minf((inner_w * dpr if gut else cw) / W, (inner_h * dpr if gut else ch) / H)
	var k: float = fit if (tight or gut) else (floorf(fit) if fit >= 1.0 else fit)
	var ox: float
	var oy: float
	if gut:
		ox = floorf((_ins("l") + need.x) * dpr + (inner_w * dpr - W * k) / 2.0)
		oy = floorf(_ins("t") * dpr + (inner_h * dpr - H * k) / 2.0)
	else:
		ox = floorf((cw - W * k) / 2.0)
		oy = floorf((ch - H * k) / 2.0)
	return {"k": k, "ox": ox, "oy": oy, "cw": cw, "ch": ch}


## Rectángulo del juego en px físicos.
func game_rect() -> Rect2:
	var b: Dictionary = scale_box()
	var k: float = b["k"]
	return Rect2(b["ox"] as float, b["oy"] as float, W * k, H * k)


## toNative(): px CSS de pantalla -> píxel interno del juego (320 x 180).
func to_game(css: Vector2) -> Vector2:
	var b: Dictionary = scale_box()
	var k: float = b["k"]
	return Vector2((css.x * dpr - (b["ox"] as float)) / k, (css.y * dpr - (b["oy"] as float)) / k)


## touchUI(): {"jx","jy","jr","x0","y0","x1","y1","buttons": [{id,k,l,x,y,r}]}.
func ui() -> Dictionary:
	var b: Dictionary = scale_box()
	var x0: float = _ins("l") + MARGIN
	var y0: float = _ins("t") + MARGIN
	var x1: float = css_size.x - _ins("r") - right_safe(css_size.x) - MARGIN
	var y1: float = css_size.y - _ins("b") - MARGIN
	var gx: float = (b["ox"] as float) / dpr
	var gw: float = W * (b["k"] as float) / dpr
	var left1: float = gx - GAP_GAME if gx > 8 else x0 + maxf(TMIN + 8, (x1 - x0) * 0.22)
	var right0: float = gx + gw + GAP_GAME
	if left1 - x0 < TMIN + 8:
		left1 = minf(left1, x0 + (x1 - x0) * 0.28)
	if left1 - x0 < TMIN + 8:
		left1 = x0 + TMIN + 8
	if x1 - right0 < TMIN + 8:
		right0 = maxf(right0, x1 - (x1 - x0) * 0.28)
	if x1 - right0 < TMIN + 8:
		right0 = x1 - TMIN - 8
	if right0 < left1 + 8:
		var mid: float = (x0 + x1) / 2.0
		left1 = mid - 4
		right0 = mid + 4
	var out: Dictionary = {"x0": x0, "y0": y0, "x1": x1, "y1": y1}
	var btns: Array[Dictionary] = []
	out["buttons"] = btns
	if not play_t():
		if scene == "cine" or ((scene == "top" or scene == "side") and overlay == "dialog"):
			var r2: float = maxf(TMIN / 2, minf(24.0, (x1 - x0) * 0.06))
			btns.append(_btn("skip", "Tab", "Saltar", minf(x1 - r2, gx + gw + r2 + 8), y0 + r2, r2))
		var jr0: float = maxf(TMIN / 2, minf(52.0, minf(left1 - x0, y1 - y0) * 0.42))
		out["jx"] = x0 + jr0
		out["jy"] = y1 - jr0
		out["jr"] = jr0
		return out
	var pr: float = maxf(TMIN / 2, minf(24.0, minf(left1 - x0, 80.0) * 0.35))
	btns.append(_btn("p", "KeyP", "Pausa", left1 - pr, y0 + pr, pr))
	if _tutorial():
		btns.append(_btn("skip", "Tab", "Saltar\ntutorial", x1 - SKIP_R, y0 + SKIP_R, SKIP_R))
	_grid(btns, _items(), right0, x1, y1)
	var joy_top: float = y0 + pr * 2 + 10
	var jr: float = maxf(TMIN / 2, minf(52.0, minf((left1 - x0) * 0.46, (y1 - joy_top) * 0.46)))
	out["jx"] = left1 - jr
	out["jy"] = minf(y1 - jr - 2, maxf(joy_top + jr, y1 - jr - 8))
	out["jr"] = jr
	return out


## Botones de la columna derecha en orden, con prioridad (2 = Atacar, 12 % más grande).
func _items() -> Array[Dictionary]:
	var side: bool = scene == "side"
	var it: Array[Dictionary] = [{"id": "atk", "k": "KeyJ", "l": "Atacar", "pri": 2}]
	if side or has_dash:
		it.append({"id": "jmp", "k": "Space", "l": "Salto" if side else "Dash", "pri": 1})
	it.append({"id": "sh", "k": "KeyK", "l": "Tantar", "pri": 1})
	if side:
		if has_dash:
			it.append({"id": "dsh", "k": "ShiftLeft", "l": "Dash", "pri": 1})
	else:
		it.append({"id": "rv", "k": "KeyR", "l": "Revivir", "pri": 1})
		it.append({"id": "e", "k": "KeyE", "l": "Hablar", "pri": 1})
		it.append({"id": "f", "k": "KeyF", "l": "Abrir", "pri": 0})
		it.append({"id": "g", "k": "KeyG", "l": "Cosechar", "pri": 0})
	it.append({"id": "q", "k": "KeyQ", "l": "Arma", "pri": 0})
	if has_amulet:
		it.append({"id": "pal", "k": "KeyV", "l": "Paloma", "pri": 0})
	it.append({"id": "r", "k": "KeyZ", "l": "Comer", "pri": 0})
	if manual_reload or side:
		it.append({"id": "rel", "k": "KeyC", "l": "Recargar", "pri": 0})
	if side:
		it.append({"id": "x", "k": "KeyX", "l": "Soplo\ndel Sol", "pri": 1})
	return it


func _tutorial() -> bool:
	return scene == "top" and stage_id == "tut"


## Arriba de la columna derecha: debajo de Saltar tutorial, si está.
func _col_top() -> float:
	var y0: float = _ins("t") + MARGIN
	return y0 + SKIP_R * 2 + GAP_BTN if _tutorial() else y0


## Cómo caben los botones de la columna derecha: la menor cantidad de columnas (de 1 a 3)
## con la que el radio no baja de TMIN / 2 dejando GAP_BTN entre botones.
## {"cols", "rows", "r", "w": ancho de la grilla}.
func _plan() -> Dictionary:
	var n: int = _items().size()
	var col_h: float = css_size.y - _ins("b") - MARGIN - _col_top()
	var out: Dictionary = {}
	for cols: int in range(1, 4):
		var rows: int = ceili(float(n) / cols)
		# Radio con el que `rows` botones y sus separaciones llenan el alto.
		var r: float = minf(R_MAX, (col_h - (rows - 1) * GAP_BTN) / rows / 2.0)
		out = {"cols": cols, "rows": rows, "r": maxf(TMIN / 2, r)}
		if r >= TMIN / 2:
			break
	var d: float = (out["r"] as float) * 2
	out["w"] = (out["cols"] as int) * d + ((out["cols"] as int) - 1) * GAP_BTN
	return out


## Grilla pegada abajo y a la derecha: Atacar queda en la esquina, bajo el pulgar.
func _grid(
	btns: Array[Dictionary], items: Array[Dictionary], right0: float, x1: float, y1: float
) -> void:
	var pl: Dictionary = _plan()
	var cols: int = pl["cols"]
	var r: float = pl["r"]
	# Si la columna es más angosta que la grilla (pantallas raras), se reparte lo que hay.
	var paso_x: float = r * 2 + GAP_BTN
	if cols > 1:
		paso_x = minf(paso_x, (x1 - right0 - r * 2) / (cols - 1))
	var paso_y: float = r * 2 + GAP_BTN
	for i: int in items.size():
		var it: Dictionary = items[i]
		# El primero de cada fila va a la derecha; las filas suben desde abajo.
		var col: int = i % cols
		var row: int = floori(float(i) / cols)
		# REQ-CTL-020: el radio nunca baja de TMIN / 2.
		var rr: float = r + ATK_EXTRA if (it["pri"] as int) >= 2 else r
		btns.append(
			_btn(
				it["id"] as String,
				it["k"] as String,
				it["l"] as String,
				x1 - r - col * paso_x,
				y1 - r - row * paso_y,
				rr
			)
		)


static func _btn(id: String, k: String, l: String, x: float, y: float, r: float) -> Dictionary:
	return {"id": id, "k": k, "l": l, "x": x, "y": y, "r": r}


## tPress(): botón tocado (hasta 1,2 veces su radio) o {} si ninguno.
## Si el toque cae entre dos botones, gana el más cercano a su centro.
func hit(css: Vector2) -> Dictionary:
	var mejor: Dictionary = {}
	var mejor_d: float = INF
	for b: Dictionary in ui()["buttons"] as Array:
		var d: float = css.distance_to(Vector2(b["x"] as float, b["y"] as float))
		if d < (b["r"] as float) * HIT_RADIUS_MULT and d < mejor_d:
			mejor = b
			mejor_d = d
	return mejor


## Zona del joystick flotante (REQ-CTL-018).
func in_joystick_zone(css: Vector2) -> bool:
	if not play_t():
		return false
	var u: Dictionary = ui()
	var lim: float = maxf(
		css_size.x * JOY_ZONE_FRACTION, (u["jx"] as float) + (u["jr"] as float) + 8
	)
	return css.x < lim and css.y > (u["y0"] as float)


## tMove(): la perilla llega como máximo al radio y arrastra la base.
## Devuelve {"base": Vector2, "tilt": Vector2 en -1..1}.
static func joystick_drag(base: Vector2, finger: Vector2, jr: float) -> Dictionary:
	var d: Vector2 = finger - base
	var dist: float = d.length()
	var b: Vector2 = base
	if dist > jr:
		b += d / dist * (dist - jr)
		d = d / dist * jr
	return {"base": b, "tilt": d / jr}


## Botón resaltado: el del paso del tutorial o el del último aviso (REQ-CTL-024).
func highlight_id(tut_step: int, hl_b: String, hl_t: float) -> String:
	if play_t() and stage_id == "tut" and tut_step >= 0 and tut_step < Texts.TUTB.size():
		var id: String = Texts.TUTB[tut_step]
		if not id.is_empty():
			return id
	return hl_b if hl_t > 0 else ""
