@tool
class_name Obstaculo
extends Node2D
## Árbol, roca, palmera o espinas del nivel con nodos (hijos del nodo Obstaculos). Se arrastra
## en el editor y se queda pegado al centro de la casilla de 16 px más cercana.
## Al empezar, el juego pone su tipo en esa casilla del mapa: las colisiones, el dibujo, las
## copas y la IA de los enemigos salen de ahí, igual que en el juego actual. En el juego el
## nodo no se ve; solo se dibuja en el editor.

const TS: int = TileMapData.TS
const ATLAS: Texture2D = preload("res://assets/nivel/terreno_atlas.png")
const COPA_PNG: String = "res://assets/nivel/copa_%d.png"
## Tipos con copa de árbol encima: árbol (3) y árbol sin choque (16).
const CON_COPA: Array[int] = [3, 16]
const PALMERA: int = 6

## Tipo de casilla del mapa (nombres en Terreno.NOMBRES): 3 árbol, 4 roca, 6 palmera,
## 14 espinas, 16 árbol sin choque.
@export var tipo: int = 3:
	set(v):
		tipo = v
		queue_redraw()
## Dibujo de la copa del árbol (0, 1 o 2).
@export_range(0, 2) var variante: int = 0:
	set(v):
		variante = v
		queue_redraw()


## Centro en píxeles de una casilla.
static func centro(celda: Vector2i) -> Vector2:
	return Vector2(celda * TS) + Vector2(TS / 2.0, TS / 2.0)


func casilla() -> Vector2i:
	return Vector2i(floori(position.x / TS), floori(position.y / TS))


func _ready() -> void:
	if Engine.is_editor_hint():
		set_notify_transform(true)


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		var pegada: Vector2 = centro(casilla())
		if position != pegada:
			position = pegada


func _draw() -> void:
	# La casilla del atlas (columna = tipo), centrada en el nodo.
	draw_texture_rect_region(
		ATLAS, Rect2(-TS / 2.0, -TS / 2.0, TS, TS), Rect2(tipo * TS, 0, TS, TS)
	)
	if tipo in CON_COPA:
		# Misma posición que en Copas: 18 px a la izquierda y 32 px arriba del centro.
		draw_texture(load(COPA_PNG % variante) as Texture2D, Vector2(-18, -32))
	elif tipo == PALMERA:
		_dibujar_palmera(Vector2(0, -14))


## Hojas de la palmera, como ActorsDraw.palm() en la Amazonía baja: 7 hojas de 13 x 2 px
## repartidas en media vuelta (de -180° a 0°, una cada 30°).
func _dibujar_palmera(c: Vector2) -> void:
	for i: int in 7:
		draw_set_transform(c, -PI + i * PI / 6)
		draw_rect(Rect2(0, -1, 13, 2), Color("#2f7a34"))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(c.x - 2, c.y - 2, 4, 3), Color("#4a9a44"))
