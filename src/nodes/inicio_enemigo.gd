@tool
class_name InicioEnemigo
extends Node2D
## Lugar donde aparece un enemigo al empezar la etapa (hijo del nodo Enemigos). En el editor
## se ve el enemigo; en el juego, NivelPrueba pone ahí un enemigo de verdad.
## Los lazo que cuidan las plumas no van aquí: salen solos alrededor de cada pluma.

## Tipo de enemigo: sombra, murci (murciélago) o espinero.
@export_enum("sombra", "murci", "espinero") var tipo: String = "sombra":
	set(v):
		tipo = v
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var g := Gfx.new(self)
	g.begin()
	# Etapa 3 (4.1) y región 0 (Amazonía baja): solo cambian vida y tamaño del dibujo.
	ActorsDraw.enemy(g, Enemy.make(tipo, Vector2.ZERO, 3, 0, GameRng.new()), Vector2.ZERO, 0.0)
