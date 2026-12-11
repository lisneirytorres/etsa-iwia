class_name EtsaLateral
extends Node2D
## Etsa en la vista lateral: el objeto P del prototipo (L792) con la física de updSide()
## (L1980-L2006: correr, salto con coyote y búfer, gravedad, plataformas de un sentido,
## dash), el Tantar, la recarga, el escudo de plumas (L1545-L1550), attack(true) (L1569)
## y su dibujo de drawSide() (L3657-L3665).

const GR: float = LateralDatos.GR
const GRAVEDAD: float = 700.0
const SALTO: float = -255.0
const CORRER: float = 92.0
const COYOTE: float = 0.1
const BUFER_SALTO: float = 0.12
const DASH_T: float = 0.16
const DASH_V: float = 260.0
const X_MIN: float = 10.0

var pelea: PeleaIwia
var x: float = 50.0
var y: float = GR
var vx: float = 0.0
var vy: float = 0.0
## En el suelo o sobre una plataforma (P.gr).
var gr: bool = true
## Coyote time (P.coy) y búfer de salto (P.jb).
var coy: float = 0.0
var jb: float = 0.0
var fx: float = 1.0
## 0 cerbatana, 1 Nanki.
var wpn: int = 0
var cd: float = 0.0
var ammo: int = 8
var ammo_t: float = 0.0
var dash: float = 0.0
var dash_cd: float = 0.0
var ddx: float = 1.0
var inv: float = 0.0
## Tantar levantado (P.sh), el cuadro anterior (P.shW) y desde cuándo (P.shT).
var sh: bool = false
var sh_w: bool = false
var sh_t: float = 0.0
var sta: float = 100.0
var anim: float = 0.0
var speed_t: float = 0.0
var orb: float = 0.0
var eat_cd: float = 0.0
var slash: float = 0.0
## Yápankam a la vista (P.pal, P.palMax).
var pal: float = 0.0
var pal_max: float = 1.0
## Plumas de escudo del guacamayo y su recarga (P.sh3, P.shRg).
var sh3: int = 0
var sh_rg: float = 0.0
var dry: float = -9.0
var rel_flash: float = 0.0
var dardos: Array[LateralDatos.Dardo] = []

var _paso_t: float = 0.0
var _g: Gfx
var _vis := RandomNumberGenerator.new()


## Parte de Etsa en startSide().
func iniciar() -> void:
	var run: RunState = pelea.run
	x = 50.0
	y = GR
	vx = 0.0
	vy = 0.0
	gr = true
	coy = 0.0
	jb = 0.0
	fx = 1.0
	ammo = run.ammo_max
	ammo_t = 0.0
	cd = 0.0
	dash = 0.0
	dash_cd = 0.0
	inv = 0.0
	sh = false
	sh_w = false
	sta = 100.0
	orb = 0.0
	speed_t = 0.0
	wpn = 0
	pal = 0.0
	sh3 = 3 if run.has_bird("guacamayo") else 0
	sh_rg = 0.0
	dardos.clear()


## Temporizadores, escudo de plumas, recarga automática y Tantar (inicio de updSide()).
func antes(dt: float, f: InputFrame) -> void:
	var run: RunState = pelea.run
	cd -= dt
	dash_cd -= dt
	inv -= dt
	speed_t -= dt
	orb -= dt
	eat_cd -= dt
	slash -= dt
	anim += dt
	pal -= dt
	_regenerar_escudo(dt)
	ammo_t += dt
	if ammo_t > 0.5 * _mult_ataque() and ammo < run.ammo_max:
		ammo += 1
		ammo_t = 0.0
	sh = f.shield and sta > 4 and dash <= 0
	if sh and not sh_w:
		sh_t = 0.0
	sh_w = sh
	sh_t += dt
	sta = maxf(0.0, sta - (10 * dt) / run.shield) if sh else minf(100.0, sta + 28 * dt)


## Dash, salto, carrera, gravedad, aliento de Iwia, suelo y plataformas.
func mover(dt: float, f: InputFrame, izq: bool, der: bool) -> void:
	var run: RunState = pelea.run
	var col_p: bool = run.has_bird("ermitano")
	if f.dash_shift and col_p and dash_cd <= 0:
		var mira: float = 1.0 if fx >= 0 else -1.0
		ddx = -1.0 if izq and not der else (1.0 if der and not izq else mira)
		dash = DASH_T
		dash_cd = 0.75 * run.dash_mul * (0.7 if col_p else 1.0)
		inv = maxf(inv, 0.18)
		SonidosLateral.ruido(pelea.ev, 0.12, 700, 1.4, 0.04)
	if f.jump:
		jb = BUFER_SALTO
	var sp: float = CORRER * _mult_velocidad() * (1.4 if speed_t > 0 else 1.0)
	sp *= 0.5 if sh else 1.0
	if dash > 0:
		dash -= dt
		vx = ddx * DASH_V
		vy = 0.0
		var p := LateralDatos.Particula.new()
		p.x = x
		p.y = y - 14
		p.life = 0.2
		p.tope = 0.2
		p.c = Color("#c8f0ff")
		p.s = 2
		pelea.efectos.agregar(p)
	else:
		vx = -sp if izq and not der else (sp if der and not izq else 0.0)
		if vx != 0:
			fx = signf(vx)
		_pisadas(dt, vx != 0 and gr)
	if f.mouse_used > 0 and dash <= 0:
		fx = 1.0 if f.mouse_pos.x >= x else -1.0
	coy = COYOTE if gr else coy - dt
	jb -= dt
	if jb > 0 and coy > 0 and dash <= 0:
		vy = SALTO
		gr = false
		coy = 0.0
		jb = 0.0
		pelea.ev.tone(420, 0.08, "square", 0.02, -200)
	if dash <= 0:
		vy += GRAVEDAD * dt
	if pelea.iwia.st == "atk" and pelea.iwia.ataque == "inhale":
		x += 62 * dt * (0.4 if sh else 1.0)
		pelea.efectos.hojas()
	var py0: float = y
	x = clampf(x + vx * dt, X_MIN, pelea.iwia.pie() - 50)
	y += vy * dt
	gr = false
	if vy >= 0 and y >= GR:
		y = GR
		vy = 0.0
		gr = true
	if f.down:
		return
	for p: Vector3 in LateralDatos.PLAT:
		if x + 4 > p.x and x - 4 < p.x + p.z and vy >= 0 and py0 <= p.y + 2 and y >= p.y:
			y = p.y
			vy = 0.0
			gr = true


## attack(true): dardo o golpe de Nanki hacia sideAim().
func atacar() -> void:
	var a: Vector2 = pelea.apuntar()
	var o := Vector2(x, y - 16)
	var ev: GameEvents = pelea.ev
	if wpn == 0:
		if ammo <= 0:
			cd = 0.3
			if absf(pelea.s_t - dry) > 1.6:
				dry = pelea.s_t
				pelea.efectos.flo(x, y - 34, "sin dardos", Color("#c9b48c"))
			return
		ammo -= 1
		ammo_t = -0.3
		cd = 0.26 * _mult_ataque()
		var d := LateralDatos.Dardo.new()
		d.x = o.x + a.x * 8
		d.y = o.y + a.y * 8
		d.vx = a.x * 240
		d.vy = a.y * 240
		dardos.append(d)
		ev.tone(1400, 0.05, "triangle", 0.03, -700)
		SonidosLateral.ruido(ev, 0.05, 3000, 2, 0.02)
		return
	cd = 0.42 * _mult_ataque()
	slash = 0.14
	SonidosLateral.ruido(ev, 0.12, 1400, 1, 0.05)
	ev.tone(300, 0.08, "triangle", 0.03, -150)
	var pie: float = pelea.iwia.pie()
	if Vector2(pie - 40 - o.x, GR - 60 - o.y).length() < 60 or o.x > pie - 80:
		pelea.iwia.golpear(22, o.x + a.x * 20, o.y + a.y * 20, false, true)
	for r: LateralDatos.Roca in pelea.peligros.rocks:
		if Vector2(r.x - o.x, r.y - o.y).length() < 26:
			r.y = 999
			pelea.efectos.burst(o.x + a.x * 16, o.y, 6, Color("#a08060"), 80)


## shieldHit(): una pluma de escudo absorbe el golpe.
func golpe_al_escudo(hx: float, hy: float) -> bool:
	if sh3 <= 0 or not pelea.run.has_bird("guacamayo"):
		return false
	sh3 -= 1
	sh_rg = 0.0
	inv = 0.6
	pelea.efectos.burst(hx, hy, 12, Color("#2a6ad8"), 70)
	pelea.efectos.burst(hx, hy, 6, Color("#ffc21a"), 60)
	var s: String = "Escudo %d" % sh3 if sh3 else "¡Escudo roto!"
	pelea.efectos.flo(hx, hy - 20, s, Color("#8ac8ff"))
	pelea.ev.tone(700, 0.08, "triangle", 0.04, -300)
	return true


func _regenerar_escudo(dt: float) -> void:
	if not pelea.run.has_bird("guacamayo") or sh3 >= 3:
		return
	sh_rg += dt
	if sh_rg > 12:
		sh_rg = 0.0
		sh3 += 1
		pelea.efectos.flo(x, y - 34, "Escudo %d" % sh3, Color("#8ac8ff"))


func _pisadas(dt: float, moviendo: bool) -> void:
	if not moviendo:
		_paso_t = minf(_paso_t, 0.06)
		return
	_paso_t -= dt
	if _paso_t > 0:
		return
	_paso_t = 0.3
	SonidosLateral.pisada(pelea.ev, _vis)


## atkM(): el carpintero acelera los ataques.
func _mult_ataque() -> float:
	return 0.65 if pelea.run.has_bird("carpintero") else 1.0


## spdM(): vencejo y hoacín.
func _mult_velocidad() -> float:
	var run: RunState = pelea.run
	return (1.2 if run.has_bird("vencejo") else 1.0) * (1.08 if run.has_bird("hoacin") else 1.0)


func _draw() -> void:
	if pelea == null or pelea.run == null:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	var g: Gfx = _g
	var s_t: float = pelea.s_t
	# Parpadeo de invulnerabilidad: oculta un cuadro de cada dos a 20 Hz (salvo en dash).
	if not (inv > 0 and dash <= 0 and floori(inv * 20) % 2 == 0):
		var fr: int = 2 if not gr else (1 + floori(anim * 9) % 4 if absf(vx) > 5 else 0)
		var antes_amu: bool = Sprites.amu_worn
		var antes_top: bool = Sprites.top_scene
		Sprites.amu_worn = pelea.run.has_amulet()
		Sprites.top_scene = false
		Sprites.draw_etsa(g, Vector2(x, y), fr, fx < 0, pelea.herida_fl > 0.2)
		Sprites.amu_worn = antes_amu
		Sprites.top_scene = antes_top
		if wpn == 1:
			var a: Vector2 = pelea.apuntar()
			var ex: float = 8.0 if slash > 0 else 0.0
			g.save()
			g.translate(x, y - 16)
			g.rotate(atan2(a.y, a.x))
			g.rect(-4 + ex, -1, 18, 2, Color("#7a4a24"))
			g.rect(14 + ex, -2, 4, 4, Color("#d8d0c0"))
			g.restore()
		if sh:
			g.save()
			g.translate(x + fx * 9, y - 15)
			g.fill_style = Color("#5a3418")
			g.ell(0, 0, 3, 9)
			for i: int in range(-6, 7, 3):
				g.rect(-1, i, 2, 1, Color("#b5201c") if (i / 3) % 2 != 0 else Color("#111111"))
			g.restore()
	for k: int in sh3:
		var a2: float = s_t * 3 + (k * TAU) / sh3
		var at := Vector2(x + cos(a2) * 12, y - 14 + sin(a2) * 8)
		BirdsDraw.feather_ico(g, at, "guacamayo", a2)
	var punta: Color = Color("#8cff5a") if pelea.run.poison else Color("#c04a3a")
	for p: LateralDatos.Dardo in dardos:
		g.save()
		g.translate(p.x, p.y)
		g.rotate(atan2(p.vy, p.vx))
		g.rect(-5, 0, 7, 1, Color("#e8dcc0"))
		g.rect(2, -1, 2, 2, punta)
		g.restore()
