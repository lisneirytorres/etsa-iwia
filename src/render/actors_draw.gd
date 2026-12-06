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
	_enemy_bars(g, e, x, y, t)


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
	var hy: float = y - (24 if e.kind == "murci" else 18)
	if e.hp < e.max_hp:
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
