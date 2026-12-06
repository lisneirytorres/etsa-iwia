class_name GameClock
extends RefCounted
## Paso de tiempo acotado (REQ-TEC-008) y congelamiento por impacto (REQ-TEC-009).
## Igual que frame() del prototipo: si hay congelamiento pendiente, el cuadro lo
## descuenta y la lógica no avanza.

const MAX_DT: float = 0.05
const HIT_STOP_CRIT: float = 0.05
const HIT_STOP_NANKI: float = 0.035
const HIT_STOP_HURT: float = 0.04
const HIT_STOP_PARRY: float = 0.05

var hit_stop_left: float = 0.0


## Pide un congelamiento; se conserva el mayor valor pendiente.
func request_hit_stop(seconds: float) -> void:
	hit_stop_left = maxf(hit_stop_left, seconds)


func is_frozen() -> bool:
	return hit_stop_left > 0.0


## Devuelve el dt que debe avanzar la simulación en este cuadro.
func consume(raw_delta: float) -> float:
	var dt: float = clampf(raw_delta, 0.0, MAX_DT)
	if hit_stop_left > 0.0:
		hit_stop_left = maxf(0.0, hit_stop_left - dt)
		return 0.0
	return dt
