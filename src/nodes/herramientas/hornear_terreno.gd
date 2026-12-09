extends SceneTree
## Guarda el mapa de la etapa en nivel_prueba.tscn para moverlo y pintarlo en el editor: el
## suelo en el nodo Terreno y los árboles, rocas, palmeras y espinas como nodos hijos de
## Obstaculos. Se corre desde la carpeta del proyecto, con estos pasos:
##   godot --headless --path . -s res://src/nodes/herramientas/hornear_terreno.gd -- atlas
##     Pinta la paleta (assets/nivel/terreno_atlas.png) y las copas (copa_0.png a copa_2.png).
##     Después hay que correr: godot --headless --path . --import
##   ... -- escena
##     Guarda assets/nivel/terreno.tres y pinta el mapa generado. Borra lo hecho a mano.
##   ... -- obstaculos
##     Pasa a nodos los árboles, rocas, palmeras y espinas que estén pintados en el Terreno.

const ESCENA: String = "res://src/nodes/nivel_prueba.tscn"
## Escena de cada tipo de casilla que se vuelve nodo.
const OBSTACULOS: Dictionary = {
	3: "res://assets/nivel/arbol.tscn",
	4: "res://assets/nivel/roca.tscn",
	6: "res://assets/nivel/palmera.tscn",
	14: "res://assets/nivel/espinas.tscn",
	16: "res://assets/nivel/arbol_sin_choque.tscn",
}
const COPAS: int = 3


func _init() -> void:
	# GEN_EDIT_STATE_INSTANCE: abre la escena como el editor, para guardarla sin cambiar
	# lo que no se tocó (por ejemplo, Etsa sigue siendo una instancia de etsa.tscn).
	var escena: PackedScene = load(ESCENA)
	var nivel: NivelPrueba = escena.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	var info: Dictionary = Stages.LIST[nivel.etapa]
	var id: String = info["id"]
	var reg: int = info.get("reg", 0)
	var pasos: PackedStringArray = OS.get_cmdline_user_args()
	if "atlas" in pasos:
		Terreno.pintar_atlas(id, reg).save_png(ProjectSettings.globalize_path(Terreno.ATLAS_PNG))
		for v: int in COPAS:
			var ruta: String = ProjectSettings.globalize_path(Obstaculo.COPA_PNG % v)
			MapPainter.canopy(reg, v).save_png(ruta)
		print("Paleta y copas guardadas en assets/nivel/")
	var terreno: Terreno = nivel.get_node("Terreno")
	if "escena" in pasos:
		ResourceSaver.save(
			Terreno.crear_tile_set(load(Terreno.ATLAS_PNG) as Texture2D), Terreno.TILE_SET
		)
		terreno.tile_set = load(Terreno.TILE_SET)
		var obstaculos: Node = nivel.get_node_or_null("Obstaculos")
		if obstaculos != null:
			for o: Node in obstaculos.get_children():
				o.free()
		terreno.escribir(LevelLayout.build(id, GameFlow.preset(nivel.etapa), null).map)
	if "escena" in pasos or "obstaculos" in pasos:
		var n: int = _sacar_obstaculos(nivel, terreno, id, reg)
		var nueva := PackedScene.new()
		nueva.pack(nivel)
		ResourceSaver.save(nueva, ESCENA)
		print("Mapa de %d x %d con %d obstáculos guardado" % [terreno.ancho, terreno.alto, n])
	nivel.free()
	quit()


## Cambia cada casilla de obstáculo del Terreno por un nodo y deja pasto en su lugar.
func _sacar_obstaculos(nivel: Node, terreno: Terreno, id: String, reg: int) -> int:
	var padre: Node2D = nivel.get_node_or_null("Obstaculos")
	if padre == null:
		padre = Node2D.new()
		padre.name = "Obstaculos"
		# Ordena por altura: la copa de un árbol más abajo tapa a la del de arriba.
		padre.y_sort_enabled = true
		nivel.add_child(padre)
		nivel.move_child(padre, terreno.get_index() + 1)
		# owner = nodo raíz: sin esto el nodo no se guarda en la escena.
		padre.owner = nivel
	var mapa: TileMapData = terreno.leer()
	# La copa que eligió MapPainter para cada árbol, para que se vea igual que antes.
	var variantes: Dictionary = {}
	for c: Dictionary in MapPainter.new(mapa, id, reg).cans:
		variantes[c["id"]] = c["v"]
	var n: int = 0
	for y: int in mapa.height:
		for x: int in mapa.width:
			var t: int = mapa.tile(x, y)
			if not OBSTACULOS.has(t):
				continue
			var o: Obstaculo = (load(OBSTACULOS[t] as String) as PackedScene).instantiate(
				PackedScene.GEN_EDIT_STATE_INSTANCE
			)
			o.position = Obstaculo.centro(Vector2i(x, y))
			o.variante = variantes.get(y * mapa.width + x, 0)
			# true: nombre legible y sin repetir (Arbol, Arbol2, Arbol3...).
			padre.add_child(o, true)
			o.owner = nivel
			terreno.poner(Vector2i(x, y), 0)
			n += 1
	return n
