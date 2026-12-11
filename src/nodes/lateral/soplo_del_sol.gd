class_name SoploDelSol
extends Node2D
## Soplo del Sol (invento del juego): se carga al golpear a Iwia (sun, L1962), avisa al
## llenarse (L1964), se usa con X (L1991) y golpea 9 cada 0,1 s durante 2 s (L1992). Dibuja
## el tono dorado de la pantalla mientras dura (L3670).

const CARGA_MAX: float = 100.0

var pelea: PeleaIwia
## sun, sunReady, sunT y sunTick del prototipo.
var carga: float = 0.0
var listo: bool = false
var activo_t: float = 0.0
var tick: float = 0.0

var _g: Gfx


func iniciar() -> void:
	carga = 0.0
	listo = false
	activo_t = 0.0
	tick = 0.0


func cargar(n: float) -> void:
	carga = minf(CARGA_MAX, carga + n)


## Parte de hitIw(): al llegar a 100, queda listo y lo anuncia (REQ-IWI-012).
func avisar_si_listo() -> void:
	if carga >= CARGA_MAX and not listo:
		listo = true
		pelea.decir_b(
			"¡El SOPLO DEL SOL está listo! Presiona X",
			"¡El SOPLO DEL SOL está listo! Toca Soplo del Sol",
			3.5
		)
		pelea.ev.tone(880, 0.3, "triangle", 0.05, 0)


## X (REQ-IWI-013).
func usar() -> void:
	if not listo:
		pelea.decir("El Soplo del Sol se carga al golpear a Iwia", 1.6)
		return
	var ev: GameEvents = pelea.ev
	listo = false
	carga = 0.0
	activo_t = 2.0
	tick = 0.0
	pelea.iwia.aturdir(3)
	pelea.peligros.ondas.clear()
	pelea.peligros.sweeps.clear()
	pelea.temblor = 10
	pelea.herida_fl = 0.0
	ev.tone(523, 0.8, "triangle", 0.06, 0)
	ev.tone(784, 0.8, "triangle", 0.05, 0, 0.15)
	ev.tone(1046, 1, "triangle", 0.05, 0, 0.3)
	pelea.aliados.vuelo_del_sol(mini(30, pelea.run.revived + 6))


func paso(dt: float) -> void:
	if activo_t <= 0:
		return
	activo_t -= dt
	tick -= dt
	if tick <= 0:
		tick = 0.1
		var pie: float = pelea.iwia.pie()
		var rng: GameRng = pelea.rng
		pelea.iwia.golpear(
			9, pie + rng.randf_range(-30, 20), LateralDatos.GR - rng.randf_range(40, 130), false
		)


func _draw() -> void:
	if pelea == null or activo_t <= 0:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	_g.fill_style = Gfx.rgba(255, 210, 120, 0.12 + sin(pelea.s_t * 20) * 0.05)
	_g.fill_rect(0, 0, Gfx.W, Gfx.H)
