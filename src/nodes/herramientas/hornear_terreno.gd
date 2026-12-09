extends SceneTree
## Guarda el mapa generado de la etapa en el nodo Terreno de nivel_prueba.tscn, para poder
## moverlo y pintarlo en el editor. Se corre en dos pasos desde la carpeta del proyecto:
##   1) godot --headless --path . -s res://src/nodes/herramientas/hornear_terreno.gd -- atlas
##      (pinta la paleta en assets/nivel/terreno_atlas.png)
##   2) godot --headless --path . --import
##   3) godot --headless --path . -s res://src/nodes/herramientas/hornear_terreno.gd -- escena
##      (guarda assets/nivel/terreno.tres y pinta el Terreno de la escena)
## Ojo: el paso 3 borra lo que se haya pintado a mano en el Terreno.

const ESCENA: String = "res://src/nodes/nivel_prueba.tscn"


func _init() -> void:
	var nivel: NivelPrueba = (load(ESCENA) as PackedScene).instantiate()
	var info: Dictionary = Stages.LIST[nivel.etapa]
	var id: String = info["id"]
	var reg: int = info.get("reg", 0)
	var pasos: PackedStringArray = OS.get_cmdline_user_args()
	if "atlas" in pasos:
		var img: Image = Terreno.pintar_atlas(id, reg)
		img.save_png(ProjectSettings.globalize_path(Terreno.ATLAS_PNG))
		print("Atlas guardado en ", Terreno.ATLAS_PNG)
	if "escena" in pasos:
		var ts: TileSet = Terreno.crear_tile_set(load(Terreno.ATLAS_PNG) as Texture2D)
		ResourceSaver.save(ts, Terreno.TILE_SET)
		var layout := LevelLayout.build(id, GameFlow.preset(nivel.etapa), null)
		var terreno: Terreno = nivel.get_node_or_null("Terreno")
		if terreno == null:
			terreno = Terreno.new()
			terreno.name = "Terreno"
			nivel.add_child(terreno)
			nivel.move_child(terreno, nivel.get_node("Fondo").get_index() + 1)
			# owner = nodo raíz: sin esto el nodo no se guarda en la escena.
			terreno.owner = nivel
		terreno.tile_set = load(Terreno.TILE_SET)
		terreno.escribir(layout.map)
		var escena := PackedScene.new()
		escena.pack(nivel)
		ResourceSaver.save(escena, ESCENA)
		print("Terreno de %d x %d guardado en %s" % [terreno.ancho, terreno.alto, ESCENA])
	nivel.free()
	quit()
