class_name MapGenResult
extends RefCounted
## Resultado de genMap()/genLevel(): casillas y puntos clave (en casillas).

var map: TileMapData
var start: Vector2i = Vector2i.ZERO
var feathers: Array[Vector2i] = []
var exit: Vector2i = Vector2i.ZERO
var npc: Vector2i = Vector2i.ZERO
## Atajo (scG, scLever, scOpen) y objetivo sellado (secG, secOpen, ojo de piedra sw).
var shortcut_gates: PackedInt32Array = PackedInt32Array()
var shortcut_lever: Vector2 = Vector2.ZERO
var has_shortcut: bool = false
var shortcut_open_tile: int = 1
var sealed_gates: PackedInt32Array = PackedInt32Array()
var sealed_open_tile: int = 1
var eye_index: int = -1
