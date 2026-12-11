class_name AliadosLateral
extends Node2D
## Ayuda de las aves rescatadas y de Yápankam en la pelea: apoyo automático de updSide()
## (L2055-L2061), callDove() en la vista lateral (L1605-L1620) y su dibujo (asts, la
## paloma y las aves del Soplo del Sol, L3667-L3669).

const GR: float = LateralDatos.GR

var pelea: PeleaIwia
## Espera hasta la siguiente ayuda (astT) y si aún no se mostró el primer aviso.
var ast_t: float = 4.0
var ast_first: bool = true
var asts: Array[LateralDatos.Ave] = []
var flys: Array[LateralDatos.Vuelo] = []

var _g: Gfx


func iniciar() -> void:
	ast_t = 4.0
	ast_first = true
	asts.clear()
	flys.clear()


## Todas las aves rescatadas contra Iwia (fase 2 y Yápankam): sep px y retraso s entre
## cada una; con `eufonia_cura` la eufonia va a curar a Etsa.
func lanzar_todas(sep: float, retraso: float, eufonia_cura: bool) -> void:
	var birds: Array[String] = pelea.run.birds
	for i: int in birds.size():
		var s: String = birds[i]
		_ave(
			s,
			-10 - i * sep,
			pelea.rng.randf_range(20, 80),
			retraso * i,
			eufonia_cura and s == "eufonia"
		)


## Aves que cruzan la pantalla con el Soplo del Sol.
func vuelo_del_sol(n: int) -> void:
	var rng: GameRng = pelea.rng
	var birds: Array[String] = pelea.run.birds
	for i: int in n:
		var f := LateralDatos.Vuelo.new()
		f.k = birds[i % birds.size()] if not birds.is_empty() else Birds.SPL[i % 9] as String
		f.x = rng.randf_range(-40, 0)
		f.y = rng.randf_range(10, 150)
		f.vx = rng.randf_range(180, 260)
		f.vy = rng.randf_range(-40, 20)
		f.t = 2.0
		flys.append(f)


## callDove() en la pelea (REQ-IWI-028).
func llamar_paloma() -> void:
	var run: RunState = pelea.run
	var ev: GameEvents = pelea.ev
	if not run.has_amulet():
		pelea.decir("Aún no tienes el amuleto de Yápankam", 1.8)
		return
	if run.dove <= 0:
		pelea.decir("Ya llamaste a Yápankam tres veces", 2)
		return
	run.dove -= 1
	pelea.etsa.pal = 4.0
	pelea.etsa.pal_max = 4.0
	BirdSystem.chirp(ev, "paloma")
	ev.tone(523, 0.6, "triangle", 0.05, 0)
	ev.tone(659, 0.6, "triangle", 0.05, 0, 0.12)
	ev.tone(784, 0.9, "triangle", 0.05, 0, 0.24)
	pelea.temblor = 6
	pelea.curar(50)
	pelea.iwia.aturdir(3)
	pelea.peligros.vaciar()
	lanzar_todas(12.0, -0.25, false)
	_ave("paloma", -10, 30, -0.5, false)
	var msg: String = "Yápankam te ayudó. Te quedan %d llamadas." % run.dove
	if run.dove <= 0:
		msg = "Yápankam te ayudó. Ya no te quedan llamadas."
	elif run.dove == 1:
		msg = "Yápankam te ayudó. Te queda 1 llamada."
	pelea.decir(msg, 3)


## Apoyo automático (REQ-IWI-027): fase 1 solo halcón (ataca) y eufonia (cura); fase 2
## todas. Cada ave llega a los 0,8 s.
func paso(dt: float) -> void:
	var run: RunState = pelea.run
	var iw: IwiaLateral = pelea.iwia
	ast_t -= dt
	if ast_t <= 0 and iw.st != "dead":
		ast_t = 5.0 if iw.fase == 1 else 3.2
		var hb: bool = run.has_bird("eufonia") and run.hp < run.max_hp * 0.55
		var atk: Array[String] = []
		for s: String in run.birds:
			if (iw.fase == 1 and s == "halcon") or (iw.fase != 1 and s != "eufonia"):
				atk.append(s)
		if hb or not atk.is_empty():
			var sp2: String = "eufonia" if hb else atk[pelea.rng.pick_index(atk.size())]
			_ave(sp2, -10, pelea.rng.randf_range(20, 70), 0.0, hb)
			if ast_first:
				ast_first = false
				var s2: String = "¡Tus aves pelean contigo!"
				if iw.fase != 1:
					s2 = "¡Todas tus aves vienen a ayudarte!"
				pelea.decir(s2, 2.5)
	var etsa: EtsaLateral = pelea.etsa
	for a: LateralDatos.Ave in asts:
		var t0: float = a.t
		a.t += dt
		var meta: Vector2 = Vector2(etsa.x, etsa.y - 30) if a.heal else iw.cabeza()
		a.x += (meta.x - a.x) * minf(1.0, dt * 4)
		a.y += (meta.y - a.y) * minf(1.0, dt * 4)
		if t0 < 0.8 and a.t >= 0.8:
			BirdSystem.chirp(pelea.ev, a.sp)
			if a.heal:
				pelea.curar(14)
			else:
				var base: float = 6 + minf(20, run.revived * 0.6)
				var d: float = (1.6 if a.sp == "halcon" else 1.0) * run.bird_dmg * base
				iw.golpear(d / run.dmg, a.x, a.y, false)
				pelea.soplo.cargar(6)
	asts = asts.filter(func(a: LateralDatos.Ave) -> bool: return a.t < 1.4)
	for f: LateralDatos.Vuelo in flys:
		f.t -= dt
		f.x += f.vx * dt
		f.y += f.vy * dt
		f.vy += ((GR - 100) - f.y) * dt * 2
	flys = flys.filter(func(f: LateralDatos.Vuelo) -> bool: return f.t > 0)


func _ave(sp: String, x: float, y: float, t: float, heal: bool) -> void:
	var a := LateralDatos.Ave.new()
	a.sp = sp
	a.x = x
	a.y = y
	a.t = t
	a.heal = heal
	asts.append(a)


func _draw() -> void:
	if pelea == null or pelea.run == null:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	var g: Gfx = _g
	var s_t: float = pelea.s_t
	for a: LateralDatos.Ave in asts:
		BirdsDraw.bird(g, Vector2(a.x, a.y), a.sp, s_t * 18, false, 1)
	var etsa: EtsaLateral = pelea.etsa
	if etsa.pal > 0:
		# m: entra en 0,8 s y sale en los últimos 0,8 s.
		var m: float = minf(
			clampf((etsa.pal_max - etsa.pal) / 0.8, 0, 1), clampf(etsa.pal / 0.8, 0, 1)
		)
		g.fill_style = Gfx.rgba(255, 250, 230, 0.12 * m)
		g.fill_rect(0, 0, Gfx.W, Gfx.H)
		var at := Vector2(
			etsa.x + 16 - 150 * (1 - m), etsa.y - 50 - 40 * (1 - m) + sin(s_t * 3) * 2
		)
		BirdsDraw.bird(g, at, "paloma", s_t * 10, false, 2)
	for f: LateralDatos.Vuelo in flys:
		BirdsDraw.bird(g, Vector2(f.x, f.y), f.k, s_t * 18 + f.x, false, 1)
