class_name TileMapData
extends RefCounted
## Mapa de casillas de 16 px (M, MW, MH) con la colisión del prototipo: solidT(), solidAt(),
## tileAt(), boxHit() y moveC() (L696-L700). Fuera del mapa cuenta como árbol (3).

const TS: int = 16
const OUTSIDE_TILE: int = 3
## solidT(): 19 tierra y 21 tronco bajo (este solo mientras no hay dash) se suman a los de antes.
const SOLID_TILES: Array[int] = [3, 4, 6, 14, 15, 17, 19, 21]

var width: int = 0
var height: int = 0
var tiles: PackedByteArray = PackedByteArray()


func _init(w: int, h: int) -> void:
	width = w
	height = h
	tiles.resize(w * h)


static func is_solid_tile(t: int) -> bool:
	return t in SOLID_TILES


func tile(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= width or y >= height:
		return OUTSIDE_TILE
	return tiles[y * width + x]


func set_tile(x: int, y: int, t: int) -> void:
	if x >= 0 and y >= 0 and x < width and y < height:
		tiles[y * width + x] = t


## tileAt(): casilla bajo un punto en píxeles del mundo.
func tile_at(px: float, py: float) -> int:
	return tile(floori(px / TS), floori(py / TS))


func solid_at(px: float, py: float) -> bool:
	return is_solid_tile(tile_at(px, py))


## boxHit(): ¿alguna esquina del cuadrado de radio r cae en una casilla sólida?
func box_hit(px: float, py: float, r: float) -> bool:
	return (
		solid_at(px - r, py - r)
		or solid_at(px + r, py - r)
		or solid_at(px - r, py + r)
		or solid_at(px + r, py + r)
	)


## moveC(): mueve cada eje por separado para deslizarse por las paredes.
func move_collide(pos: Vector2, delta: Vector2, r: float) -> Vector2:
	var out: Vector2 = pos
	if not box_hit(out.x + delta.x, out.y, r):
		out.x += delta.x
	if not box_hit(out.x, out.y + delta.y, r):
		out.y += delta.y
	return out
