class_name Dialogo
extends RefCounted
## Diálogo dentro del juego con opciones (interfaz Dlg L831, openDlg L873, updDlg L3846).
## Enter/Espacio/clic completan o avanzan · Shift x3 · Retroceso: línea anterior (sin
## pasar lk) · Tab: hasta la próxima línea con opciones o cierra · flechas/W/S, 1-3 y
## clic eligen. Al cerrar solo marca `closed`: GameFlow quita la capa y llama on_end.

const CPS: float = 45.0
const FAST: float = 3.0
const AUTO_DELAY: float = 1.8

## [{"w": hablante de Texts.WHO, "t": texto, "ch"?: [opciones]}]
var lines: Array = []
var i: int = 0
var t: float = 0.0
var sel: int = 0
## Última línea con opciones ya respondida: Retroceso no vuelve hasta ella.
var lk: int = -1
var auto: bool = false
## on_choice(c) -> Array de líneas que se insertan tras la línea de opciones.
var on_choice: Callable
var on_end: Callable
var closed: bool = false
var ev: GameEvents


func _init(
	p_lines: Array, p_on_end: Callable, p_on_choice: Callable = Callable(), p_auto: bool = false
) -> void:
	lines = p_lines.duplicate()
	on_end = p_on_end
	on_choice = p_on_choice
	auto = p_auto


func line() -> Dictionary:
	return lines[i]


func choices() -> Array:
	return line().get("ch", [])


func _tf(k: int) -> float:
	return ((lines[k] as Dictionary)["t"] as String).length() / CPS


func full() -> bool:
	return t >= _tf(i)


func chars() -> int:
	return floori(t * CPS)


func step(dt: float, f: InputFrame) -> void:
	if closed:
		return
	t += dt * (FAST if f.fast else 1.0)
	var tf: float = _tf(i)
	var is_full: bool = t >= tf
	if f.back:
		if i - 1 > lk:
			i -= 1
			sel = 0
			t = _tf(i)
			if ev != null:
				ev.tone(330.0, 0.04, "square", 0.015, 0.0)
		return
	if f.skip:
		var j: int = i
		while j < lines.size() and not (lines[j] as Dictionary).has("ch"):
			j += 1
		if j >= lines.size():
			closed = true
		elif j > i:
			i = j
			t = _tf(j)
			sel = 0
		return
	var ch: Array = choices()
	if not ch.is_empty() and is_full:
		_choose(f, ch.size())
		return
	if f.confirm or f.click:
		if not is_full:
			t = tf
		else:
			_next()
		return
	if auto and is_full and t > tf + AUTO_DELAY:
		_next()


func _choose(f: InputFrame, n: int) -> void:
	if f.menu_up:
		sel = (sel + n - 1) % n
	if f.menu_down:
		sel = (sel + 1) % n
	var go: bool = false
	if f.digit >= 1 and f.digit <= n:
		sel = f.digit - 1
		go = true
	if f.click and f.button >= 0 and f.button < n:
		sel = f.button
		go = true
	# confirmP() del .tsx no cuenta el clic: un clic fuera de las opciones no elige.
	var key_confirm: bool = f.enter or f.space or (f.confirm and not f.click)
	if not (key_confirm or go):
		return
	var extra: Array = on_choice.call(sel) if on_choice.is_valid() else []
	for k: int in extra.size():
		lines.insert(i + 1 + k, extra[k])
	lk = i
	_next()


func _next() -> void:
	i += 1
	t = 0.0
	sel = 0
	if i >= lines.size():
		i = lines.size() - 1
		closed = true
