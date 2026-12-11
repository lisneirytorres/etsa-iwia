class_name ActorsDraw
extends RefCounted
## Dibujo de enemigos, personajes y palmeras de la vista desde arriba (drawEnt L2623,
## personajes de drawTop L2985, drawJaula L2898, drawPalm L970). Coordenadas de pantalla.

const C_SHADOW: Color = Color(0, 0, 0, 0.3)
const C_GOLD: Color = Color("#ffd21a")


## drawEnt().
static func enemy(g: Gfx, e: Enemy, at: Vector2, t: float) -> void:
	var x: float = Gfx.r0(at.x)
	var y: float = Gfx.r0(at.y)
	var white: bool = e.flash > 0
	g.fill_style = C_SHADOW
	g.ell(x, y, e.r + 1, 2)
	if e.elite:
		g.fill_style = Gfx.rgba(170, 80, 255, 0.35)
		g.ell(x, y - 8, e.r + 5, e.r + 4)
	match e.kind:
		"sombra", "lazo":
			var c: Color = Color.WHITE if white else Color("#1a1024")
			g.rect(x - 5, y - 13, 10, 9, c)
			g.rect(x - 6, y - 10, 12, 6, c)
			for i: int in 3:
				g.rect(
					x - 5 + i * 4,
					y - 4 + sin(t * 8 + i) * 1,
					2,
					3,
					Color.WHITE if white else Color("#2a1a3a")
				)
			g.rect(x - 3, y - 10, 2, 2, Color("#ff3a2a"))
			g.rect(x + 1, y - 10, 2, 2, Color("#ff3a2a"))
		"murci":
			_bat(g, e, x, y, white)
		"espinero":
			var c2: Color = Color.WHITE if white else Color("#2a3a1e")
			g.rect(x - 6, y - 9, 12, 9, c2)
			g.rect(x - 4, y - 12, 8, 3, c2)
			g.rect(x - 7, y - 6, 1, 3, Color("#9a7aa0"))
			g.rect(x + 6, y - 6, 1, 3, Color("#9a7aa0"))
			g.rect(x - 1, y - 15, 2, 3, Color("#9a7aa0"))
			var eye: Color = Color("#5a1a3a")
			if e.st == "w":
				eye = C_GOLD if floori(e.t * 20) % 2 == 1 else Color("#ff4a2a")
			g.rect(x - 3, y - 10, 6, 3, eye)
		"guardian":
			_guardian(g, e, x, y, white)
		"jaguar":
			g.save()
			if e.st == "camo":
				# Camuflado: casi invisible, titila entre 14 % y 30 % de opacidad.
				g.global_alpha = 0.22 + 0.08 * sin(t * 12)
			corteza(g, x, y, e, white, t)
			g.restore()
	_enemy_bars(g, e, x, y, t)


## Guardián de piedra (edits51 drawEnt): tiembla al cargar; ojo rojo al embestir y
## amarillo cuando queda expuesto ("r", recibe x1,5 de daño).
static func _guardian(g: Gfx, e: Enemy, x: float, y: float, white: bool) -> void:
	var c: Color = Color.WHITE if white else Color("#3a3836")
	var sh: float = (randf() * 2.0 - 1.0) if e.st == "w" else 0.0
	g.rect(x - 8 + sh, y - 18, 16, 18, c)
	g.rect(x - 10 + sh, y - 14, 3, 8, c)
	g.rect(x + 7 + sh, y - 14, 3, 8, c)
	g.rect(x - 6 + sh, y - 18, 6, 3, Color("#3a6a40"))
	var ojo: Color = Color("#a02010")
	if e.st == "w" or e.st == "c":
		ojo = Color("#ff3a1a")
	elif e.st == "r":
		ojo = C_GOLD
	g.rect(x - 2 + sh, y - 13, 4, 3, ojo)
	if e.st == "r":
		g.tx("!", x, y - 30, C_GOLD, 8, 1)


## drawCorteza(): camaleón de corteza con cola en espiral, musgo, cresta y ojo amarillo;
## mira a Etsa o hacia donde ataca (e.aim). Con e = null se dibuja quieto (retratos).
static func corteza(g: Gfx, x: float, y: float, e: Enemy, white: bool, t: float) -> void:
	var st: String = e.st if e != null else ""
	var ataca: bool = st in ["lunge", "lw", "tw", "tongue"]
	var f: float = 1.0
	if e != null and ataca:
		f = -1.0 if e.aim.x < 0 else 1.0
	elif e != null:
		f = -1.0 if e.face_left else 1.0
	var b: Color = Color.WHITE if white else Color("#6a4424")
	var d: Color = Color.WHITE if white else Color("#3e2614")
	var hh: Color = Color.WHITE if white else Color("#8a6038")
	var g1: Color = Color.WHITE if white else Color("#4a8a30")
	var g2: Color = Color.WHITE if white else Color("#7ac04a")
	var k: Color = Color.WHITE if white else Color("#24140a")
	# Paso de las patas: rápido al embestir o camuflarse, lento al acechar.
	var paso: float = sin(t * 24) if st == "lunge" or st == "camo" else sin(t * 6) * 0.5
	var mandibula: int = 3 if st in ["bw", "tw", "tongue"] else 1
	var p: int = roundi(paso)
	g.save()
	g.translate(roundf(x), roundf(y))
	g.scale(f, 1)
	# Cola en espiral: 26 puntos con radio que se achica (8 - k * 0,27) y vuelta de 0,42 rad.
	for i: int in 26:
		var a: float = i * 0.42
		var rr: float = 8 - i * 0.27
		g.rect(
			roundf(-26 + cos(a + 3.2) * rr),
			roundf(-19 + sin(a + 3.2) * rr),
			2,
			2,
			d if i % 5 == 0 else b
		)
	g.rect(-24, -15, 8, 3, b)
	g.rect(-20, -14, 4, 2, d)
	g.rect(-9, -11, 3, 7 + p, d)
	g.rect(3, -11, 3, 7 - p, d)
	g.rect(-17, -21, 29, 11, k)
	g.rect(-16, -20, 27, 9, b)
	g.rect(-15, -21, 23, 2, hh)
	g.rect(-14, -12, 23, 2, d)
	for cx: int in [-12, -6, 0, 6]:
		g.rect(cx, -19, 1, 4, d)
		g.rect(cx + 1, -16, 1, 3, d)
	for sx: int in [-13, -7, -1, 5]:
		g.rect(sx, -24, 2, 3, hh)
		g.rect(sx, -26, 1, 2, d)
	g.rect(-15, -22, 9, 2, g1)
	g.rect(-5, -23, 7, 1, g2)
	g.rect(3, -22, 5, 1, g1)
	g.rect(-9, -20, 1, 9, g1)
	g.rect(-3, -19, 1, 6, g2)
	g.rect(-22, -16, 5, 1, g1)
	g.rect(-25, -21, 1, 4, g1)
	g.rect(10, -25, 15, 14, k)
	g.rect(11, -24, 13, 12, b)
	g.rect(11, -24, 13, 2, hh)
	g.rect(12, -29, 8, 4, b)
	g.rect(13, -32, 2, 3, hh)
	g.rect(17, -31, 2, 2, hh)
	g.rect(20, -28, 2, 3, d)
	# Ojo amarillo; casi blanco mientras prepara un ataque.
	var ojo: Color = Color("#fff6a0") if st in ["lw", "tw", "bw"] else C_GOLD
	g.rect(17, -22, 5, 4, k)
	g.rect(18, -21, 3, 2, Color.WHITE if white else ojo)
	g.rect(19, -21, 1, 2, k)
	g.rect(13, -15, 12, 2 + mandibula, k)
	for i: int in 5:
		g.rect(14 + i * 2, -15, 1, 2, Color("#f4ead8"))
		g.rect(15 + i * 2, -14 + mandibula, 1, 2, Color("#f4ead8"))
	g.rect(-14, -11, 3, 7 - p, b)
	g.rect(-16, -4, 7, 2, d)
	g.rect(-16, -3, 1, 2, Color("#e8dcc0"))
	g.rect(-12, -3, 1, 2, Color("#e8dcc0"))
	g.rect(8, -11, 3, 7 + p, b)
	g.rect(6, -4, 7, 2, d)
	g.rect(6, -3, 1, 2, Color("#e8dcc0"))
	g.rect(11, -3, 1, 2, Color("#e8dcc0"))
	g.restore()
	if e != null and st == "tongue":
		var x0: float = x + e.aim.x * 14
		var y0: float = y - 10 + e.aim.y * 6
		var fin := Vector2(x0, y0) + e.aim * e.tongue
		g.stroke_style = Color("#e85a8a")
		g.line_width = 2
		g.line(x0, y0, fin.x, fin.y)
		g.rect(roundf(fin.x) - 2, roundf(fin.y) - 2, 4, 4, Color("#ff8ab0"))


static func _bat(g: Gfx, e: Enemy, x: float, y: float, white: bool) -> void:
	var fy: float = y - 14 + sin(e.t * 6) * 2
	var up: bool = sin(e.t * 20) > 0
	var c: Color = Color("#221428")
	if white:
		c = Color.WHITE
	elif e.st == "w":
		c = Color("#5a1a2a")
	g.rect(x - 2, fy - 2, 5, 4, c)
	if up:
		g.rect(x - 8, fy - 4, 6, 2, c)
		g.rect(x + 3, fy - 4, 6, 2, c)
	else:
		g.rect(x - 7, fy, 5, 2, c)
		g.rect(x + 3, fy, 5, 2, c)
	g.rect(x - 1, fy - 1, 1, 1, Color("#ff4a2a"))
	g.rect(x + 1, fy - 1, 1, 1, Color("#ff4a2a"))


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
		g.rect(nx - 4, ny - 2, 8, 3, Color("#4a4844"))
		g.save()
		g.translate(nx, ny - 2)
		g.rotate(0.9 if done else -0.9)
		g.rect(-1, -12, 2, 12, Color("#7a5228"))
		g.rect(-2, -14, 4, 3, Color("#b5201c"))
		g.restore()
	elif k == "cofre":
		if not chest_seen:
			return
		if not done:
			g.fill_style = Gfx.rgba(255, 230, 140, 0.2 + sin(t * 4) * 0.1)
			g.ell(nx, ny - 4, 12, 8)
		g.rect(nx - 7, ny - 9, 14, 9, Color("#4a3018") if done else Color("#7a4a1e"))
		g.rect(nx - 7, ny - 9, 14, 2, Color("#a8702a"))
		g.rect(nx - 1, ny - 6, 2, 3, C_GOLD)
		return
	elif k == "jaula":
		cage(g, nx, ny, done, t)
	else:
		g.rect(nx - 9, ny - 8, 18, 8, Color("#5a5a58"))
		g.rect(nx - 6, ny - 20, 12, 12, Color("#6a6a66"))
		g.rect(nx - 4, ny - 18, 8, 2, Color("#b5201c"))
		g.rect(nx - 4, ny - 14, 8, 1, C_GOLD)
		g.fill_style = Gfx.rgba(90, 232, 208, 0.25 + sin(t * 2) * 0.1)
		g.ell(nx, ny - 26, 6, 8)
	if not done:
		g.tx("!", nx, ny - 40 + sin(t * 5) * 2, C_GOLD, 9, 1)


## drawJaula().
static func cage(g: Gfx, x: float, y: float, done: bool, t: float) -> void:
	g.fill_style = C_SHADOW
	g.ell(x, y, 10, 3)
	var c: Color = Color("#4a3018") if done else Color("#7a5228")
	if not done:
		BirdsDraw.bird(g, Vector2(x, y - 9), "perico", t * 3, false, 1)
	g.rect(x - 9, y - 2, 18, 2, c)
	if done:
		g.rect(x - 9, y - 6, 2, 4, c)
		g.rect(x + 7, y - 7, 2, 5, c)
		g.rect(x - 2, y - 4, 2, 2, c)
		return
	g.rect(x - 9, y - 20, 18, 2, c)
	for i: int in range(-8, 9, 4):
		g.rect(x + i, y - 19, 1, 17, c)
	g.rect(x - 1, y - 24, 2, 4, c)


## drawPalm().
static func palm(g: Gfx, x: float, y: float, fruit: bool, reg: int) -> void:
	var is_reg: bool = reg == 1
	g.fill_style = Color("#2a6a50") if is_reg else Color("#2f7a34")
	for i: int in 7:
		var a: float = -PI + i * PI / 6
		g.save()
		g.translate(x, y)
		g.rotate(a)
		g.fill_rect(0, -1, 13, 2)
		g.restore()
	g.fill_style = Color("#3a8a68") if is_reg else Color("#4a9a44")
	g.fill_rect(x - 2, y - 2, 4, 3)
	if fruit:
		g.rect(x - 3, y + 1, 2, 2, Color("#d8401c"))
		g.rect(x, y + 2, 2, 2, Color("#e85a1c"))
		g.rect(x + 2, y + 1, 2, 2, Color("#c8301c"))
