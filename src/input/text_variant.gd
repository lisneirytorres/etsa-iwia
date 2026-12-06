class_name TextVariant
extends RefCounted
## T(): variante táctil o de teclado de un texto (REQ-CTL-025, L575).


static func pick(keyboard_text: String, touch_text: String, touch_on: bool) -> String:
	return touch_text if touch_on else keyboard_text
