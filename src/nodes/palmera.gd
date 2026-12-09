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
		# tono(Hz, segundos, onda, volumen, desliz en Hz, retraso en s):
		# 700 Hz, onda sine (suave), sube 300 Hz.
		fx.tono(700.0, 0.1, "sine", 0.04, 300.0)
		# Eventos del juego: abre la ficha "chonta" del códice y muestra el contador.
		fx.ev.emit_event("codex", ["chonta"])
		fx.ev.emit_event("cht_show", [Mechanisms.SHOW_AFTER_GIFT])
	queue_redraw()


func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	ActorsDraw.palm(g, 0, -8, not cosechada, reg)
