class_name InputRouter
extends RefCounted
## Traduce eventos (con los códigos de tecla del prototipo: "KeyA", "ArrowUp"...) a un
## InputFrame por cuadro. Port de keys/hit/kd()/pr(), onKD(), la guarda rdG (L3599) y el
## vector de movimiento de updTop() (L1226-L1230).

const GUARD_SECONDS: float = 0.25
const GUARDED_CODES: Array[String] = [
	"Space", "ShiftLeft", "ShiftRight", "Enter", "KeyE", "KeyF", "KeyG", "KeyW", "ArrowUp"
]
const JOYSTICK_DEADZONE: float = 0.22
const MOUSE_USED_ON_MOVE: float = 2.0

var guard_left: float = 0.0

var _keys: Dictionary = {}
var _hits: Dictionary = {}
var _mouse_left: bool = false
var _mouse_right: bool = false
var _mouse_click: bool = false
var _wheel: int = 0
var _mouse_pos: Vector2 = Vector2(160, 90)
var _mouse_used: float = 0.0
var _joy_on: bool = false
var _joy: Vector2 = Vector2.ZERO
var _focus_lost: bool = false


## Tecla abajo o arriba; la autorrepetición no cuenta como pulsación (REQ-CTL-016).
func key_event(code: String, pressed: bool, echo: bool) -> void:
	if pressed and not echo:
		_hits[code] = true
	_keys[code] = pressed


func mouse_button(button: MouseButton, pressed: bool) -> void:
	if button == MOUSE_BUTTON_RIGHT:
		_mouse_right = pressed
	elif button == MOUSE_BUTTON_LEFT:
		_mouse_left = pressed
		if pressed:
			_mouse_click = true


func mouse_motion(pos: Vector2) -> void:
	_mouse_pos = pos
	_mouse_used = MOUSE_USED_ON_MOVE


func wheel(direction: int) -> void:
	_wheel = signi(direction)


func set_joystick(on: bool, tilt: Vector2) -> void:
	_joy_on = on
	_joy = tilt


## onBlur(): suelta todo; quien consume el cuadro abre la pausa (REQ-TEC-018).
func focus_lost() -> void:
	_keys.clear()
	_mouse_left = false
	_mouse_right = false
	_focus_lost = true


## Tras cerrar un diálogo o terminar una cinemática (REQ-CTL-015).
func start_guard() -> void:
	guard_left = GUARD_SECONDS
	_mouse_left = false


func build_frame(dt: float) -> InputFrame:
	_apply_guard(dt)
	if _mouse_used > 0.0:
		_mouse_used -= dt
	var f := InputFrame.new(_hit("KeyC"))
	f.move = _move_vector()
	f.mouse_pos = _mouse_pos
	f.mouse_used = _mouse_used
	f.attack = _mouse_left or _down("KeyJ")
	f.attack_allowed = guard_left <= 0.0
	f.shield = _mouse_right or _down("KeyK")
	f.blow = _down("KeyR")
	f.fast = _down("ShiftLeft") or _down("ShiftRight")
	f.weapon_switch = _hit("KeyQ") or _wheel != 0
	f.interact = _hit("KeyE")
	f.open = _hit("KeyF")
	f.harvest = _hit("KeyG")
	f.eat = _hit("KeyZ")
	f.call_dove = _hit("KeyV")
	f.dash = _hit("Space") or _hit("ShiftLeft") or _hit("ShiftRight")
	f.pause = _hit("KeyP") or _hit("Escape")
	f.confirm = (
		_hit("Enter") or _hit("NumpadEnter") or _hit("Space") or _hit("KeyE") or _mouse_click
	)
	f.back = _hit("Backspace")
	f.skip = _hit("Tab")
	f.menu_up = _hit("ArrowUp") or _hit("KeyW")
	f.menu_down = _hit("ArrowDown") or _hit("KeyS")
	f.mute = _hit("KeyM")
	f.enter = _hit("Enter") or _hit("NumpadEnter")
	f.escape = _hit("Escape")
	f.space = _hit("Space")
	f.menu_left = _hit("ArrowLeft") or _hit("KeyA")
	f.menu_right = _hit("ArrowRight") or _hit("KeyD")
	for n: int in range(1, 4):
		if _hit("Digit%d" % n) or _hit("Numpad%d" % n):
			f.digit = n
	f.jump = _hit("KeyW") or _hit("ArrowUp") or _hit("Space")
	f.dash_shift = _hit("ShiftLeft") or _hit("ShiftRight")
	f.sun = _hit("KeyX")
	f.down = _down("KeyS") or _down("ArrowDown") or (_joy_on and _joy.y > 0.75)
	f.click = _mouse_click
	f.focus_lost = _focus_lost
	return f


## Fin del cuadro: se borran los flancos (frame() L3842).
func end_frame() -> void:
	_hits.clear()
	_mouse_click = false
	_wheel = 0
	_focus_lost = false


func _apply_guard(dt: float) -> void:
	if guard_left <= 0.0:
		return
	guard_left -= dt
	for code: String in GUARDED_CODES:
		_hits.erase(code)
	_mouse_left = false
	_mouse_click = false


func _move_vector() -> Vector2:
	var v := Vector2.ZERO
	if _down("KeyA") or _down("ArrowLeft"):
		v.x -= 1.0
	if _down("KeyD") or _down("ArrowRight"):
		v.x += 1.0
	if _down("KeyW") or _down("ArrowUp"):
		v.y -= 1.0
	if _down("KeyS") or _down("ArrowDown"):
		v.y += 1.0
	if _joy_on and _joy.length() > JOYSTICK_DEADZONE:
		v = _joy
	if v.length() > 0.0:
		v = v.normalized()
	return v


func _down(code: String) -> bool:
	return _keys.get(code, false)


func _hit(code: String) -> bool:
	return _hits.get(code, false)


## Toque normal como clic en un píxel del juego (tPress() L3708, REQ-CTL-023): no marca
## el mouse como usado, igual que toNative() + mClick en el prototipo.
func touch_click(pos: Vector2) -> void:
	_mouse_pos = pos
	_mouse_click = true
