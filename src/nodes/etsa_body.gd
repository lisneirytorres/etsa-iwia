# gdlint: disable=max-file-lines
class_name EtsaBody
extends CharacterBody2D
## Etsa como nodo de Godot (versión con nodos de la 4.1): se mueve con move_and_slide,
## choca con su CollisionShape2D, anima su AnimatedSprite2D "Sprite", dispara dardos y
## golpea con el Nanki, se cubre con el Tantar (y para espinas), sopla plumas, come y
## recibe daño en su Area2D "Herida". Lee la misma entrada que el juego (InputFrame de
## InputRouter) y usa los valores, sonidos y dibujos de Player, Combat y TopView.
## El juego actual (main.tscn) no usa este script: solo lee el nodo Sprite de la escena.

signal murio
## Pulsó E (el nivel decide: cofre, palanca o palmera).
signal interactua
## Mensaje para el jugador (como say del juego).
signal dice(texto: String, segundos: float)

## Dash (edits51): 0,16 s a 250 px/s; cruza el agua y los troncos bajos.
const DASH_SEGUNDOS: float = 0.16
const DASH_VELOCIDAD: float = 250.0
## Racha: +3 % de crítico por punto (tope 60 %) y +0,1 al multiplicador (x2 a x3).
const RACHA_MAX: int = 10
const ESCUDO_PLUMAS: int = 3
const ESCUDO_REGEN: float = 12.0

## Velocidad en píxeles por segundo (Player.BASE_SPEED).
@export var velocidad: float = Personajes.num(Personajes.ETSA, "velocidad", Player.BASE_SPEED)
## Capa de mapa con colisiones y el dato "velocidad" (agua y barro).
@export var terreno: TileMapLayer
## Recarga con la tecla C (como en la 4.1); si no, los dardos vuelven solos.
@export var recarga_manual: bool = true
## Etapa (id de Stages.LIST): decide si C recarga (manRel).
@export var etapa_id: String = "b1"

## Vida, vida máxima, dardos máximos, daño, crítico y mejoras (RunState del juego actual).
var run: RunState = GameFlow.preset(3)
## Entrada del cuadro (la arma el nivel con InputRouter); null = sin teclas.
var entrada: InputFrame
## Hacia dónde mira Etsa (normalizado).
var facing: Vector2 = Vector2.RIGHT
## 0 cerbatana, 1 Nanki.
var arma: int = 0
var municion: int = 0
var estamina: float = Player.STAMINA_MAX
var escudo: bool = false
## Segundos desde que levantó el Tantar (parada si una espina llega antes de 0,3 s).
var escudo_t: float = 0.0
## Espinas detenidas con el Tantar (Combat.blocks).
var bloqueos: int = 0
## Dónde se agregan los dardos (el nivel lo indica; si no, el padre).
var proyectiles: Node
## Tiempo que le queda de invulnerabilidad.
var inv: float = 0.0
## Destello al recibir daño (Player.hurt_flash): Etsa blanca y la pantalla roja.
var rojo: float = 0.0
## Manteniendo E sobre una pluma (no se mueve ni ataca).
var soplando: bool = false
var moviendose: bool = false
## Aviso "C: recargar" (Combat.reload_flash, reload_hold, reload_tip).
var recarga_brillo: float = 0.0
var recarga_fija: bool = false
var recarga_ensenada: bool = false
var recarga_consejo: float = Combat.RELOAD_TIP_SECONDS
## Dash en curso (segundos que quedan), espera hasta el próximo y dirección.
var dash: float = 0.0
var dash_cd: float = 0.0
var dash_dir: Vector2 = Vector2.RIGHT
## Golpes seguidos sin recibir daño (REQ-CMB-022..025).
var racha: int = 0
## Plumas del guacamayo que giran alrededor de Etsa y paran un golpe cada una (sh3).
var escudo_plumas: int = 0
## Cuenta atrás del próximo paso sobre hojas (footstep, cada 0,3 s al caminar).
var paso_t: float = 0.0
## Pasos que sonaron (para las pruebas).
var pasos_sonados: int = 0
var _escudo_regen: float = 0.0
## Ángulo de las plumas que giran (orbA).
var _orbita: float = 0.0

var _comer_cd: float = 0.0
var _cd: float = 0.0
var _corte: float = 0.0
var _corte_angulo: float = 0.0
var _municion_t: float = 0.0
var _sin_dardos_t: float = -99.0
var _t: float = 0.0
var _anim: float = 0.0
var _azar_pasos := RandomNumberGenerator.new()

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("etsa")
	municion = run.ammo_max
	escudo_plumas = ESCUDO_PLUMAS if run.has_bird("guacamayo") else 0
	collision_mask = Capas.PAREDES | Capas.TRONCOS
	var sombra := Node2D.new()
	sombra.name = "Sombra"
	sombra.show_behind_parent = true
	sombra.draw.connect(
		func() -> void: sombra.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 1.0 / 3.0))
	)
	# Color(rojo, verde, azul, alfa) de 0 a 1: negro con alfa 0,35 (alfa = opacidad:
	# 0 invisible, 1 opaco), o sea una sombra negra semitransparente.
	sombra.draw.connect(func() -> void: sombra.draw_circle(Vector2.ZERO, 6, Color(0, 0, 0, 0.35)))
	add_child(sombra)
	move_child(sombra, 0)


func _f() -> InputFrame:
	if entrada == null:
		entrada = InputFrame.new()
	return entrada


func _physics_process(dt: float) -> void:
	var f: InputFrame = _f()
	_t += dt
	inv -= dt
	_cd -= dt
	_corte -= dt
	rojo -= dt
	_comer_cd -= dt
	recarga_brillo -= dt
	recarga_consejo -= dt
	dash_cd -= dt
	_orbita += dt * 5
	_regenerar_plumas(dt)
	var dir: Vector2 = f.move
	if f.mouse_used > 0.0:
		facing = apuntar_raton()
	elif dir != Vector2.ZERO:
		facing = dir
	_actualizar_escudo(f.shield and dash <= 0, dt)
	_soplar(f.blow and dash <= 0, dt)
	if soplando:
		dir = Vector2.ZERO
	if f.dash and run.has_bird("ermitano") and dash_cd <= 0 and not soplando:
		empezar_dash(dir)
	moviendose = dir != Vector2.ZERO
	_pisadas(dt, moviendose and dash <= 0)
	_anim += dt
	var mult: float = multiplicador_terreno() * Player.speed_mult(run)
	mult *= Player.SHIELD_SPEED_MULT if escudo else 1.0
	velocity = dir * velocidad * mult
	if dash > 0:
		dash -= dt
		velocity = dash_dir * DASH_VELOCIDAD
		var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
		# 80 % de los cuadros deja una estela verde menta detrás de Etsa.
		if fx != null and randf() < 0.8:
			fx.particulas.spawn(
				global_position - Vector2(0, 12), Vector2.ZERO, 0.2, Color("#2fd39a"), 2, 0.0
			)
	# Durante el dash los troncos bajos no chocan (passLog).
	collision_mask = Capas.PAREDES | (0 if dash > 0 else Capas.TRONCOS)
	move_and_slide()
	if dash <= 0 and _dentro_de_tronco():
		# Para no quedar dentro de un tronco al terminar el dash, lo alarga un poco.
		dash = 0.03
	if f.eat:
		comer()
	_armas(f, dt)
	if recarga_manual and municion <= 0 and not recarga_ensenada:
		recarga_fija = true
	animar(moviendose)
	_parpadeo()
	queue_redraw()
	(get_node("Sombra") as Node2D).queue_redraw()


## Flechas o WASD, normalizado como en InputRouter._move_vector() (para pruebas).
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


func _pecho() -> Vector2:
	return global_position - Vector2(0, Player.AIM_Y_OFFSET)


func apuntar_raton() -> Vector2:
	# El ratón llega en píxeles de la pantalla de 320 x 180: se pasa al mundo con la cámara.
	var raton: Vector2 = get_canvas_transform().affine_inverse() * _f().mouse_pos
	var v: Vector2 = raton - _pecho()
	return v.normalized() if v != Vector2.ZERO else facing


## Combat.aim_dir(): con ratón, hacia el ratón; si no, al enemigo más cercano (< 150 px),
## luego al ojo de piedra (< 140 px) y si no, al frente.
func apuntar() -> Vector2:
	if _f().mouse_used > 0.0:
		return apuntar_raton()
	var mejor: Node2D = null
	var mejor_d: float = Combat.AUTO_AIM_RANGE
	for e: Node in get_tree().get_nodes_in_group("enemigos"):
		var d: float = (e as Node2D).global_position.distance_to(global_position)
		if d < mejor_d:
			mejor_d = d
			mejor = e as Node2D
	var hacia: Vector2 = Vector2.ZERO
	if mejor != null:
		hacia = mejor.global_position - Vector2(0, 4) - _pecho()
	else:
		for nodo: Node in get_tree().get_nodes_in_group("ojos"):
			var ojo: Ojo = nodo as Ojo
			if (
				not ojo.activo
				and ojo.global_position.distance_to(global_position) < Combat.EYE_AIM_RANGE
			):
				hacia = ojo.global_position - Vector2(0, 8) - _pecho()
	return hacia.normalized() if hacia != Vector2.ZERO else facing


## Player._update_shield(): F, K o clic derecho; gasta estamina y se recupera al bajarlo.
func _actualizar_escudo(quiere: bool, dt: float) -> void:
	var antes: bool = escudo
	escudo = quiere and estamina > Player.STAMINA_MIN_TO_RAISE
	if escudo and not antes:
		escudo_t = 0.0
	escudo_t += dt
	if escudo:
		estamina = maxf(0.0, estamina - Player.STAMINA_DRAIN * dt / run.shield)
	else:
		estamina = minf(Player.STAMINA_MAX, estamina + Player.STAMINA_REGEN * dt)


func _armas(f: InputFrame, dt: float) -> void:
	if f.weapon_switch:
		cambiar_arma()
	if recarga_manual:
		if f.reload_pressed(etapa_id):
			recargar()
	else:
		_municion_t += dt
		if _municion_t > Combat.AUTO_RELOAD_EVERY and municion < run.ammo_max:
			municion += 1
			_municion_t = 0.0
	var puede: bool = f.attack_allowed and _cd <= 0.0 and not escudo and not soplando and dash <= 0
	if f.attack and puede:
		atacar(apuntar())


## Combat.switch_weapon().
func cambiar_arma() -> void:
	arma = 1 - arma
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		# tono(frecuencia Hz, duración s, onda, volumen, desliz Hz). Más Hz = más agudo.
		# "square" (onda cuadrada) suena áspero, a videojuego antiguo; desliz 0 = tono fijo.
		fx.tono(400.0 if arma == 1 else 800.0, 0.06, "square", 0.02, 0.0)
		if arma == 1:
			fx.ev.emit_event("codex", ["nanki"])


## Combat.reload(): tecla C en la 4.1, solo si faltan dardos.
func recargar() -> void:
	if municion >= run.ammo_max:
		return
	municion = run.ammo_max
	recarga_fija = false
	recarga_ensenada = true
	recarga_brillo = Combat.RELOAD_FLASH
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		fx.rafaga(8, Combat.COLOR_GOLD, global_position - Vector2(0, 12), 55.0)
		# Dos pitidos que suben (880 Hz y luego 1175 Hz); el último número es el retraso (s).
		fx.tono(880.0, 0.06, "square", 0.025, 200.0)
		fx.tono(1175.0, 0.07, "square", 0.02, 0.0, 0.04)


## Combat.reload_notice_visible(): fijo hasta la primera recarga; si no, parpadea sin
## dardos o se ve los primeros 4 s.
func aviso_recarga(tiempo: float) -> bool:
	if not recarga_manual:
		return false
	if recarga_fija:
		return true
	var parpadeo: bool = floori(tiempo * Combat.NOTICE_BLINK_HZ) % 2 == 0
	return (
		(municion <= 0 and recarga_brillo <= 0 and parpadeo)
		or (recarga_consejo > 0 and municion > 0)
	)


## Combat.attack(): dardo con la cerbatana o corte con el Nanki.
func atacar(dir: Vector2) -> void:
	facing = dir
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	var mult: float = Combat.attack_mult(run)
	if arma == 0:
		if municion <= 0:
			_cd = Combat.DRY_COOLDOWN
			if absf(_t - _sin_dardos_t) > Combat.DRY_NOTICE_EVERY and fx != null:
				_sin_dardos_t = _t
				fx.texto("sin dardos", Combat.COLOR_DRY, global_position - Vector2(0, 34))
			return
		municion -= 1
		_municion_t = Combat.AMMO_TIMER_AFTER_SHOT
		_cd = Combat.DART_COOLDOWN * mult
		var dardo: Proyectil = Proyectil.dardo(_pecho(), dir, terreno)
		dardo.perfora = run.pierce
		dardo.veneno = run.poison > 0
		(proyectiles if proyectiles != null else get_parent()).add_child(dardo)
		if fx != null:
			# "triangle" = onda suave, como un silbido; desliz negativo = baja de tono.
			# ruido() = soplido de ruido blanco (dur, frecuencia Hz, q, vol).
			fx.tono(1400.0, 0.05, "triangle", 0.03, -700.0)
			fx.ruido(0.05, 3000.0, 2.0, 0.02)
		return
	_cd = Combat.NANKI_COOLDOWN * mult
	_corte = Combat.NANKI_SLASH
	_corte_angulo = dir.angle()
	if fx != null:
		fx.ruido(0.12, 1400.0, 1.0, 0.05)
		fx.tono(300.0, 0.08, "triangle", 0.03, -150.0)
	var origen: Vector2 = _pecho()
	for nodo: Node in get_tree().get_nodes_in_group("enemigos"):
		var e: EnemigoBody = nodo as EnemigoBody
		var delta := Vector2(
			e.global_position.x - global_position.x, e.global_position.y - 6.0 - origen.y
		)
		# Ángulos en radianes (PI = 180 grados). Golpea si el enemigo está dentro del arco
		# del tajo: diferencia con la dirección del corte menor que NANKI_ARC (~60 grados).
		var ang: float = absf(angle_difference(_corte_angulo, delta.angle()))
		if delta.length() < Combat.NANKI_REACH + e.datos.r and ang < Combat.NANKI_ARC:
			e.recibir_golpe(Combat.NANKI_DAMAGE, delta.normalized() * Combat.NANKI_KNOCK, "n")
	for nodo: Node in get_tree().get_nodes_in_group("espinas"):
		var espina: Node2D = nodo as Node2D
		var a_espina := Vector2(
			espina.global_position.x - global_position.x, espina.global_position.y - origen.y
		)
		if a_espina.length() < Combat.NANKI_BREAK_RADIUS:
			if fx != null:
				# Color hexadecimal "#RRGGBB" (rojo, verde, azul de 00 a ff): lila claro.
				fx.rafaga(4, Color("#c080ff"), espina.global_position, 50.0)
			espina.queue_free()


## Combat._foe_projectile(): una espina llega al pecho. Con el Tantar de frente se
## detiene y, si lo levantó hace menos de 0,3 s, rebota (parada). Devuelve "parada",
## "bloqueo" o "herida".
func recibir_espina(espina: Proyectil) -> String:
	# El escudo para la espina si su ángulo se parece al de facing (menos de 1,3 rad ≈ 75°).
	var a: float = (espina.global_position - global_position).angle()
	if escudo and absf(angle_difference(a, facing.angle())) < Combat.BLOCK_ARC:
		bloqueos += 1
		estamina -= Combat.BLOCK_STAMINA / run.shield
		var fx: Efectos = Efectos.de(self)
		fx.tono(500.0, 0.06, "square", 0.03, -200.0)
		if escudo_t < Combat.PARRY_WINDOW:
			fx.texto("¡Parada!", Combat.COLOR_GOLD, global_position - Vector2(0, 30))
			fx.ev.hit_stop(GameClock.HIT_STOP_PARRY)
			return "parada"
		fx.rafaga(5, Player.COLOR_BLOCK, espina.global_position, 50.0)
		return "bloqueo"
	recibir_dano(espina.dmg, espina.global_position)
	return "herida"


## Player.hurt(): el Tantar de frente reduce el daño; devuelve true si perdió vida.
func recibir_dano(cantidad: float, desde: Vector2) -> bool:
	if inv > 0.0 or dash > 0.0:
		return false
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if _parar_con_plumas(fx):
		return false
	var d: float = cantidad
	var de_frente: bool = (
		absf(angle_difference(facing.angle(), (desde - global_position).angle()))
		< Player.SHIELD_ARC
	)
	if escudo and de_frente:
		estamina -= Player.SHIELD_STAMINA_COST / run.shield
		d *= Player.SHIELD_DAMAGE_MULT
		if fx != null:
			fx.tono(320.0, 0.06, "square", 0.03, -100.0)
			var en := global_position + Vector2(facing.x * 8.0, -10.0 + facing.y * 8.0)
			fx.rafaga(5, Player.COLOR_BLOCK, en, 60.0)
		if d < Player.SHIELD_ABSORB_BELOW:
			inv = Player.SHIELD_ABSORB_INV
			return false
	var perdida: int = GameRng.js_round(
		d * (Player.MIRLO_DAMAGE_MULT if run.has_bird("mirlo") else 1.0)
	)
	soplando = false
	racha_perdida()
	run.hp -= perdida
	inv = Player.HURT_INVULNERABILITY
	rojo = Player.HURT_FLASH
	if fx != null:
		fx.sacudir(Player.HURT_SHAKE)
		fx.ev.hit_stop(GameClock.HIT_STOP_HURT)
		fx.texto("-%d" % perdida, Player.COLOR_DAMAGE, global_position - Vector2(0, 30))
		# "sawtooth" (onda de sierra) = sonido zumbón y áspero; 150 Hz es grave.
		fx.tono(150.0, 0.18, "sawtooth", 0.05, -70.0)
	if run.hp <= 0.0:
		run.hp = 0.0
		if fx != null:
			fx.tono(110.0, 1.0, "sawtooth", 0.06, -60.0)
		murio.emit()
	return true


## Espacio o Shift con el ermitaño: hacia donde se mueve o, quieta, hacia donde mira.
func empezar_dash(dir: Vector2) -> void:
	dash_dir = dir if dir != Vector2.ZERO else facing
	dash = DASH_SEGUNDOS
	# Espera: 0,85 s por la mejora de dash (dashMul) y x0,7 por el ermitaño.
	dash_cd = dash_espera()
	inv = maxf(inv, 0.2)
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		fx.tono(900.0, 0.1, "sine", 0.03, 700.0)
		fx.ruido(0.12, 2000.0, 1.0, 0.03)


func _pisadas(dt: float, moviendo: bool) -> void:
	if not moviendo:
		paso_t = minf(paso_t, 0.06)
		return
	paso_t -= dt
	if paso_t > 0:
		return
	paso_t = 0.3
	pasos_sonados += 1
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		SonidosLateral.pisada(fx.ev, _azar_pasos)


func dash_espera() -> float:
	return 0.85 * run.dash_mul * 0.7


func _dentro_de_tronco() -> bool:
	if terreno == null:
		return false
	var celda: Vector2i = terreno.local_to_map(terreno.to_local(global_position))
	return terreno.get_cell_atlas_coords(celda).x == Terreno.TIPO_TRONCO


func prob_critico() -> float:
	return minf(0.6, run.crit + 0.03 * racha)


func mult_critico() -> float:
	return 2.0 + 0.1 * racha


## Un golpe que acierta suma 1 a la racha (rachaUp).
func racha_sube() -> void:
	if racha >= RACHA_MAX:
		return
	racha += 1
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx == null:
		return
	if racha == 5 or racha == RACHA_MAX:
		var texto: String = "¡Racha máxima! x3" if racha == RACHA_MAX else "¡Racha x5!"
		fx.texto(texto, Color("#ffb21a"), global_position - Vector2(0, 40))
	if racha >= 3 and not run.flags.has("tipRacha"):
		run.flags.append("tipRacha")
		dice.emit("¡Racha! Golpes seguidos sin recibir daño suben tu crítico", 3.2)


func racha_perdida() -> void:
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if racha >= 3 and fx != null:
		fx.texto("Racha perdida", Color("#c9b48c"), global_position - Vector2(0, 46))
	racha = 0


## Escudo de plumas del guacamayo: para el golpe entero y deja 0,6 s de invulnerabilidad.
func _parar_con_plumas(fx: Efectos) -> bool:
	if escudo_plumas <= 0 or not run.has_bird("guacamayo"):
		return false
	escudo_plumas -= 1
	_escudo_regen = 0.0
	inv = 0.6
	if fx != null:
		var en: Vector2 = global_position - Vector2(0, 14)
		# Azul y amarillo: los colores del guacamayo.
		fx.rafaga(12, Color("#2a6ad8"), en, 70.0)
		fx.rafaga(6, Color("#ffc21a"), en, 60.0)
		var texto: String = "Escudo %d" % escudo_plumas if escudo_plumas > 0 else "¡Escudo roto!"
		fx.texto(texto, Color("#8ac8ff"), en - Vector2(0, 20))
		fx.tono(700.0, 0.08, "triangle", 0.04, -300.0)
	return true


func _regenerar_plumas(dt: float) -> void:
	if not run.has_bird("guacamayo") or escudo_plumas >= ESCUDO_PLUMAS:
		return
	_escudo_regen += dt
	if _escudo_regen > ESCUDO_REGEN:
		_escudo_regen = 0.0
		escudo_plumas += 1
		var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
		if fx != null:
			fx.texto(
				"Escudo %d" % escudo_plumas, Color("#8ac8ff"), global_position - Vector2(0, 34)
			)


## Player.heal(): cura con número verde y destellos.
func curar(cantidad: float) -> void:
	var h: float = minf(run.max_hp - run.hp, cantidad)
	run.hp += h
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		if h > 0.0:
			fx.texto(
				"+%d" % GameRng.js_round(h), Player.COLOR_HEAL, global_position - Vector2(0, 34)
			)
		fx.rafaga(10, Player.COLOR_HEAL, global_position - Vector2(0, 12), 50.0)


## Igual que Player.etsa_frame(): de lado o hacia abajo; quieta muestra el primer cuadro.
func animar(se_mueve: bool) -> void:
	var de_lado: bool = absf(facing.x) >= absf(facing.y) * Player.SIDE_RATIO
	var anim: StringName = &"caminar_lado" if de_lado else &"caminar_abajo"
	if not se_mueve and de_lado:
		anim = &"quieto_lado"
	if sprite.animation != anim:
		sprite.play(anim)
	if se_mueve:
		if not sprite.is_playing():
			sprite.play(anim)
	else:
		sprite.pause()
		sprite.frame = 0
	# Voltear alrededor de los pies, como el juego (scale -1), no con flip_h.
	var mirar_izq: bool = de_lado and facing.x < 0.0
	sprite.scale.x = -absf(sprite.scale.x) if mirar_izq else absf(sprite.scale.x)
	# Quieta sube y baja 1 px (Player.bob()).
	sprite.position.y = 1.0 if not se_mueve and floori(_anim * Player.BOB_HZ) % 2 == 1 else 0.0


## Cuadro de Sprites.draw_etsa(): 0 quieta de lado, 1-4 caminando de lado, 5-8 hacia abajo.
func cuadro() -> int:
	if sprite.animation == &"caminar_lado":
		return 1 + sprite.frame
	if sprite.animation == &"caminar_abajo":
		return 5 + sprite.frame
	return 0


## Parpadea mientras es invulnerable y brilla al recibir daño, como en drawPlayerTop().
func _parpadeo() -> void:
	sprite.visible = not (inv > 0.0 and floori(inv * 20) % 2 == 0)
	# modulate multiplica los colores: Color(4, 4, 4) los cuadruplica (Etsa blanca).
	sprite.modulate = Color(4, 4, 4) if rojo > 0.15 else Color.WHITE


## BirdSystem.step(): mantener E sobre una pluma la revive poco a poco.
func _soplar(mantiene: bool, dt: float) -> void:
	soplando = false
	if not mantiene:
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
		dice.emit("No tienes chontaduros. Cosecha en las palmeras de chonta (G)", 2.4)
		return false
	if run.hp >= run.max_hp:
		dice.emit("Ya tienes la vida llena", 1.4)
		return false
	run.cht -= 1
	_comer_cd = Mechanisms.EAT_COOLDOWN
	curar(Mechanisms.EAT_HEAL)
	# "sine" (onda senoidal) = el sonido más suave y limpio.
	Efectos.sonar(self, 660.0, 0.1, "sine", 0.04, 200.0)
	return true


## TopView.draw_player(): cerbatana o Nanki en la mano, collar, corte, Tantar y el brillo
## de la recarga. El cuerpo es el AnimatedSprite2D "Sprite".
func _draw() -> void:
	if not sprite.visible:
		return
	var g := Gfx.new(self)
	g.begin()
	var y: float = sprite.position.y
	var f: int = cuadro()
	var a: float = facing.angle()
	if arma == 0 and f >= 5:
		# Marrón oscuro (madera).
		g.stroke_style = Color("#563822")
		g.line_width = 1.5
		g.line(0, y - 18, cos(a) * 14, y - 18 + sin(a) * 14)
	if arma == 1:
		var ex: float = 8 if _corte > 0 else 0
		g.save()
		g.translate(0, y - 14)
		g.rotate(a)
		# Mango marrón, hoja gris claro, y adornos rojo y azul.
		g.rect(-4 + ex, -1, 18, 2, Color("#7a4a24"))
		g.rect(14 + ex, -2, 4, 4, Color("#d8d0c0"))
		g.rect(-2 + ex, 1, 2, 3, Color("#e8262b"))
		g.rect(1 + ex, 1, 2, 3, Color("#2a74e8"))
		g.restore()
	for k: int in escudo_plumas:
		# Plumas que giran en un óvalo de 12 x 8 px alrededor del pecho.
		var ao: float = _orbita * 0.6 + k * TAU / escudo_plumas
		BirdsDraw.feather_ico(g, Vector2(cos(ao) * 12, y - 12 + sin(ao) * 8), "guacamayo", ao)
	if run.has_amulet():
		var atras: bool = facing.y < 0 and absf(facing.x) < absf(facing.y) * Player.SIDE_RATIO
		Sprites.draw_worn_collar(g, Vector2(0, y), f, sprite.scale.x < 0, atras)
	if _corte > 0.0:
		# rgba(rojo, verde, azul de 0 a 255, alfa de 0 a 1): crema que se desvanece.
		g.stroke_style = Gfx.rgba(255, 240, 200, _corte * 6)
		g.line_width = 2
		g.stroke_arc(0, y - 12, 22, _corte_angulo - 1, _corte_angulo + 1)
	if escudo:
		g.save()
		g.translate(facing.x * 9, y - 12 + facing.y * 7)
		g.rotate(a)
		# Óvalo marrón con rayas rojo oscuro (#b5201c) y negro (#111111).
		g.fill_style = Color("#5a3418")
		g.ell(0, 0, 3, 9)
		for i: int in range(-6, 7, 3):
			g.rect(-1, i, 2, 1, Color("#b5201c") if (i / 3) % 2 != 0 else Color("#111111"))
		g.restore()
	if recarga_manual and recarga_brillo > 0:
		g.save()
		# global_alpha = transparencia (0 a 1) del brillo, que se apaga en 0,28 s.
		g.global_alpha = clampf(recarga_brillo / 0.28, 0, 1)
		g.stroke_style = TopView.C_GOLD
		g.line_width = 1
		g.stroke_ellipse(0, y - 12, 10, 16)
		g.restore()
