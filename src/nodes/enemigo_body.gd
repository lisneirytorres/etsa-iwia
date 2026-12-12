class_name EnemigoBody
extends CharacterBody2D
## Enemigo como nodo de Godot (fase 2 de la versión con nodos): sombra, murciélago o
## espinero. Persigue a Etsa con la conducta de EnemyAI, choca con las paredes con su
## CollisionShape2D (el murciélago vuela por encima) y recibe dardos y golpes de Nanki en
## su Area2D "Herida". Se dibuja con ActorsDraw.enemy() (sprite de assets/personajes/enemigos/).

signal murio(enemigo: EnemigoBody)

## "sombra", "murci", "espinero", "guardian", "jaguar" (Emboscado de corteza) o "lazo".
@export var tipo: String = "sombra"

## Datos del juego actual (vida, velocidad, temporizadores, estado de la conducta).
var datos: Enemy
var run: RunState
var reg: int = 0
var etapa: int = 0
## Rectángulo donde puede volar el murciélago (el mapa menos un margen).
var limites: Rect2 = Rect2(-INF, -INF, INF, INF)
## Dónde se agregan las espinas del espinero (el nivel lo indica; si no, el padre).
var proyectiles: Node
var terreno: TileMapLayer
var rng: GameRng = GameRng.new()
## Nivel genérico (Nivel): decide si el espinero dispara (nlShoot), rompe árboles y busca
## lugares libres. null en la 4.1 antigua.
var nivel: Node

@onready var herida: Area2D = $Herida
@onready var dibujo: Node2D = $Dibujo


func _ready() -> void:
	add_to_group("enemigos")
	if datos == null:
		datos = Enemy.make(tipo, position, etapa, reg, rng)
	tipo = datos.kind
	var cuerpo := CircleShape2D.new()
	# 0.7: el cuerpo que choca es más chico que el dibujo (como mucho 6 px de radio).
	cuerpo.radius = minf(6.0, datos.r * 0.7)
	($Colision as CollisionShape2D).shape = cuerpo
	var zona := CircleShape2D.new()
	# +3: la zona donde recibe golpes es 3 px más grande que el enemigo.
	zona.radius = datos.r + 3.0
	var forma: CollisionShape2D = $Herida/Forma
	forma.shape = zona
	forma.position = datos.hit_point() - datos.pos
	collision_layer = 0 if vuela() else Capas.ENEMIGOS
	collision_mask = 0 if vuela() else Capas.PAREDES | Capas.CAIDA | Capas.TRONCOS


func vuela() -> bool:
	return datos.kind == "murci" or datos.kind == "lazo"


func _physics_process(dt: float) -> void:
	var e: Enemy = datos
	e.t += dt
	e.flash -= dt
	e.cd -= dt
	e.hc -= dt
	e.mark -= dt
	if run != null:
		_danos_en_el_tiempo(dt)
	if e.dead:
		return
	var etsa: EtsaBody = get_tree().get_first_node_in_group("etsa") as EtsaBody
	var mv: Vector2 = Vector2.ZERO
	var dmg: float = Personajes.enemigo(e.kind, "dano")
	var d: float = INF
	if etsa != null:
		var delta: Vector2 = etsa.global_position - global_position
		d = maxf(delta.length(), 1.0)
		var u: Vector2 = delta / d
		e.face_left = delta.x < 0
		if e.stun > 0:
			e.stun -= dt
		elif e.kind == "sombra":
			mv = u * e.spd if d < EnemyAI.SHADOW_RANGE else Vector2.ZERO
		elif e.kind == "murci":
			mv = _murcielago(d, u)
		elif e.kind == "lazo":
			mv = _lazo(d, u, etsa.soplando)
		elif e.kind == "espinero":
			_espinero(d, delta, etsa)
		elif e.kind == "guardian":
			dmg = Personajes.enemigo(e.kind, "dano_carga" if e.st == "c" else "dano")
			mv = _guardian(d, u)
		elif e.kind == "jaguar":
			dmg = Personajes.enemigo(e.kind, "dano_embestida" if e.st == "lunge" else "dano")
			mv = _corteza(d, u, etsa)
		# Hoacín: los enemigos a menos de 70 px de Etsa van al 60 %.
		if run != null and run.has_bird("hoacin") and d < 70:
			mv *= 0.6
	var choco: bool = _mover(mv, dt)
	if choco and e.st == "lunge":
		_choque_de_embestida()
	elif choco and e.st == "c":
		e.st = "r"
		e.t = 0.0
	# Empujón: pow(0.002, dt) deja solo el 0,2 % por segundo, así se frena muy rápido.
	e.knock *= pow(EnemyAI.KNOCK_DECAY, dt)
	e.pos = global_position
	var contacto: bool = d < e.r + EnemyAI.CONTACT_PAD and e.hc <= 0 and e.stun <= 0
	if contacto and e.kind != "espinero":
		var cantidad: float = dmg * (EnemyAI.REG_DAMAGE_MULT if reg != 0 else 1.0)
		e.hc = (
			EnemyAI.HIT_WAIT_HURT
			if etsa.recibir_dano(cantidad, global_position)
			else EnemyAI.HIT_WAIT_MISS
		)
	dibujo.queue_redraw()


## Guardián (edits51 updEnt): se acerca; a menos de 80 px avisa 0,8 s, embiste 0,45 s a
## 170 px/s y queda expuesto 0,9 s (recibe x1,5).
func _guardian(d: float, u: Vector2) -> Vector2:
	var e: Enemy = datos
	match e.st:
		"w":
			if e.t > 0.8:
				e.st = "c"
				e.t = 0.0
				var fx0: Efectos = Efectos.de(self)
				if fx0 != null:
					fx0.golpe_sordo(0.05)
			return Vector2.ZERO
		"c":
			if e.t > 0.45:
				e.st = "r"
				e.t = 0.0
			return e.aim * 170.0
		"r":
			if e.t > 0.9:
				e.st = ""
			return Vector2.ZERO
	var mv: Vector2 = u * e.spd if d < 170 else Vector2.ZERO
	if d < 80 and e.cd <= 0:
		e.st = "w"
		e.t = 0.0
		e.aim = u
		e.cd = 3.0
		var fx: Efectos = Efectos.de(self)
		if fx != null:
			fx.aviso_linea(global_position, u.angle(), 80.0, 0.8)
	return mv


## Emboscado de corteza (mini jefe; por dentro "jaguar"): acecha en círculo a 80 px y
## elige lengua, embestida, abanico de espinas o camuflaje. Con menos de media vida
## avisa más rápido y repite el abanico.
func _corteza(d: float, u: Vector2, etsa: EtsaBody) -> Vector2:
	var e: Enemy = datos
	var fase2: bool = e.hp < e.max_hp / 2
	var fx: Efectos = Efectos.de(self)
	match e.st:
		"", "stalk":
			e.st = "stalk"
			var lado: float = 1.0 if sin(e.t * 0.7) > 0 else -1.0
			# Gira alrededor de Etsa (perpendicular a u) y se acerca o aleja hasta 80 px.
			var mv := Vector2(-u.y * lado * e.spd, u.x * lado * e.spd) + u * (d - 80) * 1.2
			if e.cd <= 0:
				_corteza_elige(u, fase2, fx)
			return mv
		"camo":
			var hacia: Vector2 = e.camo_to - global_position
			var qd: float = maxf(hacia.length(), 1.0)
			if qd < 8 or e.t > 1.7:
				_aviso_embestida(u, 0.2, fx)
				return Vector2.ZERO
			return hacia / qd * 150.0
		"tw":
			if e.t > (0.5 if fase2 else 0.65):
				e.st = "tongue"
				e.t = 0.0
				e.tongue = 0.0
				Efectos.sonar(self, 500.0, 0.15, "square", 0.03, -300.0)
		"tongue":
			_lengua(etsa)
		"lw":
			if e.t > (0.55 if fase2 else 0.75):
				e.st = "lunge"
				e.t = 0.0
				Efectos.sonar(self, 90.0, 0.4, "sawtooth", 0.06, -30.0)
		"lunge":
			if e.t > 0.5:
				e.st = "rec"
				e.t = 0.0
			return e.aim * 250.0
		"bw":
			if e.t > 0.8:
				_abanico(fase2, fx)
		"rec":
			if e.t > 0.6:
				e.st = "stalk"
				e.cd = rng.randf_range(0.9, 1.3) if fase2 else rng.randf_range(1.4, 2.0)
	return Vector2.ZERO


func _corteza_elige(u: Vector2, fase2: bool, fx: Efectos) -> void:
	var e: Enemy = datos
	var r: float = rng.randf()
	e.t = 0.0
	if r < 0.28:
		e.st = "tw"
		e.aim = u
		if fx != null:
			fx.aviso_linea(
				global_position - Vector2(0, 4), u.angle(), 120.0, 0.5 if fase2 else 0.65
			)
		Efectos.sonar(self, 320.0, 0.4, "triangle", 0.03, 400.0)
	elif r < 0.55:
		e.st = "lw"
		e.aim = u
		if fx != null:
			fx.aviso_linea(global_position, u.angle(), 160.0, 0.55 if fase2 else 0.75)
			fx.ruido(0.6, 300.0, 1.0, 0.06)
	elif r < 0.8:
		e.st = "bw"
		if fx != null:
			fx.aviso(global_position, 46.0, 0.8)
		Efectos.sonar(self, 200.0, 0.7, "sawtooth", 0.03, 300.0)
	else:
		e.st = "camo"
		e.camo_to = global_position
		if nivel != null:
			var lugar: Variant = nivel.call("lugar_libre", Rect2i(4, 8, 19, 7), -1, 100.0)
			if lugar != null:
				e.camo_to = lugar
		if fx != null:
			fx.ruido(0.5, 900.0, 0.6, 0.03)
			fx.texto("¡Se camufla!", Color("#c8e8a0"), global_position - Vector2(0, 30))


func _aviso_embestida(u: Vector2, t0: float, fx: Efectos) -> void:
	var e: Enemy = datos
	e.st = "lw"
	e.t = t0
	e.aim = u
	if fx != null:
		fx.aviso_linea(global_position, u.angle(), 160.0, 0.55)
		fx.ruido(0.6, 300.0, 1.0, 0.06)


## Lengua: sale en 0,15 s hasta 120 px (o hasta una pared), hiere 16 y vuelve.
func _lengua(etsa: EtsaBody) -> void:
	var e: Enemy = datos
	var k: float = e.t / 0.15 if e.t < 0.15 else maxf(0.0, 1.0 - (e.t - 0.2) / 0.15)
	var x0: Vector2 = global_position + Vector2(e.aim.x * 14, -10 + e.aim.y * 6)
	var largo: float = 0.0
	while largo < 120 * k and not Proyectil.es_pared(terreno, x0 + e.aim * largo + Vector2(0, 8)):
		largo += 4
	e.tongue = largo
	if e.hc <= 0 and etsa != null:
		var q: float = 0.0
		while q <= largo:
			var punta: Vector2 = x0 + e.aim * q
			if punta.distance_to(etsa.global_position - Vector2(0, 8)) < 8:
				if etsa.recibir_dano(Personajes.enemigo("jaguar", "dano_lengua"), global_position):
					var fx: Efectos = Efectos.de(self)
					if fx != null:
						fx.texto(
							"¡Lengua!", Color("#ff8ab0"), etsa.global_position - Vector2(0, 40)
						)
				e.hc = 0.6
				break
			q += 4
	if e.t > 0.4:
		e.st = "rec"
		e.t = 0.0
		e.tongue = 0.0


## Abanico de 9 espinas (12 con menos de media vida, dos veces seguidas).
func _abanico(fase2: bool, fx: Efectos) -> void:
	var e: Enemy = datos
	var n: int = 12 if fase2 else 9
	for i: int in n:
		var a: float = i * TAU / n + e.t
		var espina: Proyectil = Proyectil.espina(
			global_position - Vector2(0, 8), Vector2.from_angle(a), 12.0, terreno
		)
		espina.vel = Vector2.from_angle(a) * 85.0
		espina.vida = 2.4
		(proyectiles if proyectiles != null else get_parent()).add_child(espina)
	if fase2 and e.ph == 0:
		e.ph = 1
		e.t = 0.45
	else:
		e.ph = 0
		e.st = "rec"
		e.t = 0.0
	if fx != null:
		fx.sacudir(4.0)
		fx.ruido(0.3, 500.0, 1.0, 0.05)


## La embestida choca: queda aturdido 1 s y rompe los árboles de enfrente.
func _choque_de_embestida() -> void:
	var e: Enemy = datos
	e.st = "rec"
	e.t = -0.6
	e.stun = 1.0
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.sacudir(6.0)
		fx.golpe_sordo(0.08)
		fx.texto("¡Aturdido!", Color("#ffd21a"), global_position - Vector2(0, 24))
	if nivel != null:
		nivel.call("romper_arbol", global_position + e.aim * 14)


## Devuelve true si chocó con una pared (moveE de edits51).
func _mover(mv: Vector2, dt: float) -> bool:
	velocity = mv + datos.knock
	if vuela():
		var p: Vector2 = position + velocity * dt
		position = Vector2(
			clampf(p.x, limites.position.x, limites.end.x),
			clampf(p.y, limites.position.y, limites.end.y)
		)
		return false
	move_and_slide()
	return get_slide_collision_count() > 0


## EnemyAI._bat(): zigzag hacia Etsa y, cerca, carga y se lanza en picada.
func _murcielago(d: float, u: Vector2) -> Vector2:
	var e: Enemy = datos
	if e.st == "w":
		if e.t > EnemyAI.BAT_WINDUP:
			e.st = "s"
			e.t = 0.0
		return Vector2.ZERO
	if e.st == "s":
		if e.t > EnemyAI.BAT_DIVE_TIME:
			e.st = ""
			e.t = 0.0
			e.cd = rng.randf_range(1.6, 2.6)
		return e.aim * EnemyAI.BAT_DIVE_SPEED
	var mv: Vector2 = Vector2.ZERO
	if d < EnemyAI.BAT_RANGE:
		# Zigzag: sin(t * 4) oscila entre -1 y 1 y se suma de lado (perpendicular a u).
		var wv: float = sin(e.t * 4.0) * EnemyAI.BAT_WEAVE
		mv = Vector2(u.x * e.spd - u.y * wv, u.y * e.spd + u.x * wv)
	if d < EnemyAI.BAT_DIVE_RANGE and e.cd <= 0:
		e.st = "w"
		e.t = 0.0
		e.aim = u
	return mv


## EnemyAI._thornbush(): carga y dispara 1 espina (3 en la región alta).
func _espinero(d: float, delta: Vector2, etsa: EtsaBody) -> void:
	var e: Enemy = datos
	if e.st == "w":
		if e.t > EnemyAI.THORN_WINDUP:
			var n: int = 3 if reg != 0 else 1
			# Ángulo en radianes hacia el pecho de Etsa (10 px arriba) desde la boca (8 px arriba).
			var a0: float = atan2(
				etsa.global_position.y - 10.0 - (global_position.y - 8.0), delta.x
			)
			var dano: float = EnemyAI.THORN_DAMAGE * (EnemyAI.REG_DAMAGE_MULT if reg != 0 else 1.0)
			for i: int in n:
				var a: float = a0 + (i - (n - 1) / 2.0) * EnemyAI.THORN_SPREAD
				var espina: Proyectil = Proyectil.espina(
					global_position - Vector2(0, 8), Vector2.from_angle(a), dano, terreno
				)
				espina.pasa_tierra = _disparo() == 2
				(proyectiles if proyectiles != null else get_parent()).add_child(espina)
			e.st = ""
			e.cd = rng.randf_range(2.0, 2.8)
			# Sonido: 500 Hz (más alto = más agudo), 0,08 s, onda cuadrada, volumen 0,02,
			# y baja 200 Hz mientras suena.
			Efectos.sonar(self, 500.0, 0.08, "square", 0.02, -200.0)
	elif d < EnemyAI.THORN_RANGE and e.cd <= 0 and _disparo() > 0:
		e.st = "w"
		e.t = 0.0


## nlShoot(): 0 no dispara, 1 normal, 2 por encima del muro de tierra (meganivel).
func _disparo() -> int:
	if nivel == null:
		return 1
	return nivel.call("puede_disparar", datos) as int


## Combat.hit_enemy(): daño (crítico x2 según run.crit, marca), destello, empujón,
## número flotante, sonido, veneno y quemadura con dardos ("d"), sangrado con el
## Nanki ("n"). Devuelve el daño hecho.
func recibir_golpe(
	base: float, empujon: Vector2, fuente: String = "d", _veneno: bool = false
) -> int:
	var e: Enemy = datos
	if e.dead:
		return 0
	var marca: bool = e.mark > 0
	var crit_extra: float = Combat.MARK_CRIT_BONUS if marca else 0.0
	var etsa: EtsaBody = null
	if is_inside_tree():
		etsa = get_tree().get_first_node_in_group("etsa") as EtsaBody
	var prob: float = run.crit if run != null else 0.0
	var crit_mult: float = Combat.CRIT_MULT
	if etsa != null and run != null:
		prob = etsa.prob_critico()
		crit_mult = etsa.mult_critico()
		if fuente == "d" or fuente == "n":
			etsa.racha_sube()
	var crit: bool = run != null and rng.randf() < prob + crit_extra
	var mult: float = (run.dmg if run != null else 1.0) * (crit_mult if crit else 1.0)
	mult *= Combat.MARK_DAMAGE_MULT if marca else 1.0
	# El guardián expuesto (tras embestir) recibe x1,5.
	mult *= 1.5 if e.kind == "guardian" and e.st == "r" else 1.0
	var dmg: int = maxi(1, GameRng.js_round(base * mult))
	e.hp -= dmg
	e.flash = Combat.ENEMY_FLASH
	e.knock += empujon * (Combat.KNOCK_MULT.get(e.kind, 1.0) as float)
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		var color: Color = Combat.COLOR_GOLD if crit else Combat.COLOR_HIT
		fx.texto(str(dmg) + ("!" if crit else ""), color, global_position - Vector2(0, 18))
		if crit:
			fx.ev.hit_stop(GameClock.HIT_STOP_CRIT)
			fx.sacudir(2.0)
			# Tono de crítico: 1200 Hz, 0,08 s, onda cuadrada, volumen 0,02 y sube 400 Hz.
			fx.tono(1200.0, 0.08, "square", 0.02, 400.0)
		if fuente == "n":
			fx.ev.hit_stop(GameClock.HIT_STOP_NANKI)
		# Sangre: verde (#5a8a3a, hex "#rrggbb") si es espinero; si no, morado oscuro.
		var sangre: Color = Color("#5a8a3a") if e.kind == "espinero" else Color("#3a2050")
		fx.rafaga(4, sangre, global_position - Vector2(0, 6), 60.0)
		fx.tono(rng.randf_range(260.0, 340.0), 0.05, "square", 0.018, -120.0)
	if run != null and fuente == "d":
		e.poison_t = Combat.POISON_SECONDS if run.poison > 0 else e.poison_t
		e.burn_t = Combat.BURN_SECONDS if run.burn > 0 else e.burn_t
	if run != null and fuente == "n":
		e.bleed_t = Combat.BLEED_SECONDS if run.bleed > 0 else e.bleed_t
	if e.hp <= 0:
		morir()
	return dmg


## Combat.kill(): experiencia, nubes de humo y ruido.
func morir() -> void:
	var e: Enemy = datos
	if e.dead:
		return
	e.dead = true
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if run != null:
		run.kills += 1
	if fx != null:
		var xp: float = (
			(Combat.EXP_BY_KIND.get(e.kind, 0) as int) * (Combat.ELITE_EXP_MULT if e.elite else 1.0)
		)
		fx.ev.emit_event("exp", [GameRng.js_round(xp)])
		fx.rafaga(14, Color("#1a1024"), global_position - Vector2(0, 6), 90.0)
		fx.rafaga(6, Color("#8a5ad0"), global_position - Vector2(0, 6), 120.0)
		# Ruido de la muerte: 0,2 s, 400 Hz, filtro q 2 y volumen 0,04.
		fx.ruido(0.2, 400.0, 2.0, 0.04)
	murio.emit(self)
	queue_free()


## Combat.step_dot(): veneno, sangrado y quemadura cada 0,5 s.
func _danos_en_el_tiempo(dt: float) -> void:
	var e: Enemy = datos
	if e.poison_t <= 0 and e.bleed_t <= 0 and e.burn_t <= 0:
		return
	e.dot += dt
	if e.dot >= Combat.DOT_EVERY:
		e.dot = 0.0
		if e.poison_t > 0:
			_dano_lento(1.5 + 1.5 * run.poison, Combat.COLOR_POISON)
		if e.bleed_t > 0:
			_dano_lento(4.0, Combat.COLOR_BLEED)
		if e.burn_t > 0:
			_dano_lento(4.0, Combat.COLOR_BURN)
	e.poison_t -= dt
	e.bleed_t -= dt
	e.burn_t -= dt


func _dano_lento(d: float, color: Color) -> void:
	if datos.dead:
		return
	datos.hp -= d
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.texto(str(GameRng.js_round(d)), color, global_position - Vector2(0, 14))
	if datos.hp <= 0:
		morir()


## EnemyAI._lazo(): ronda su pluma y persigue a Etsa si se acerca (más lejos si sopla).
func _lazo(d: float, u: Vector2, soplando: bool) -> Vector2:
	var e: Enemy = datos
	var ta: float = e.t * (1.1 + e.ph * 0.25)
	# Ronda su pluma en un ocho: 26 px a los lados y 12 px arriba y abajo.
	var meta := Vector2(e.anchor.x + sin(ta) * 26.0, e.anchor.y + sin(ta * 2.0) * 12.0)
	var cerca: bool = d < EnemyAI.LAZO_NEAR or (soplando and d < EnemyAI.LAZO_BLOW_NEAR)
	if e.st != "c" and e.cd <= 0 and cerca:
		e.st = "c"
	if e.st == "c":
		if d > EnemyAI.LAZO_GIVE_UP or global_position.distance_to(e.anchor) > EnemyAI.LAZO_LEASH:
			e.st = ""
			e.cd = EnemyAI.LAZO_COOLDOWN
		return u * e.spd * EnemyAI.LAZO_CHASE_MULT
	# * 3.0: va hacia su punto de ronda más rápido cuanto más lejos esté.
	return (meta - global_position) * 3.0
