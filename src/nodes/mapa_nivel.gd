@tool
class_name MapaNivel
extends Node2D
## Raíz de la escena de un nivel de la fase final (assets/niveles/nivel_1.tscn y demás).
## Todo se cambia a mano en el editor:
## - Terreno: el suelo, los árboles, rocas, palmeras, agua, espinas... Se pinta con la
##   pestaña "TileMap" de abajo. La columna de la paleta es el tipo de casilla y la fila
##   es solo el dibujo; en los árboles, la fila (0, 1 o 2) elige la copa.
## - Marcas: dónde empieza Etsa, la salida, las plumas, el cofre, la garza, el altar, la
##   jaula y el mini jefe (nodos MarcaNivel; se arrastran).
## Las copas salen solas de los árboles y palmeras pintados. Los dibujos son PNG en
## assets/niveles/terreno/ y assets/niveles/copas/. Los grupos de enemigos, las emboscadas
## y las subregiones siguen en data/etapas.json.
## Botón del Inspector: "Volver al mapa original" (el mapa de texto de data/etapas.json).

const DIR: String = "res://assets/niveles/"
## Archivo de la escena de cada etapa.
const ARCHIVOS: Dictionary = {
	"b1": "nivel_1",
	"b2": "nivel_2",
	"b3": "nivel_3",
	"mini": "nivel_4_mini_jefe",
	"a1": "nivel_5",
	"a2": "nivel_6",
}

## Etapa de esta escena (b1, b2, b3, mini, a1 o a2).
@export var etapa_id: String = ""
## Borra el suelo y las marcas y los vuelve a poner desde el mapa de texto de la etapa.
## Para deshacerlo: Escena > Revertir escena (sin guardar).
@export_tool_button("Volver al mapa original", "Reload")
var boton_original: Callable = volver_al_mapa_original


static func ruta(id: String) -> String:
	return DIR + (ARCHIVOS[id] as String) + ".tscn"


static func cargar(id: String) -> MapaNivel:
	return (load(ruta(id)) as PackedScene).instantiate()


func volver_al_mapa_original() -> void:
	print(HorneadoNivel.hornear(self), ". Guarda la escena para quedártelo.")
	if Engine.is_editor_hint() and Engine.has_singleton("EditorInterface"):
		var editor: Object = Engine.get_singleton("EditorInterface")
		if editor != null:
			editor.call("mark_scene_as_unsaved")


func terreno() -> Terreno:
	return get_node("Terreno")


## El mapa y las marcas de la escena, con la misma forma que el mapa de texto.
func leer() -> MapaTexto:
	var r := MapaTexto.new()
	r.mapa = terreno().leer()
	r.salida = Vector2i(r.mapa.width - 3, 3)
	var plumas: Array[MarcaNivel] = []
	for nodo: Node in get_node("Marcas").get_children():
		var m: MarcaNivel = nodo as MarcaNivel
		if m == null:
			continue
		var c: Vector2i = m.casilla()
		match m.tipo:
			"inicio":
				r.inicio = c
			"salida":
				r.salida = c
			"pluma":
				plumas.append(m)
			_:
				r.marcas.append({"x": c.x, "y": c.y, "c": m.letra()})
	plumas.sort_custom(func(a: MarcaNivel, b: MarcaNivel) -> bool: return a.numero < b.numero)
	for m: MarcaNivel in plumas:
		r.plumas.append(m.casilla())
	return r
