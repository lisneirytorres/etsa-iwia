@tool
class_name ZonaNombre
extends Node2D
## Zona con nombre del nivel (hija del nodo Zonas): la primera vez que Etsa entra en el
## círculo, el nombre sale en pantalla ("Río crecido", "Pozas del claro"...).
## En el editor se ve el círculo y el nombre; en el juego no se dibuja.

@export var nombre: String = "Zona":
	set(v):
		nombre = v
		queue_redraw()
## Radio del círculo en píxeles.
@export var radio: float = 48.0:
	set(v):
		radio = v
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	# Color(rojo, verde, azul, alfa) de 0 a 1: celeste semitransparente.
	var color := Color(0.5, 0.85, 1.0, 0.6)
	draw_arc(Vector2.ZERO, radio, 0, TAU, 48, color, 1.0)
	draw_rect(Rect2(-3, -3, 6, 6), color)
	var fuente: Font = ThemeDB.fallback_font
	draw_string(fuente, Vector2(-60, -6), nombre, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, color)
