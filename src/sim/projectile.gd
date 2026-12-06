class_name Projectile
extends RefCounted
## Proyectil (Proj del prototipo): dardo del jugador o espina enemiga.

var pos: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
var dmg: float = 0.0
var life: float = 0.0
var foe: bool = false
var pierce: int = 0
var hits: Array[Enemy] = []
var kind: int = 0
