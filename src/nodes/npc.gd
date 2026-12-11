@tool
class_name Npc
extends Node2D
## Objeto con el que Etsa interactúa con E (versión con nodos, fase 3): el cofre secreto
## (oculto hasta acercarse y sellado mientras el ojo de piedra siga cerrado) o la palanca
## del atajo. Reglas de Mechanisms.talk_npc(); dibujo de ActorsDraw.npc().

signal usado(npc: Npc)

## "cofre", "palanca", "garza" o "altar".
@export_enum("cofre", "palanca", "garza", "altar") var tipo: String = "cofre":
	set(v):
		tipo = v
		queue_redraw()

var hecho: bool = false
## El cofre no se ve hasta que Etsa se acerca (CHEST_REVEAL).
var visto: bool = false

var _t: float = 0.0


func _ready() -> void:
	# En el editor solo se dibuja, y el cofre se ve aunque esté escondido.
	if Engine.is_editor_hint():
		set_process(false)
		visto = true
		queue_redraw()
		return
	add_to_group("npcs")
	visto = tipo != "cofre"


func cerca(pos: Vector2) -> bool:
	return not hecho and global_position.distance_to(pos) < Mechanisms.TALK_RADIUS


## Cofre y palanca se abren con F; la garza y el altar hablan con E.
func se_abre() -> bool:
	return tipo == "cofre" or tipo == "palanca"


func ayuda() -> String:
	return Mechanisms._npc_hint(tipo, false)


func _process(dt: float) -> void:
	_t += dt
	if not visto:
		var etsa: Node2D = get_tree().get_first_node_in_group("etsa") as Node2D
		if (
			etsa != null
			and etsa.global_position.distance_to(global_position) < Mechanisms.CHEST_REVEAL
		):
			visto = true
	queue_redraw()


func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	ActorsDraw.npc(g, {"k": tipo, "done": hecho}, Vector2.ZERO, _t, visto)
