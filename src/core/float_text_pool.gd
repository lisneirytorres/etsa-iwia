class_name FloatTextPool
extends RefCounted
## Textos flotantes acotados a 60 (REQ-TEC-020, P-TEC-03): duran 0,8 s, suben 18 px/s,
## nacen con ±3 px al azar en x y se desvanecen en sus últimos 0,4 s (flo() L588).

const MAX_TEXTS: int = 60
const LIFETIME: float = 0.8
const RISE_SPEED: float = 18.0
const X_JITTER: float = 3.0
const FADE_TIME: float = 0.4

var count: int = 0

var _rng: GameRng
var _pos: PackedVector2Array = PackedVector2Array()
var _time: PackedFloat32Array = PackedFloat32Array()
var _text: PackedStringArray = PackedStringArray()
var _color: PackedColorArray = PackedColorArray()


func _init(rng: GameRng) -> void:
	_rng = rng
	_pos.resize(MAX_TEXTS)
	_time.resize(MAX_TEXTS)
	_text.resize(MAX_TEXTS)
	_color.resize(MAX_TEXTS)


func spawn(x: float, y: float, text: String, color: Color) -> bool:
	if count >= MAX_TEXTS:
		return false
	_pos[count] = Vector2(x + _rng.randf_range(-X_JITTER, X_JITTER), y)
	_time[count] = LIFETIME
	_text[count] = text
	_color[count] = color
	count += 1
	return true


func step(dt: float) -> void:
	var i: int = 0
	while i < count:
		_time[i] -= dt
		_pos[i].y -= RISE_SPEED * dt
		if _time[i] <= 0.0:
			_remove(i)
		else:
			i += 1


func clear() -> void:
	count = 0


func get_x(i: int) -> float:
	return _pos[i].x


func get_y(i: int) -> float:
	return _pos[i].y


func get_text(i: int) -> String:
	return _text[i]


func get_color(i: int) -> Color:
	return _color[i]


func get_alpha(i: int) -> float:
	return clampf(_time[i] / FADE_TIME, 0.0, 1.0)


func _remove(i: int) -> void:
	count -= 1
	_pos[i] = _pos[count]
	_time[i] = _time[count]
	_text[i] = _text[count]
	_color[i] = _color[count]
