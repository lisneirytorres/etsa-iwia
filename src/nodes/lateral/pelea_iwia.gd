class_name PeleaIwia
extends Node2D
## Pelea final con Iwia en vista lateral (escena "side" del prototipo): startSide() L1937,
## updSide() L1980-L2062, sHurt() L2072, la racha (L851-L866), el diálogo automático de la
## fase 2 (openDlg/updDlg/dlgBox) y el reparto del dibujo entre los nodos hijos.
## Contrato: el juego llama preparar() una vez y paso() en cada cuadro en que el mundo
## avanza (sin pausa ni capas); toda la lógica corre en paso(). `completada` se emite
## cuando Iwia muere y termina su animación (3 s). Vive en un SubViewport de 320 x 180.

signal completada

const GR: float = LateralDatos.GR
const ESCENARIO: Dictionary = {
	"sat": 0.6, "dark": 0.15, "birds": 0, "huts": 0, "fire": false, "sky": 3, "ruin": false
}
const DIALOGO_FASE2: Array[Dictionary] = [
	{"w": "IE", "t": "¡Esas aves eran MÍAS! ¡Las devoraré otra vez!"},
	{"w": "E", "t": "Nunca fueron tuyas. ¡Aves, conmigo!"},
]
## Letras por segundo del diálogo (d.t * 45).
const LETRAS_S: float = 45.0

var run: RunState
var ev: GameEvents
var rng: GameRng
var tactil: bool = false
## sT del prototipo: segundos desde que empezó la escena.
var s_t: float = 0.0
var aviso: String = ""
var aviso_t: float = 0.0
var temblor: float = 0.0
var herida_fl: float = 0.0
var racha: int = 0
var raton: Vector2 = Vector2(160, 90)
var raton_usado: float = 0.0
## Diálogo de la fase 2 (ov = "dialog" del prototipo).
var dlg_lineas: Array[Dictionary] = []
var dlg_i: int = 0
var dlg_t: float = 0.0

var _dlg_fin: Callable = Callable()
var _completada_emitida: bool = false
var _vis := RandomNumberGenerator.new()

@onready var mundo: Node2D = $Mundo
@onready var fondo: LayeredCanvas = $Mundo/Fondo
@onready var iwia: IwiaLateral = $Mundo/Iwia
@onready var peligros: PeligrosLateral = $Mundo/Peligros
@onready var etsa: EtsaLateral = $Mundo/Etsa
@onready var aliados: AliadosLateral = $Mundo/Aliados
@onready var soplo: SoploDelSol = $Mundo/SoploDelSol
@onready var efectos: EfectosLateral = $Mundo/Efectos
@onready var hud: HudLateral = $Hud


## startSide(): deja la pelea lista. Se llama una vez, ya dentro del árbol.
func preparar(p_run: RunState, p_ev: GameEvents, p_rng: GameRng, p_tactil: bool) -> void:
	run = p_run
	ev = p_ev
	rng = p_rng
	tactil = p_tactil
	for n: Node in [iwia, peligros, etsa, aliados, soplo, efectos, hud]:
		n.set("pelea", self)
	fondo.painter = _pintar_fondo
	if not iwia.animacion_terminada.is_connected(_al_terminar_iwia):
		iwia.animacion_terminada.connect(_al_terminar_iwia)
	s_t = 0.0
	racha = 0
	etsa.iniciar()
	iwia.iniciar()
	peligros.vaciar()
	aliados.iniciar()
	soplo.iniciar()
	efectos.vaciar()
	temblor = 8.0
	ev.emit_event("thud", [0.1])
	ev.tone(70, 1.1, "sawtooth", 0.07, -30)
	SonidosLateral.rugido(ev, true)
	decir_b(
		"¡Salta las ondas (W/Espacio) y dispara a la cabeza!",
		"¡Salta las ondas con Salto y dispara con Atacar!",
		3.5
	)
	_redibujar()


## Un cuadro de la pelea (update() + updSide() del prototipo).
func paso(dt: float, f: InputFrame) -> void:
	if run == null:
		return
	_global(dt)
	raton = f.mouse_pos
	raton_usado = f.mouse_used
	if run.hp > 0.0:
		if dialogo_abierto():
			_paso_dialogo(dt, f)
		else:
			_paso_lateral(dt, f)
	_redibujar()


## Ganchos de depuración y pruebas.
func estado() -> Dictionary:
	return {
		"iw_hp": iwia.hp,
		"iw_max": iwia.hp_max,
		"fase": iwia.fase,
		"ataque": iwia.ataque,
		"iw_estado": iwia.st,
		"iw_pos": iwia.pos,
		"furia": iwia.furia,
		"etsa_x": etsa.x,
		"etsa_y": etsa.y,
		"en_suelo": etsa.gr,
		"sol": soplo.carga,
		"sol_listo": soplo.listo,
		"racha": racha,
		"dialogo": dialogo_abierto(),
	}


## T(teclado, táctil).
func texto(k: String, t: String) -> String:
	return t if tactil else k


## say(): en la vista lateral el aviso dura lo pedido (sin el tope de 3,2 s).
func decir(s: String, d: float = 2.6) -> void:
	aviso = s
	aviso_t = d


## sayB(): aviso con versión táctil.
func decir_b(k: String, t: String, d: float) -> void:
	decir(texto(k, t), d)


## critCh() y critMul() con la racha (REQ-CMB-022).
func prob_critico() -> float:
	return minf(0.6, run.crit + 0.03 * racha)


func mult_critico() -> float:
	return 2.0 + 0.1 * racha


## rachaUp() (REQ-CMB-022, REQ-CMB-023).
func racha_sube() -> void:
	if racha >= 10:
		return
	racha += 1
	if racha == 5 or racha == 10:
		var s: String = "¡Racha máxima! x3" if racha == 10 else "¡Racha x5!"
		efectos.flo(etsa.x, etsa.y - 40, s, Color("#ffb21a"))
	if racha >= 3 and not run.flags.has("tipRacha"):
		run.flags.append("tipRacha")
		decir("¡Racha! Golpes seguidos sin recibir daño suben tu crítico", 3.2)


## rachaReset() (REQ-CMB-024).
func racha_reinicia() -> void:
	if racha >= 3:
		efectos.flo(etsa.x, etsa.y - 46, "Racha perdida", Color("#c9b48c"))
	racha = 0


## sHurt(d): daño a Etsa en la vista lateral (REQ-IWI-026). Devuelve si la hirió.
func herir(d: float) -> bool:
	if etsa.inv > 0 or etsa.dash > 0 or iwia.st == "dead":
		return false
	if etsa.golpe_al_escudo(etsa.x, etsa.y - 16):
		return false
	var dano: int = GameRng.js_round(d * (0.75 if run.has_bird("mirlo") else 1.0))
	run.hp -= dano
	racha_reinicia()
	etsa.inv = 0.9
	temblor = maxf(temblor, 6.0)
	herida_fl = 0.3
	ev.hit_stop(0.06)
	efectos.flo(etsa.x, etsa.y - 34, "-%d" % dano, Color("#ff5a4a"))
	ev.tone(150, 0.2, "sawtooth", 0.06, -70)
	efectos.burst(etsa.x, etsa.y - 14, 10, Color("#ff6a4a"), 80, 40)
	if run.hp <= 0:
		run.hp = 0
		ev.tone(80, 0.8, "sawtooth", 0.07, -40)
		ev.defeat()
	return true


## heal(n).
func curar(n: float) -> void:
	var h: float = minf(run.max_hp - run.hp, n)
	run.hp += h
	if h > 0:
		efectos.flo(etsa.x, etsa.y - 34, "+%d" % GameRng.js_round(h), Color("#7cff7a"))
	efectos.burst(etsa.x, etsa.y - 12, 10, Color("#7cff7a"), 50)


## sideAim() (REQ-IWI-007): dirección unitaria desde 16 px sobre los pies de Etsa.
func apuntar() -> Vector2:
	var origen := Vector2(etsa.x, etsa.y - 16)
	if raton_usado > 0:
		return _dir(raton - origen)
	if tactil:
		var meta: Vector2 = iwia.cabeza()
		for o: LateralDatos.Espiritu in peligros.orbs:
			if Vector2(o.x - etsa.x, o.y - etsa.y).length() < 90:
				meta = Vector2(o.x, o.y)
				break
		return _dir(meta - origen)
	return Vector2(0.97 if etsa.fx >= 0 else -0.97, -0.24)


## openDlg(L, end, undefined, true): diálogo automático; el mundo se detiene mientras dura.
func abrir_dialogo(lineas: Array[Dictionary], fin: Callable) -> void:
	dlg_lineas = lineas.duplicate()
	dlg_i = 0
	dlg_t = 0.0
	_dlg_fin = fin


func dialogo_abierto() -> bool:
	return dlg_i < dlg_lineas.size()


## Al pasar a la fase 2: diálogo y, al cerrarlo, el aviso de ayuda (REQ-IWI-014).
func dialogo_fase2() -> void:
	abrir_dialogo(DIALOGO_FASE2, _tras_dialogo_fase2)


func _tras_dialogo_fase2() -> void:
	if run.has_amulet() and run.dove > 0:
		decir_b(
			"¡Todas tus aves te ayudan! · V: llama a Yápankam",
			"¡Todas tus aves te ayudan! · toca Paloma: llama a Yápankam",
			3.5
		)
	else:
		decir("¡Sigue en pie! Cuidado con el barrido, su aliento y los espíritus", 3.2)


static func _dir(v: Vector2) -> Vector2:
	var d: float = v.length()
	return v / (d if d != 0.0 else 1.0)


## Parte común de update(): reloj de escena, avisos, destellos, temblor y efectos.
func _global(dt: float) -> void:
	s_t += dt
	aviso_t -= dt
	herida_fl -= dt
	etsa.rel_flash -= dt
	temblor = maxf(0.0, temblor - dt * 25)
	efectos.paso(dt)


func _paso_lateral(dt: float, f: InputFrame) -> void:
	run.add_time(dt)
	var izq: bool = f.move.x < -0.3
	var der: bool = f.move.x > 0.3
	etsa.antes(dt, f)
	iwia.inv -= dt
	iwia.destello -= dt
	if f.weapon_switch:
		etsa.wpn = 1 - etsa.wpn
	if f.eat:
		_comer()
	if f.call_dove:
		aliados.llamar_paloma()
	if f.reload_hit() and etsa.ammo < run.ammo_max:
		etsa.ammo = run.ammo_max
		etsa.ammo_t = 0.0
		etsa.rel_flash = 0.28
		ev.tone(880, 0.06, "square", 0.025, 200)
	if f.sun:
		soplo.usar()
	soplo.paso(dt)
	etsa.mover(dt, f, izq, der)
	if f.attack and f.attack_allowed and etsa.cd <= 0 and not etsa.sh:
		etsa.atacar()
	_dardos(dt)
	iwia.paso(dt)
	peligros.paso(dt)
	_contacto()
	aliados.paso(dt)


## Dardos contra Iwia, rocas y espíritus (REQ-IWI-010, REQ-IWI-023).
func _dardos(dt: float) -> void:
	var cab: Vector2 = iwia.cabeza()
	var cuerpo: Vector2 = iwia.cuerpo()
	for p: LateralDatos.Dardo in etsa.dardos:
		p.x += p.vx * dt
		p.y += p.vy * dt
		p.life -= dt
		if p.life <= 0:
			continue
		var en_cabeza: bool = Vector2(p.x, p.y).distance_to(cab) < 24
		var dx: float = (p.x - cuerpo.x) / IwiaLateral.CUERPO_RX
		var dy: float = (p.y - cuerpo.y) / IwiaLateral.CUERPO_RY
		if en_cabeza or dx * dx + dy * dy < 1:
			p.life = 0
			if en_cabeza:
				iwia.golpear(p.dmg * 1.5, p.x, p.y, false, true)
				if rng.randf() < 0.3:
					efectos.flo(p.x, p.y - 8, "¡Cabeza!", Color("#ffd21a"))
			else:
				iwia.golpear(p.dmg, p.x, p.y, false, true)
		for r: LateralDatos.Roca in peligros.rocks:
			if Vector2(r.x - p.x, r.y - p.y).length() < r.r + 2:
				p.life = 0
		for o: LateralDatos.Espiritu in peligros.orbs:
			if p.life > 0 and o.hp > 0 and Vector2(o.x - p.x, o.y - p.y).length() < 8:
				p.life = 0
				o.hp -= 1
				efectos.burst(o.x, o.y, 5, Color("#b48cff"), 50)
				if o.hp <= 0:
					soplo.cargar(3)
					ev.tone(700, 0.08, "triangle", 0.03, 200)
	etsa.dardos = etsa.dardos.filter(
		func(p: LateralDatos.Dardo) -> bool:
			return p.life > 0 and p.x > -10 and p.x < Gfx.W + 10 and p.y > -20 and p.y < Gfx.H
	)


## Contacto con Iwia quieto (REQ-IWI-025).
func _contacto() -> void:
	if (
		etsa.x > iwia.pie() - 76
		and etsa.y > GR - 100
		and iwia.st != "dead"
		and absf(iwia.objetivo - iwia.pos) < 0.5
	):
		if herir(14):
			etsa.x -= 24
			etsa.vx = -100


## eat(): comer un chontaduro.
func _comer() -> void:
	if etsa.eat_cd > 0:
		return
	if run.cht <= 0:
		decir(
			texto(
				"No tienes chontaduros. Cosecha en las palmeras de chonta (G)",
				"No tienes chontaduros. Cosecha en las palmeras de chonta (toca Cosechar)"
			),
			2.4
		)
		return
	if run.hp >= run.max_hp:
		decir("Ya tienes la vida llena", 1.4)
		return
	run.cht -= 1
	etsa.eat_cd = 1.0
	curar(30)
	ev.tone(660, 0.1, "sine", 0.04, 200)


## updDlg(): Enter/Espacio/clic completa o avanza; Shift x3; Retroceso; Tab cierra.
func _paso_dialogo(dt: float, f: InputFrame) -> void:
	dlg_t += dt * (3.0 if f.fast else 1.0)
	var tf: float = (dlg_lineas[dlg_i]["t"] as String).length() / LETRAS_S
	var lleno: bool = dlg_t >= tf
	if f.back:
		if dlg_i - 1 > -1:
			dlg_i -= 1
			dlg_t = (dlg_lineas[dlg_i]["t"] as String).length() / LETRAS_S
			ev.tone(330, 0.04, "square", 0.015, 0)
		return
	if f.skip:
		_cerrar_dialogo()
		return
	if f.confirm or f.click:
		if not lleno:
			dlg_t = tf
		else:
			_siguiente_linea()
		return
	if lleno and dlg_t > tf + 1.8:
		_siguiente_linea()


func _siguiente_linea() -> void:
	dlg_i += 1
	dlg_t = 0.0
	if dlg_i >= dlg_lineas.size():
		_cerrar_dialogo()


func _cerrar_dialogo() -> void:
	dlg_lineas.clear()
	dlg_i = 0
	ev.emit_event("guard", [])
	if not run.flags.has("kh"):
		run.flags.append("kh")
	if _dlg_fin.is_valid():
		var fin: Callable = _dlg_fin
		_dlg_fin = Callable()
		fin.call()


func _al_terminar_iwia() -> void:
	if _completada_emitida:
		return
	_completada_emitida = true
	completada.emit()


func _redibujar() -> void:
	# Temblor: el mundo se corre un entero al azar en [-temblor, temblor]; el HUD no.
	var sx: float = Gfx.r0(_vis.randf_range(-temblor, temblor)) if temblor > 0 else 0.0
	var sy: float = Gfx.r0(_vis.randf_range(-temblor, temblor)) if temblor > 0 else 0.0
	mundo.position = Vector2(sx, sy)
	fondo.refresh(Scenery.saturation(ESCENARIO))
	queue_redraw()
	for n: CanvasItem in [iwia, peligros, etsa, aliados, soplo, efectos, hud]:
		n.queue_redraw()


## drawSide() L3636-L3642: fondo (capa 0, se desatura a 0,6) y, encima, oscurecido,
## relámpago, suelo con matas (semilla 44) y plataformas (capa 1).
func _pintar_fondo(g: Gfx, capa: int) -> void:
	if capa == 0:
		Scenery.scenery(g, ESCENARIO, 0.0, "all")
		return
	Scenery.scenery_dark(g, ESCENARIO)
	if sin(s_t * 0.9) > 0.995:
		g.fill_style = Gfx.rgba(255, 255, 255, 0.25)
		g.fill_rect(0, 0, Gfx.W, Gfx.H)
	g.rect(0, GR, Gfx.W, 20, Color("#2a1c10"))
	g.rect(0, GR, Gfx.W, 2, Color("#245028"))
	var sr := SeededRng.new(44)
	var x: int = 0
	while x < Gfx.W:
		var y: float = GR - 2 - sr.next_float() * 3
		g.rect(x, y, 2, 4, Color("#2a6a30") if sr.next_float() < 0.5 else Color("#1e4a24"))
		x += 5
	for p: Vector3 in LateralDatos.PLAT:
		g.rect(p.x, p.y, p.z, 4, Color("#5a3a20"))
		g.rect(p.x, p.y, p.z, 1, Color("#7a542c"))
		var i: int = 0
		while i < p.z:
			g.rect(p.x + i + 1, p.y - 3, 4, 3, Color("#3a6a30"))
			i += 6
