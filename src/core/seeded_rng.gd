class_name SeededRng
extends RefCounted
## Port de sr() (mulberry32) del prototipo, L268 (REQ-TEC-021). Determinista (P-TEC-04).
## Se trabaja en uint32 enmascarado: equivale a |0, >>> e imul de JavaScript.

const MASK32: int = 0xFFFFFFFF
const INCREMENT: int = 0x6D2B79F5
const TWO_POW_32: float = 4294967296.0

var _state: int = 0


func _init(seed_value: int = 1) -> void:
	reseed(seed_value)


## Igual que asignar `seed = valor` en el prototipo.
func reseed(seed_value: int) -> void:
	_state = seed_value & MASK32


## sr(): número en [0, 1).
func next_float() -> float:
	_state = (_state + INCREMENT) & MASK32
	var t: int = _state
	t = _imul(t ^ (t >> 15), t | 1)
	t = ((t + _imul(t ^ (t >> 7), t | 61)) & MASK32) ^ t
	return float((t ^ (t >> 14)) & MASK32) / TWO_POW_32


## sra(a, b): a + sr() * (b - a).
func next_range(a: float, b: float) -> float:
	return a + next_float() * (b - a)


static func _imul(a: int, b: int) -> int:
	return (a * b) & MASK32
