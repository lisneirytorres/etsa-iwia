@tool
class_name Obstaculo
extends Node2D
## Árbol, roca, palmera o espinas del nivel con nodos (hijos del nodo Obstaculos). Se arrastra
## en el editor y se queda pegado al centro de la casilla de 16 px más cercana. Se dibuja
## con Sprite2D (Casilla y Copa) para poder seleccionarlo con un clic en el tronco o la copa.
## Al empezar, el juego pone su tipo en esa casilla del mapa: las colisiones, el dibujo, las
## copas y la IA de los enemigos salen de ahí, igual que en el juego actual. En el juego el
## nodo no se ve; solo se ve en el editor.

const TS: int = TileMapData.TS
const COPA_PNG: String = "res://assets/nivel/copa_%d.png"
const PALMERA: int = 6

## Tipo de casilla del mapa (nombres en Terreno.NOMBRES): 3 árbol, 4 roca, 6 palmera,
## 14 espinas, 16 árbol sin choque.
@export var tipo: int = 3:
	set(v):
		tipo = v
		_actualizar()
## Dibujo de la copa del árbol (0, 1 o 2).
@export_range(0, 2) var variante: int = 0:
	set(v):
		variante = v
		_actualizar()


## Centro en píxeles de una casilla.
static func centro(celda: Vector2i) -> Vector2:
	return Vector2(celda * TS) + Vector2(TS / 2.0, TS / 2.0)


func casilla() -> Vector2i:
	return Vector2i(floori(position.x / TS), floori(position.y / TS))


func _ready() -> void:
	_actualizar()
	if Engine.is_editor_hint():
		set_notify_transform(true)


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		var pegada: Vector2 = centro(casilla())
		if position != pegada:
			position = pegada


## Casilla del atlas (columna = tipo) y copa elegida.
func _actualizar() -> void:
	var dibujo: Sprite2D = get_node_or_null("Casilla")
	if dibujo != null:
		dibujo.region_rect = Rect2(tipo * TS, 0, TS, TS)
	var copa: Sprite2D = get_node_or_null("Copa")
	if copa != null:
		copa.texture = load(COPA_PNG % variante)
	queue_redraw()


func _draw() -> void:
	if tipo == PALMERA:
		# Las hojas de la palmera (sprite de la Amazonía baja, sin fruto) a 14 px del pie.
		var g := Gfx.new(self)
		g.begin()
		SceneryArt.draw(g, SceneryArt.PALMERA, "baja", Vector2(0, -6))
