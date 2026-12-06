class_name GameEvents
extends RefCounted
## Efectos que la simulación pide a la presentación (textos flotantes, temblor, sonidos,
## partículas, avisos). La lógica no conoce nodos (plan §2.1-6): emite aquí, la UI y el
## audio se suscriben a `event`, y las pruebas leen `log`.

signal event(kind: String, args: Array)

## Cada entrada: [kind, args].
var log: Array = []
## Guarda el registro (pruebas). El juego lo apaga para no acumular memoria.
var record: bool = true


func emit_event(kind: String, args: Array) -> void:
	if record:
		log.append([kind, args])
	event.emit(kind, args)


func float_text(text: String, color: Color, pos: Vector2) -> void:
	emit_event("float_text", [text, color, pos])


func shake(strength: float) -> void:
	emit_event("shake", [strength])


func hit_stop(seconds: float) -> void:
	emit_event("hit_stop", [seconds])


## tone(f, dur, tipo, vol, deslizamiento, retraso) del prototipo (L484).
func tone(
	freq: float, dur: float, wave: String, vol: float, slide: float, delay: float = 0.0
) -> void:
	emit_event("tone", [freq, dur, wave, vol, slide, delay])


## burst(x, y, n, color, velocidad, gravedad) del prototipo (L587).
func burst(count: int, color: Color, pos: Vector2, speed: float, gravity: float = 0.0) -> void:
	emit_event("burst", [count, color, pos, speed, gravity])


## say(texto, segundos): aviso del cartel superior.
func say(text: String, seconds: float) -> void:
	emit_event("say", [text, seconds])


func defeat() -> void:
	emit_event("defeat", [])


func count(kind: String) -> int:
	var n: int = 0
	for e: Array in log:
		if e[0] == kind:
			n += 1
	return n


## ¿Hubo un evento `kind` cuyos primeros argumentos coinciden con `prefix`?
func has(kind: String, prefix: Array) -> bool:
	for e: Array in log:
		if e[0] == kind and _matches(e[1] as Array, prefix):
			return true
	return false


func clear() -> void:
	log.clear()


static func _matches(args: Array, prefix: Array) -> bool:
	if prefix.size() > args.size():
		return false
	for i: int in prefix.size():
		var a: Variant = args[i]
		var b: Variant = prefix[i]
		if (
			(typeof(a) == TYPE_FLOAT or typeof(a) == TYPE_INT)
			and typeof(b) in [TYPE_FLOAT, TYPE_INT]
		):
			if not is_equal_approx(float(a as float), float(b as float)):
				return false
		elif typeof(a) == TYPE_COLOR and typeof(b) == TYPE_COLOR:
			if not (a as Color).is_equal_approx(b as Color):
				return false
		elif a != b:
			return false
	return true
