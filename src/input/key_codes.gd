class_name KeyCodes
extends RefCounted
## Traduce las teclas de Godot a los códigos del prototipo (KeyboardEvent.code).

const NAMED: Dictionary = {
	KEY_UP: "ArrowUp",
	KEY_DOWN: "ArrowDown",
	KEY_LEFT: "ArrowLeft",
	KEY_RIGHT: "ArrowRight",
	KEY_SPACE: "Space",
	KEY_ENTER: "Enter",
	KEY_KP_ENTER: "NumpadEnter",
	KEY_ESCAPE: "Escape",
	KEY_TAB: "Tab",
	KEY_BACKSPACE: "Backspace",
}


static func from_event(event: InputEventKey) -> String:
	var key: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if key == KEY_SHIFT:
		return "ShiftRight" if event.location == KEY_LOCATION_RIGHT else "ShiftLeft"
	if NAMED.has(key):
		return NAMED[key]
	if key >= KEY_A and key <= KEY_Z:
		return "Key" + char(key)
	if key >= KEY_0 and key <= KEY_9:
		return "Digit" + char(key)
	return ""


## Pasa un InputEvent de Godot al router.
static func feed(router: InputRouter, event: InputEvent) -> void:
	if event is InputEventKey:
		var k: InputEventKey = event
		var code: String = from_event(k)
		if not code.is_empty():
			router.key_event(code, k.pressed, k.echo)
	elif event is InputEventMouseButton:
		var b: InputEventMouseButton = event
		if b.button_index == MOUSE_BUTTON_WHEEL_UP and b.pressed:
			router.wheel(-1)
		elif b.button_index == MOUSE_BUTTON_WHEEL_DOWN and b.pressed:
			router.wheel(1)
		else:
			router.mouse_button(b.button_index, b.pressed)
	elif event is InputEventMouseMotion:
		router.mouse_motion((event as InputEventMouseMotion).position)
