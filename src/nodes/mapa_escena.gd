class_name MapaEscena
extends RefCounted
## Arma el nivel con nodos con lo que está en la escena (lo que se pinta y se mueve en el
## editor) en lugar de lo que ubica el generador: el mapa del Terreno con los Obstaculos
## encima, la posición de Etsa, las plumas, la salida, el ojo de piedra, el cofre, la
## palanca, la emboscada y las zonas con nombre (los troncos los lee Rio). Lo copia en el
## LevelLayout, que es lo que lee el resto del código (río, llamada a Yápankam, HUD, enemigos).

const TS: int = TileMapData.TS
## Casillas del mapa: 14 espinas y 15 ojo de piedra.
const ESPINAS: int = 14
const OJO: int = 15


## El mapa del juego pasa a ser el pintado en el Terreno, con los Obstaculos encima y la
## roca del ojo de piedra. Devuelve la copa de cada árbol: {índice de casilla: variante}.
static func leer_mapa(n: NivelPrueba) -> Dictionary:
	var lay: LevelLayout = n.layout
	var terreno: Terreno = n.terreno
	if terreno.ancho <= 0 or terreno.alto <= 0:
		terreno.escribir(lay.map)
	lay.map = terreno.leer()
	lay.gen.map = lay.map
	var copas: Dictionary = terreno.poner_obstaculos(n.obstaculos, lay.map)
	n.ojo = null
	for nodo: Node in n.objetos.get_children():
		if nodo is Ojo:
			n.ojo = nodo
	lay.eye_index = -1
	if n.ojo != null:
		n.ojo.celda = Vector2i((n.ojo.position / TS).floor())
		lay.eye_index = n.ojo.celda.y * lay.map.width + n.ojo.celda.x
		lay.eye_pos = Obstaculo.centro(n.ojo.celda)
		lay.map.set_tile(n.ojo.celda.x, n.ojo.celda.y, OJO)
		terreno.poner(n.ojo.celda, OJO)
	# Las espinas que abre el ojo de piedra son las que haya en el mapa.
	lay.gen.sealed_gates = PackedInt32Array()
	for i: int in lay.map.tiles.size():
		if lay.map.tiles[i] == ESPINAS:
			lay.gen.sealed_gates.append(i)
	terreno.poner_borde()
	# El dibujo lo hace Fondo (MapPainter); Terreno y Obstaculos no se ven en el juego.
	terreno.visible = false
	n.obstaculos.visible = false
	return copas


## Etsa, plumas, salida, cofre, palanca, emboscada y zonas de la escena al LevelLayout.
static func leer_objetos(n: NivelPrueba) -> void:
	var lay: LevelLayout = n.layout
	lay.player_start = n.etsa.position
	lay.last_safe = lay.player_start
	lay.chaser_pos = lay.player_start - Vector2(LevelLayout.CHASER_OFFSET_X, 0)
	lay.feathers.clear()
	lay.npcs.clear()
	n.salida = null
	n.emboscada = null
	for nodo: Node in n.objetos.get_children() + n.actores.get_children():
		var lugar: Vector2 = (nodo as Node2D).position if nodo is Node2D else Vector2.ZERO
		if nodo is Pluma:
			lay.feathers.append({"pos": lugar, "sp": (nodo as Pluma).especie})
		elif nodo is Salida:
			n.salida = nodo
			lay.exit_pos = lugar
		elif nodo is Npc:
			lay.npcs.append({"pos": lugar, "k": (nodo as Npc).tipo})
		elif nodo is Emboscada:
			n.emboscada = nodo
			lay.arena_pos = lugar
			lay.arena_radius = (nodo as Emboscada).radio
			lay.arena_state = (nodo as Emboscada).estado
	var zonas: Node = n.get_node_or_null("Zonas")
	if zonas != null:
		lay.zones.clear()
		for nodo: Node in zonas.get_children():
			var z: ZonaNombre = nodo as ZonaNombre
			if z != null:
				lay.zones.append({"pos": z.position, "r": z.radio, "n": z.nombre})
	assert(n.salida != null, "nivel_prueba.tscn necesita un nodo Salida dentro de Objetos")
	assert(n.emboscada != null, "nivel_prueba.tscn necesita un nodo Emboscada dentro de Objetos")
