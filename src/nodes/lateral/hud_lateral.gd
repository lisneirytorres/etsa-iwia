class_name HudLateral
extends Node2D
## HUD de la pelea lateral: hud(true) (L3697-L3745) con sideStrip() (L3685), slot() (L3678),
## rachaHud() (L862), la barra de Iwia y el marco del Soplo del Sol, el aviso centrado,
## la mira del mouse y la caja del diálogo de la fase 2 (dlgBox() L3826). No tiembla.

const GR: float = LateralDatos.GR
const W: int = Gfx.W
const H: int = Gfx.H
const C_TEXT: Color = Color("#f4ead8")
const C_KEY: Color = Color("#ffd27a")

var pelea: PeleaIwia

var _g: Gfx


func _draw() -> void:
	if pelea == null or pelea.run == null:
		return
	if _g == null:
		_g = Gfx.new(self)
	_g.begin()
	var g: Gfx = _g
	var run: RunState = pelea.run
	Sprites.frame_box(g, 2, 2, 32, 12)
	g.tx("Menú", 18, 4, C_TEXT, 8, 1)
	g.button(2, 2, 32, 12, HudView.MENU_BUTTON)
	Sprites.frame_box(g, W - 38, 2, 36, 12)
	g.tx(HudView.fmt(run.time), W - 20, 4, C_TEXT, 8, 1)
	_franja(g)
	_racha(g, 2, 18)
	_barra_iwia(g)
	_soplo(g)
	var dialogo: bool = pelea.dialogo_abierto()
	if pelea.aviso_t > 0 and not dialogo:
		g.global_alpha = clampf(pelea.aviso_t, 0, 1)
		var ln: PackedStringArray = Gfx.wrap(pelea.aviso, 280, 9)
		for i: int in ln.size():
			g.tx(ln[i], W / 2.0, 22 + i * 11, Color("#fff0b0"), 9, 1)
		g.global_alpha = 1
	if pelea.raton_usado > 0 and not dialogo:
		var m: Vector2 = pelea.raton
		var c := Color("#fff6c8")
		g.rect(m.x - 3, m.y, 2, 1, c)
		g.rect(m.x + 2, m.y, 2, 1, c)
		g.rect(m.x, m.y - 3, 1, 2, c)
		g.rect(m.x, m.y + 2, 1, 2, c)
	if dialogo:
		_dialogo(g)


## sideStrip(): arma, vida, dardos y accesos bajo el suelo.
func _franja(g: Gfx) -> void:
	var run: RunState = pelea.run
	var etsa: EtsaLateral = pelea.etsa
	var tactil: bool = pelea.tactil
	var y: float = GR + 1
	Sprites.frame_box(g, 2, y, 158, H - y)
	Sprites.w_icon(g, etsa.wpn, 12, y + 8)
	if not tactil:
		g.tx("Q", 21, y + 2, C_KEY, 8, 0)
	var hf: float = clampf(run.hp / run.max_hp, 0, 1)
	g.rect(27, y + 4, 36, 4, Color("#3a1010"))
	g.rect(27, y + 4, 36 * hf, 4, Color("#e84a4a"))
	g.rect(27, y + 4, 36 * hf, 1, Color("#ff8a7a"))
	g.tx("%d/%d" % [ceili(run.hp), roundi(run.max_hp)], 65, y + 1, C_TEXT, 8, 0)
	if etsa.wpn == 1:
		g.tx("Nanki", 27, y + 8, Color("#c9b48c"), 8, 0)
	else:
		for i: int in run.ammo_max:
			var c: Color = Color("#e8dcc0") if i < etsa.ammo else Color("#3a2a1a")
			g.rect(27 + i * 4, y + 11, 2, 4, c)
	var col_p: bool = run.has_bird("ermitano")
	var dmax: float = 0.85 * run.dash_mul * (0.7 if col_p else 1.0)
	var sy: float = y + 2
	_slot_marco(g, 101, sy, col_p)
	g.rect(104, sy + 6, 7, 2, Color("#e8e0d0"))
	g.rect(109, sy + 4, 2, 6, Color("#e8e0d0"))
	_slot_fin(g, 101, sy, "⇧", etsa.dash_cd / dmax if col_p else 0.0)
	_slot_marco(g, 115, sy, true)
	g.fill_style = Color("#8a5a2a")
	g.ell(121, sy + 7, 3, 5)
	g.rect(120, sy + 5, 2, 1, Color("#b5201c"))
	_slot_fin(g, 115, sy, "K", 1 - etsa.sta / 100.0)
	_slot_marco(g, 129, sy, run.has_amulet() and run.dove > 0)
	BirdsDraw.bird(g, Vector2(136, sy + 8), "paloma", 0, false, 1)
	_slot_fin(g, 129, sy, "V", 0.0)
	var sh_on: bool = run.has_bird("guacamayo")
	_slot_marco(g, 143, sy, etsa.sh3 > 0)
	if sh_on:
		BirdsDraw.feather_ico(g, Vector2(149, sy + 8), "guacamayo", -0.5)
	_slot_fin(g, 143, sy, str(etsa.sh3) if sh_on else "", 1 - etsa.sh3 / 3.0 if sh_on else 0.0)


## slot(): marco y, con save/globalAlpha, el icono (atenuado si no está disponible).
func _slot_marco(g: Gfx, x: float, y: float, on: bool) -> void:
	var c := Color("#8a5a2a")
	g.rect(x, y, 14, 14, Color("#1a120c"))
	g.rect(x, y, 14, 1, c)
	g.rect(x, y + 13, 14, 1, c)
	g.rect(x, y, 1, 14, c)
	g.rect(x + 13, y, 1, 14, c)
	g.save()
	g.global_alpha = 1.0 if on else 0.35


func _slot_fin(g: Gfx, x: float, y: float, key: String, frac: float) -> void:
	g.restore()
	if frac > 0:
		g.rect(x + 1, y + 1, 12, 12 * clampf(frac, 0, 1), Gfx.rgba(0, 0, 0, 0.65))
	var digito: bool = key.length() == 1 and key >= "0" and key <= "9"
	if not pelea.tactil or digito:
		g.tx(key, x + 13, y + 7, C_KEY, 8, 2)


## rachaHud(x, y).
func _racha(g: Gfx, x: float, y: float) -> void:
	var r: int = pelea.racha
	var c: Color
	if r == 0:
		c = Color("#8a7a60")
	elif r < 5:
		c = Color("#ffd27a")
	elif r < 10:
		c = Color("#ffb21a")
	else:
		c = Color("#ff6a2a") if floori(pelea.s_t * 6) % 2 else Color("#ffd21a")
	Sprites.frame_box(g, x, y, 84, 12)
	g.rect(x + 4, y + 5, 5, 1, c)
	g.rect(x + 6, y + 3, 1, 5, c)
	g.rect(x + 5, y + 4, 3, 3, c)
	var crit: int = GameRng.js_round(pelea.prob_critico() * 100)
	g.tx("Racha %d · crít %d%%" % [r, crit], x + 46, y + 2, c, 8, 1)


## Barra de Iwia (REQ-IWI-032): fase 1 roja de la mitad al total; fase 2 morada.
func _barra_iwia(g: Gfx) -> void:
	var iw: IwiaLateral = pelea.iwia
	Sprites.frame_box(g, 44, 2, 232, 15)
	g.rect(48, 10, 224, 4, Color("#200606"))
	var hf: float = iw.hp_max * 0.5
	var fr: float
	if iw.fase == 1:
		fr = clampf((iw.hp - hf) / hf, 0, 1)
	else:
		fr = clampf(iw.hp / hf, 0, 1) * (1 - iw.barra2_t / 1.2)
		var borde: bool = iw.barra2_t > 0 and floori(pelea.s_t * 12) % 2 != 0
		g.rect(47, 9, 226, 6, Color.WHITE if borde else Color("#5a1030"))
		g.rect(48, 10, 224, 4, Color("#200606"))
	g.rect(48, 10, 224 * fr, 4, Color("#a01818") if iw.fase == 1 else Color("#c02ad8"))
	if iw.fase == 2:
		g.rect(48, 10, 224 * fr, 1, Color("#f0a0ff"))
	g.tx("IWIA", 160, 1, Color("#ff8a6a"), 8, 1)


## Marco del Soplo del Sol (REQ-IWI-033).
func _soplo(g: Gfx) -> void:
	var s: SoploDelSol = pelea.soplo
	Sprites.frame_box(g, 162, GR + 1, 106, H - GR - 1, Color("#ffd21a"))
	g.rect(166, GR + 11, 98, 4, Color("#2a1a08"))
	var parpadeo: bool = s.listo and floori(pelea.s_t * 6) % 2 != 0
	g.rect(
		166, GR + 11, 98 * s.carga / 100.0, 4, Color("#fff6c8") if parpadeo else Color("#ffb21a")
	)
	var txt: String = "Soplo del Sol"
	if s.listo:
		txt = pelea.texto("SOPLO DEL SOL: ¡X!", "¡SOPLO DEL SOL listo!")
	g.tx(txt, 215, GR + 2, C_KEY, 8, 1)


## dlgBox(ln, n, sel, full): retrato a la derecha con el nombre debajo y el texto a la
## izquierda, letra por letra.
func _dialogo(g: Gfx) -> void:
	var ln: Dictionary = pelea.dlg_lineas[pelea.dlg_i]
	var w_key: String = ln["w"]
	var t: String = ln["t"]
	var n: int = floori(pelea.dlg_t * PeleaIwia.LETRAS_S)
	var full: bool = n >= t.length()
	var who: Dictionary = Texts.WHO.get(w_key, Texts.WHO["N"])
	var nombre: String = who["n"]
	var tag: String = who.get("tag", "")
	var ac: Color = Color("#ff4a2a") if not tag.is_empty() else Color("#b5201c")
	var px: float = 268
	var nw: float = maxf(48, Gfx.tw(nombre, 8) + 10)
	var nx: float = 316 - nw
	Sprites.frame_box(g, px, 96, 48, 48, ac)
	Sprites.portrait(g, w_key, px + 4, 100, pelea.s_t)
	Sprites.frame_box(g, nx, 145, nw, 15, ac if not tag.is_empty() else Color("#ffd21a"))
	g.tx(nombre, nx + nw / 2, 147, Color(who["c"] as String), 8, 1)
	if not tag.is_empty():
		var tg: float = Gfx.tw(tag, 8) + 10
		Sprites.frame_box(g, 316 - tg, 83, tg, 12, ac)
		g.tx(tag, 316 - tg / 2, 85, Color("#ff8a6a"), 8, 1)
	var tr: float = minf(px, nx) - 3
	Sprites.frame_box(g, 4, 124, tr - 4, 52, ac)
	var lx: float = 11
	var lines: PackedStringArray = Gfx.wrap(t, int(tr - lx - 8), 9)
	var rem: int = n
	for i: int in lines.size():
		g.tx(lines[i], lx, 131 + i * 10, C_TEXT, 9, 0, maxi(rem, 0))
		rem -= lines[i].length() + 1
	if not pelea.run.flags.has("kh") and not full:
		var s: String = pelea.texto("Shift »  Retroceso ◂  Tab saltar", "Toca para avanzar")
		g.rect(10, 168, Gfx.tw(s, 8) + 6, 8, Gfx.rgba(16, 10, 8, 0.95))
		g.tx(s, 13, 168, Color("#a89878"), 8, 0)
	if full and floori(pelea.s_t * 2.5) % 2 == 0:
		g.tx(pelea.texto("Enter ▸", "Toca ▸"), tr - 4, 166, C_KEY, 9, 2)
