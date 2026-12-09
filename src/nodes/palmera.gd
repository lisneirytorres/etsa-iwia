class_name Palmera
extends Node2D
## Copa de una palmera de chonta (versión con nodos, fase 3). Con E cerca de su base da
## 2 chontaduros una vez (Mechanisms.interact). Dibujo de ActorsDraw.palm().

## Casilla del mapa (y * ancho + x).
var casilla: int = -1
var reg: int = 0
var cosechada: bool = false


func _ready() -> void:
	add_to_group("palmeras")


func lista(pos: Vector2) -> bool:
	var base: Vector2 = global_position + Vector2(0, Mechanisms.PALM_FOOT_Y)
	return not cosechada and base.distance_to(pos) < Mechanisms.PALM_RADIUS


func cosechar(run: RunState) -> void:
	cosechada = true
	run.cht += 2
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.texto("+2 chontaduro", Mechanisms.COLOR_HARVEST, global_position)
	queue_redraw()


func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	ActorsDraw.palm(g, 0, -8, not cosechada, reg)
