extends SceneTree
## Lo mismo que los botones del nodo Terreno, pero desde la consola (en la carpeta del
## proyecto). Casi siempre basta con los botones del editor; esto hace falta para rehacer
## la paleta (paso "atlas"). Pasos:
##   godot --headless --path . -s res://src/nodes/herramientas/hornear_terreno.gd -- atlas
##     Pinta la paleta (assets/nivel/terreno_atlas.png) y las copas (copa_0.png a copa_2.png)
##     y guarda assets/nivel/terreno.tres. Antes de "escena" hay que correr:
##     godot --headless --path . --import
##   ... -- escena
##     Pone en nivel_prueba.tscn el mapa de siempre de la etapa (HorneadoMapa.generar).
##     Borra lo hecho a mano. Con "-- escena 25" usa la semilla 25 (otro mapa).
##   ... -- obstaculos
##     Pasa a nodos los árboles, rocas, palmeras y espinas que estén pintados en el Terreno.

const ESCENA: String = "res://src/nodes/nivel_prueba.tscn"
const COPAS: int = 3


func _init() -> void:
	# GEN_EDIT_STATE_INSTANCE: abre la escena como el editor, para guardarla sin cambiar
	# lo que no se tocó (por ejemplo, Etsa sigue siendo una instancia de etsa.tscn).
	var nivel: Node = (load(ESCENA) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	var id: String = HorneadoMapa.etapa_id(nivel)
	var reg: int = (Stages.LIST[nivel.get("etapa") as int] as Dictionary).get("reg", 0)
	var pasos: PackedStringArray = OS.get_cmdline_user_args()
	var guardar: bool = false
	if "atlas" in pasos:
		Terreno.pintar_atlas(id, reg).save_png(ProjectSettings.globalize_path(Terreno.ATLAS_PNG))
		for v: int in COPAS:
			var ruta: String = ProjectSettings.globalize_path(Obstaculo.COPA_PNG % v)
			MapPainter.canopy(reg, v).save_png(ruta)
		if ResourceLoader.exists(Terreno.ATLAS_PNG):
			var textura: Texture2D = load(Terreno.ATLAS_PNG)
			ResourceSaver.save(Terreno.crear_tile_set(textura), Terreno.TILE_SET)
		print("Paleta, copas y TileSet guardados en assets/nivel/")
	if "escena" in pasos:
		var i: int = pasos.find("escena")
		var semilla: int = int(pasos[i + 1]) if i + 1 < pasos.size() else -1
		print(HorneadoMapa.generar(nivel, semilla))
		guardar = true
	if "obstaculos" in pasos:
		var n: int = HorneadoMapa.sacar_obstaculos(nivel, nivel.get_node("Terreno") as Terreno)
		print("%d obstáculos pasados a nodos" % n)
		guardar = true
	if guardar:
		var nueva := PackedScene.new()
		nueva.pack(nivel)
		ResourceSaver.save(nueva, ESCENA)
		print("Guardado en ", ESCENA)
	nivel.free()
	quit()
