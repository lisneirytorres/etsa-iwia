@tool
class_name Terreno
extends TileMapLayer
## El TileMapLayer "Terreno" de la versión con nodos. Está guardado en nivel_prueba.tscn y se
## pinta en el editor: se selecciona el nodo Terreno y se usa la pestaña "TileMap" de abajo.
## Al empezar, el juego lee las casillas pintadas y arma con ellas el mapa (TileMapData).
## El dibujo del juego lo sigue haciendo MapPainter (nodo Fondo); en el juego Terreno es
## invisible y solo pone las colisiones, el agua y el barro.
##
## Paleta: la columna de la casilla en el atlas es su tipo de casilla del mapa.
## Una celda sin pintar cuenta como pasto (0).
## Botones del Inspector (grupo "Generar mapa"): un mapa nuevo al azar o el de siempre.
## Rehacer la paleta: ver herramientas/hornear_terreno.gd.

const TS: int = TileMapData.TS
const TILE_SET: String = "res://assets/nivel/terreno.tres"
const ATLAS_PNG: String = "res://assets/nivel/terreno_atlas.png"
## Nombre de cada tipo de casilla, en el orden del atlas (columna 0, 1, 2...).
const NOMBRES: Array[String] = [
	"pasto",
	"tierra",
	"agua",
	"árbol",
	"roca",
	"arbusto",
	"palmera",
	"flores",
	"río",
	"vacío",
	"barro",
	"losa",
	"puente",
	"hierba",
	"espinas",
	"ojo de piedra",
	"árbol sin choque",
	"cascada",
	"(sin uso)",
	"tierra",
	"espinas del suelo",
	"tronco bajo",
]
const TIPOS: int = 22
## Filas (variantes de dibujo) de las paletas de los niveles de la fase final.
const FILAS: int = 6
## Tronco bajo (21): choca en su propia capa (TRONCOS) para que el dash lo cruce.
const TIPO_TRONCO: int = 21
## Casillas donde caen los enemigos que caminan: río (8) y vacío (9).
const TIPOS_CAIDA: Array[int] = [8, 9]

## Tamaño del mapa en casillas. Fuera de él todo es árbol, como en TileMapData.
@export var ancho: int = 0:
	set(v):
		ancho = v
		queue_redraw()
@export var alto: int = 0:
	set(v):
		alto = v
		queue_redraw()

@export_group("Generar mapa")
## Semilla del próximo mapa nuevo. -1 = al azar (cada clic da un mapa distinto).
@export var semilla_mapa: int = -1
## Semilla del mapa que está ahora en la escena (-1 = el mapa de siempre de la etapa).
## La usa el juego para saber dónde van los puentes de la palanca.
@export var semilla_usada: int = -1
## Borra todo lo del nivel (suelo, obstáculos, objetos, enemigos, troncos y zonas) y pone
## un mapa nuevo del generador. Para deshacerlo: Escena > Revertir escena (sin guardar).
@export_tool_button("Generar mapa nuevo", "RandomNumberGenerator")
var boton_generar: Callable = generar_mapa_nuevo
## Igual, pero con el mapa de siempre de la etapa.
@export_tool_button("Volver al mapa original", "Reload")
var boton_original: Callable = volver_al_mapa_original


func generar_mapa_nuevo() -> void:
	_generar(semilla_mapa if semilla_mapa >= 0 else randi_range(0, 99999))


func volver_al_mapa_original() -> void:
	_generar(-1)


func _generar(semilla: int) -> void:
	var nivel: Node = owner if owner != null else get_parent()
	if nivel is MapaNivel:
		# Niveles de la fase final: el mapa es el de texto de data/etapas.json, sin azar.
		if semilla >= 0:
			push_warning("Este nivel no tiene mapas al azar: usa «Volver al mapa original».")
			return
		(nivel as MapaNivel).volver_al_mapa_original()
		return
	var texto: String = HorneadoMapa.generar(nivel, semilla)
	semilla_usada = semilla
	print("%s (semilla %d). Guarda la escena para quedártelo." % [texto, semilla])
	# En el editor, la escena queda marcada con cambios sin guardar (*). Se busca por
	# nombre porque EditorInterface no existe en el juego exportado.
	if Engine.is_editor_hint() and Engine.has_singleton("EditorInterface"):
		var editor: Object = Engine.get_singleton("EditorInterface")
		if editor != null:
			editor.call("mark_scene_as_unsaved")


## Celda del atlas para un tipo de casilla del mapa.
static func celda_de(tipo: int) -> Vector2i:
	return Vector2i(tipo, 0)


## Terreno nuevo con las casillas de un mapa y su borde de árboles.
static func crear(mapa: TileMapData) -> Terreno:
	var capa := Terreno.new()
	capa.name = "Terreno"
	capa.tile_set = load(TILE_SET)
	capa.escribir(mapa)
	capa.poner_borde()
	return capa


## Tipo de casilla pintado en una celda (sin pintar = pasto).
func tipo_en(celda: Vector2i) -> int:
	if get_cell_source_id(celda) < 0:
		return 0
	return get_cell_atlas_coords(celda).x


## fila: variante del dibujo en la paleta (la fila del atlas). El tipo es la columna.
func poner(celda: Vector2i, tipo: int, fila: int = 0) -> void:
	set_cell(celda, 0, Vector2i(tipo, fila))


## Variante pintada en una celda (la fila del atlas; 0 si no está pintada).
func fila_en(celda: Vector2i) -> int:
	if get_cell_source_id(celda) < 0:
		return 0
	return get_cell_atlas_coords(celda).y


## Variante para una casilla de un nivel de la fase final (paletas de FILAS filas):
## árbol = su copa (0 a 2); tronco bajo = 0 a 2 de lado, 3 a 5 de pie (si tiene otro
## tronco arriba o abajo); lo demás, una fila fija según la casilla.
static func fila_para(mapa: TileMapData, x: int, y: int, copa: int = 0) -> int:
	var t: int = mapa.tile(x, y)
	# Mezcla de la casilla (números primos grandes) para repartir las variantes sin azar.
	var h: int = absi((x * 73856093) ^ (y * 19349663))
	if t == 3 or t == 16:
		return copa
	if t == TIPO_TRONCO:
		var de_pie: bool = mapa.tile(x, y - 1) == t or mapa.tile(x, y + 1) == t
		return (3 if de_pie else 0) + h % 3
	return h % FILAS


## Las casillas pintadas, como el mapa del juego.
func leer() -> TileMapData:
	var mapa := TileMapData.new(ancho, alto)
	for y: int in alto:
		for x: int in ancho:
			mapa.set_tile(x, y, tipo_en(Vector2i(x, y)))
	return mapa


## Pinta todas las casillas de un mapa (borra lo que hubiera).
func escribir(mapa: TileMapData) -> void:
	clear()
	ancho = mapa.width
	alto = mapa.height
	for y: int in alto:
		for x: int in ancho:
			poner(Vector2i(x, y), mapa.tile(x, y))


## Pone en el mapa y en el Terreno el tipo de cada Obstaculo hijo de padre (en su casilla).
## Devuelve la copa elegida para cada casilla: {índice de casilla: variante}.
func poner_obstaculos(padre: Node, mapa: TileMapData) -> Dictionary:
	var variantes: Dictionary = {}
	for nodo: Node in padre.get_children():
		var o: Obstaculo = nodo as Obstaculo
		if o == null:
			continue
		var c: Vector2i = o.casilla()
		if c.x < 0 or c.y < 0 or c.x >= mapa.width or c.y >= mapa.height:
			push_warning("%s está fuera del mapa: no cuenta" % o.name)
			continue
		mapa.set_tile(c.x, c.y, o.tipo)
		poner(c, o.tipo)
		variantes[c.y * mapa.width + c.x] = o.variante
	return variantes


## Una fila y una columna de árboles por cada lado, para que nadie salga del mapa. No se
## guarda en la escena: el juego la pone al empezar.
func poner_borde() -> void:
	for y: int in range(-1, alto + 1):
		for x: int in range(-1, ancho + 1):
			if x < 0 or y < 0 or x >= ancho or y >= alto:
				poner(Vector2i(x, y), TileMapData.OUTSIDE_TILE)


## En el editor, un recuadro amarillo marca el borde del mapa.
func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(0, 0, ancho * TS, alto * TS), Color(1.0, 0.85, 0.2), false, 1.0)


## Imagen de la paleta: una casilla de 16 x 16 por tipo, pintada por MapPainter igual que
## en el juego (el árbol y la palmera solo con el tronco; la copa va aparte).
static func pintar_atlas(etapa_id: String, reg: int) -> Image:
	var muestra := TileMapData.new(TIPOS, 1)
	for t: int in TIPOS:
		muestra.set_tile(t, 0, t)
	return MapPainter.new(muestra, etapa_id, reg).map_img


## TileSet de la paleta: colisión en las casillas sólidas (capa física 0, PAREDES), en el
## río y el vacío solo para enemigos (capa física 1, CAIDA), en los troncos bajos (capa
## física 2, TRONCOS) y el dato "velocidad".
static func crear_tile_set(textura: Texture2D, filas: int = 1) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TS, TS)
	ts.add_physics_layer()
	# mask 0: las casillas no buscan chocar con nada (son los cuerpos los que chocan con ellas).
	ts.set_physics_layer_collision_layer(0, Capas.PAREDES)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, Capas.CAIDA)
	ts.set_physics_layer_collision_mask(1, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(2, Capas.TRONCOS)
	ts.set_physics_layer_collision_mask(2, 0)
	# Dato propio "velocidad": multiplica la velocidad de quien pisa la casilla.
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "velocidad")
	ts.set_custom_data_layer_type(0, TYPE_FLOAT)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = textura
	atlas.texture_region_size = Vector2i(TS, TS)
	ts.add_source(atlas, 0)
	# Cuadrado de colisión de la casilla, medido desde su centro (de -8 a +8 px).
	var mitad: float = TS / 2.0
	var cuadrado := PackedVector2Array(
		[
			Vector2(-mitad, -mitad),
			Vector2(mitad, -mitad),
			Vector2(mitad, mitad),
			Vector2(-mitad, mitad)
		]
	)
	for i: int in TIPOS * filas:
		var t: int = i % TIPOS
		var celda := Vector2i(t, i / TIPOS)
		atlas.create_tile(celda)
		var datos: TileData = atlas.get_tile_data(celda, 0)
		var velocidad: float = 1.0
		if t == 2:
			velocidad = Player.WATER_SPEED_MULT
		elif t == 10:
			velocidad = Player.MUD_SPEED_MULT
		elif t == 20:
			# Espinas del suelo: Etsa va al 75 % (updTop L1773).
			velocidad = 0.75
		datos.set_custom_data("velocidad", velocidad)
		var capa_fisica: int = -1
		if t == TIPO_TRONCO:
			capa_fisica = 2
		elif TileMapData.is_solid_tile(t):
			capa_fisica = 0
		elif t in TIPOS_CAIDA:
			capa_fisica = 1
		if capa_fisica >= 0:
			datos.add_collision_polygon(capa_fisica)
			datos.set_collision_polygon_points(capa_fisica, 0, cuadrado)
	return ts
