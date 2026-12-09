class_name EtsaBody
extends CharacterBody2D
## Etsa como nodo de Godot (versión con nodos, fases 1 y 2): se mueve con move_and_slide,
## choca con su CollisionShape2D, anima su AnimatedSprite2D "Sprite", dispara dardos y
## golpea con el Nanki, se cubre con el Tantar y recibe daño en su Area2D "Herida".
## Los valores salen de Player y Combat para que se sienta como el juego actual.
## El juego actual (main.tscn) no usa este script: solo lee el nodo Sprite de la escena.

signal murio
## Pulsó E (el nivel decide: cofre, palanca o palmera).
signal interactua
## Mensaje para el jugador (como say del juego).
signal dice(texto: String, segundos: float)

## Velocidad en píxeles por segundo (Player.BASE_SPEED).
@export var velocidad: float = Player.BASE_SPEED
## Capa de mapa con colisiones y el dato "velocidad" (agua y barro).
@export var terreno: TileMapLayer
## Recarga con la tecla C (como en la 4.1); si no, los dardos vuelven solos.
@export var recarga_manual: bool = true

## Vida, vida máxima, dardos máximos, daño y crítico (RunState del juego actual).
var run: RunState = GameFlow.preset(3)
## Hacia dónde mira Etsa (normalizado).
var facing: Vector2 = Vector2.RIGHT
## 0 cerbatana, 1 Nanki.
var arma: int = 0
var municion: int = 0
var estamina: float = Player.STAMINA_MAX
var escudo: bool = false
## Dónde se agregan los dardos (el nivel lo indica; si no, el padre).
var proyectiles: Node

## Tiempo que le queda de invulnerabilidad.
var inv: float = 0.0
## Manteniendo E sobre una pluma (no se mueve ni ataca).
var soplando: bool = false
var _comer_cd: float = 0.0
var _cd: float = 0.0
var _corte: float = 0.0
var _corte_angulo: float = 0.0
var _rojo: float = 0.0
var _municion_t: float = 0.0
var _raton_t: float = 0.0
var _teclas_antes: Dictionary = {}

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("etsa")
	municion = run.ammo_max


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion or evento is InputEventMouseButton:
		_raton_t = 1.0


func _physics_process(dt: float) -> void:
	inv -= dt
	_cd -= dt
	_corte -= dt
	_rojo -= dt
	_raton_t -= dt
	var dir: Vector2 = leer_direccion()
	if dir != Vector2.ZERO:
		facing = dir
	if _raton_t > 0.0:
		facing = apuntar_raton()
	_actualizar_escudo(dt)
	_comer_cd -= dt
	_soplar(dt)
	if soplando:
		dir = Vector2.ZERO
	if _recien(KEY_E):
		interactua.emit()
	if _recien(KEY_R):
		comer()
	var mult: float = multiplicador_terreno() * (Player.SHIELD_SPEED_MULT if escudo else 1.0)
	velocity = dir * velocidad * mult
	move_and_slide()
	_armas(dt)
	animar(dir != Vector2.ZERO)
	_parpadeo()
	queue_redraw()


## Flechas o WASD, normalizado como en InputRouter._move_vector().
static func leer_direccion() -> Vector2:
	var v := Vector2.ZERO
	if _tecla(KEY_A) or _tecla(KEY_LEFT):
		v.x -= 1.0
	if _tecla(KEY_D) or _tecla(KEY_RIGHT):
		v.x += 1.0
	if _tecla(KEY_W) or _tecla(KEY_UP):
		v.y -= 1.0
	if _tecla(KEY_S) or _tecla(KEY_DOWN):
		v.y += 1.0
	return v.normalized()


static func _tecla(k: Key) -> bool:
	return Input.is_physical_key_pressed(k)


## Solo en el cuadro en que se pulsa.
func _recien(k: Key) -> bool:
	var ahora: bool = _tecla(k)
	var antes: bool = _teclas_antes.get(k, false)
	_teclas_antes[k] = ahora
	return ahora and not antes


## Agua x0,6 y barro x0,68, leídos del dato "velocidad" de la celda bajo los pies.
func multiplicador_terreno() -> float:
	if terreno == null:
		return 1.0
	var celda: Vector2i = terreno.local_to_map(terreno.to_local(global_position))
	var datos: TileData = terreno.get_cell_tile_data(celda)
	if datos == null:
		return 1.0
	return datos.get_custom_data("velocidad") as float


func _pecho() -> Vector2:
	return global_position - Vector2(0, Player.AIM_Y_OFFSET)


func apuntar_raton() -> Vector2:
	var v: Vector2 = get_global_mouse_position() - _pecho()
	return v.normalized() if v != Vector2.ZERO else facing


## Combat.aim_dir(): con ratón, hacia el ratón; si no, al enemigo más cercano (< 150 px).
func apuntar() -> Vector2:
	if _raton_t > 0.0:
		return apuntar_raton()
	var mejor: Node2D = null
	var mejor_d: float = Combat.AUTO_AIM_RANGE
	for e: Node in get_tree().get_nodes_in_group("enemigos"):
		var d: float = (e as Node2D).global_position.distance_to(global_position)
		if d < mejor_d:
			mejor_d = d
			mejor = e as Node2D
	if mejor == null:
		return facing
	var hacia: Vector2 = mejor.global_position - Vector2(0, 4) - _pecho()
	return hacia.normalized() if hacia != Vector2.ZERO else facing


## Player._update_shield(): F, K o clic derecho; gasta estamina y se recupera al bajarlo.
func _actualizar_escudo(dt: float) -> void:
	var quiere: bool = (
		_tecla(KEY_F) or _tecla(KEY_K) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	)
	escudo = quiere and estamina > Player.STAMINA_MIN_TO_RAISE
	if escudo:
		estamina = maxf(0.0, estamina - Player.STAMINA_DRAIN * dt / run.shield)
	else:
		estamina = minf(Player.STAMINA_MAX, estamina + Player.STAMINA_REGEN * dt)


func _armas(dt: float) -> void:
	if _recien(KEY_Q):
		arma = 1 - arma
	if recarga_manual:
		if _recien(KEY_C):
			municion = run.ammo_max
	else:
		_municion_t += dt
		if _municion_t > Combat.AUTO_RELOAD_EVERY and municion < run.ammo_max:
			municion += 1
			_municion_t = 0.0
	var ataca: bool = _tecla(KEY_J) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if ataca and _cd <= 0.0 and not escudo and not soplando:
		atacar(apuntar())


## Combat.attack(): dardo con la cerbatana o corte con el Nanki.
func atacar(dir: Vector2) -> void:
	facing = dir
	if arma == 0:
		if municion <= 0:
			_cd = Combat.DRY_COOLDOWN
			return
		municion -= 1
		_municion_t = Combat.AMMO_TIMER_AFTER_SHOT
		_cd = Combat.DART_COOLDOWN
		var dardo: Proyectil = Proyectil.dardo(_pecho(), dir, terreno)
		(proyectiles if proyectiles != null else get_parent()).add_child(dardo)
		return
	_cd = Combat.NANKI_COOLDOWN
	_corte = Combat.NANKI_SLASH
	_corte_angulo = dir.angle()
	var origen: Vector2 = _pecho()
	for nodo: Node in get_tree().get_nodes_in_group("enemigos"):
		var e: EnemigoBody = nodo as EnemigoBody
		var delta := Vector2(
			e.global_position.x - global_position.x, e.global_position.y - 6.0 - origen.y
		)
		var ang: float = absf(angle_difference(_corte_angulo, delta.angle()))
		if delta.length() < Combat.NANKI_REACH + e.datos.r and ang < Combat.NANKI_ARC:
			e.recibir_golpe(Combat.NANKI_DAMAGE, delta.normalized() * Combat.NANKI_KNOCK)
	for nodo: Node in get_tree().get_nodes_in_group("espinas"):
		var espina: Node2D = nodo as Node2D
		var a_espina := Vector2(
			espina.global_position.x - global_position.x, espina.global_position.y - origen.y
		)
		if a_espina.length() < Combat.NANKI_BREAK_RADIUS:
			espina.queue_free()


## Player.hurt(): el Tantar de frente reduce el daño; devuelve true si perdió vida.
func recibir_dano(cantidad: float, desde: Vector2) -> bool:
	if inv > 0.0:
		return false
	var d: float = cantidad
	var de_frente: bool = (
		absf(angle_difference(facing.angle(), (desde - global_position).angle()))
		< Player.SHIELD_ARC
	)
	if escudo and de_frente:
		estamina -= Player.SHIELD_STAMINA_COST / run.shield
		d *= Player.SHIELD_DAMAGE_MULT
		if d < Player.SHIELD_ABSORB_BELOW:
			inv = Player.SHIELD_ABSORB_INV
			return false
	soplando = false
	run.hp -= GameRng.js_round(d)
	inv = Player.HURT_INVULNERABILITY
	_rojo = Player.HURT_FLASH
	if run.hp <= 0.0:
		run.hp = 0.0
		murio.emit()
	return true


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


## Parpadea mientras es invulnerable y brilla al recibir daño, como en drawPlayerTop().
func _parpadeo() -> void:
	sprite.visible = not (inv > 0.0 and floori(inv * 20) % 2 == 0)
	sprite.modulate = Color(4, 4, 4) if _rojo > 0.15 else Color.WHITE


## Corte del Nanki y Tantar, como en TopView.draw_player().
func _draw() -> void:
	var a: float = facing.angle()
	if _corte > 0.0:
		var c := Color(1, 240 / 255.0, 200 / 255.0, clampf(_corte * 6, 0, 1))
		draw_arc(Vector2(0, -12), 22, _corte_angulo - 1, _corte_angulo + 1, 12, c, 2)
	if escudo:
		draw_set_transform(Vector2(facing.x * 9, -12 + facing.y * 7), a)
		draw_circle(Vector2.ZERO, 3, Color("#5a3418"))
		draw_rect(Rect2(-3, -9, 6, 18), Color("#5a3418"))
		draw_set_transform(Vector2.ZERO)


## BirdSystem.step(): mantener E sobre una pluma la revive poco a poco.
func _soplar(dt: float) -> void:
	soplando = false
	if not _tecla(KEY_E):
		return
	var cercana: Pluma = null
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		var p: Pluma = nodo as Pluma
		if p.cerca(self):
			cercana = p
	if cercana != null:
		soplando = true
		cercana.soplar(dt)


## Mechanisms.eat(): tecla R; come un chontaduro y cura 30.
func comer() -> bool:
	if _comer_cd > 0.0:
		return false
	if run.cht <= 0:
		dice.emit("No tienes chontaduros. Cosecha en las palmeras de chonta (E)", 2.4)
		return false
	if run.hp >= run.max_hp:
		dice.emit("Ya tienes la vida llena", 1.4)
		return false
	run.cht -= 1
	_comer_cd = Mechanisms.EAT_COOLDOWN
	var cura: float = minf(run.max_hp - run.hp, Mechanisms.EAT_HEAL)
	run.hp += cura
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.texto(
			"+%d" % GameRng.js_round(cura), Player.COLOR_HEAL, global_position - Vector2(0, 34)
		)
		fx.rafaga(10, Player.COLOR_HEAL, global_position - Vector2(0, 12), 50.0)
	return true
