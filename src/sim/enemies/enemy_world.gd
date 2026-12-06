class_name EnemyWorld
extends RefCounted
## Contexto que comparten los enemigos al actualizarse: Etsa, la partida, el mapa,
## el combate (proyectiles, daño), los eventos y el azar de la jugabilidad.

var player: Player
var run: RunState
var map: TileMapData
var combat: Combat
var ev: GameEvents
var rng: GameRng
var stage_id: String = ""
var stage_index: int = 0
var reg: int = 0
