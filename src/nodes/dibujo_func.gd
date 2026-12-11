class_name DibujoFunc
extends Node2D
## Nodo que se dibuja cada cuadro con una función (pintar: Callable(g: Gfx)). Lo usa el
## nivel para lo que no tiene escena propia: la jaula, los derrumbes y las flechas DASH.

var pintar: Callable = Callable()


static func con(f: Callable, z: int = 0) -> DibujoFunc:
	var d := DibujoFunc.new()
	d.pintar = f
	d.z_index = z
	return d


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not pintar.is_valid():
		return
	var g := Gfx.new(self)
	g.begin()
	pintar.call(g)
