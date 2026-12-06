class_name HudView
extends RefCounted
## HUD de la vista desde arriba (hud L3102-L3153 sin la franja lateral, slot L3083):
## menú, tiempo, arma, vida, dardos, experiencia, accesos, minimapa, chontaduros,
## plumas, panel del tutorial, carteles y silencio.

const W: int = Gfx.W
const H: int = Gfx.H
const TS: int = TileMapData.TS
const C_TEXT: Color = Color("#f4ead8")
const C_KEY: Color = Color("#ffd27a")
const C_GOLD: Color = Color("#ffd21a")
const MENU_BUTTON: int = 99

var touch: bool = false
var overlay_open: bool = false
var muted: bool = false
var mouse_pos: Vector2 = Vector2.ZERO
var mouse_used: float = 0.0


func draw(g: Gfx, w: StageWorld, painter: MapPainter) -> void:
	Sprites.frame_box(g, 2, 2, 32, 12)
	g.tx("Menú", 18, 4, C_TEXT, 8, 1)
	g.button(2, 2, 32, 12, MENU_BUTTON)
	Sprites.frame_box(g, W - 38, 2, 36, 12)
	g.tx(fmt(w.run.time), W - 20, 4, C_TEXT, 8, 1)
	_bottom(g, w)
	_minimap(g, w, painter)
	_top_panels(g, w)
	_banners(g, w)
	if mouse_used > 0 and not overlay_open:
		var mx: float = mouse_pos.x
		var my: float = mouse_pos.y
		g.rect(mx - 3, my, 2, 1, Color("#fff6c8"))
		g.rect(mx + 2, my, 2, 1, Color("#fff6c8"))
		g.rect(mx, my - 3, 1, 2, Color("#fff6c8"))
		g.rect(mx, my + 2, 1, 2, Color("#fff6c8"))
	if muted:
		g.tx(
			TextVariant.pick("Silencio (M)", "Silencio", touch), W - 40, 16, Color("#a89878"), 8, 2
		)


## fmt(): m:ss.
static func fmt(t: float) -> String:
	var s: int = floori(t)
	return "%d:%02d" % [s / 60, s % 60]


func _bottom(g: Gfx, w: StageWorld) -> void:
	var p: Player = w.player
	var run: RunState = w.run
	var by: float = H - 36
	Sprites.frame_box(g, 2, by, 152, 34)
	g.rect(6, by + 4, 18, 18, Color("#24180e"))
	Sprites.w_icon(g, p.weapon, 15, by + 12)
	g.save()
	g.global_alpha = 0.6
	Sprites.w_icon(g, 1 - p.weapon, 12, by + 27)
	g.restore()
	if not touch:
		g.tx("Q", 23, by + 22, C_KEY, 8, 0)
	var hpk: float = clampf(run.hp / run.max_hp, 0, 1)
	g.rect(28, by + 5, 48, 5, Color("#3a1010"))
	g.rect(28, by + 5, 48 * hpk, 5, Color("#e84a4a"))
	g.rect(28, by + 5, 48 * hpk, 1, Color("#ff8a7a"))
	g.tx("%d/%d" % [ceili(run.hp), roundi(run.max_hp)], 78, by + 2, C_TEXT, 8, 0)
	var manual: bool = Combat.manual_reload(w.stage_id)
	var ammo_col: Color = C_GOLD if manual and w.combat.reload_flash > 0 else Color("#e8dcc0")
	for i: int in run.ammo_max:
		g.rect(28 + i * 4, by + 13, 2, 6, ammo_col if i < p.ammo else Color("#3a2a1a"))
	var ax: float = 28 + run.ammo_max * 4 + 2
	if p.weapon == 1:
		g.tx("Nanki", ax, by + 12, Color("#c9b48c"), 8, 0)
	elif manual:
		g.tx("%d/%d" % [p.ammo, run.ammo_max], ax, by + 12, ammo_col, 8, 0)
	if w.combat.reload_notice_visible(p, w.stage_id, w.s_t, overlay_open) and not overlay_open:
		g.tx("Recargar" if touch else "C: recargar", 28, by - 10, C_GOLD, 8, 0)
	var ek: float = clampf(float(run.exp) / Progression.next_exp(run), 0, 1)
	g.rect(28, by + 25, 64, 3, Color("#0a2028"))
	g.rect(28, by + 25, 64 * ek, 3, Color("#5ae8f0"))
	g.tx("Nv %d" % run.level, 94, by + 22, Color("#5ae8f0"), 8, 0)
	_slots(g, w, by)


func _slot_frame(g: Gfx, x: float, y: float) -> void:
	g.rect(x, y, 14, 14, Color("#1a120c"))
	g.rect(x, y, 14, 1, Color("#8a5a2a"))
	g.rect(x, y + 13, 14, 1, Color("#8a5a2a"))
	g.rect(x, y, 1, 14, Color("#8a5a2a"))
	g.rect(x + 13, y, 1, 14, Color("#8a5a2a"))


func _slot_end(g: Gfx, x: float, y: float, key: String, frac: float) -> void:
	if frac > 0:
		g.rect(x + 1, y + 1, 12, 12 * clampf(frac, 0, 1), Gfx.rgba(0, 0, 0, 0.65))
	if not touch or (key.length() == 1 and key >= "0" and key <= "9"):
		g.tx(key, x + 13, y + 7, C_KEY, 8, 2)


## Accesos: dash, escudo, paloma y escudo de plumas.
func _slots(g: Gfx, w: StageWorld, by: float) -> void:
	var p: Player = w.player
	var run: RunState = w.run
	var col_p: bool = run.has_bird("ermitano")
	_slot_frame(g, 118, by + 3)
	g.save()
	g.global_alpha = 1.0 if col_p else 0.35
	g.rect(121, by + 9, 7, 2, Color("#e8e0d0"))
	g.rect(126, by + 7, 2, 6, Color("#e8e0d0"))
	g.restore()
	_slot_end(g, 118, by + 3, "⇧", 0.0)
	_slot_frame(g, 135, by + 3)
	g.fill_style = Color("#8a5a2a")
	g.ell(141, by + 10, 3, 5)
	g.rect(140, by + 8, 2, 1, Color("#b5201c"))
	_slot_end(g, 135, by + 3, "F", 1 - p.stamina / Player.STAMINA_MAX)
	var pal_ok: bool = run.has_amulet() and run.dove > 0
	_slot_frame(g, 118, by + 18)
	g.save()
	g.global_alpha = 1.0 if pal_ok else 0.35
	BirdsDraw.bird(g, Vector2(125, by + 26), "paloma", 0, false, 1)
	g.restore()
	_slot_end(g, 118, by + 18, "V", 0.0)
	var sh_on: bool = run.has_bird("guacamayo")
	_slot_frame(g, 135, by + 18)
	g.save()
	g.global_alpha = 1.0 if p.feather_shield > 0 else 0.35
	if sh_on:
		BirdsDraw.feather_ico(g, Vector2(141, by + 26), "guacamayo", -0.5)
	g.restore()
	var frac: float = 1.0 - p.feather_shield / 3.0 if sh_on else 0.0
	_slot_end(g, 135, by + 18, str(p.feather_shield) if sh_on else "", frac)


func _minimap(g: Gfx, w: StageWorld, painter: MapPainter) -> void:
	var m: TileMapData = w.lay.map
	var mw: int = mini(48, m.width)
	var mh: int = mini(28, m.height)
	var mx0: float = W - 54
	var my0: float = H - 34
	Sprites.frame_box(g, mx0, my0, 52, 32)
	var p: Vector2 = w.player.pos
	var sx0: int = clampi(floori(p.x / TS) - mw / 2, 0, m.width - mw)
	var sy0: int = clampi(floori(p.y / TS) - mh / 2, 0, m.height - mh)
	g.image_region(painter.mini_img, Rect2(sx0, sy0, mw, mh), Rect2(mx0 + 2, my0 + 2, mw, mh))
	var ctx: Dictionary = {"sx0": sx0, "sy0": sy0, "mw": mw, "mh": mh, "x": mx0, "y": my0}
	for e: Enemy in w.enemies.list:
		_dot(g, ctx, e.pos, Color("#ff3a2a"), 1)
	for f: Dictionary in w.birds.feathers:
		if not f["done"]:
			_dot(g, ctx, f["pos"] as Vector2, C_GOLD, 2)
	if w.exit_open():
		_dot(g, ctx, w.lay.exit_pos, Color.WHITE, 2)
	for n: Dictionary in w.mech.npcs:
		if not n["done"] and (n["k"] != "cofre" or w.mech.chest_seen):
			_dot(g, ctx, n["pos"] as Vector2, Color("#5ae8d0"), 2)
	_dot(g, ctx, p, Color.WHITE if floori(w.s_t * 4) % 2 == 1 else Color("#2fd39a"), 2)
	if w.mech.cht_show > 0:
		Sprites.frame_box(g, W - 54, H - 48, 52, 13)
		g.rect(W - 49, H - 44, 4, 5, Color("#d8401c"))
		g.rect(W - 48, H - 45, 2, 1, Color("#3a7a30"))
		var txt: String = "x%d%s" % [w.run.cht, TextVariant.pick(" (R)", "", touch)]
		g.tx(txt, W - 42, H - 46, Color("#ffb08a"), 8, 0)


func _dot(g: Gfx, ctx: Dictionary, at: Vector2, c: Color, s: int) -> void:
	var dx: int = floori(at.x / TS) - (ctx["sx0"] as int)
	var dy: int = floori(at.y / TS) - (ctx["sy0"] as int)
	if dx >= 0 and dy >= 0 and dx < (ctx["mw"] as int) and dy < (ctx["mh"] as int):
		var x0: float = ctx["x"]
		var y0: float = ctx["y"]
		g.rect(x0 + 2 + dx - (s >> 1), y0 + 2 + dy - (s >> 1), s, s, c)


## Plumas de la etapa y panel del tutorial.
func _top_panels(g: Gfx, w: StageWorld) -> void:
	if Stages.LIST[w.stage_index]["k"] == "lvl":
		var req: Array[Dictionary] = w.birds.feathers.filter(
			func(f: Dictionary) -> bool: return not f["opt"]
		)
		var dn: int = req.filter(func(f: Dictionary) -> bool: return f["done"]).size()
		Sprites.frame_box(g, W / 2.0 - 34, 2, 68, 12)
		var open: bool = w.exit_open()
		g.tx(
			"¡A la salida!" if open else "Plumas %d/%d" % [dn, req.size()],
			W / 2.0,
			4,
			C_KEY if open else C_TEXT,
			8,
			1
		)
	var tut: Tutorial = w.tutorial
	if tut == null or tut.completed:
		return
	var tw_max: int = 248 if touch else 226
	var lines: PackedStringArray = (
		PackedStringArray([tut.panel_text(touch)])
		if tut.pending >= 0
		else Gfx.wrap(tut.panel_text(touch), tw_max, 8)
	)
	var gap: int = 8 if touch else 9
	var bh: float = (15 if touch else 17) + lines.size() * gap
	var bx: float = 38
	var by: float = 2
	var bw: float = W - 78
	Sprites.frame_box(g, bx, by, bw, bh, Color("#2a74e8"))
	for i: int in lines.size():
		g.tx(lines[i], W / 2.0, by + 2 + i * gap, Color("#fff6c8"), 8, 1)
	g.tx(tut.panel_footer(touch), W / 2.0, by + 2 + lines.size() * gap, Color("#9ad0ff"), 8, 1)
	g.rect(bx + 8, by + bh - 3, (bw - 16) * tut.bar_fraction(), 1, Color("#5ae8d0"))


## Cartel grande de la región y aviso superior (say).
func _banners(g: Gfx, w: StageWorld) -> void:
	if overlay_open or (w.say_t <= 0 and (w.big_t <= 0 or w.big_card.is_empty())):
		return
	var y0: float = 48 if w.stage_id == "tut" else 18
	if w.big_t > 0 and not w.big_card.is_empty():
		g.save()
		g.global_alpha = clampf(w.big_t * 2, 0, 1)
		g.rect(70, y0 - 1, 180, 11, Gfx.rgba(10, 6, 4, 0.65))
		g.rect(70, y0 + 10, 180, 1, Color("#b5201c"))
		g.tx(w.big_card, W / 2.0, y0, C_KEY, 9, 1)
		g.restore()
		y0 += 13
	if w.say_t > 0:
		var ln: PackedStringArray = Gfx.wrap(w.say_text, 290, 8)
		if ln.size() > 2:
			ln = ln.slice(0, 2)
		g.save()
		g.global_alpha = clampf(w.say_t * 2, 0, 1)
		g.rect(12, y0 - 1, 296, 2 + ln.size() * 9, Gfx.rgba(10, 6, 4, 0.6))
		for i: int in ln.size():
			g.tx(ln[i], W / 2.0, y0 + i * 9, Color("#fff0b0"), 8, 1)
		g.restore()
