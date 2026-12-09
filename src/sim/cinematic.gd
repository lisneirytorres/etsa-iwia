class_name Cinematic
extends RefCounted
## Cinemáticas (updCine L3410, endCine L688, amuleto L652-L687, cineTo de la API de
## pruebas). La verdad (c3) termina en la toma 4: se quita su cartel final (OBS-01).

const CHARS_PER_SECOND: float = 45.0
const FAST_MULT: float = 3.0
const CARD_DEFAULT: float = 3.0
const CARD_CONFIRM_AFTER: float = 0.6
const AMU_GLOW: float = 0.4
const AMU_FLIGHT: float = 1.6
const AMU_END: float = AMU_GLOW + AMU_FLIGHT
const AMU_FLASH: float = 0.4
const AMU_TRAIL_MAX: int = 18
const AMU_TRAIL_FADE: float = 1.8

var id: String = ""
var shots: Array[Dictionary] = []
var shot_i: int = 0
var line_i: int = 0
var shot_t: float = 0.0
var line_t: float = 0.0
var finished: bool = false
## Vuelo del amuleto: -1 sin vuelo, 0..2 en curso (0,4 s de brillo + 1,6 s de vuelo), 2 entregado.
var amu_fly: float = -1.0
var amu_done: bool = false
var amu_flash: float = 0.0
## Estela: {"p": progreso del arco 0..1, "a": opacidad}.
var amu_trail: Array[Dictionary] = []

var _run: RunState
var _ev: GameEvents


func _init(cine_id: String, run: RunState, ev: GameEvents) -> void:
	id = cine_id
	_run = run
	_ev = ev
	for sh: Dictionary in Texts.CINE[cine_id] as Array:
		if cine_id == "c3" and sh.has("card"):
			continue
		shots.append(sh)


func current_line() -> Dictionary:
	if shot_i >= shots.size():
		return {}
	var lines: Array = shots[shot_i].get("L", [])
	return lines[line_i] if line_i < lines.size() else {}


func _line_len() -> int:
	return (current_line().get("t", "") as String).length()


func visible_chars() -> int:
	return mini(_line_len(), floori(line_t * CHARS_PER_SECOND))


func line_full() -> bool:
	return line_t >= _line_len() / CHARS_PER_SECOND


## La línea del amuleto se reconoce por "amu": true en Texts.CINE, no por su texto.
static func is_amu(line: Dictionary) -> bool:
	return line.get("amu", false) as bool


## Posición (plano, línea) de la línea del amuleto; (-1, -1) si no hay.
static func amu_line_pos(shot_list: Array) -> Vector2i:
	for i: int in shot_list.size():
		var lines: Array = (shot_list[i] as Dictionary).get("L", [])
		for j: int in lines.size():
			if is_amu(lines[j] as Dictionary):
				return Vector2i(i, j)
	return Vector2i(-1, -1)


func is_amu_line() -> bool:
	return id == "c3" and is_amu(current_line())


func _after_amu_line() -> bool:
	if id != "c3":
		return false
	for i: int in mini(shot_i + 1, shots.size()):
		var lines: Array = shots[i].get("L", [])
		var last: int = line_i if i == shot_i else lines.size() - 1
		for j: int in mini(last + 1, lines.size()):
			if is_amu(lines[j] as Dictionary) and (i < shot_i or j < line_i):
				return true
	return false


## Collar de la paloma (REQ-FLU-024).
func dove_collar() -> bool:
	if _run.has_amulet():
		return false
	return not (is_amu_line() and amu_fly >= AMU_GLOW)


## cineTo(): salta a una toma y línea con el texto completo (API de pruebas).
func cine_to(si: int, li: int) -> void:
	shot_i = si
	line_i = li
	shot_t = 1.0
	line_t = _line_len() / CHARS_PER_SECOND + 1.0 if not current_line().is_empty() else 0.0
	_sync_amulet()


func _sync_amulet() -> void:
	if _after_amu_line():
		_amu_finish(false)
	elif is_amu_line():
		amu_fly = AMU_END if amu_done else -1.0
	else:
		amu_fly = -1.0
		amu_trail.clear()
		amu_flash = 0.0


func _amu_finish(play_fx: bool) -> void:
	var first: bool = not amu_done
	amu_fly = AMU_END
	_give_amulet()
	amu_done = true
	amu_trail.clear()
	if play_fx and first:
		amu_flash = AMU_FLASH
		_ev.tone(784.0, 0.08, "sine", 0.05, 0.0)
		_ev.tone(1046.0, 0.14, "sine", 0.045, 200.0, 0.06)
		_ev.tone(1318.0, 0.12, "triangle", 0.03, 0.0, 0.12)


func _give_amulet() -> void:
	if not _run.has_amulet():
		_run.flags.append("amuleto")
		_run.dove = maxi(_run.dove, 3)


func _end() -> void:
	finished = true
	if id == "c3" and not _run.has_amulet():
		_run.flags.append("amuleto")
		_run.dove = 3


func _next_shot() -> void:
	shot_i += 1
	shot_t = 0.0
	line_i = 0
	line_t = 0.0
	if shot_i >= shots.size():
		_end()


func step(dt: float, f: InputFrame) -> void:
	if finished:
		return
	_run.add_time(dt)
	shot_t += dt
	if f.skip:
		_end()
		return
	var sh: Dictionary = shots[shot_i]
	var confirm: bool = f.confirm or f.click
	if sh.has("card"):
		var dur: float = sh.get("dur", CARD_DEFAULT)
		if shot_t > dur or (confirm and shot_t > CARD_CONFIRM_AFTER):
			_next_shot()
		return
	var ln: Dictionary = current_line()
	if ln.is_empty():
		_next_shot()
		return
	var t0: float = line_t
	line_t += dt * (FAST_MULT if f.fast else 1.0)
	if t0 <= 0 and ln["w"] == "Y":
		BirdSystem.chirp(_ev, "paloma")
	if f.back:
		_go_back()
		return
	_step_amulet(dt)
	if confirm:
		if is_amu_line() and amu_fly >= 0 and amu_fly < AMU_END:
			_amu_finish(true)
			_advance()
			return
		if not line_full():
			line_t = _line_len() / CHARS_PER_SECOND
		else:
			_advance()


func _advance() -> void:
	line_i += 1
	line_t = 0.0
	if line_i >= (shots[shot_i].get("L", []) as Array).size():
		_next_shot()


func _go_back() -> void:
	if line_i > 0:
		line_i -= 1
	elif shot_i > 0:
		var prev: Dictionary = shots[shot_i - 1]
		var prev_lines: Array = prev.get("L", [])
		if not prev.has("card") and prev_lines.size() > 0:
			shot_i -= 1
			line_i = prev_lines.size() - 1
			shot_t = 1.0
	line_t = _line_len() / CHARS_PER_SECOND
	_sync_amulet()
	_ev.tone(330.0, 0.04, "square", 0.015, 0.0)


func _step_amulet(dt: float) -> void:
	if is_amu_line():
		if amu_fly < 0:
			amu_fly = AMU_END if amu_done else 0.0
		if amu_fly < AMU_END:
			amu_fly = minf(AMU_END, amu_fly + dt)
			if amu_fly >= AMU_GLOW:
				amu_trail.append({"p": flight_progress(), "a": 1.0})
				if amu_trail.size() > AMU_TRAIL_MAX:
					amu_trail.pop_front()
			if amu_fly >= AMU_END:
				_amu_finish(true)
	elif amu_fly >= 0 and amu_fly < AMU_END:
		amu_fly = -1.0
		amu_trail.clear()
	if amu_flash > 0:
		amu_flash = maxf(0.0, amu_flash - dt)
	for p: Dictionary in amu_trail:
		p["a"] = (p["a"] as float) - dt * AMU_TRAIL_FADE
	while not amu_trail.is_empty() and (amu_trail[0]["a"] as float) <= 0:
		amu_trail.pop_front()


## Progreso del vuelo (0..1) después del brillo inicial.
func flight_progress() -> float:
	return clampf((amu_fly - AMU_GLOW) / AMU_FLIGHT, 0.0, 1.0) if amu_fly > AMU_GLOW else 0.0
