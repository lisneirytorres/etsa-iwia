class_name IwiaLateral
extends Node2D
## Iwia en la pelea lateral: el objeto iw (L814), hitIw() (L1957), pickAtk() (L1975), su
## IA de updSide() (L2021-L2040), fireIw() (L2063) y su dibujo: avisos de drawSide()
## (L3643-L3650), drawIwiaBoss() (L2179) y las estrellas de aturdido (L3652).

signal animacion_terminada

const GR: float = LateralDatos.GR
const IWX: float = LateralDatos.IWX
const VIDA: float = 8000.0
const CUERPO_RX: float = 44.0
const CUERPO_RY: float = 50.0
const CAMINAR: float = 46.0
## Preparación de cada ataque en fase 1 (× 0,78 en fase 2).
const PREP: Dictionary = {
	"slam": 0.85, "throw": 0.7, "sweep": 0.9, "debris": 0.8, "inhale": 0.6, "orbs": 0.9
}
const ATAQUES_F1: Array[String] = ["slam", "throw", "slam", "throw"]
const ATAQUES_F2: Array[String] = [
	"slam", "throw", "sweep", "debris", "inhale", "orbs", "sweep", "orbs"
]
const CADENA_FURIA: Array[String] = ["slam", "throw", "sweep", "orbs"]
const ESCALA: int = 3

## Tintes ya hechos (source-atop del .tsx): clave "id|color" -> Image.
static var _tintes: Dictionary = {}

var pelea: PeleaIwia
var hp: float = 1.0
var hp_max: float = 1.0
var fase: int = 1
## "roar", "idle", "wind", "atk" o "dead".
var st: String = "idle"
var t: float = 0.0
var dur: float = 1.0
var ataque: String = ""
var brazo: float = 0.0
var brazo2: float = 0.0
var inclinacion: float = 0.0
var boca: float = 0.0
var destello: float = 0.0
var aturdido: float = 0.0
var muerto_t: float = 0.0
var ultimo: String = ""
var inv: float = 0.0
var furia: bool = false
var cola: Array[String] = []
var trans: float = 0.0
var herido: float = 0.0
## Pie de Iwia (iwPos), a dónde camina (iwTgt), ataques desde el último cambio (iwN) y
## parpadeo de la barra al pasar a la fase 2 (bar2T).
var pos: float = IWX
var objetivo: float = IWX
var cuenta: int = 0
var barra2_t: float = 0.0

var _fin_avisado: bool = false
var _g: Gfx
var _vis := RandomNumberGenerator.new()


func iniciar() -> void:
	pos = IWX
	objetivo = IWX
	cuenta = 0
	barra2_t = 0.0
	hp = VIDA
	hp_max = VIDA
	fase = 1
	st = "roar"
	t = 0.0
	dur = 1.6
	ataque = ""
	brazo = 0.0
	brazo2 = 0.0
	inclinacion = 0.0
	boca = 1.0
	destello = 0.0
	aturdido = 0.0
	muerto_t = 0.0
	ultimo = ""
	inv = 1.6
	furia = false
	cola.clear()
	trans = 0.0
	herido = 0.0
	_fin_avisado = false


func pie() -> float:
	return pos


func cabeza() -> Vector2:
	return Vector2(pos, GR - 128)


func cuerpo() -> Vector2:
	return Vector2(pos + 2, GR - 48)


## pS(): las preparaciones se acortan en la fase 2.
func factor() -> float:
	return 1.0 if fase == 1 else 0.78


## pickAtk() (REQ-IWI-016).
func elegir_ataque() -> String:
	if not cola.is_empty():
		var c: String = cola.pop_front()
		ultimo = c
		return c
	var o: Array[String] = ATAQUES_F1 if fase == 1 else ATAQUES_F2
	var a: String = o[pelea.rng.pick_index(o.size())]
	if a == ultimo:
		a = o[(o.find(a) + 1) % o.size()]
	if ultimo.is_empty():
		a = "slam"
	ultimo = a
	return a


## hitIw(d, x, y, crit, pl) (REQ-IWI-011 a 015, REQ-IWI-030).
func golpear(d: float, hx: float, hy: float, crit: bool, de_etsa: bool = false) -> void:
	var ev: GameEvents = pelea.ev
	if st == "dead" or inv > 0:
		ev.tone(180, 0.04, "square", 0.012, 0)
		return
	var c: bool = crit or pelea.rng.randf() < pelea.prob_critico()
	if de_etsa:
		pelea.racha_sube()
	var m: float = (pelea.mult_critico() if c else 1.0) * (1.3 if aturdido > 0 else 1.0)
	var dano: int = GameRng.js_round(d * pelea.run.dmg * m)
	hp -= dano
	destello = 0.07
	if fase == 1 and Vector2(hx, hy).distance_to(cabeza()) < 26:
		herido = 0.35
	pelea.soplo.cargar(dano * 0.13)
	var txt: String = "%d!" % dano if c else str(dano)
	pelea.efectos.flo(hx, hy, txt, Color("#ffd21a") if c else Color("#f4ead8"))
	pelea.efectos.burst(hx, hy, 4, Color("#ffd24a"), 60)
	ev.tone(_vis.randf_range(240, 320), 0.05, "square", 0.02, -100)
	pelea.soplo.avisar_si_listo()
	if hp <= 0:
		_morir()
		return
	if fase == 1 and hp < hp_max * 0.5:
		_pasar_a_fase2()
	if fase == 2 and not furia and hp < hp_max * 0.25:
		_enfurecer()


## IA de updSide(): caminar, estados y daño del aliento; muerto, se hunde 3 s.
func paso(dt: float) -> void:
	var etsa: EtsaLateral = pelea.etsa
	if barra2_t > 0:
		barra2_t = maxf(0.0, barra2_t - dt)
	if st != "dead" and absf(objetivo - pos) > 0.5:
		pos += signf(objetivo - pos) * minf(absf(objetivo - pos), CAMINAR * dt)
		var s_t: float = pelea.s_t
		if floori(s_t * 3) != floori((s_t - dt) * 3):
			pelea.ev.emit_event("thud", [0.04])
			pelea.efectos.burst(pos - 20, GR - 2, 4, Color("#6a4a28"), 40, 20)
		if etsa.x > pos - 80:
			etsa.x = pos - 80
	if trans > 0:
		trans = maxf(0.0, trans - dt)
	if herido > 0:
		herido = maxf(0.0, herido - dt)
	if st == "dead":
		muerto_t += dt
		inclinacion = muerto_t * 10
		if muerto_t > 3 and not _fin_avisado:
			_fin_avisado = true
			animacion_terminada.emit()
		return
	t += dt
	var u: float = clampf(t / dur, 0, 1) if dur > 0 else 1.0
	if aturdido > 0:
		aturdido -= dt
		brazo = 0.5
		inclinacion = 4
		boca = 0.2
	elif st == "roar":
		boca = 1
		brazo = -0.3 + sin(t * 10) * 0.2
		inclinacion = sin(t * 8) * 3
		if t >= dur:
			st = "idle"
			t = 0.0
			dur = 0.6
	elif st == "idle":
		brazo *= 0.9
		brazo2 *= 0.9
		boca = 0.15
		inclinacion = sin(pelea.s_t * 1.2) * 2
		if t >= dur:
			_preparar_ataque()
	elif st == "wind":
		_pose_preparando(u)
		if t >= dur:
			disparar()
	elif st == "atk":
		_pose_atacando()
		if t >= dur:
			_terminar_ataque()
	if st == "atk" and ataque == "inhale" and etsa.x > pie() - 80 and etsa.inv <= 0:
		if pelea.herir(18):
			etsa.x -= 40


## fireIw(): suelta el ataque preparado.
func disparar() -> void:
	var p: PeligrosLateral = pelea.peligros
	var ev: GameEvents = pelea.ev
	st = "atk"
	t = 0.0
	match ataque:
		"slam":
			dur = 0.25
			pelea.temblor = 10
			ev.emit_event("thud", [0.1])
			pelea.efectos.burst(pie() - 50, GR - 4, 16, Color("#6a4a28"), 90, 60)
			p.onda(pie() - 50, -(150 + fase * 25))
			if fase == 2:
				p.onda(pie() - 50, -95)
		"throw":
			dur = 0.25
			SonidosLateral.ruido(ev, 0.2, 400, 1.2, 0.05)
			for i: int in fase:
				p.lanzar_roca(i)
		"sweep":
			dur = 0.55 * factor()
			SonidosLateral.ruido(ev, 0.35, 220, 0.7, 0.07)
			p.barrido(pie() - 20)
		"inhale":
			dur = 2.2
			SonidosLateral.ruido(ev, 2.2, 300, 0.5, 0.06)
		"orbs":
			dur = 0.4
			ev.tone(200, 0.5, "triangle", 0.05, -120)
			for i: int in 4 if furia else 3:
				p.espiritu(i)
		_:
			dur = 0.3
			SonidosLateral.ruido(ev, 0.3, 300, 1, 0.06)


## Aturdir y dejarlo quieto (Soplo del Sol y Yápankam).
func aturdir(s: float) -> void:
	aturdido = maxf(aturdido, s)
	st = "idle"
	t = 0.0
	dur = s


func _preparar_ataque() -> void:
	var ev: GameEvents = pelea.ev
	ataque = elegir_ataque()
	st = "wind"
	if ataque == "slam" or ataque == "sweep":
		SonidosLateral.grunido(ev, _vis)
	elif ataque == "inhale":
		SonidosLateral.rugido(ev, false)
	t = 0.0
	dur = (PREP[ataque] as float) * factor()
	if ataque == "debris":
		pelea.peligros.marcar_escombros(4 + fase, dur)
	if ataque == "slam":
		SonidosLateral.ruido(ev, 0.4, 80, 0.8, 0.04)
	if ataque == "inhale":
		pelea.decir("¡Te jala! Corre a la izquierda o usa el Tantar", 2)


func _pose_preparando(u: float) -> void:
	match ataque:
		"slam":
			brazo = -1.6 * u
			inclinacion = 6 * u
		"throw":
			brazo2 = -1.4 * u
		"sweep":
			brazo = 0.8 * u
			inclinacion = -4 * u
		"inhale":
			boca = u
			inclinacion = -3 * u
		_:
			brazo = -1 * u
			brazo2 = -1 * u


func _pose_atacando() -> void:
	if ataque == "slam":
		brazo = 0.6
		inclinacion = -5
	elif ataque == "sweep":
		brazo = 1.5
	elif ataque == "inhale":
		boca = 1


## Espera tras el ataque y, cada 4 (fase 1) o 3 (fase 2), cambio de posición.
func _terminar_ataque() -> void:
	st = "idle"
	t = 0.0
	if not cola.is_empty():
		dur = 0.45
	elif fase == 1:
		dur = 1.15
	else:
		dur = 0.65 if furia else 0.8
	ataque = ""
	if cola.is_empty():
		cuenta += 1
		if cuenta >= (4 if fase == 1 else 3):
			cuenta = 0
			objetivo = IWX if objetivo > IWX + 8 else IWX + 24
			dur += 0.7
			var s: String = "Iwia retrocede" if objetivo > pos else "¡Iwia avanza!"
			pelea.efectos.flo(pos - 20, GR - 150, s, Color("#ff8a6a"))


func _morir() -> void:
	hp = 0
	st = "dead"
	muerto_t = 0.0
	pelea.temblor = 14
	pelea.efectos.burst(pie() - 10, GR - 100, 60, Color("#1a0f24"), 160)
	pelea.ev.tone(70, 1.5, "sawtooth", 0.08, -40)
	SonidosLateral.ruido(pelea.ev, 1.2, 200, 0.7, 0.1)


func _pasar_a_fase2() -> void:
	hp = hp_max * 0.5
	barra2_t = 1.2
	objetivo = IWX + 24
	cuenta = 0
	fase = 2
	trans = 1.15
	st = "roar"
	t = 0.0
	dur = 1.6
	inv = 1.6
	pelea.peligros.ondas.clear()
	pelea.peligros.sweeps.clear()
	pelea.temblor = 12
	pelea.ev.tone(60, 1.2, "sawtooth", 0.08, -20)
	SonidosLateral.rugido(pelea.ev, true)
	pelea.aliados.lanzar_todas(14.0, -0.3, true)
	pelea.aliados.ast_t = 4.0
	pelea.dialogo_fase2()


func _enfurecer() -> void:
	furia = true
	st = "roar"
	t = 0.0
	dur = 1.4
	inv = 1.4
	cola = CADENA_FURIA.duplicate()
	pelea.temblor = 12
	pelea.ev.tone(55, 1.2, "sawtooth", 0.08, -20)
	SonidosLateral.rugido(pelea.ev, false)
	pelea.decir("¡Iwia se enfurece! Ataques en cadena: mira las señales", 3)


## Imagen con todos sus píxeles visibles pintados de `col` (el source-atop del .tsx).
static func tenido(im: Image, col: Color) -> Image:
	var clave: String = "%d|%s" % [im.get_instance_id(), col.to_html()]
	if _tintes.has(clave):
		return _tintes[clave]
	var out: Image = im.duplicate()
	if out.is_compressed():
		out.decompress()
	out.convert(Image.FORMAT_RGBA8)
	for yy: int in out.get_height():
		for xx: int in out.get_width():
			var a: float = out.get_pixel(xx, yy).a
			if a > 0:
				out.set_pixel(xx, yy, Color(col.r, col.g, col.b, a))
	_tintes[clave] = out
	return out


func _draw() -> void:
	if pelea == null or pelea.run == null:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	_avisos(_g)
	var dead: bool = st == "dead"
	var gy: float = GR + (muerto_t * 12 if dead else 0.0)
	_dibujar_iwia(_g, pie(), gy, maxf(0, 1 - muerto_t / 3) if dead else 1.0)
	if aturdido > 0:
		for i: int in 4:
			var a: float = pelea.s_t * 5 + i * 1.6
			var c: Vector2 = cabeza()
			_g.rect(c.x + cos(a) * 26, c.y - 28 + sin(a) * 4, 2, 2, Color("#ffd21a"))


## Avisos de los ataques y marcas del suelo (telegráfos de drawSide()).
func _avisos(g: Gfx) -> void:
	if st == "wind" and ataque == "slam":
		g.fill_style = Gfx.rgba(255, 60, 30, 0.2 + 0.3 * (t / dur))
		g.fill_rect(0, GR - 6, pie() - 50, 6)
	if st == "wind" and ataque == "sweep":
		g.fill_style = Gfx.rgba(255, 220, 60, 0.2 + 0.2 * sin(t * 20))
		g.fill_rect(0, GR - 36, 210, 36)
		g.tx("¡A LA RAMA ALTA O DASH!", 105, GR - 50, Color("#ffe58a"), 8, 1)
	if st == "wind" and ataque == "inhale":
		g.tx("¡ALIENTO! Aléjate", 105, 40, Color("#ffe58a"), 9, 1)
	if st == "wind" and ataque == "orbs":
		g.tx("¡ESPÍRITUS! Dispárales o usa el Tantar", 105, 40, Color("#d8c0ff"), 9, 1)
		g.fill_style = Gfx.rgba(150, 90, 255, 0.25 + 0.25 * sin(t * 18))
		g.ell(pie() - 10, GR - 108, 14, 22)
	for m: LateralDatos.Marca in pelea.peligros.marks:
		var pp: float = 0.4 + 0.4 * sin(m.t * 20)
		g.stroke_style = Gfx.rgba(255, 80, 40, pp)
		g.line_width = 1
		g.stroke_ellipse(m.x, m.y - 1, 7, 2)
		if m.tope > 0:
			g.fill_style = Gfx.rgba(255, 60, 30, pp * 0.3)
			g.fill_rect(m.x - 1, 0, 2, m.y)


## drawIwiaBoss(fx, gy, alpha): sprite v16 a 3x con aplastamiento, tintes, ojos y boca.
func _dibujar_iwia(g: Gfx, fx: float, gy: float, alpha: float) -> void:
	var s_t: float = pelea.s_t
	var moving: bool = absf(objetivo - pos) > 0.5 and st != "dead"
	var im: Image = Sprites.iwia16_frame("walk" if moving else "idle", s_t)
	var dw: float = im.get_width() * ESCALA
	var dh: float = im.get_height() * ESCALA
	var sq: float = clampf(-brazo, -1.6, 1.6) * 0.035
	sq += -0.06 if st == "atk" and ataque == "slam" else 0.0
	var inh: float = 0.04 * sin(s_t * 30) if st == "atk" and ataque == "inhale" else 0.0
	g.save()
	g.global_alpha = alpha
	g.translate(Gfx.r0(fx), Gfx.r0(gy))
	g.rotate(inclinacion * 0.012)
	g.scale(1 - sq * 0.5 + inh, 1 + sq)
	if fase == 2:
		g.fill_style = Gfx.rgba(150, 60, 220, 0.16 + 0.08 * sin(s_t * 4))
		g.ell(0, -dh * 0.45, dw * 0.55, dh * 0.5)
	g.fill_style = Gfx.rgba(0, 0, 0, 0.35)
	g.ell(0, 0, dw * 0.38, 5)
	var x0: float = -23 * ESCALA
	var y0: float = -(dh - 1)
	var dst := Rect2(x0, y0, dw, dh)
	var src := Rect2(Vector2.ZERO, im.get_size())
	g.image_region(im, src, dst)
	if fase == 2:
		g.global_alpha = alpha * (0.22 + 0.1 * sin(s_t * 6))
		g.image_region(tenido(im, Color("#a040ff")), src, dst)
		g.global_alpha = alpha
	if destello > 0 or herido > 0.08:
		g.global_alpha = alpha * 0.65
		g.image_region(tenido(im, Color.WHITE), src, dst)
		g.global_alpha = alpha
	if st == "wind" or st == "roar" or furia:
		var eg: float = 0.5 + 0.5 * sin(t * 24) if st == "wind" else 0.8
		g.fill_style = Gfx.rgba(255, 80 if fase == 2 else 190, 30, eg)
		g.fill_rect(x0 + 18 * ESCALA, y0 + 11 * ESCALA, 2 * ESCALA, 2 * ESCALA)
		g.fill_rect(x0 + 26 * ESCALA, y0 + 11 * ESCALA, 2 * ESCALA, 2 * ESCALA)
	if boca > 0.35:
		var a: float = minf(0.85, boca)
		g.fill_style = Gfx.rgba(200, 80, 255, a) if fase == 2 else Gfx.rgba(255, 110, 40, a)
		g.ell(0, y0 + 18 * ESCALA, 13 * boca + 4, 3 + 5 * boca)
	if brazo2 < -0.5:
		g.rect(x0 + 40 * ESCALA, y0 + 6 * ESCALA, 8, 8, Color("#6a4a28"))
		g.rect(x0 + 40 * ESCALA, y0 + 6 * ESCALA, 8, 2, Color("#9a7448"))
	g.restore()
