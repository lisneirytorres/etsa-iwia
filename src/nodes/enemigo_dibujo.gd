extends Node2D
## Dibuja al enemigo padre con ActorsDraw.enemy(), el mismo dibujo del juego actual.
## Cuando haya PNG de los enemigos, se puede cambiar por un AnimatedSprite2D.


func _draw() -> void:
	var cuerpo: EnemigoBody = get_parent() as EnemigoBody
	if cuerpo == null or cuerpo.datos == null:
		return
	var g := Gfx.new(self)
	g.begin()
	ActorsDraw.enemy(g, cuerpo.datos, Vector2.ZERO, cuerpo.datos.t)
