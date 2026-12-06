class_name ScreenShake
extends RefCounted
## Temblor de cámara (REQ-TEC-010): desplaza la vista al azar entre -s y +s px por eje
## y baja s a razón de 25 por segundo hasta 0 (update() L3567, drawTop() L2958).

const DECAY_PER_SECOND: float = 25.0

var intensity: float = 0.0

var _rng: GameRng


func _init(rng: GameRng) -> void:
	_rng = rng


## Equivale a `shake = Math.max(shake, s)`.
func add(strength: float) -> void:
	intensity = maxf(intensity, strength)


func step(dt: float) -> void:
	intensity = maxf(0.0, intensity - dt * DECAY_PER_SECOND)


func offset() -> Vector2i:
	if intensity <= 0.0:
		return Vector2i.ZERO
	var x: int = GameRng.js_round(_rng.randf_range(-intensity, intensity))
	var y: int = GameRng.js_round(_rng.randf_range(-intensity, intensity))
	return Vector2i(x, y)
