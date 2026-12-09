extends SceneTree
## Guarda el mapa de la etapa en nivel_prueba.tscn para moverlo y pintarlo en el editor: el
## suelo en el nodo Terreno y los árboles, rocas, palmeras y espinas como nodos hijos de
## Obstaculos. Se corre desde la carpeta del proyecto, con estos pasos:
##   godot --headless --path . -s res://src/nodes/herramientas/hornear_terreno.gd -- atlas
##     Pinta la paleta (assets/nivel/terreno_atlas.png) y las copas (copa_0.png a copa_2.png).
##     Después hay que correr: godot --headless --path . --import
##   ... -- escena
##     Guarda assets/nivel/terreno.tres y pinta el mapa generado. Borra lo hecho a mano.
##     También hace los pasos "obstaculos", "objetos" y "rio".
##   ... -- obstaculos
##     Pasa a nodos los árboles, rocas, palmeras y espinas que estén pintados en el Terreno.
##   ... -- objetos
##     Pone a Etsa, plumas, salida, ojo de piedra, emboscada, cofre, palanca y enemigos del
##     comienzo donde los ubica el generador. Borra los que hubiera.
##   ... -- rio
##     Pone los troncos y canoas (hijos de Rio) y las zonas con nombre (hijas de Zonas)
##     donde los ubica el generador. Borra los que hubiera.

const ESCENA: String = "res://src/nodes/nivel_prueba.tscn"
const PLUMA: String = "res://assets/nivel/pluma.tscn"
const SALIDA: String = "res://assets/nivel/salida.tscn"
const OJO: String = "res://assets/nivel/ojo.tscn"
const EMBOSCADA: String = "res://assets/nivel/emboscada.tscn"
const NPC: String = "res://assets/nivel/npc.tscn"
const INICIO_ENEMIGO: String = "res://assets/personajes/enemigo/inicio_enemigo.tscn"
const TRONCO: String = "res://assets/nivel/tronco.tscn"
const ZONA: String = "res://assets/nivel/zona_nombre.tscn"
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
		print("Mapa de %d x %d con %d obstáculos" % [terreno.ancho, terreno.alto, n])
	if "escena" in pasos or "objetos" in pasos:
		_poner_objetos(nivel, terreno, id)
	if "escena" in pasos or "rio" in pasos:
		_poner_rio(nivel, id)
	if "escena" in pasos or "obstaculos" in pasos or "objetos" in pasos or "rio" in pasos:
		var nueva := PackedScene.new()
		nueva.pack(nivel)
		ResourceSaver.save(nueva, ESCENA)
		print("Guardado en ", ESCENA)
	nivel.free()
	quit()


## Troncos y canoas del río y zonas con nombre donde los ubica el generador.
func _poner_rio(nivel: NivelPrueba, id: String) -> void:
	var lay := LevelLayout.build(id, GameFlow.preset(nivel.etapa), null)
	var rio: Node = nivel.get_node("Rio")
	var zonas: Node2D = nivel.get_node_or_null("Zonas")
	if zonas == null:
		zonas = Node2D.new()
		zonas.name = "Zonas"
		nivel.add_child(zonas)
		nivel.move_child(zonas, rio.get_index() + 1)
		zonas.owner = nivel
	for padre: Node in [rio, zonas]:
		for hijo: Node in padre.get_children():
			hijo.free()
	for lg: Dictionary in lay.logs:
		var lugar := Vector2(lg["x"] as float, lg["y"] as float).round()
		var tronco: Tronco = _agregar(TRONCO, rio, lugar, nivel, "Canoa" if lg["c"] else "Tronco")
		tronco.alto = lg["h"]
		tronco.velocidad = lg["vy"]
		tronco.canoa = lg["c"]
	for z: Dictionary in lay.zones:
		var zona: ZonaNombre = _agregar(ZONA, zonas, z["pos"] as Vector2, nivel, z["n"] as String)
		zona.nombre = z["n"]
		zona.radio = z["r"]
	print("%d troncos y %d zonas puestos" % [rio.get_child_count(), zonas.get_child_count()])


## Instancia una escena como hija de padre, en una posición, para guardarla en el nivel.
func _agregar(
	ruta: String, padre: Node, lugar: Vector2, nivel: Node, nombre: String = ""
) -> Node2D:
	var nodo: Node2D = (load(ruta) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	nodo.position = lugar
	if not nombre.is_empty():
		nodo.name = nombre
	# true: nombre legible y sin repetir (Pluma, Pluma2...).
	padre.add_child(nodo, true)
	# owner = nodo raíz: sin esto el nodo no se guarda en la escena.
	nodo.owner = nivel
	return nodo


## Etsa, objetos y enemigos del comienzo donde los ubica el generador.
func _poner_objetos(nivel: NivelPrueba, terreno: Terreno, id: String) -> void:
	var lay := LevelLayout.build(id, GameFlow.preset(nivel.etapa), null)
	var objetos: Node = nivel.get_node("Objetos")
	var actores: Node = nivel.get_node("Actores")
	var enemigos: Node2D = nivel.get_node_or_null("Enemigos")
	if enemigos == null:
		enemigos = Node2D.new()
		enemigos.name = "Enemigos"
		nivel.add_child(enemigos)
		nivel.move_child(enemigos, actores.get_index() + 1)
		enemigos.owner = nivel
	for padre: Node in [objetos, actores, enemigos]:
		for hijo: Node in padre.get_children():
			if hijo.name != "Etsa":
				hijo.free()
	(actores.get_node("Etsa") as Node2D).position = lay.player_start
	for f: Dictionary in lay.feathers:
		(_agregar(PLUMA, objetos, f["pos"] as Vector2, nivel) as Pluma).especie = f["sp"]
	_agregar(SALIDA, objetos, lay.exit_pos, nivel)
	if lay.eye_index >= 0:
		_agregar(OJO, objetos, lay.eye_pos, nivel)
		# La roca del ojo la pone el nodo Ojo; en el Terreno queda pasto.
		terreno.poner(Vector2i((lay.eye_pos / TileMapData.TS).floor()), 0)
	var arena: Emboscada = _agregar(EMBOSCADA, objetos, lay.arena_pos, nivel)
	arena.radio = lay.arena_radius
	arena.estado = lay.arena_state
	for n: Dictionary in lay.npcs:
		var npc: Npc = _agregar(
			NPC, actores, n["pos"] as Vector2, nivel, (n["k"] as String).capitalize()
		)
		npc.tipo = n["k"]
	# Enemigos del comienzo como en Enemies.begin_level(): n0 de la mezcla en lugares libres.
	var rng := GameRng.new()
	rng.set_seed(maxi(nivel.semilla, 0))
	var mundo := EnemyWorld.new()
	mundo.map = lay.map
	mundo.rng = rng
	mundo.player = Player.new()
	mundo.player.pos = lay.player_start
	var buscador := Enemies.new(mundo)
	var lc: Dictionary = Stages.LCF[id]
	var mezcla: Array = lc["mix"]
	for i: int in lc["n0"] as int:
		var lugar: Array = buscador.free_spot(Enemies.INITIAL_MIN, Enemies.INITIAL_MAX)
		if not lugar.is_empty():
			var inicio: InicioEnemigo = _agregar(
				INICIO_ENEMIGO, enemigos, (lugar[0] as Vector2).round(), nivel
			)
			inicio.tipo = mezcla[rng.pick_index(mezcla.size())]
	print("Objetos y %d enemigos del comienzo puestos" % enemigos.get_child_count())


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
