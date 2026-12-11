class_name Proyectil
extends Area2D
## Dardo de Etsa o espina del espinero (fase 2 de la versión con nodos).
## Avanza en línea recta, se rompe contra las paredes y hiere lo que su máscara toca:
## los dardos buscan la "Herida" de los enemigos y las espinas la de Etsa.
## Valores de Combat (DART_*) y EnemyAI (THORN_*).

const RADIO: float = 1.0
## El .tsx mira la pared 8 px por debajo del proyectil (va a la altura del pecho).
const PARED_Y: float = 8.0

var vel: Vector2 = Vector2.ZERO
var dmg: float = Combat.DART_DAMAGE
var vida: float = Combat.DART_LIFE
## true = espina enemiga; false = dardo de Etsa.
var enemigo: bool = false
var terreno: TileMapLayer
## Enemigos más que puede atravesar (run.pierce).
var perfora: int = 0
## Punta verde y envenena (run.poison).
var veneno: bool = false
## Espina del meganivel que pasa por encima del muro de tierra (19).
var pasa_tierra: bool = false
## Enemigos ya tocados (un dardo perforante no hiere dos veces al mismo).
var _tocados: Array = []


## Dardo de Etsa desde `origen` hacia `dir`.
static func dardo(origen: Vector2, dir: Vector2, capa: TileMapLayer) -> Proyectil:
	var p := Proyectil.new()
	p.position = origen + dir * Combat.DART_MUZZLE
	p.vel = dir * Combat.DART_SPEED
	p.terreno = capa
	# La máscara dice qué capas "ve" el dardo: solo la herida de los enemigos (valor 8 =
	# capa 4; cada capa es un bit: 1, 2, 4, 8, 16...).
	p.collision_mask = Capas.HERIDA_ENEMIGO
	return p


## Espina del espinero.
static func espina(origen: Vector2, dir: Vector2, dano: float, capa: TileMapLayer) -> Proyectil:
	var p := Proyectil.new()
	p.position = origen
	p.vel = dir * EnemyAI.THORN_SPEED
	p.dmg = dano
	p.vida = EnemyAI.THORN_LIFE
	p.enemigo = true
	p.terreno = capa
	# Valor 16 = capa 5: la herida de Etsa.
	p.collision_mask = Capas.HERIDA_ETSA
	p.add_to_group("espinas")
	return p


func _init() -> void:
	# Capa 0 = no está en ninguna capa: nadie lo detecta, solo él detecta a otros.
	collision_layer = 0
	monitorable = false
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = RADIO
	forma.shape = circulo
	add_child(forma)
	area_entered.connect(_al_tocar)


func _physics_process(delta: float) -> void:
	position += vel * delta
	vida -= delta
	var pared: Vector2 = global_position + Vector2(0, PARED_Y)
	if vida <= 0.0:
		queue_free()
	elif es_pared(terreno, pared) and not (pasa_tierra and _casilla(pared) == 19):
		# Un dardo que entra en la casilla del ojo de piedra lo activa (Combat.eye_hit).
		var ojo: bool = false
		if not enemigo:
			ojo = Ojo.golpear_en(get_tree(), terreno.local_to_map(terreno.to_local(pared)))
		if not ojo:
			var fx: Efectos = Efectos.de(self)
			if fx != null:
				# Color hexadecimal "#RRGGBB" (rojo, verde, azul de 00 a ff): marrón claro.
				fx.rafaga(3, Color("#a08060"), global_position, 40.0)
		queue_free()
	queue_redraw()


func _al_tocar(zona: Area2D) -> void:
	if is_queued_for_deletion():
		return
	var duenno: Node = zona.get_parent()
	if enemigo and duenno is EtsaBody:
		if (duenno as EtsaBody).recibir_espina(self) == "parada":
			rebotar()
		else:
			queue_free()
	elif not enemigo and duenno is EnemigoBody and not _tocados.has(duenno):
		_tocados.append(duenno)
		(duenno as EnemigoBody).recibir_golpe(dmg, vel * 0.3, "d", veneno)
		if perfora > 0:
			perfora -= 1
		else:
			queue_free()


## Parada con el Tantar: la espina vuelve contra los enemigos (Combat: PARRY_*).
func rebotar() -> void:
	enemigo = false
	remove_from_group("espinas")
	# Godot no deja cambiar colisiones en medio de un choque: set_deferred lo hace al
	# final del cuadro.
	set_deferred("collision_mask", Capas.HERIDA_ENEMIGO)
	vel = -vel * Combat.PARRY_SPEED_MULT
	vida = Combat.PARRY_LIFE
	dmg = Combat.PARRY_DAMAGE


func _casilla(punto: Vector2) -> int:
	return terreno.get_cell_atlas_coords(terreno.local_to_map(terreno.to_local(punto))).x


## Celda con colisión del Terreno en ese punto.
static func es_pared(capa: TileMapLayer, punto: Vector2) -> bool:
	if capa == null:
		return false
	var datos: TileData = capa.get_cell_tile_data(capa.local_to_map(capa.to_local(punto)))
	return datos != null and datos.get_collision_polygons_count(0) > 0


## Igual que TopView._projectiles().
func _draw() -> void:
	# Espina: cuadro morado muy oscuro con centro lila. Dardo: palito crema con punta
	# verde chillón (veneno) o rojo ladrillo.
	if enemigo:
		draw_rect(Rect2(-2, -2, 4, 4), Color("#3a1050"))
		draw_rect(Rect2(-1, -1, 2, 2), Color("#e080ff"))
	else:
		draw_set_transform(Vector2.ZERO, vel.angle())
		draw_rect(Rect2(-5, 0, 7, 1), Color("#e8dcc0"))
		draw_rect(Rect2(2, -1, 2, 2), Color("#8cff5a") if veneno else Color("#c04a3a"))
