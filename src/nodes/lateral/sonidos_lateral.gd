class_name SonidosLateral
extends RefCounted
## Sonidos de la pelea lateral hechos con tone()/noise(): roar() y growl() (L725-L731) y
## los pasos de footstep() (L734). Se piden por GameEvents ("tone", "noise").


static func ruido(ev: GameEvents, dur: float, f: float, q: float, vol: float, z: float = 0) -> void:
	ev.emit_event("noise", [dur, f, q, vol, z])


## roar(big): rugido de Iwia.
static func rugido(ev: GameEvents, big: bool) -> void:
	var d: float = 1.6 if big else 0.95
	var v: float = 0.07 if big else 0.05
	var n: int = 16 if big else 9
	ev.tone(96.0 if big else 120.0, d, "sawtooth", v, -56.0 if big else -60.0)
	ev.tone(72.0 if big else 90.0, d * 0.95, "sawtooth", v * 0.8, -36, 0.03)
	ev.tone(48.0 if big else 60.0, d, "square", v * 0.3, -16, 0.05)
	ruido(ev, d * 0.9, 380, 0.6, v * 1.1)
	ruido(ev, d * 0.6, 900, 0.9, v * 0.45, 0.08)
	for i: int in n:
		ruido(ev, 0.05, 200 + (i % 3) * 70, 1.4, v * 0.6, (i * d) / n)


## growl(): gruñido antes del golpe y del barrido.
static func grunido(ev: GameEvents, azar: RandomNumberGenerator) -> void:
	for i: int in 10:
		ruido(ev, 0.06, 150 + azar.randf() * 90, 1.8, 0.04, i * 0.07)
	ev.tone(68, 0.75, "sawtooth", 0.035, -20)


## Pisada de footstep() (cada 0,3 s mientras corre en el suelo).
static func pisada(ev: GameEvents, azar: RandomNumberGenerator) -> void:
	ruido(ev, 0.06, 1800 + azar.randf() * 1400, 1.6, 0.011)
	ruido(ev, 0.05, 700 + azar.randf() * 400, 1.2, 0.006, 0.025)
