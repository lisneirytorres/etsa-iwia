class_name ActorsDraw
extends RefCounted
## Dibujo de enemigos, personajes y palmeras de la vista desde arriba (drawEnt L2623,
## personajes de drawTop L2985, drawJaula L2898, drawPalm L970). Coordenadas de pantalla.

const C_SHADOW: Color = Color(0, 0, 0, 0.3)
const C_GOLD: Color = Color("#ffd21a")


## drawEnt(): el enemigo es un sprite (EnemigoArte, PNG en assets/personajes/enemigos/);
## el aura de élite, la lengua del mini jefe, las barras y las marcas siguen en el código.
static func enemy(g: Gfx, e: Enemy, at: Vector2, t: float) -> void:
	var x: float = Gfx.r0(at.x)
	var y: float = Gfx.r0(at.y)
	if e.elite:
		g.fill_style = Gfx.rgba(170, 80, 255, 0.35)
		g.ell(x, y - 8, e.r + 5, e.r + 4)
	EnemigoArte.dibujar(g, e, Vector2(x, y), t, e.flash > 0)
	if e.kind == "jaguar" and e.st == "tongue":
		lengua(g, x, y, e)
	_enemy_bars(g, e, x, y, t)


## Lengua del mini jefe: sale 14 px delante de él y llega hasta e.tongue px.
static func lengua(g: Gfx, x: float, y: float, e: Enemy) -> void:
	var x0: float = x + e.aim.x * 14
	var y0: float = y - 10 + e.aim.y * 6
	var fin := Vector2(x0, y0) + e.aim * e.tongue
	g.stroke_style = Color("#e85a8a")
	g.line_width = 2
	g.line(x0, y0, fin.x, fin.y)
	g.rect(roundf(fin.x) - 2, roundf(fin.y) - 2, 4, 4, Color("#ff8ab0"))


static func _enemy_bars(g: Gfx, e: Enemy, x: float, y: float, t: float) -> void:
	var hy: float = y - (24 if e.kind in ["murci", "guardian", "jaguar"] else 18)
	if e.hp < e.max_hp and e.kind != "jaguar":
		g.rect(x - 7, hy, 14, 2, Color("#200808"))
		g.rect(x - 7, hy, 14 * clampf(e.hp / e.max_hp, 0, 1), 2, Color("#e84a4a"))
	var ix: float = x - 6
	if e.poison_t > 0:
		g.rect(ix, hy - 4, 2, 2, Color("#8cff5a"))
		ix += 3
	if e.bleed_t > 0:
		g.rect(ix, hy - 4, 2, 2, Color("#ff5050"))
		ix += 3
	if e.burn_t > 0:
		g.rect(ix, hy - 4, 2, 2, Color("#ffa030"))
		ix += 3
	if e.mark > 0:
		g.rect(ix, hy - 4, 2, 2, Color("#ff5a12"))
	if e.stun > 0:
		for i: int in 3:
			var a: float = t * 6 + i * 2.1
			g.rect(x + cos(a) * 6, hy - 2 + sin(a) * 2, 1, 1, C_GOLD)


static func npc(g: Gfx, n: Dictionary, at: Vector2, t: float, chest_seen: bool) -> void:
	var nx: float = at.x
	var ny: float = at.y
	var k: String = n["k"]
	var done: bool = n["done"]
	if k == "paloma":
		Sprites.dove_big(g, Vector2(nx, ny - 16), t, true, true)
	elif k == "garza":
		BirdsDraw.bird(g, Vector2(nx, ny - 8), "garza", 0, true, 1)
	elif k == "palanca":
		SceneryArt.draw(g, SceneryArt.PALANCA, "activada" if done else "apagada", at)
	elif k == "cofre":
		if not chest_seen:
			return
		if not done:
			# Brillo dorado que late entre 10 % y 30 % de opacidad.
			g.fill_style = Gfx.rgba(255, 230, 140, 0.2 + sin(t * 4) * 0.1)
			g.ell(nx, ny - 4, 12, 8)
		SceneryArt.draw(g, SceneryArt.COFRE, "abierto" if done else "cerrado", at)
		return
	elif k == "jaula":
		cage(g, nx, ny, done, t)
	else:
		SceneryArt.draw(g, SceneryArt.ALTAR, "quieto", at)
		g.fill_style = Gfx.rgba(90, 232, 208, 0.25 + sin(t * 2) * 0.1)
		g.ell(nx, ny - 26, 6, 8)
	if not done:
		g.tx("!", nx, ny - 40 + sin(t * 5) * 2, C_GOLD, 9, 1)


## drawJaula().
static func cage(g: Gfx, x: float, y: float, done: bool, t: float) -> void:
	g.fill_style = C_SHADOW
	g.ell(x, y, 10, 3)
	if not done:
		BirdsDraw.bird(g, Vector2(x, y - 9), "perico", t * 3, false, 1)
	SceneryArt.draw(g, SceneryArt.JAULA_PERICO, "rota" if done else "cerrada", Vector2(x, y))


## drawPalm(): (x, y) es el centro de las hojas, 8 px sobre el pie de la palmera.
static func palm(g: Gfx, x: float, y: float, fruit: bool, reg: int) -> void:
	var anim: String = ("alta" if reg == 1 else "baja") + ("_fruto" if fruit else "")
	SceneryArt.draw(g, SceneryArt.PALMERA, anim, Vector2(x, y + 8))


## Nanki de Etsa tomada en `at`, girada `a` y adelantada `ex` px al dar el corte.
static func nanki(g: Gfx, at: Vector2, a: float, ex: float, lateral: bool) -> void:
	g.save()
	g.translate(at.x, at.y)
	g.rotate(a)
	SceneryArt.draw(g, SceneryArt.NANKI, "lateral" if lateral else "arriba", Vector2(ex, 0))
	g.restore()


## Escudo de Etsa con el centro en `at`, girado `a`.
static func escudo(g: Gfx, at: Vector2, a: float) -> void:
	g.save()
	g.translate(at.x, at.y)
	g.rotate(a)
	SceneryArt.draw(g, SceneryArt.ESCUDO, "quieto", Vector2.ZERO)
	g.restore()


## Tronco o canoa del río de alto h con el centro del borde de arriba en (x, y): las
## piezas de rio.tscn apiladas (la sombra la pone quien llama).
static func river_log(g: Gfx, x: float, y: float, h: float, canoa: bool) -> void:
	var ox: float = x + (PixelSpriteBuilder.look(SceneryArt.RIO)["offset"] as Vector2).x
	if canoa:
		_pieza(g, "canoa_proa", ox, y, INF)
		_pieza(g, "canoa_cuerpo", ox, y + 7, h - 14)
		_pieza(g, "canoa_popa", ox, y + h - 7, INF)
		# El banco va encima de todo, en la mitad (redondeada como un rectángulo).
		_pieza(g, "canoa_banco", ox, roundf(y + h / 2), INF)
	else:
		_pieza(g, "tronco_punta", ox, y, INF)
		_pieza(g, "tronco_cuerpo", ox, y + 5, h - 7)
		_pieza(g, "tronco_fin", ox, y + h - 2, INF)


## Una pieza en (x, y); con `largo` finito se repite hacia abajo hasta cubrir ese largo.
static func _pieza(g: Gfx, anim: String, x: float, y: float, largo: float) -> void:
	var img: Image = SceneryArt.frame(SceneryArt.RIO, anim, 0.0)
	var w: float = img.get_width()
	var alto: float = img.get_height()
	if largo == INF:
		g.image_part(img, Rect2(0, 0, w, alto), Rect2(x, y, w, alto), Color.WHITE)
		return
	var hecho: float = 0.0
	while hecho < largo:
		var filas: float = minf(alto, largo - hecho)
		g.image_part(img, Rect2(0, 0, w, filas), Rect2(x, y + hecho, w, filas), Color.WHITE)
		hecho += filas
