class_name NivelHud
extends RefCounted
## HUD del nivel genérico con nodos (edits51 hud() sin la pelea lateral): menú, tiempo,
## racha, panel de abajo (arma, vida, dardos, recarga, experiencia y accesos), minimapa,
## chontaduros, panel de arriba (nlLabel), barra del Emboscado de corteza, carteles,
## indicación sobre Etsa, flecha al objetivo, mira y destello rojo. Coordenadas de la
## pantalla de 320 x 180; el mundo se pasa a pantalla con la cámara del nivel.

const W: int = Gfx.W
const H: int = Gfx.H
const TS: int = TileMapData.TS
const C_TEXT: Color = Color("#f4ead8")
const C_KEY: Color = Color("#ffd27a")
const C_GOLD: Color = Color("#ffd21a")
const MENU_BUTTON: int = 99


static func draw(
	g: Gfx, n: Nivel, flow: GameFlow, touch: bool, mouse: Vector2, mused: float
) -> void:
	var capa: bool = flow.overlay != ""
	var xf: Transform2D = n.get_viewport().canvas_transform
	ambiente(g, (Stages.LCF[n.id] as Dictionary).get("mech", "") as String, n.s_t)
	if n.etsa.rojo > 0:
		# Destello rojo al recibir daño: alfa hasta 0,5 que baja con el tiempo (hurtFl).
		g.rect(0, 0, W, H, Gfx.rgba(255, 30, 30, n.etsa.rojo * 0.5))
	if not capa:
		_indicacion(g, n, xf, touch)
	Sprites.frame_box(g, 2, 2, 32, 12)
	g.tx("Menú", 18, 4, C_TEXT, 8, 1)
	g.button(2, 2, 32, 12, MENU_BUTTON)
	Sprites.frame_box(g, W - 38, 2, 36, 12)
	g.tx(HudView.fmt(n.run.time), W - 20, 4, C_TEXT, 8, 1)
	racha(g, n.etsa, 158, H - 14, n.s_t)
	_abajo(g, n, capa, touch)
	_minimapa(g, n)
	_arriba(g, n)
	if not capa:
		_carteles(g, n)
		if mused > 0:
			# Mira color crema: 4 rayitas de 2 px alrededor del ratón.
			var c := Color("#fff6c8")
			g.rect(mouse.x - 3, mouse.y, 2, 1, c)
			g.rect(mouse.x + 2, mouse.y, 2, 1, c)
			g.rect(mouse.x, mouse.y - 3, 1, 2, c)
			g.rect(mouse.x, mouse.y + 2, 1, 2, c)
	if flow.muted:
		g.tx(
			TextVariant.pick("Silencio (M)", "Silencio", touch), W - 40, 16, Color("#a89878"), 8, 2
		)


## rachaHud(): estrellita y "Racha n · crít x%" con el color según la racha.
static func racha(g: Gfx, e: EtsaBody, x: float, y: float, s_t: float) -> void:
	var r: int = e.racha
	var c: Color = Color("#8a7a60")
	if r >= 10:
		# Racha máxima: parpadea 6 veces por segundo entre naranja y dorado.
		c = Color("#ff6a2a") if floori(s_t * 6) % 2 == 1 else C_GOLD
	elif r >= 5:
		c = Color("#ffb21a")
	elif r > 0:
		c = C_KEY
	Sprites.frame_box(g, x, y, 84, 12)
	g.rect(x + 4, y + 5, 5, 1, c)
	g.rect(x + 6, y + 3, 1, 5, c)
	g.rect(x + 5, y + 4, 3, 3, c)
	g.tx("Racha %d · crít %d%%" % [r, roundi(e.prob_critico() * 100)], x + 46, y + 2, c, 8, 1)


static func _abajo(g: Gfx, n: Nivel, capa: bool, touch: bool) -> void:
	var e: EtsaBody = n.etsa
	var run: RunState = n.run
	var by: float = H - 36
	Sprites.frame_box(g, 2, by, 152, 34)
	g.rect(6, by + 4, 18, 18, Color("#24180e"))
	Sprites.w_icon(g, e.arma, 15, by + 12)
	g.save()
	g.global_alpha = 0.6
	Sprites.w_icon(g, 1 - e.arma, 12, by + 27)
	g.restore()
	if not touch:
		g.tx("Q", 23, by + 22, C_KEY, 8, 0)
	var hpk: float = clampf(run.hp / run.max_hp, 0, 1)
	# Barra de vida: fondo rojo oscuro, relleno rojo y brillo rosado arriba.
	g.rect(28, by + 5, 48, 5, Color("#3a1010"))
	g.rect(28, by + 5, 48 * hpk, 5, Color("#e84a4a"))
	g.rect(28, by + 5, 48 * hpk, 1, Color("#ff8a7a"))
	g.tx("%d/%d" % [ceili(run.hp), roundi(run.max_hp)], 78, by + 2, C_TEXT, 8, 0)
	var manual: bool = e.recarga_manual
	var col: Color = C_GOLD if manual and e.recarga_brillo > 0 else Color("#e8dcc0")
	for i: int in run.ammo_max:
		g.rect(28 + i * 4, by + 13, 2, 6, col if i < e.municion else Color("#3a2a1a"))
	var ax: float = 28 + run.ammo_max * 4 + 2
	if e.arma == 1:
		g.tx("Nanki", ax, by + 12, Color("#c9b48c"), 8, 0)
	elif manual:
		g.tx("%d/%d" % [e.municion, run.ammo_max], ax, by + 12, col, 8, 0)
	if not capa and e.aviso_recarga(n.s_t):
		g.tx(TextVariant.pick("C: recargar", "Recargar", touch), 28, by - 10, C_GOLD, 8, 0)
	var ek: float = clampf(float(run.exp) / Progression.next_exp(run), 0, 1)
	g.rect(28, by + 25, 64, 3, Color("#0a2028"))
	g.rect(28, by + 25, 64 * ek, 3, Color("#5ae8f0"))
	g.tx("Nv %d" % run.level, 94, by + 22, Color("#5ae8f0"), 8, 0)
	var con_dash: bool = run.has_bird("ermitano")
	var frac_dash: float = e.dash_cd / e.dash_espera() if con_dash else 0.0
	_marco(g, 118, by + 3, "⇧", frac_dash, con_dash, touch)
	g.save()
	g.global_alpha = 1.0 if con_dash else 0.35
	g.rect(121, by + 9, 7, 2, Color("#e8e0d0"))
	g.rect(126, by + 7, 2, 6, Color("#e8e0d0"))
	g.restore()
	_marco(g, 135, by + 3, "K", 1 - e.estamina / Player.STAMINA_MAX, true, touch)
	g.fill_style = Color("#8a5a2a")
	g.ell(141, by + 10, 3, 5)
	g.rect(140, by + 8, 2, 1, Color("#b5201c"))
	var paloma: bool = run.has_amulet() and run.dove > 0
	_marco(g, 118, by + 18, "V", 0.0, paloma, touch)
	g.save()
	g.global_alpha = 1.0 if paloma else 0.35
	BirdsDraw.bird(g, Vector2(125, by + 26), "paloma", 0, false, 1)
	g.restore()
	var con_plumas: bool = run.has_bird("guacamayo")
	var sh: int = e.escudo_plumas
	_marco(
		g,
		135,
		by + 18,
		str(sh) if con_plumas else "",
		1 - sh / 3.0 if con_plumas else 0.0,
		sh > 0,
		touch
	)
	if con_plumas:
		BirdsDraw.feather_ico(g, Vector2(141, by + 26), "guacamayo", -0.5)


## slot(): marco de 14 x 14 con la tecla y la espera oscurecida de arriba hacia abajo.
static func _marco(
	g: Gfx, x: float, y: float, tecla: String, frac: float, _on: bool, touch: bool
) -> void:
	g.rect(x, y, 14, 14, Color("#1a120c"))
	g.rect(x, y, 14, 1, Color("#8a5a2a"))
	g.rect(x, y + 13, 14, 1, Color("#8a5a2a"))
	g.rect(x, y, 1, 14, Color("#8a5a2a"))
	g.rect(x + 13, y, 1, 14, Color("#8a5a2a"))
	if frac > 0:
		g.rect(x + 1, y + 1, 12, 12 * clampf(frac, 0, 1), Gfx.rgba(0, 0, 0, 0.65))
	var digito: bool = tecla.length() == 1 and tecla >= "0" and tecla <= "9"
	if not touch or digito:
		g.tx(tecla, x + 13, y + 7, C_KEY, 8, 2)


static func _minimapa(g: Gfx, n: Nivel) -> void:
	var m: TileMapData = n.mapa
	var mw: int = mini(48, m.width)
	var mh: int = mini(28, m.height)
	var mx0: float = W - 54
	var my0: float = H - 34
	Sprites.frame_box(g, mx0, my0, 52, 32)
	var p: Vector2 = n.etsa.global_position
	var sx0: int = clampi(floori(p.x / TS) - mw / 2, 0, m.width - mw)
	var sy0: int = clampi(floori(p.y / TS) - mh / 2, 0, m.height - mh)
	g.image_region(n.pintor.mini_img, Rect2(sx0, sy0, mw, mh), Rect2(mx0 + 2, my0 + 2, mw, mh))
	var ctx: Dictionary = {"sx0": sx0, "sy0": sy0, "mw": mw, "mh": mh, "x": mx0, "y": my0}
	for e: EnemigoBody in n.enemigos():
		_punto(g, ctx, e.global_position, Color("#ff3a2a"), 1)
	for nodo: Node in n.get_tree().get_nodes_in_group("plumas"):
		if not (nodo as Pluma).hecha:
			_punto(g, ctx, (nodo as Node2D).global_position, C_GOLD, 2)
	if n.salida.abierta:
		_punto(g, ctx, n.salida.global_position, Color.WHITE, 2)
	for nodo: Node in n.get_tree().get_nodes_in_group("npcs"):
		var npc: Npc = nodo as Npc
		if not npc.hecho and npc.visto:
			_punto(g, ctx, npc.global_position, Color("#5ae8d0"), 2)
	# Etsa parpadea entre blanco y verde menta 4 veces por segundo.
	var parpadeo: bool = floori(n.s_t * 4) % 2 == 1
	_punto(g, ctx, p, Color.WHITE if parpadeo else Color("#2fd39a"), 2)
	if n.chonta_t > 0:
		Sprites.frame_box(g, W - 54, H - 48, 52, 13)
		g.rect(W - 49, H - 44, 4, 5, Color("#d8401c"))
		g.rect(W - 48, H - 45, 2, 1, Color("#3a7a30"))
		var tecla: String = "" if n.tactil else " (Z)"
		g.tx("x%d%s" % [n.run.cht, tecla], W - 42, H - 46, Color("#ffb08a"), 8, 0)


static func _punto(g: Gfx, ctx: Dictionary, en: Vector2, c: Color, s: int) -> void:
	var dx: int = floori(en.x / TS) - (ctx["sx0"] as int)
	var dy: int = floori(en.y / TS) - (ctx["sy0"] as int)
	if dx >= 0 and dy >= 0 and dx < (ctx["mw"] as int) and dy < (ctx["mh"] as int):
		var x0: float = ctx["x"]
		var y0: float = ctx["y"]
		# s >> 1 = mitad de s: centra el punto.
		g.rect(x0 + 2 + dx - (s >> 1), y0 + 2 + dy - (s >> 1), s, s, c)


## Panel de arriba (nlLabel) o, en el mini jefe, la barra del Emboscado de corteza.
static func _arriba(g: Gfx, n: Nivel) -> void:
	if n.info["k"] == "lvl":
		var lb: Array = n.etiqueta()
		Sprites.frame_box(g, W / 2.0 - 46, 2, 92, 12)
		g.tx(lb[0] as String, W / 2.0, 4, lb[1] as Color, 8, 1)
	for e: EnemigoBody in n.enemigos():
		if e.datos.kind == "jaguar":
			Sprites.frame_box(g, 60, 2, 200, 14)
			g.rect(64, 9, 192, 4, Color("#200606"))
			g.rect(64, 9, 192 * clampf(e.datos.hp / e.datos.max_hp, 0, 1), 4, Color("#a01818"))
			g.tx("EMBOSCADO DE CORTEZA", 160, 1, C_KEY, 8, 1)


static func _carteles(g: Gfx, n: Nivel) -> void:
	var y0: float = 18
	if n.cartel_t > 0 and not n.cartel.is_empty():
		g.save()
		g.global_alpha = clampf(n.cartel_t * 2, 0, 1)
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


## Indicación sobre Etsa (F: abrir, E: hablar, R: revivir, G: cosechar) y flecha en el
## borde hacia la salida abierta o la pluma más cercana.
static func _indicacion(g: Gfx, n: Nivel, xf: Transform2D, touch: bool) -> void:
	var e: EtsaBody = n.etsa
	var p: Vector2 = e.global_position
	var pp: Vector2 = xf * p
	var hint: String = ""
	for nodo: Node in n.get_tree().get_nodes_in_group("npcs"):
		var npc: Npc = nodo as Npc
		if npc.cerca(p):
			match npc.tipo:
				"cofre":
					hint = TextVariant.pick("F: abrir cofre", "Toca Abrir: abrir cofre", touch)
				"palanca":
					hint = TextVariant.pick(
						"F: mover la palanca", "Toca Abrir: mover la palanca", touch
					)
				_:
					hint = TextVariant.pick("E: hablar", "Toca Hablar", touch)
	var j: Dictionary = n.jaula
	if hint.is_empty() and not j.is_empty() and not j["abierta"] and n.jefe_muerto:
		if (j["pos"] as Vector2).distance_to(p) < 40:
			hint = TextVariant.pick("F: abrir la jaula", "Toca Abrir: abrir la jaula", touch)
	if hint.is_empty():
		for nodo: Node in n.get_tree().get_nodes_in_group("plumas"):
			if (nodo as Pluma).cerca(e):
				hint = (
					"Soplando..."
					if e.soplando
					else TextVariant.pick("Mantén R: revivir ave", "Mantén Revivir", touch)
				)
	if hint.is_empty():
		for nodo: Node in n.get_tree().get_nodes_in_group("palmeras"):
			if (nodo as Palmera).lista(p):
				hint = TextVariant.pick(
					"G: cosechar chontaduro", "Toca Cosechar: chontaduro", touch
				)
	if not hint.is_empty():
		g.tx(hint, pp.x, pp.y - 44, Color("#fff6c8"), 8, 1)
	var meta: Variant = null
	if n.salida.abierta:
		meta = n.salida.global_position
	else:
		var mejor: float = INF
		for nodo: Node in n.get_tree().get_nodes_in_group("plumas"):
			var pl: Pluma = nodo as Pluma
			var d: float = pl.global_position.distance_to(p)
			if not pl.hecha and d < mejor:
				mejor = d
				meta = pl.global_position
	if meta == null:
		return
	var t: Vector2 = xf * (meta as Vector2)
	if t.x >= 8 and t.y >= 8 and t.x <= W - 8 and t.y <= H - 8:
		return
	var a: float = atan2(t.y - H / 2.0, t.x - W / 2.0)
	# edgeP(): punto del borde hacia el objetivo; margen 10 px a los lados, 22 arriba y
	# 42 abajo (para no tapar el panel de abajo).
	var dv: Vector2 = t - Vector2(W / 2.0, H / 2.0)
	var kx: float = (W / 2.0 - 10) / absf(dv.x) if absf(dv.x) > 0.01 else 1e9
	var ky: float = 1e9
	if absf(dv.y) > 0.01:
		ky = ((H / 2.0 - 42) if dv.y > 0 else (H / 2.0 - 22)) / absf(dv.y)
	var b: Vector2 = Vector2(W / 2.0, H / 2.0) + dv * minf(minf(kx, ky), 1.0)
	g.save()
	g.translate(b.x, b.y)
	g.rotate(a)
	g.fill_style = Color("#fff6c8")
	g.tri(6, 0, -4, -4, -4, 4)
	g.restore()


## drawAmb() L3547-L3548: hojas que caen en la Amazonía Baja (REQ-NIV-019) y polvo en la
## Alta (REQ-DER-007), en coordenadas de pantalla.
static func ambiente(g: Gfx, mech: String, t: float) -> void:
	if mech in ["puente", "dash", "embosc", "corteza"]:
		for i: int in 12:
			# x: columna fija (i·53) con vaivén de 18 px; y: baja a 10-19 px/s y da la vuelta.
			var x: float = Gfx.r0(fposmod(i * 53 + sin(t * 0.8 + i) * 18 + 40, W))
			var y: float = Gfx.r0(fposmod(t * (10 + (i % 4) * 3) + i * 37, H + 20) - 10)
			var c: Color = [Color("#c8a040"), Color("#6aa83a"), Color("#4a8a30")][i % 3]
			if sin(t * 2.2 + i) > 0:
				g.rect(x, y, 4, 2, c)
				g.rect(x + 1, y + 1, 2, 1, Color("#2a4a1a"))
			else:
				g.rect(x + 1, y - 1, 2, 4, c)
				g.rect(x + 1, y, 1, 2, Color("#2a4a1a"))
	elif mech in ["derrumbe", "mega"]:
		for i: int in 14:
			var x2: float = Gfx.r0(fposmod(i * 61 + t * 6, W))
			var y2: float = Gfx.r0(fposmod(i * 29 + sin(t * 0.9 + i) * 10 + 20, H))
			g.rect(x2, y2, 1, 1, Gfx.rgba(200, 170, 120, 0.45))
