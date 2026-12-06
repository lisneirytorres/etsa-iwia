class_name GameRng
extends RefCounted
## Azar de la jugabilidad (equivale a Math.random del prototipo). Se inyecta para que
## las pruebas fijen la semilla; en el juego se siembra al azar.

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func set_seed(value: int) -> void:
	_rng.seed = value


## Math.random(): número en [0, 1).
func randf() -> float:
	return _next()


## Ojo: dentro de esta clase, una llamada sin prefijo a randf() resuelve a la función
## global de Godot (sin semilla), no al método. Por eso todo pasa por _next().
func _next() -> float:
	var v: float = _rng.randf()
	return 0.0 if v >= 1.0 else v


## rnd(a, b) del prototipo: a + random * (b - a).
func randf_range(a: float, b: float) -> float:
	return a + _next() * (b - a)


func randi_range(a: int, b: int) -> int:
	return _rng.randi_range(a, b)


## pick(): elemento al azar de un arreglo no vacío.
func pick_index(size: int) -> int:
	return mini(int(floorf(_next() * size)), size - 1)


## Math.round de JavaScript (redondea .5 hacia +infinito).
static func js_round(v: float) -> int:
	return int(floorf(v + 0.5))
