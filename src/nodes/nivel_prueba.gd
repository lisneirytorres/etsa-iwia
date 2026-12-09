class_name NivelPrueba
extends Node2D
## Nivel de prueba de la versión con nodos (fase 1): genera el mapa de una etapa con el
## mismo código del juego (LevelLayout), lo pinta igual (MapPainter) y crea un
## TileMapLayer "Terreno" con colisiones en las paredes y el dato "velocidad" en el agua
## y el barro. Etsa (CharacterBody2D) choca con él y la Camara la sigue.
## Se abre con F6; el juego actual (main.tscn) no lo usa.

## Celdas del atlas de Terreno.
const CELDA_PARED := Vector2i(0, 0)
const CELDA_AGUA := Vector2i(1, 0)
const CELDA_BARRO := Vector2i(2, 0)
const TS: int = TileMapData.TS

## Etapa de Stages.LIST (3 = 4.1 Baja: Río crecido).
@export var etapa: int = 3
## Semilla del mapa; -1 = al azar, como el juego.
@export var semilla: int = 1

var layout: LevelLayout

@onready var etsa: EtsaBody = $Etsa
@onready var camara: Camera2D = $Etsa/Camara


func _ready() -> void:
	# 320 x 180 ampliado por un factor entero, como el juego (que lo hace en game.gd).
	var ventana: Window = get_window()
	ventana.content_scale_size = Vector2i(Gfx.W, Gfx.H)
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ventana.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	var rng := GameRng.new()
	if semilla >= 0:
		rng.set_seed(semilla)
	var info: Dictionary = Stages.LIST[etapa]
	var id: String = info["id"]
	layout = LevelLayout.build(id, GameFlow.preset(etapa), rng)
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
	camara.limit_right = mapa.width * TS
	camara.limit_bottom = mapa.height * TS
	camara.reset_smoothing()


## TileMapLayer invisible con paredes (colisión) y agua/barro (dato "velocidad").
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
	return capa


static func crear_tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TS, TS)
	ts.add_physics_layer()
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "velocidad")
	ts.set_custom_data_layer_type(0, TYPE_FLOAT)
	var atlas := TileSetAtlasSource.new()
	var img := Image.create_empty(TS * 3, TS, false, Image.FORMAT_RGBA8)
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
	for celda: Vector2i in [CELDA_PARED, CELDA_AGUA, CELDA_BARRO]:
		atlas.create_tile(celda)
	var pared: TileData = atlas.get_tile_data(CELDA_PARED, 0)
	pared.add_collision_polygon(0)
	pared.set_collision_polygon_points(0, 0, cuadrado)
	pared.set_custom_data("velocidad", 1.0)
	atlas.get_tile_data(CELDA_AGUA, 0).set_custom_data("velocidad", Player.WATER_SPEED_MULT)
	atlas.get_tile_data(CELDA_BARRO, 0).set_custom_data("velocidad", Player.MUD_SPEED_MULT)
	return ts
