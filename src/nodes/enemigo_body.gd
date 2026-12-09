class_name EnemigoBody
extends CharacterBody2D
## Enemigo como nodo de Godot (fase 2 de la versión con nodos): sombra, murciélago o
## espinero. Persigue a Etsa con la conducta de EnemyAI, choca con las paredes con su
## CollisionShape2D (el murciélago vuela por encima) y recibe dardos y golpes de Nanki en
## su Area2D "Herida". Se dibuja con ActorsDraw.enemy(), igual que en el juego actual.

signal murio(enemigo: EnemigoBody)

## "sombra", "murci", "espinero" o "lazo" (cuida las plumas).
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

@onready var herida: Area2D = $Herida
@onready var dibujo: Node2D = $Dibujo


func _ready() -> void:
	add_to_group("enemigos")
	if datos == null:
		datos = Enemy.make(tipo, position, etapa, reg, rng)
	tipo = datos.kind
	var cuerpo := CircleShape2D.new()
	cuerpo.radius = minf(6.0, datos.r * 0.7)
	($Colision as CollisionShape2D).shape = cuerpo
	var zona := CircleShape2D.new()
	zona.radius = datos.r + 3.0
	var forma: CollisionShape2D = $Herida/Forma
	forma.shape = zona
	forma.position = datos.hit_point() - datos.pos
	collision_layer = 0 if vuela() else Capas.ENEMIGOS
	collision_mask = 0 if vuela() else Capas.PAREDES | Capas.CAIDA


func vuela() -> bool:
	return datos.kind == "murci" or datos.kind == "lazo"


func _physics_process(dt: float) -> void:
	var e: Enemy = datos
	e.t += dt
	e.flash -= dt
	e.cd -= dt
	e.hc -= dt
	var etsa: EtsaBody = get_tree().get_first_node_in_group("etsa") as EtsaBody
	var mv: Vector2 = Vector2.ZERO
	var dmg: float = 10.0
	var d: float = INF
	if etsa != null:
		var delta: Vector2 = etsa.global_position - global_position
		d = maxf(delta.length(), 1.0)
		var u: Vector2 = delta / d
		if e.stun > 0:
			e.stun -= dt
		elif e.kind == "sombra":
			mv = u * e.spd if d < EnemyAI.SHADOW_RANGE else Vector2.ZERO
		elif e.kind == "murci":
			dmg = 8.0
			mv = _murcielago(d, u)
		elif e.kind == "lazo":
			dmg = 8.0
			mv = _lazo(d, u, etsa.soplando)
		elif e.kind == "espinero":
			_espinero(d, delta, etsa)
	_mover(mv, dt)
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


func _mover(mv: Vector2, dt: float) -> void:
	velocity = mv + datos.knock
	if vuela():
		var p: Vector2 = position + velocity * dt
		position = Vector2(
			clampf(p.x, limites.position.x, limites.end.x),
			clampf(p.y, limites.position.y, limites.end.y)
		)
	else:
		move_and_slide()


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
			var a0: float = atan2(
				etsa.global_position.y - 10.0 - (global_position.y - 8.0), delta.x
			)
			var dano: float = EnemyAI.THORN_DAMAGE * (EnemyAI.REG_DAMAGE_MULT if reg != 0 else 1.0)
			for i: int in n:
				var a: float = a0 + (i - (n - 1) / 2.0) * EnemyAI.THORN_SPREAD
				var espina: Proyectil = Proyectil.espina(
					global_position - Vector2(0, 8), Vector2.from_angle(a), dano, terreno
				)
				(proyectiles if proyectiles != null else get_parent()).add_child(espina)
			e.st = ""
			e.cd = rng.randf_range(2.0, 2.8)
	elif d < EnemyAI.THORN_RANGE and e.cd <= 0:
		e.st = "w"
		e.t = 0.0


## Combat.hit_enemy() sin aves ni estados: daño (crítico x2 según run.crit), destello y
## empujón. Devuelve el daño hecho.
func recibir_golpe(base: float, empujon: Vector2) -> int:
	var e: Enemy = datos
	if e.dead:
		return 0
	var crit: bool = run != null and rng.randf() < run.crit
	var mult: float = (run.dmg if run != null else 1.0) * (Combat.CRIT_MULT if crit else 1.0)
	var dmg: int = maxi(1, GameRng.js_round(base * mult))
	e.hp -= dmg
	e.flash = Combat.ENEMY_FLASH
	e.knock += empujon * (Combat.KNOCK_MULT.get(e.kind, 1.0) as float)
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null:
		var color: Color = Combat.COLOR_GOLD if crit else Combat.COLOR_HIT
		fx.texto(str(dmg) + ("!" if crit else ""), color, global_position - Vector2(0, 18))
		var sangre: Color = Color("#5a8a3a") if e.kind == "espinero" else Color("#3a2050")
		fx.rafaga(4, sangre, global_position - Vector2(0, 6), 60.0)
		if crit:
			fx.sacudir(2.0)
	if e.hp <= 0:
		e.dead = true
		murio.emit(self)
		queue_free()
	return dmg


## EnemyAI._lazo(): ronda su pluma y persigue a Etsa si se acerca (más lejos si sopla).
func _lazo(d: float, u: Vector2, soplando: bool) -> Vector2:
	var e: Enemy = datos
	var ta: float = e.t * (1.1 + e.ph * 0.25)
	var meta := Vector2(e.anchor.x + sin(ta) * 26.0, e.anchor.y + sin(ta * 2.0) * 12.0)
	var cerca: bool = d < EnemyAI.LAZO_NEAR or (soplando and d < EnemyAI.LAZO_BLOW_NEAR)
	if e.st != "c" and e.cd <= 0 and cerca:
		e.st = "c"
	if e.st == "c":
		if d > EnemyAI.LAZO_GIVE_UP or global_position.distance_to(e.anchor) > EnemyAI.LAZO_LEASH:
			e.st = ""
			e.cd = EnemyAI.LAZO_COOLDOWN
		return u * e.spd * EnemyAI.LAZO_CHASE_MULT
	return (meta - global_position) * 3.0
