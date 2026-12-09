class_name Pantalla
extends Node2D
## HUD y capas de la 4.1 con nodos, en un CanvasLayer (320 x 180). Dibuja lo mismo que
## HudView (menú, tiempo, plumas, arma, vida, dardos, experiencia, accesos, minimapa,
## chontaduros, carteles, silencio y mira) leyendo los nodos del nivel, y las capas del
## juego actual con OverlayView (pausa, Mis aves, mejora, códice y derrota).

const W: int = Gfx.W
const H: int = Gfx.H
const TS: int = TileMapData.TS
const C_TEXT: Color = HudView.C_TEXT
const C_KEY: Color = HudView.C_KEY
const C_GOLD: Color = HudView.C_GOLD

var _g: Gfx


func _ready() -> void:
	_g = Gfx.new(self)


func _process(_dt: float) -> void:
	queue_redraw()


func _nivel() -> NivelPrueba:
	return get_tree().get_first_node_in_group("nivel") as NivelPrueba


## Botón de la pantalla en ese punto (HUD o capa), o -1.
func boton_en(p: Vector2) -> int:
	return _g.button_at(p) if _g != null else -1


func _draw() -> void:
	var n: NivelPrueba = _nivel()
	if n == null or n.layout == null:
		return
	var g: Gfx = _g
	g.begin()
	var capa: bool = n.flow.overlay != ""
	# La pantalla mide 320 x 180 píxeles (W x H); (0, 0) es la esquina de arriba a la izquierda.
	# tx(texto, x, y, color, tamaño 8, alineación): 0 = izquierda, 1 = centrado, 2 = derecha.
	Sprites.frame_box(g, 2, 2, 32, 12)
	g.tx("Menú", 18, 4, C_TEXT, 8, 1)
	g.button(2, 2, 32, 12, HudView.MENU_BUTTON)
	Sprites.frame_box(g, W - 38, 2, 36, 12)
	g.tx(HudView.fmt(n.run.time), W - 20, 4, C_TEXT, 8, 1)
	_abajo(g, n, capa)
	_minimapa(g, n)
	_plumas(g, n)
	if not capa:
		_carteles(g, n)
		_zona(g, n)
		_mira(g, n)
	if n.synth != null and n.synth.muted:
		# Color("#rrggbb"): rojo, verde y azul en hexadecimal (00 a ff). #a89878 = beige grisáceo.
		g.tx("Silencio (M)", W - 40, 16, Color("#a89878"), 8, 2)
	if capa:
		OverlayView.draw(g, n.flow, false)
		if n.etsa.aviso_recarga(n.s_t) and n.etsa.recarga_fija:
			g.tx("C: recargar", 50, 4, C_GOLD, 8, 0)


## HudView._bottom(): arma, vida, dardos, aviso de recarga, experiencia y accesos.
func _abajo(g: Gfx, n: NivelPrueba, capa: bool) -> void:
	var e: EtsaBody = n.etsa
	var run: RunState = n.run
	# by = borde de arriba del panel de abajo: 36 píxeles desde el borde de abajo (H).
	var by: float = H - 36
	Sprites.frame_box(g, 2, by, 152, 34)
	g.rect(6, by + 4, 18, 18, Color("#24180e"))
	Sprites.w_icon(g, e.arma, 15, by + 12)
	# save()/restore(): guarda y recupera el estado de dibujo; global_alpha 0.6 = 60 % visible.
	g.save()
	g.global_alpha = 0.6
	Sprites.w_icon(g, 1 - e.arma, 12, by + 27)
	g.restore()
	g.tx("Q", 23, by + 22, C_KEY, 8, 0)
	var hpk: float = clampf(run.hp / run.max_hp, 0, 1)
	# Barra de vida de 48 px: fondo rojo oscuro, relleno rojo (largo según hpk) y brillo rosado.
	g.rect(28, by + 5, 48, 5, Color("#3a1010"))
	g.rect(28, by + 5, 48 * hpk, 5, Color("#e84a4a"))
	g.rect(28, by + 5, 48 * hpk, 1, Color("#ff8a7a"))
	g.tx("%d/%d" % [ceili(run.hp), roundi(run.max_hp)], 78, by + 2, C_TEXT, 8, 0)
	var manual: bool = e.recarga_manual
	# Dardos: crema si quedan (dorado al recargar a mano); #3a2a1a = marrón, dardo gastado.
	var col: Color = C_GOLD if manual and e.recarga_brillo > 0 else Color("#e8dcc0")
	for i: int in run.ammo_max:
		g.rect(28 + i * 4, by + 13, 2, 6, col if i < e.municion else Color("#3a2a1a"))
	var ax: float = 28 + run.ammo_max * 4 + 2
	if e.arma == 1:
		g.tx("Nanki", ax, by + 12, Color("#c9b48c"), 8, 0)
	elif manual:
		g.tx("%d/%d" % [e.municion, run.ammo_max], ax, by + 12, col, 8, 0)
	if not capa and e.aviso_recarga(n.s_t):
		g.tx("C: recargar", 28, by - 10, C_GOLD, 8, 0)
	var ek: float = clampf(float(run.exp) / Progression.next_exp(run), 0, 1)
	# Barra de experiencia: fondo azul casi negro y relleno celeste (#5ae8f0).
	g.rect(28, by + 25, 64, 3, Color("#0a2028"))
	g.rect(28, by + 25, 64 * ek, 3, Color("#5ae8f0"))
	g.tx("Nv %d" % run.level, 94, by + 22, Color("#5ae8f0"), 8, 0)
	_accesos(g, n, by)


func _marco(g: Gfx, x: float, y: float) -> void:
	# Cuadro de 14 x 14 px: fondo marrón casi negro y 4 bordes de 1 px en marrón claro.
	g.rect(x, y, 14, 14, Color("#1a120c"))
	g.rect(x, y, 14, 1, Color("#8a5a2a"))
	g.rect(x, y + 13, 14, 1, Color("#8a5a2a"))
	g.rect(x, y, 1, 14, Color("#8a5a2a"))
	g.rect(x + 13, y, 1, 14, Color("#8a5a2a"))


func _fin_marco(g: Gfx, x: float, y: float, tecla: String, frac: float) -> void:
	if frac > 0:
		# Gfx.rgba(r, g, b, a): r, g, b de 0 a 255; a = opacidad (0 a 1). Aquí: negro al 65 %.
		g.rect(x + 1, y + 1, 12, 12 * clampf(frac, 0, 1), Gfx.rgba(0, 0, 0, 0.65))
	g.tx(tecla, x + 13, y + 7, C_KEY, 8, 2)


## HudView._slots(): dash, Tantar, Yápankam y escudo de plumas.
func _accesos(g: Gfx, n: NivelPrueba, by: float) -> void:
	var run: RunState = n.run
	_marco(g, 118, by + 3)
	g.save()
	g.global_alpha = 1.0 if run.has_bird("ermitano") else 0.35
	# Flecha color hueso del dash: opaca si tiene el ermitaño; si no, al 35 % (apagada).
	g.rect(121, by + 9, 7, 2, Color("#e8e0d0"))
	g.rect(126, by + 7, 2, 6, Color("#e8e0d0"))
	g.restore()
	_fin_marco(g, 118, by + 3, "⇧", 0.0)
	_marco(g, 135, by + 3)
	g.fill_style = Color("#8a5a2a")
	g.ell(141, by + 10, 3, 5)
	g.rect(140, by + 8, 2, 1, Color("#b5201c"))
	_fin_marco(g, 135, by + 3, "F", 1 - n.etsa.estamina / Player.STAMINA_MAX)
	_marco(g, 118, by + 18)
	g.save()
	g.global_alpha = 1.0 if run.has_amulet() and run.dove > 0 else 0.35
	BirdsDraw.bird(g, Vector2(125, by + 26), "paloma", 0, false, 1)
	g.restore()
	_fin_marco(g, 118, by + 18, "V", 0.0)
	_marco(g, 135, by + 18)
	var con_plumas: bool = run.has_bird("guacamayo")
	if con_plumas:
		BirdsDraw.feather_ico(g, Vector2(141, by + 26), "guacamayo", -0.5)
	_fin_marco(g, 135, by + 18, "", 0.0)


## HudView._minimap(): ventana de 48 x 28 casillas alrededor de Etsa con puntos.
func _minimapa(g: Gfx, n: NivelPrueba) -> void:
	var m: TileMapData = n.layout.map
	# Ventana de 48 x 28 casillas (menos si el mapa es chico); cada casilla es 1 píxel.
	var mw: int = mini(48, m.width)
	var mh: int = mini(28, m.height)
	# Esquina del minimapa: 54 px desde la derecha y 34 px desde abajo.
	var mx0: float = W - 54
	var my0: float = H - 34
	Sprites.frame_box(g, mx0, my0, 52, 32)
	var p: Vector2 = n.etsa.global_position
	# Primera casilla de la ventana, con Etsa al centro; clampi impide salirse del mapa.
	var sx0: int = clampi(floori(p.x / TS) - mw / 2, 0, m.width - mw)
	var sy0: int = clampi(floori(p.y / TS) - mh / 2, 0, m.height - mh)
	g.image_region(n.pintor.mini_img, Rect2(sx0, sy0, mw, mh), Rect2(mx0 + 2, my0 + 2, mw, mh))
	var ctx: Dictionary = {"sx0": sx0, "sy0": sy0, "mw": mw, "mh": mh, "x": mx0, "y": my0}
	for e: Node in get_tree().get_nodes_in_group("enemigos"):
		# Puntos: rojo = enemigos, dorado = plumas, blanco = salida, turquesa = personajes.
		_punto(g, ctx, (e as Node2D).global_position, Color("#ff3a2a"), 1)
	for f: Node in get_tree().get_nodes_in_group("plumas"):
		if not (f as Pluma).hecha:
			_punto(g, ctx, (f as Node2D).global_position, C_GOLD, 2)
	if n.salida.abierta:
		_punto(g, ctx, n.salida.global_position, Color.WHITE, 2)
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		var npc: Npc = nodo as Npc
		if not npc.hecho and npc.visto:
			_punto(g, ctx, npc.global_position, Color("#5ae8d0"), 2)
	# Parpadeo: s_t * 4 cambia de entero 4 veces por segundo y % 2 alterna entre 0 y 1;
	# Etsa se ve blanco o verde menta (#2fd39a).
	var parpadeo: bool = floori(n.s_t * 4) % 2 == 1
	_punto(g, ctx, p, Color.WHITE if parpadeo else Color("#2fd39a"), 2)
	if n.chonta_t > 0:
		Sprites.frame_box(g, W - 54, H - 48, 52, 13)
		# Chontaduro: cuadrito naranja rojizo con tallo verde; el texto va en naranja claro.
		g.rect(W - 49, H - 44, 4, 5, Color("#d8401c"))
		g.rect(W - 48, H - 45, 2, 1, Color("#3a7a30"))
		g.tx("x%d (R)" % n.run.cht, W - 42, H - 46, Color("#ffb08a"), 8, 0)


func _punto(g: Gfx, ctx: Dictionary, en: Vector2, c: Color, s: int) -> void:
	var dx: int = floori(en.x / TS) - (ctx["sx0"] as int)
	var dy: int = floori(en.y / TS) - (ctx["sy0"] as int)
	if dx >= 0 and dy >= 0 and dx < (ctx["mw"] as int) and dy < (ctx["mh"] as int):
		var x0: float = ctx["x"]
		var y0: float = ctx["y"]
		# s >> 1 = s dividido entre 2 (sin decimales): centra el punto de s x s píxeles.
		g.rect(x0 + 2 + dx - (s >> 1), y0 + 2 + dy - (s >> 1), s, s, c)


## HudView._top_panels(): plumas de la etapa o "¡A la salida!".
func _plumas(g: Gfx, n: NivelPrueba) -> void:
	var total: int = n.layout.feathers.size()
	var hechas: int = total - n.plumas_pendientes()
	Sprites.frame_box(g, W / 2.0 - 34, 2, 68, 12)
	var abierta: bool = n.salida.abierta
	g.tx(
		"¡A la salida!" if abierta else "Plumas %d/%d" % [hechas, total],
		W / 2.0,
		4,
		C_KEY if abierta else C_TEXT,
		8,
		1
	)


## HudView._banners(): cartel grande de la región y aviso de arriba.
func _carteles(g: Gfx, n: NivelPrueba) -> void:
	var y0: float = 18
	if n.cartel_t > 0 and not n.cartel.is_empty():
		g.save()
		# Se desvanece: alpha = cartel_t * 2 baja de 1 a 0 en el último medio segundo.
		g.global_alpha = clampf(n.cartel_t * 2, 0, 1)
		# Franja casi negra al 65 % de opacidad y raya roja debajo.
		g.rect(70, y0 - 1, 180, 11, Gfx.rgba(10, 6, 4, 0.65))
		g.rect(70, y0 + 10, 180, 1, Color("#b5201c"))
		g.tx(n.cartel, W / 2.0, y0, C_KEY, 9, 1)
		g.restore()
		y0 += 13
	if n.aviso_t > 0:
		var ln: PackedStringArray = Gfx.wrap(n.aviso, 290, 8)
		if ln.size() > 2:
			ln = ln.slice(0, 2)
		g.save()
		g.global_alpha = clampf(n.aviso_t * 2, 0, 1)
		g.rect(12, y0 - 1, 296, 2 + ln.size() * 9, Gfx.rgba(10, 6, 4, 0.6))
		for i: int in ln.size():
			g.tx(ln[i], W / 2.0, y0 + i * 9, Color("#fff0b0"), 8, 1)
		g.restore()


## TopView._zone(): nombre de la zona al entrar.
func _zona(g: Gfx, n: NivelPrueba) -> void:
	if n.zona_t <= 0 or n.zona_nombre.is_empty():
		return
	var y: float = 17
	if n.aviso_t > 0:
		y = 50 if n.cartel_t > 0 else 40
	g.save()
	g.global_alpha = clampf(n.zona_t / 0.5, 0, 1)
	g.tx("· " + n.zona_nombre + " ·", W / 2.0, y, Color("#d8f0c0"), 8, 1)
	g.restore()


## Mira del ratón mientras se usa.
func _mira(g: Gfx, n: NivelPrueba) -> void:
	if n.entrada == null or n.entrada.mouse_used <= 0:
		return
	var m: Vector2 = n.entrada.mouse_pos
	# Mira color crema: 4 rayitas de 2 px alrededor del ratón.
	var c := Color("#fff6c8")
	g.rect(m.x - 3, m.y, 2, 1, c)
	g.rect(m.x + 2, m.y, 2, 1, c)
	g.rect(m.x, m.y - 3, 1, 2, c)
	g.rect(m.x, m.y + 2, 1, 2, c)
