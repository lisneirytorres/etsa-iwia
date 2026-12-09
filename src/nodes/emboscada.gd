@tool
class_name Emboscada
extends Node2D
## Emboscada de la 4.1 con nodos (fase 3), con las reglas de Ambush: al entrar Etsa en la
## sala, un anillo de espinas la cierra y aparecen enemigos con aviso rojo; al vencerlos
## las espinas se retiran y queda un chontaduro en el centro.

signal cerrada
signal abierta

## 0 esperando, 1 activa, 2 terminada (2 = sin emboscada).
@export_enum("esperando", "activa", "terminada") var estado: int = 0
## Radio de la sala en casillas (16 px). En el editor se ve como un círculo rojo.
@export var radio: float = 5.0:
	set(v):
		radio = v
		queue_redraw()
var nivel: NivelPrueba

var _casillas := PackedInt32Array()
var _originales := PackedInt32Array()
## {"pos", "t"}
var _pendientes: Array[Dictionary] = []
## Enemigos de la oleada (pueden estar ya liberados).
var _oleada: Array = []


func preparar(n: NivelPrueba) -> void:
	nivel = n


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		queue_redraw()


## Solo en el editor: la sala (radio) y por dónde se cierra el anillo de espinas.
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var ts: float = TileMapData.TS
	# Color(rojo, verde, azul, alfa) de 0 a 1: rojo semitransparente.
	draw_arc(Vector2.ZERO, radio * ts, 0, TAU, 48, Color(1, 0.3, 0.2, 0.8), 1.0)
	draw_arc(Vector2.ZERO, (radio + Ambush.RING_OUT) * ts, 0, TAU, 48, Color(1, 0.3, 0.2, 0.3))
	draw_rect(Rect2(-3, -3, 6, 6), Color(1, 0.3, 0.2))


func activa() -> bool:
	return estado == 1


func _physics_process(dt: float) -> void:
	if nivel == null:
		return
	var ts: float = TileMapData.TS
	var etsa: EtsaBody = nivel.etsa
	if (
		estado == 0
		and etsa.global_position.distance_to(position) < (radio - Ambush.ENTER_MARGIN) * ts
	):
		cerrar()
	if estado != 1:
		return
	for p: Dictionary in _pendientes:
		p["t"] = (p["t"] as float) - dt
		if (p["t"] as float) <= 0:
			var mezcla: Array = (Stages.LCF[nivel.layout.stage_id]["mix"] as Array).filter(
				func(k: String) -> bool: return k != "espinero"
			)
			var tipo: String = mezcla[nivel.rng.pick_index(mezcla.size())]
			var datos := Enemy.make(tipo, p["pos"] as Vector2, nivel.etapa, nivel.reg, nivel.rng)
			_oleada.append(nivel.agregar_enemigo(datos))
			# Color hex "#RRGGBB" (rojo, verde, azul, cada uno de 00 a ff):
			# morado muy oscuro, el humo al aparecer cada enemigo.
			Efectos.de(self).rafaga(
				12, Color("#2a1040"), (p["pos"] as Vector2) - Vector2(0, 6), 60.0
			)
	_pendientes = _pendientes.filter(func(p: Dictionary) -> bool: return (p["t"] as float) > 0)
	if (
		_pendientes.is_empty()
		and _oleada.all(func(e: Variant) -> bool: return not is_instance_valid(e))
	):
		abrir()


## Ambush._close(): anillo de espinas (casilla 14) y enemigos con aviso.
func cerrar() -> void:
	estado = 1
	var m: TileMapData = nivel.layout.map
	var cx: int = floori(position.x / TileMapData.TS)
	var cy: int = floori(position.y / TileMapData.TS)
	var rr: int = ceili(radio + 2.0)
	for y: int in range(cy - rr, cy + rr + 1):
		for x: int in range(cx - rr, cx + rr + 1):
			if x < 2 or y < 2 or x >= m.width - 2 or y >= m.height - 2:
				continue
			var i: int = y * m.width + x
			var t: int = m.tiles[i]
			var d: float = sqrt(float((x - cx) * (x - cx) + (y - cy) * (y - cy)))
			var libre: bool = not TileMapData.is_solid_tile(t) and t != 8 and t != 9
			if d > radio + Ambush.RING_IN and d <= radio + Ambush.RING_OUT and libre:
				_casillas.append(i)
				_originales.append(t)
				# Casilla 14 = espinas (sólida): cierra el anillo alrededor de la sala.
				m.tiles[i] = 14
	nivel.repintar(_casillas)
	var n: int = 2 if nivel.layout.stage_id == "b1" else 3 + nivel.reg
	var dist: float = (radio - Ambush.SPAWN_INSET) * TileMapData.TS
	var fx: Efectos = Efectos.de(self)
	for k: int in n:
		# 6.283 = 2π, una vuelta entera en radianes: reparte los n enemigos en círculo.
		var ang: float = (k * 6.283) / n + Ambush.ANGLE_OFFSET
		var en := position + Vector2(cos(ang) * dist, sin(ang) * dist * Ambush.SPAWN_Y_SQUASH)
		var t0: float = Ambush.FIRST_SPAWN + k * Ambush.SPAWN_STEP
		_pendientes.append({"pos": en, "t": t0})
		fx.aviso(en, Ambush.TELEGRAPH_RADIUS, t0)
	fx.sacudir(6.0)
	fx.ruido(0.5, 300.0, 1.0, 0.06)
	# tono(Hz, segundos, onda, volumen, desliz en Hz, retraso en s):
	# 110 Hz grave con onda sierra (áspera) que sube 60 Hz en 0,6 s.
	fx.tono(110.0, 0.6, "sawtooth", 0.05, 60.0)
	nivel.decir("¡Emboscada! Las espinas cerraron la zona: vence a todos para salir", 3.0)
	cerrada.emit()


## Ambush._open(): las espinas se retiran y queda un chontaduro.
func abrir() -> void:
	estado = 2
	for k: int in _casillas.size():
		nivel.layout.map.tiles[_casillas[k]] = _originales[k]
	nivel.repintar(_casillas)
	nivel.soltar_chontaduro(position)
	var fx: Efectos = Efectos.de(self)
	fx.rafaga(20, Color("#ffd21a"), position - Vector2(0, 8), 90.0)
	fx.ev.emit_event("exp", [Ambush.CLEAR_EXP])
	# Dos notas suaves (onda triangle): Do (523 Hz) y Sol (784 Hz) 0,12 s después.
	fx.tono(523.0, 0.2, "triangle", 0.05, 0.0)
	fx.tono(784.0, 0.3, "triangle", 0.05, 0.0, 0.12)
	nivel.decir("¡Zona despejada! Las espinas se retiran", 2.6)
	abierta.emit()
