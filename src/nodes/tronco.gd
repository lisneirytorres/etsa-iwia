@tool
class_name Tronco
extends Node2D
## Tronco o canoa que baja con la corriente del río (versión con nodos, fase 3).
## El origen es el centro del borde de arriba, como los troncos de River.
## Etsa se sube si está encima (Rio lo comprueba) y la corriente la lleva.
## Es hijo del nodo Rio de la escena. En el editor se queda quieto, se arrastra y se pega al
## centro de la columna de 16 px; su lugar en el editor es donde está al empezar.

## Alto en píxeles (LevelLayout.LOG_HEIGHT).
@export var alto: float = LevelLayout.LOG_HEIGHT:
	set(v):
		alto = v
		_actualizar()
## Velocidad hacia abajo en píxeles por segundo.
@export var velocidad: float = 10.0
## true = canoa (solo cambia el dibujo).
@export var canoa: bool = false:
	set(v):
		canoa = v
		queue_redraw()

## Al pasar de `y_fin` vuelve a aparecer arriba (antes de `y_inicio`).
var y_inicio: float = 32.0
var y_fin: float = INF


func _ready() -> void:
	_actualizar()
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_notify_transform(true)


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		var ts: int = TileMapData.TS
		# Centro de la columna: casilla * 16 + 8.
		var x: float = floorf(position.x / ts) * ts + ts / 2.0
		if position.x != x:
			position.x = x


## El recuadro para elegirlo con un clic en el editor mide lo mismo que el tronco.
func _actualizar() -> void:
	var zona: Control = get_node_or_null("Zona")
	if zona != null:
		zona.size = Vector2(12, alto)
	queue_redraw()


func _physics_process(dt: float) -> void:
	position.y += velocidad * dt
	if position.y > y_fin:
		position.y = y_inicio - alto


## ¿Etsa (en `pos`) está encima? Misma regla que River.step().
func lleva(pos: Vector2) -> bool:
	var top: float = global_position.y
	var dentro_y: bool = pos.y >= top - River.RIDE_Y_PAD and pos.y <= top + alto + River.RIDE_Y_PAD
	return absf(pos.x - global_position.x) <= River.RIDE_X and dentro_y


## TopView._mech_ground().
func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	var h: float = alto
	# Gfx.rgba(rojo, verde, azul de 0 a 255, alfa de 0 = invisible a 1 = opaco):
	# sombra azul oscura al 35 % debajo del tronco.
	g.fill_style = Gfx.rgba(0, 20, 30, 0.35)
	g.ell(1, h / 2 + 2, 7, h / 2)
	if canoa:
		# Color hex "#RRGGBB" (rojo, verde, azul, cada uno de 00 a ff):
		# marrón oscuro del casco de la canoa; luego interior casi negro.
		g.fill_style = Color("#5a3418")
		g.tri(-5, 6, 5, 6, 0, 0)
		g.tri(-5, h - 6, 5, h - 6, 0, h)
		g.rect(-5, 6, 10, h - 12, Color("#5a3418"))
		g.rect(-3, 7, 6, h - 14, Color("#2e1a0c"))
		g.rect(-3, h / 2, 6, 2, Color("#7a4a22"))
		return
	# Corteza marrón, un borde más claro y vetas oscuras cada 7 px.
	g.rect(-6, 0, 12, h, Color("#6a4424"))
	g.rect(-6, 0, 3, h, Color("#8a5a30"))
	var k: float = 5
	while k < h - 2:
		g.rect(-4, k, 9, 1, Color("#4a2c14"))
		k += 7
	# Marrón claro: el corte de madera en la punta de arriba.
	g.rect(-6, 0, 12, 3, Color("#a8804a"))
	g.rect(-4, 1, 8, 1, Color("#6a4424"))
