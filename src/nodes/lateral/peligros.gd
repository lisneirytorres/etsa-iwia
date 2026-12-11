class_name PeligrosLateral
extends Node2D
## Ataques de Iwia ya lanzados: ondas, rocas, barridos, marcas, escombros y espíritus
## (fireIw() L2063 y la parte "peligros" de updSide() L2042-L2054) y su dibujo (L3653-L3656).

const GR: float = LateralDatos.GR

var pelea: PeleaIwia
var ondas: Array[LateralDatos.Onda] = []
var rocks: Array[LateralDatos.Roca] = []
var sweeps: Array[LateralDatos.Barrido] = []
var marks: Array[LateralDatos.Marca] = []
var falls: Array[LateralDatos.Piedra] = []
var orbs: Array[LateralDatos.Espiritu] = []

var _g: Gfx


func vaciar() -> void:
	ondas.clear()
	rocks.clear()
	sweeps.clear()
	marks.clear()
	falls.clear()
	orbs.clear()


func onda(x: float, vx: float) -> void:
	var s := LateralDatos.Onda.new()
	s.x = x
	s.vx = vx
	ondas.append(s)


## Roca i del lanzamiento: parábola (gravedad 500) que cae en la x de Etsa ± 14 px.
func lanzar_roca(i: int) -> void:
	var etsa: EtsaLateral = pelea.etsa
	var pie: float = pelea.iwia.pie()
	var ox: float = pie + 16
	var oy: float = GR - 130
	var tx2: float = clampf(etsa.x + pelea.rng.randf_range(-14, 14), 12, pie - 30)
	var tt: float = 0.9 + i * 0.18
	var gy: float = 500.0
	var r := LateralDatos.Roca.new()
	r.x = ox
	r.y = oy
	r.vx = (tx2 - ox) / tt
	# vy inicial para llegar a (tx2, pies - 12) en tt s con gravedad gy.
	r.vy = (etsa.y - 12 - oy) / tt - 0.5 * gy * tt
	rocks.append(r)
	_marca(tx2, etsa.y if etsa.gr else GR, -tt)


func barrido(x: float) -> void:
	var s := LateralDatos.Barrido.new()
	s.x = x
	s.vx = -440
	s.life = 0.6
	sweeps.append(s)


func espiritu(i: int) -> void:
	var o := LateralDatos.Espiritu.new()
	o.x = pelea.iwia.pie() - 10
	o.y = GR - 124 + i * 16
	o.vx = -30 - i * 8
	o.vy = pelea.rng.randf_range(-20, 20)
	orbs.append(o)


## Marcas de los escombros: n en el suelo y 1 sobre una plataforma al azar.
func marcar_escombros(n: int, tope: float) -> void:
	var rng: GameRng = pelea.rng
	for i: int in n:
		_marca(rng.randf_range(14, pelea.iwia.pie() - 30), GR, tope)
	var p: Vector3 = LateralDatos.PLAT[rng.pick_index(LateralDatos.PLAT.size())]
	_marca(p.x + rng.randf_range(8, p.z - 8), p.y, tope)


func paso(dt: float) -> void:
	var etsa: EtsaLateral = pelea.etsa
	for s: LateralDatos.Onda in ondas:
		s.x += s.vx * dt
		if absf(s.x - etsa.x) < 9 and etsa.y > GR - 12:
			pelea.herir(16)
	ondas = ondas.filter(func(s: LateralDatos.Onda) -> bool: return s.x > -20)
	_rocas(dt)
	for s: LateralDatos.Barrido in sweeps:
		s.x += s.vx * dt
		s.life -= dt
		if etsa.x > s.x - 6 and etsa.x < s.x + 40 and etsa.y > GR - 36:
			pelea.herir(20)
	sweeps = sweeps.filter(func(s: LateralDatos.Barrido) -> bool: return s.life > 0)
	for m: LateralDatos.Marca in marks:
		m.t += dt
	var iw: IwiaLateral = pelea.iwia
	if iw.st == "atk" and iw.ataque == "debris" and not marks.is_empty():
		for m: LateralDatos.Marca in marks:
			var f := LateralDatos.Piedra.new()
			f.x = m.x
			f.y = -10
			f.vy = 160
			falls.append(f)
		marks.clear()
	_escombros(dt)
	_espiritus(dt)
	# En el .tsx este filtro se hacía al dibujar: las marcas de roca duran -tope s.
	marks = marks.filter(
		func(m: LateralDatos.Marca) -> bool: return true if m.tope > 0 else m.t < -m.tope
	)


func _marca(x: float, y: float, tope: float) -> void:
	var m := LateralDatos.Marca.new()
	m.x = x
	m.y = y
	m.tope = tope
	marks.append(m)


func _rocas(dt: float) -> void:
	var etsa: EtsaLateral = pelea.etsa
	for r: LateralDatos.Roca in rocks:
		r.x += r.vx * dt
		r.y += r.vy * dt
		r.vy += 500 * dt
		var d: float = Vector2(r.x - etsa.x, r.y - (etsa.y - 14)).length()
		if d < r.r + 6:
			var mira: float = etsa.fx if etsa.fx != 0 else 1.0
			if etsa.sh and signf(r.x - etsa.x) == signf(mira):
				r.y = 999
				pelea.ev.tone(500, 0.06, "square", 0.03, -200)
				var at: Vector2 = Vector2(etsa.x + etsa.fx * 8, etsa.y - 14)
				pelea.efectos.burst(at.x, at.y, 6, Color("#d8b070"), 60)
			elif pelea.herir(16):
				r.y = 999
		if etsa.orb > 0 and d < 22:
			r.y = 999
			pelea.efectos.burst(r.x, r.y, 6, Color("#ffd21a"), 60)
		if r.y > GR - 2 and r.y < 900:
			pelea.efectos.burst(r.x, GR, 6, Color("#6a4a28"), 60, 60)
			r.y = 999
	rocks = rocks.filter(func(r: LateralDatos.Roca) -> bool: return r.y < 900)


func _escombros(dt: float) -> void:
	var etsa: EtsaLateral = pelea.etsa
	for f: LateralDatos.Piedra in falls:
		f.vy += 300 * dt
		f.y += f.vy * dt
		if Vector2(f.x - etsa.x, f.y - (etsa.y - 14)).length() < 10:
			if etsa.sh and etsa.y - 14 > f.y:
				f.y = 999
			elif pelea.herir(14):
				f.y = 999
		for p: Vector3 in LateralDatos.PLAT:
			if f.y >= p.y and f.y < p.y + 8 and f.x > p.x and f.x < p.x + p.z:
				pelea.efectos.burst(f.x, p.y, 5, Color("#4a3a28"), 50, 40)
				f.y = 999
		if f.y > GR and f.y < 900:
			pelea.efectos.burst(f.x, GR, 5, Color("#4a3a28"), 50, 40)
			f.y = 999
	falls = falls.filter(func(f: LateralDatos.Piedra) -> bool: return f.y < 900)


## Espíritus: persiguen a Etsa acelerando a 70 px/s² hasta 58 px/s (46 con el hoacín).
func _espiritus(dt: float) -> void:
	var etsa: EtsaLateral = pelea.etsa
	var vm: float = 46.0 if pelea.run.has_bird("hoacin") else 58.0
	for o: LateralDatos.Espiritu in orbs:
		o.t += dt
		var ax: float = etsa.x - o.x
		var ay: float = etsa.y - 16 - o.y
		var dd: float = Vector2(ax, ay).length()
		dd = dd if dd != 0.0 else 1.0
		o.vx += (ax / dd) * 70 * dt
		o.vy += (ay / dd) * 70 * dt
		var v: float = Vector2(o.vx, o.vy).length()
		if v > vm:
			o.vx *= vm / v
			o.vy *= vm / v
		o.x += o.vx * dt
		o.y += o.vy * dt
		if dd < 10 and o.hp > 0:
			o.hp = 0
			if etsa.sh:
				pelea.efectos.burst(o.x, o.y, 8, Color("#b48cff"), 60)
				pelea.ev.tone(500, 0.06, "square", 0.03, -200)
			else:
				pelea.herir(12)
	orbs = orbs.filter(func(o: LateralDatos.Espiritu) -> bool: return o.hp > 0 and o.t < 7)


func _draw() -> void:
	if pelea == null or pelea.run == null:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	var g: Gfx = _g
	for s: LateralDatos.Onda in ondas:
		g.rect(s.x - 7, GR - 12, 14, 12, Color("#c45a20"))
		g.rect(s.x - 7, GR - 12, 14, 2, Color("#ffd27a"))
	for s: LateralDatos.Barrido in sweeps:
		g.rect(s.x, GR - 34, 46, 30, Color("#0e0a12"))
		g.fill_style = Color("#c8bca8")
		g.tri(s.x, GR - 30, s.x - 12, GR - 20, s.x, GR - 12)
		g.tri(s.x, GR - 16, s.x - 12, GR - 6, s.x, GR - 4)
	for r: LateralDatos.Roca in rocks:
		g.fill_style = Color("#5a4030")
		g.ell(r.x, r.y, r.r, r.r * 0.85)
		g.rect(r.x - 2, r.y - 3, 3, 2, Color("#7a5a40"))
	for f: LateralDatos.Piedra in falls:
		g.fill_style = Color("#4a3a28")
		g.ell(f.x, f.y, 5, 5)
	for o: LateralDatos.Espiritu in orbs:
		var fl2: float = 0.5 + 0.5 * sin(o.t * 12)
		g.fill_style = Gfx.rgba(40, 16, 60, 0.92)
		g.ell(o.x, o.y, 6, 6)
		g.fill_style = Gfx.rgba(255, Gfx.r0(60 + fl2 * 80), 40, 1)
		g.ell(o.x, o.y, 2, 2)
		g.rect(o.x - 4, o.y + 5, 2, 3, Color("#2a1040"))
		g.rect(o.x + 2, o.y + 5, 2, 3, Color("#2a1040"))
