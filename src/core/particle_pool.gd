class_name ParticlePool
extends RefCounted
## Partículas acotadas a 400 (REQ-TEC-020, P-TEC-03) en arreglos preasignados, sin
## asignaciones por cuadro. Desvío anotado: la fricción por cuadro (0,92) se aplica como
## pow(0.92, dt * 60) para que no dependa de la frecuencia de cuadros.

const MAX_PARTICLES: int = 400
const FRICTION_PER_FRAME: float = 0.92
const REFERENCE_FPS: float = 60.0

var count: int = 0

var _pos: PackedVector2Array = PackedVector2Array()
var _vel: PackedVector2Array = PackedVector2Array()
var _life: PackedFloat32Array = PackedFloat32Array()
var _max_life: PackedFloat32Array = PackedFloat32Array()
var _gravity: PackedFloat32Array = PackedFloat32Array()
var _size: PackedInt32Array = PackedInt32Array()
var _color: PackedColorArray = PackedColorArray()


func _init() -> void:
	_pos.resize(MAX_PARTICLES)
	_vel.resize(MAX_PARTICLES)
	_life.resize(MAX_PARTICLES)
	_max_life.resize(MAX_PARTICLES)
	_gravity.resize(MAX_PARTICLES)
	_size.resize(MAX_PARTICLES)
	_color.resize(MAX_PARTICLES)


## Agrega una partícula si hay lugar; devuelve false si el tope está lleno.
func spawn(
	pos: Vector2, vel: Vector2, life: float, color: Color, size: int, gravity: float
) -> bool:
	if count >= MAX_PARTICLES:
		return false
	_pos[count] = pos
	_vel[count] = vel
	_life[count] = life
	_max_life[count] = life
	_color[count] = color
	_size[count] = size
	_gravity[count] = gravity
	count += 1
	return true


func step(dt: float) -> void:
	var friction: float = pow(FRICTION_PER_FRAME, dt * REFERENCE_FPS)
	var i: int = 0
	while i < count:
		var v: Vector2 = _vel[i]
		_pos[i] += v * dt
		_vel[i] = Vector2(v.x * friction, v.y * friction + _gravity[i] * dt)
		_life[i] -= dt
		if _life[i] <= 0.0:
			_remove(i)
		else:
			i += 1


func clear() -> void:
	count = 0


func get_position(i: int) -> Vector2:
	return _pos[i]


func get_color(i: int) -> Color:
	return _color[i]


func get_size(i: int) -> int:
	return _size[i]


## Opacidad: vida restante / vida total, entre 0 y 1.
func get_alpha(i: int) -> float:
	return clampf(_life[i] / _max_life[i], 0.0, 1.0)


func _remove(i: int) -> void:
	count -= 1
	_pos[i] = _pos[count]
	_vel[i] = _vel[count]
	_life[i] = _life[count]
	_max_life[i] = _max_life[count]
	_color[i] = _color[count]
	_size[i] = _size[count]
	_gravity[i] = _gravity[count]
