class_name Terreno
extends RefCounted
## El TileMapLayer "Terreno" de la versión con nodos: paredes, agua, barro y caídas.

## Celdas del atlas de Terreno.
## Posición (columna, fila) de cada casilla dentro de la imagen del atlas del TileSet.
const CELDA_PARED := Vector2i(0, 0)
const CELDA_AGUA := Vector2i(1, 0)
const CELDA_BARRO := Vector2i(2, 0)
const CELDA_CAIDA := Vector2i(3, 0)
const TS: int = TileMapData.TS


## Celda del atlas para una casilla del mapa (-1 = ninguna).
static func celda_de(t: int) -> Vector2i:
	if TileMapData.is_solid_tile(t):
		return CELDA_PARED
	# Números de casilla del mapa: 2 = agua, 10 = barro, 8 = río, 9 = vacío.
	if t == 2:
		return CELDA_AGUA
	if t == 10:
		return CELDA_BARRO
	if t == 8 or t == 9:
		return CELDA_CAIDA
	return Vector2i(-1, -1)


## TileMapLayer invisible con paredes (colisión para todos), agua y barro (dato
## "velocidad") y casillas de caída (colisión solo para enemigos).
## Rodea el mapa de paredes: fuera del mapa todo es sólido, como en TileMapData.
static func crear(mapa: TileMapData) -> TileMapLayer:
	var capa := TileMapLayer.new()
	capa.name = "Terreno"
	capa.tile_set = crear_tile_set()
	# De -1 a ancho/alto incluidos: una fila y columna más por cada lado (borde sólido).
	for y: int in range(-1, mapa.height + 1):
		for x: int in range(-1, mapa.width + 1):
			var atlas: Vector2i = celda_de(mapa.tile(x, y))
			if atlas.x >= 0:
				# set_cell(casilla, fuente 0 del TileSet, casilla del atlas).
				capa.set_cell(Vector2i(x, y), 0, atlas)
	return capa


static func crear_tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TS, TS)
	ts.add_physics_layer()
	# Capa física 0 = paredes y capa física 1 = caídas; mask 0 = las casillas no buscan
	# chocar con nada (son los cuerpos los que chocan con ellas).
	ts.set_physics_layer_collision_layer(0, Capas.PAREDES)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, Capas.CAIDA)
	ts.set_physics_layer_collision_mask(1, 0)
	# Dato propio "velocidad" en cada casilla: multiplica la velocidad de quien la pisa.
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "velocidad")
	ts.set_custom_data_layer_type(0, TYPE_FLOAT)
	var atlas := TileSetAtlasSource.new()
	# Imagen vacía de 4 casillas de ancho (pared, agua, barro, caída): Terreno es invisible.
	var img := Image.create_empty(TS * 4, TS, false, Image.FORMAT_RGBA8)
	atlas.texture = ImageTexture.create_from_image(img)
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
