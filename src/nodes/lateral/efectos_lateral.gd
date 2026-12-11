class_name EfectosLateral
extends Node2D
## Partículas (burst() L870), números y textos flotantes (flo() L871), su avance de
## update() (L4210-L4212) y el destello rojo al recibir daño (final de drawSide()).

const MAX_PARTICULAS: int = 400
const MAX_FLOTANTES: int = 60
const HOJAS: Array[Color] = [Color("#3a7e3a"), Color("#7a5a36"), Color("#2a5a30")]

var pelea: PeleaIwia
var parts: Array[LateralDatos.Particula] = []
var flos: Array[LateralDatos.Flotante] = []

var _g: Gfx
var _vis := RandomNumberGenerator.new()


func vaciar() -> void:
	parts.clear()
	flos.clear()


func flo(x: float, y: float, s: String, c: Color) -> void:
	if flos.size() >= MAX_FLOTANTES:
		return
	var f := LateralDatos.Flotante.new()
	f.x = x + _vis.randf_range(-3, 3)
	f.y = y
	f.s = s
	f.c = c
	flos.append(f)


## burst(x, y, n, c, sp, gr): n partículas en todas direcciones.
func burst(x: float, y: float, n: int, c: Color, sp: float, gr: float = 0.0) -> void:
	for i: int in n:
		if parts.size() >= MAX_PARTICULAS:
			return
		var a: float = _vis.randf_range(0, TAU)
		var v: float = _vis.randf_range(sp * 0.3, sp)
		var p := LateralDatos.Particula.new()
		p.x = x
		p.y = y
		p.vx = cos(a) * v
		p.vy = sin(a) * v
		p.life = _vis.randf_range(0.3, 0.7)
		p.tope = p.life
		p.c = c
		p.s = 1.0 if _vis.randf() < 0.5 else 2.0
		p.gr = gr
		parts.append(p)


func agregar(p: LateralDatos.Particula) -> void:
	parts.append(p)


## Hojas que el aliento de Iwia arrastra hacia él (la mitad de los cuadros).
func hojas() -> void:
	if _vis.randf() >= 0.5:
		return
	var p := LateralDatos.Particula.new()
	p.x = _vis.randf_range(0, 200)
	p.y = _vis.randf_range(40, 160)
	p.vx = 160
	p.vy = (LateralDatos.GR - 104 - 100) * 0.3
	p.life = 0.6
	p.tope = 0.6
	p.c = HOJAS[_vis.randi() % HOJAS.size()]
	p.s = 2
	parts.append(p)


func paso(dt: float) -> void:
	for p: LateralDatos.Particula in parts:
		p.x += p.vx * dt
		p.y += p.vy * dt
		p.vx *= 0.92
		p.vy = p.vy * 0.92 + p.gr * dt
		p.life -= dt
	parts = parts.filter(func(p: LateralDatos.Particula) -> bool: return p.life > 0)
	for f: LateralDatos.Flotante in flos:
		f.t -= dt
		f.y -= 18 * dt
	flos = flos.filter(func(f: LateralDatos.Flotante) -> bool: return f.t > 0)


func _draw() -> void:
	if pelea == null:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	var g: Gfx = _g
	for p: LateralDatos.Particula in parts:
		g.global_alpha = clampf(p.life / p.tope, 0, 1)
		g.rect(p.x, p.y, p.s, p.s, p.c)
	g.global_alpha = 1
	for f: LateralDatos.Flotante in flos:
		g.global_alpha = clampf(f.t / 0.4, 0, 1)
		g.tx(f.s, f.x, f.y, f.c, 8, 1)
	g.global_alpha = 1
	if pelea.herida_fl > 0:
		g.fill_style = Gfx.rgba(200, 0, 0, pelea.herida_fl * 0.4)
		g.fill_rect(0, 0, Gfx.W, Gfx.H)
