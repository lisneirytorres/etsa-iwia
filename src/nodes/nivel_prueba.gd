class_name NivelPrueba
extends Node2D
## Nivel de prueba de la versión con nodos (fases 1 y 2): genera el mapa de una etapa con
## el mismo código del juego (LevelLayout), lo pinta igual (MapPainter) y crea un
## TileMapLayer "Terreno" con colisiones en las paredes, el dato "velocidad" en el agua y
## el barro, y casillas de caída que solo frenan a los enemigos. Coloca los enemigos de
## la etapa (Stages.LCF) en lugares libres, como Enemies.begin_level().
## Se abre con F6; el juego actual (main.tscn) no lo usa.

## Celdas del atlas de Terreno.
const CELDA_PARED := Vector2i(0, 0)
const CELDA_AGUA := Vector2i(1, 0)
const CELDA_BARRO := Vector2i(2, 0)
const CELDA_CAIDA := Vector2i(3, 0)
const TS: int = TileMapData.TS
const ESCENA_ENEMIGO: String = "res://assets/personajes/enemigo/enemigo.tscn"

## Etapa de Stages.LIST (3 = 4.1 Baja: Río crecido).
@export var etapa: int = 3
## Semilla del mapa; -1 = al azar, como el juego.
@export var semilla: int = 1
## Colocar los enemigos de la etapa.
@export var con_enemigos: bool = true

var layout: LevelLayout
var rng: GameRng

@onready var actores: Node2D = $Actores
@onready var etsa: EtsaBody = $Actores/Etsa
@onready var camara: Camera2D = $Actores/Etsa/Camara
@onready var proyectiles: Node2D = $Proyectiles
@onready var estado: Label = $HUD/Estado


func _ready() -> void:
	# 320 x 180 ampliado por un factor entero, como el juego (que lo hace en game.gd).
	var ventana: Window = get_window()
	ventana.content_scale_size = Vector2i(Gfx.W, Gfx.H)
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ventana.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	rng = GameRng.new()
	if semilla >= 0:
		rng.set_seed(semilla)
	var info: Dictionary = Stages.LIST[etapa]
	var id: String = info["id"]
	var run: RunState = GameFlow.preset(etapa)
	layout = LevelLayout.build(id, run, rng)
	var mapa: TileMapData = layout.map
	var fondo := Sprite2D.new()
	fondo.name = "Fondo"
	fondo.centered = false
	fondo.texture = ImageTexture.create_from_image(
		MapPainter.new(mapa, id, info.get("reg", 0) as int).map_img
	)
	add_child(fondo)
	move_child(fondo, 0)
	var terreno: TileMapLayer = crear_terreno(mapa)
	add_child(terreno)
	move_child(terreno, 1)
	etsa.position = layout.player_start
	etsa.terreno = terreno
	etsa.run = run
	etsa.municion = run.ammo_max
	etsa.recarga_manual = Combat.manual_reload(id)
	etsa.proyectiles = proyectiles
	etsa.murio.connect(_al_morir_etsa)
	camara.limit_right = mapa.width * TS
	camara.limit_bottom = mapa.height * TS
	camara.reset_smoothing()
	if con_enemigos:
		colocar_enemigos(id, info.get("reg", 0) as int, run, terreno)


## Enemies.begin_level(): n0 enemigos de la mezcla de la etapa en lugares libres.
func colocar_enemigos(id: String, reg: int, run: RunState, terreno: TileMapLayer) -> void:
	var lc: Dictionary = Stages.LCF[id]
	var mundo := EnemyWorld.new()
	mundo.map = layout.map
	mundo.rng = rng
	mundo.player = Player.new()
	mundo.player.pos = layout.player_start
	var buscador := Enemies.new(mundo)
	var mezcla: Array = lc["mix"]
	var margen: float = EnemyAI.FLY_MARGIN
	var limites := Rect2(
		margen, margen, layout.map.width * TS - margen * 2, layout.map.height * TS - margen * 2
	)
	for i: int in lc["n0"] as int:
		var lugar: Array = buscador.free_spot(Enemies.INITIAL_MIN, Enemies.INITIAL_MAX)
		if lugar.is_empty():
			continue
		var tipo: String = mezcla[rng.pick_index(mezcla.size())]
		agregar_enemigo(
			Enemy.make(tipo, lugar[0] as Vector2, etapa, reg, rng), run, reg, terreno, limites
		)


func agregar_enemigo(
	datos: Enemy, run: RunState, reg: int, terreno: TileMapLayer, limites: Rect2
) -> EnemigoBody:
	var e: EnemigoBody = (load(ESCENA_ENEMIGO) as PackedScene).instantiate()
	e.datos = datos
	e.position = datos.pos
	e.run = run
	e.reg = reg
	e.etapa = etapa
	e.terreno = terreno
	e.limites = limites
	e.proyectiles = proyectiles
	actores.add_child(e)
	return e


func _process(_dt: float) -> void:
	var arma: String = "Cerbatana %d/%d" % [etsa.municion, etsa.run.ammo_max]
	if etsa.arma == 1:
		arma = "Nanki"
	var recarga: String = "  C: recargar" if etsa.recarga_manual else ""
	estado.text = (
		"Vida %d/%d  %s  Q: cambiar%s  Enemigos: %d"
		% [
			etsa.run.hp,
			etsa.run.max_hp,
			arma,
			recarga,
			get_tree().get_nodes_in_group("enemigos").size()
		]
	)


func _al_morir_etsa() -> void:
	get_tree().call_deferred("reload_current_scene")


## TileMapLayer invisible con paredes (colisión para todos), agua y barro (dato
## "velocidad") y casillas de caída (colisión solo para enemigos).
## Rodea el mapa de paredes: fuera del mapa todo es sólido, como en TileMapData.
static func crear_terreno(mapa: TileMapData) -> TileMapLayer:
	var capa := TileMapLayer.new()
	capa.name = "Terreno"
	capa.tile_set = crear_tile_set()
	for y: int in range(-1, mapa.height + 1):
		for x: int in range(-1, mapa.width + 1):
			var t: int = mapa.tile(x, y)
			if TileMapData.is_solid_tile(t):
				capa.set_cell(Vector2i(x, y), 0, CELDA_PARED)
			elif t == 2:
				capa.set_cell(Vector2i(x, y), 0, CELDA_AGUA)
			elif t == 10:
				capa.set_cell(Vector2i(x, y), 0, CELDA_BARRO)
			elif t == 8 or t == 9:
				capa.set_cell(Vector2i(x, y), 0, CELDA_CAIDA)
	return capa


static func crear_tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TS, TS)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, Capas.PAREDES)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, Capas.CAIDA)
	ts.set_physics_layer_collision_mask(1, 0)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "velocidad")
	ts.set_custom_data_layer_type(0, TYPE_FLOAT)
	var atlas := TileSetAtlasSource.new()
	var img := Image.create_empty(TS * 4, TS, false, Image.FORMAT_RGBA8)
	atlas.texture = ImageTexture.create_from_image(img)
	atlas.texture_region_size = Vector2i(TS, TS)
	ts.add_source(atlas, 0)
	var mitad: float = TS / 2.0
	var cuadrado := PackedVector2Array(
		[
			Vector2(-mitad, -mitad),
			Vector2(mitad, -mitad),
			Vector2(mitad, mitad),
			Vector2(-mitad, mitad)
		]
	)
	for celda: Vector2i in [CELDA_PARED, CELDA_AGUA, CELDA_BARRO, CELDA_CAIDA]:
		atlas.create_tile(celda)
		atlas.get_tile_data(celda, 0).set_custom_data("velocidad", 1.0)
	var pared: TileData = atlas.get_tile_data(CELDA_PARED, 0)
	pared.add_collision_polygon(0)
	pared.set_collision_polygon_points(0, 0, cuadrado)
	var caida: TileData = atlas.get_tile_data(CELDA_CAIDA, 0)
	caida.add_collision_polygon(1)
	caida.set_collision_polygon_points(1, 0, cuadrado)
	atlas.get_tile_data(CELDA_AGUA, 0).set_custom_data("velocidad", Player.WATER_SPEED_MULT)
	atlas.get_tile_data(CELDA_BARRO, 0).set_custom_data("velocidad", Player.MUD_SPEED_MULT)
	return ts
