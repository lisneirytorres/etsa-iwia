extends SceneTree
## Rehace los niveles de la fase final como escenas editables (assets/niveles/) desde los
## mapas de texto de data/etapas.json. OJO: pisa lo que se haya cambiado a mano en esas
## escenas y en sus PNG. Para un solo nivel basta el botón "Volver al mapa original".
## Pasos (en la carpeta del proyecto):
##   godot --headless --path . -s res://tools/hornear_niveles.gd -- pngs
##     Pinta las paletas (assets/niveles/terreno/) y las copas (assets/niveles/copas/).
##   godot --headless --path . --import
##   godot --headless --path . -s res://tools/hornear_niveles.gd -- escenas
##     Guarda los TileSet de las paletas y una escena por nivel.


func _init() -> void:
	var pasos: PackedStringArray = OS.get_cmdline_user_args()
	if "pngs" in pasos:
		HorneadoNivel.guardar_pngs()
		print("Paletas y copas guardadas. Ahora: godot --headless --path . --import")
	if "escenas" in pasos:
		HorneadoNivel.guardar_tile_sets()
		for id: String in MapaNivel.ARCHIVOS:
			var raiz: MapaNivel = HorneadoNivel.crear_escena(id)
			var escena := PackedScene.new()
			escena.pack(raiz)
			ResourceSaver.save(escena, MapaNivel.ruta(id))
			print(MapaNivel.ruta(id), ": ", raiz.get_node("Marcas").get_child_count(), " marcas")
			raiz.free()
	quit()
