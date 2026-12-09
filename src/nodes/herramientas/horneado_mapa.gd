class_name HorneadoMapa
extends RefCounted
## Pone en nivel_prueba.tscn un mapa del generador convertido en nodos: el suelo en el
## Terreno, los obstáculos, Etsa, los objetos, los enemigos del comienzo, los troncos del
## río y las zonas con nombre. Lo usan los botones del nodo Terreno en el editor y
## hornear_terreno.gd desde la consola. Borra lo que hubiera en esos nodos.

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


## Id de la etapa del nivel ("b1" para la 4.1). nivel es la raíz de nivel_prueba.tscn.
static func etapa_id(nivel: Node) -> String:
	return Stages.LIST[nivel.get("etapa") as int]["id"]


static func mapa_generado(nivel: Node, semilla_mapa: int = -1) -> LevelLayout:
	var etapa: int = nivel.get("etapa")
	return LevelLayout.build(etapa_id(nivel), GameFlow.preset(etapa), null, semilla_mapa)


## Todo el nivel desde el generador. semilla_mapa = -1: el mapa de siempre de la etapa.
static func generar(nivel: Node, semilla_mapa: int = -1) -> String:
	var lay: LevelLayout = mapa_generado(nivel, semilla_mapa)
	var terreno: Terreno = nivel.get_node("Terreno")
	var obstaculos: Node = nivel.get_node_or_null("Obstaculos")
	if obstaculos != null:
		for o: Node in obstaculos.get_children():
			o.free()
	terreno.escribir(lay.map)
	var n: int = sacar_obstaculos(nivel, terreno)
	poner_objetos(nivel, terreno, lay)
	poner_rio(nivel, lay)
	return "Mapa de %d x %d con %d obstáculos" % [terreno.ancho, terreno.alto, n]


## Instancia una escena como hija de padre, en una posición, para guardarla en el nivel.
static func agregar(
	ruta: String, padre: Node, lugar: Vector2, nivel: Node, nombre: String = ""
) -> Node2D:
	# GEN_EDIT_STATE_INSTANCE: como la crea el editor, para guardarla como instancia.
	var nodo: Node2D = (load(ruta) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	nodo.position = lugar
	if not nombre.is_empty():
		nodo.name = nombre
	# true: nombre legible y sin repetir (Pluma, Pluma2...).
	padre.add_child(nodo, true)
	# owner = nodo raíz: sin esto el nodo no se guarda en la escena.
	nodo.owner = nivel
	return nodo


## Hijo de la raíz con ese nombre; si no existe, lo crea después de `despues_de`.
static func contenedor(nivel: Node, nombre: String, despues_de: Node) -> Node2D:
	var nodo: Node2D = nivel.get_node_or_null(nombre)
	if nodo == null:
		nodo = Node2D.new()
		nodo.name = nombre
		nivel.add_child(nodo)
		nivel.move_child(nodo, despues_de.get_index() + 1)
		nodo.owner = nivel
	return nodo


## Cambia cada casilla de obstáculo del Terreno por un nodo y deja pasto en su lugar.
static func sacar_obstaculos(nivel: Node, terreno: Terreno) -> int:
	var padre: Node2D = contenedor(nivel, "Obstaculos", terreno)
	# Ordena por altura: la copa de un árbol más abajo tapa a la del de arriba.
	padre.y_sort_enabled = true
	var mapa: TileMapData = terreno.leer()
	var id: String = etapa_id(nivel)
	var reg: int = (Stages.LIST[nivel.get("etapa") as int] as Dictionary).get("reg", 0)
	# La copa que eligió MapPainter para cada árbol, para que se vea igual que en el juego.
	var variantes: Dictionary = {}
	for c: Dictionary in MapPainter.new(mapa, id, reg).cans:
		variantes[c["id"]] = c["v"]
	var n: int = 0
	for y: int in mapa.height:
		for x: int in mapa.width:
			var t: int = mapa.tile(x, y)
			if not OBSTACULOS.has(t):
				continue
			var celda := Vector2i(x, y)
			var o: Obstaculo = agregar(
				OBSTACULOS[t] as String, padre, Obstaculo.centro(celda), nivel
			)
			o.variante = variantes.get(y * mapa.width + x, 0)
			terreno.poner(celda, 0)
			n += 1
	return n


## Etsa, objetos y enemigos del comienzo donde los ubica el generador.
static func poner_objetos(nivel: Node, terreno: Terreno, lay: LevelLayout) -> void:
	var objetos: Node = nivel.get_node("Objetos")
	var actores: Node = nivel.get_node("Actores")
	var enemigos: Node2D = contenedor(nivel, "Enemigos", actores)
	for padre: Node in [objetos, actores, enemigos]:
		for hijo: Node in padre.get_children():
			if hijo.name != "Etsa":
				hijo.free()
	(actores.get_node("Etsa") as Node2D).position = lay.player_start
	for f: Dictionary in lay.feathers:
		(agregar(PLUMA, objetos, f["pos"] as Vector2, nivel) as Pluma).especie = f["sp"]
	agregar(SALIDA, objetos, lay.exit_pos, nivel)
	if lay.eye_index >= 0:
		agregar(OJO, objetos, lay.eye_pos, nivel)
		# La roca del ojo la pone el nodo Ojo; en el Terreno queda pasto.
		terreno.poner(Vector2i((lay.eye_pos / TileMapData.TS).floor()), 0)
	var arena: Emboscada = agregar(EMBOSCADA, objetos, lay.arena_pos, nivel)
	arena.radio = lay.arena_radius
	arena.estado = lay.arena_state
	for n: Dictionary in lay.npcs:
		var npc: Npc = agregar(
			NPC, actores, n["pos"] as Vector2, nivel, (n["k"] as String).capitalize()
		)
		npc.tipo = n["k"]
	# Enemigos del comienzo como en Enemies.begin_level(): n0 de la mezcla en lugares libres.
	var rng := GameRng.new()
	rng.set_seed(maxi(nivel.get("semilla") as int, 0))
	var mundo := EnemyWorld.new()
	mundo.map = lay.map
	mundo.rng = rng
	mundo.player = Player.new()
	mundo.player.pos = lay.player_start
	var buscador := Enemies.new(mundo)
	var lc: Dictionary = Stages.LCF[lay.stage_id]
	var mezcla: Array = lc["mix"]
	for i: int in lc["n0"] as int:
		var lugar: Array = buscador.free_spot(Enemies.INITIAL_MIN, Enemies.INITIAL_MAX)
		if not lugar.is_empty():
			var inicio: InicioEnemigo = agregar(
				INICIO_ENEMIGO, enemigos, (lugar[0] as Vector2).round(), nivel
			)
			inicio.tipo = mezcla[rng.pick_index(mezcla.size())]


## Troncos y canoas del río y zonas con nombre donde los ubica el generador.
static func poner_rio(nivel: Node, lay: LevelLayout) -> void:
	var rio: Node = nivel.get_node("Rio")
	var zonas: Node2D = contenedor(nivel, "Zonas", rio)
	for padre: Node in [rio, zonas]:
		for hijo: Node in padre.get_children():
			hijo.free()
	for lg: Dictionary in lay.logs:
		var lugar := Vector2(lg["x"] as float, lg["y"] as float).round()
		var tronco: Tronco = agregar(TRONCO, rio, lugar, nivel, "Canoa" if lg["c"] else "Tronco")
		tronco.alto = lg["h"]
		tronco.velocidad = lg["vy"]
		tronco.canoa = lg["c"]
	for z: Dictionary in lay.zones:
		var zona: ZonaNombre = agregar(ZONA, zonas, z["pos"] as Vector2, nivel, z["n"] as String)
		zona.nombre = z["n"]
		zona.radio = z["r"]
