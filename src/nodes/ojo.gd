@tool
class_name Ojo
extends Node2D
## Ojo de piedra (versión con nodos, fase 3): un dardo que choca con su casilla lo
## activa y abre las espinas que sellan el cofre (Mechanisms.hit_eye). Dibujo de TopView._eye.

signal activado

## Celda del Terreno donde está el ojo.
var celda: Vector2i = Vector2i(-1, -1)
var activo: bool = false

var _t: float = 0.0


func _ready() -> void:
	# En el editor: se ve la roca del ojo (Casilla) y se pega al centro de su casilla.
	# En el juego la roca la dibuja el Fondo (casilla 15 del mapa).
	if Engine.is_editor_hint():
		set_process(false)
		set_notify_transform(true)
		queue_redraw()
		return
	var roca: Node2D = get_node_or_null("Casilla")
	if roca != null:
		roca.visible = false
	add_to_group("ojos")


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		var pegada: Vector2 = Obstaculo.centro(Vector2i((position / TileMapData.TS).floor()))
		if position != pegada:
			position = pegada


## Proyectil: el dardo chocó con la pared en `celda`.
static func golpear_en(arbol: SceneTree, en: Vector2i) -> bool:
	for nodo: Node in arbol.get_nodes_in_group("ojos"):
		var ojo: Ojo = nodo as Ojo
		if ojo.celda == en:
			ojo.activar()
			return true
	return false


func activar() -> void:
	if activo:
		return
	activo = true
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.rafaga(16, Mechanisms.COLOR_EYE, global_position - Vector2(0, 8), 80.0)
		fx.sacudir(3.0)
		# tono(Hz, segundos, onda, volumen, desliz en Hz, retraso en s):
		# 660 Hz y luego 990 Hz (más agudo), onda triangle suave.
		fx.tono(660.0, 0.15, "triangle", 0.05, 0.0)
		fx.tono(990.0, 0.3, "triangle", 0.05, 0.0, 0.12)
	activado.emit()


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()


func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	# Color hex "#RRGGBB" (rojo, verde, azul, cada uno de 00 a ff):
	# verde brillante si está activo; si no, rojo que late con sin().
	g.fill_style = Color("#7cff7a") if activo else Gfx.rgba(255, 60 + sin(_t * 6) * 40, 40, 1)
	g.ell(0, 0, 3, 2.5)
	# Pupila: verde muy claro si está activo, rojo casi negro si no.
	g.rect(-1, -1, 2, 2, Color("#e8ffe0") if activo else Color("#2a0606"))
	if Engine.is_editor_hint():
		return
	var etsa: Node2D = get_tree().get_first_node_in_group("etsa") as Node2D
	# A menos de 90 px de Etsa, un anillo naranja parpadea para avisar.
	if not activo and etsa != null and etsa.global_position.distance_to(global_position) < 90:
		g.stroke_style = Gfx.rgba(255, 200, 80, 0.4 + sin(_t * 6) * 0.3)
		g.line_width = 1
		g.stroke_arc(0, 0, 7 + sin(_t * 6) * 1.5, 0, TAU)
