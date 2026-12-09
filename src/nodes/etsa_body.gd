class_name EtsaBody
extends CharacterBody2D
## Etsa como nodo de Godot (fase 1 de la versión con nodos): se mueve con move_and_slide,
## choca con su CollisionShape2D y anima su AnimatedSprite2D "Sprite".
## Los valores salen de Player (src/sim/player.gd) para que se sienta como el juego actual.
## El juego actual (main.tscn) no usa este script: solo lee el nodo Sprite de la escena.

## Velocidad en píxeles por segundo (Player.BASE_SPEED).
@export var velocidad: float = Player.BASE_SPEED
## Capa de mapa con los datos de terreno ("velocidad": multiplicador del agua y el barro).
@export var terreno: TileMapLayer

## Hacia dónde mira Etsa (normalizado).
var facing: Vector2 = Vector2.RIGHT

@onready var sprite: AnimatedSprite2D = $Sprite


func _physics_process(_delta: float) -> void:
	var dir: Vector2 = leer_direccion()
	if dir != Vector2.ZERO:
		facing = dir
	velocity = dir * velocidad * multiplicador_terreno()
	move_and_slide()
	animar(dir != Vector2.ZERO)


## Flechas o WASD, normalizado como en InputRouter._move_vector().
static func leer_direccion() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		v.y += 1.0
	return v.normalized()


## Agua x0,6 y barro x0,68, leídos del dato "velocidad" de la celda bajo los pies.
func multiplicador_terreno() -> float:
	if terreno == null:
		return 1.0
	var celda: Vector2i = terreno.local_to_map(terreno.to_local(global_position))
	var datos: TileData = terreno.get_cell_tile_data(celda)
	if datos == null:
		return 1.0
	return datos.get_custom_data("velocidad") as float


## Igual que Player.etsa_frame(): de lado o hacia abajo; quieta muestra el primer cuadro.
func animar(moviendose: bool) -> void:
	var de_lado: bool = absf(facing.x) >= absf(facing.y) * Player.SIDE_RATIO
	var anim: StringName = &"caminar_lado" if de_lado else &"caminar_abajo"
	if not moviendose and de_lado:
		anim = &"quieto_lado"
	if sprite.animation != anim:
		sprite.play(anim)
	if moviendose:
		if not sprite.is_playing():
			sprite.play(anim)
	else:
		sprite.pause()
		sprite.frame = 0
	# Voltear alrededor de los pies, como el juego (scale -1), no con flip_h.
	var mirar_izq: bool = de_lado and facing.x < 0.0
	sprite.scale.x = -absf(sprite.scale.x) if mirar_izq else absf(sprite.scale.x)
