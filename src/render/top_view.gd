class_name TopView
extends RefCounted
## Vista desde arriba (drawTop L2957-L3040, drawEnt L2623, etsaFrame/drawPlayerTop
## L2638-L2659, drawMechG L2827, drawMech2 L2954, drawAmb L2944, drawZone L2897,
## drawPalm L970, edgeP L2660). Solo lo que usan el tutorial y la 4.1.

const W: int = Gfx.W
const H: int = Gfx.H
const TS: int = TileMapData.TS
const C_SHADOW: Color = Color(0, 0, 0, 0.3)
const C_CREAM: Color = Color("#fff6c8")
const C_GOLD: Color = Color("#ffd21a")

var painter: MapPainter
var touch: bool = false
var overlay_open: bool = false

var _w: StageWorld
var _cx: float = 0.0
var _cy: float = 0.0
var _t: float = 0.0


func _init(world: StageWorld) -> void:
	_w = world
	painter = MapPainter.new(world.lay.map, world.stage_id, world.reg)
	world.ev.event.connect(_on_event)


func dispose() -> void:
	if _w.ev.event.is_connected(_on_event):
		_w.ev.event.disconnect(_on_event)


func _on_event(kind: String, args: Array) -> void:
	if kind == "repaint":
		painter.repaint(args[0] as PackedInt32Array)


## edgeP(): punto en el borde de la pantalla hacia (x, y).
static func edge_point(x: float, y: float) -> Vector2:
	var dx: float = x - W / 2.0
	var dy: float = y - H / 2.0
	var kx: float = (W / 2.0 - 10) / absf(dx) if absf(dx) > 0.01 else 1e9
	var ky: float = 1e9
	if absf(dy) > 0.01:
		ky = (H / 2.0 - 42 if dy > 0 else H / 2.0 - 22) / absf(dy)
	var k: float = minf(minf(kx, ky), 1.0)
	return Vector2(W / 2.0 + dx * k, H / 2.0 + dy * k)


## etsaFrame(): [cuadro, volteado].
static func etsa_frame(p: Player) -> Vector2i:
	var side_v: bool = absf(p.facing.x) >= absf(p.facing.y) * 0.8
	if p.moving:
		var k: int = floori(p.anim * 8) % 4
		return Vector2i(1 + k, 1 if p.facing.x < 0 else 0) if side_v else Vector2i(5 + k, 0)
	return Vector2i(0, 1 if p.facing.x < 0 else 0) if side_v else Vector2i(5, 0)


func draw(g: Gfx) -> void:
	var w: StageWorld = _w
	_t = w.s_t
	var sh: Vector2i = w.shake.offset()
	_cx = Gfx.r0(w.cam.x) - sh.x
	_cy = Gfx.r0(w.cam.y) - sh.y
	g.clear(Color.BLACK)
	g.image(painter.map_img, -_cx, -_cy)
	_water(g)
	_mech_ground(g)
	_eye(g)
	_exit(g)
	_telegraphs(g)
	_feathers(g)
	_picks(g)
	_sorted(g)
	if w.tutorial != null and w.tutorial.step_i < 6:
		var d: Vector2 = w.tutorial.dove_pos
		BirdsDraw.bird(
			g,
			Vector2(d.x - _cx, d.y - _cy + sin(_t * 3) * 2),
			"paloma",
			_t * 10,
			d.x < w.player.pos.x,
			1
		)
	for fl: Dictionary in w.flys:
		var fp: Vector2 = fl["pos"]
		var fv: Vector2 = fl["vel"]
		BirdsDraw.bird(g, Vector2(fp.x - _cx, fp.y - _cy), fl["k"] as String, _t * 18, fv.x < 0, 1)
	_feather_shield(g)
	_projectiles(g)
	_particles(g)
	_canopies(g)
	_ambience(g)
	_floats(g)
	if w.player.hurt_flash > 0:
		g.fill_style = Gfx.rgba(255, 30, 30, w.player.hurt_flash * 0.5)
		g.fill_rect(0, 0, W, H)
	_zone(g)
	if not overlay_open:
		_hints(g)
	_dove_reveal(g)


func _water(g: Gfx) -> void:
	var m: TileMapData = _w.lay.map
	var t0x: int = floori(_cx / TS)
	var t0y: int = floori(_cy / TS)
	var col: Color = Gfx.rgba(160, 200, 210, 0.35) if _w.reg == 1 else Gfx.rgba(220, 180, 110, 0.3)
	for ty: int in range(t0y, t0y + 13):
		for tx: int in range(t0x, t0x + 22):
			if tx < 0 or ty < 0 or tx >= m.width or ty >= m.height:
				continue
			var t: int = m.tile(tx, ty)
			if t == 2:
				var ph: float = fmod(_t * 12 + tx * 5 + ty * 3, 16)
				g.rect(tx * TS - _cx + ph, ty * TS - _cy + ((tx + ty) % 3) * 5 + 3, 3, 1, col)
			elif t == 8 and Stages.LV.has(_w.stage_id):
				for k: int in 2:
					var ph2: float = fmod(_t * 34 + k * 8 + tx * 5, 16)
					g.rect(
						tx * TS - _cx + ((tx * 5 + k * 7) % 12) + 1,
						ty * TS - _cy + ph2,
						2,
						3,
						Gfx.rgba(210, 235, 245, 0.35)
					)


## Troncos y canoas del río (drawMechG).
func _mech_ground(g: Gfx) -> void:
	for lg: Dictionary in _w.river.logs:
		var x: float = (lg["x"] as float) - _cx
		var y: float = (lg["y"] as float) - _cy
		var h: float = lg["h"]
		if y < -40 or y > H + 10 or x < -20 or x > W + 20:
			continue
		g.fill_style = Gfx.rgba(0, 20, 30, 0.35)
		g.ell(x + 1, y + h / 2 + 2, 7, h / 2)
		if lg["c"]:
			g.fill_style = Color("#5a3418")
			g.tri(x - 5, y + 6, x + 5, y + 6, x, y)
			g.tri(x - 5, y + h - 6, x + 5, y + h - 6, x, y + h)
			g.rect(x - 5, y + 6, 10, h - 12, Color("#5a3418"))
			g.rect(x - 3, y + 7, 6, h - 14, Color("#2e1a0c"))
			g.rect(x - 3, y + h / 2, 6, 2, Color("#7a4a22"))
		else:
			g.rect(x - 6, y, 12, h, Color("#6a4424"))
			g.rect(x - 6, y, 3, h, Color("#8a5a30"))
			var k: float = 5
			while k < h - 2:
				g.rect(x - 4, y + k, 9, 1, Color("#4a2c14"))
				k += 7
			g.rect(x - 6, y, 12, 3, Color("#a8804a"))
			g.rect(x - 4, y + 1, 8, 1, Color("#6a4424"))


## Ojo de piedra (drawMech2).
func _eye(g: Gfx) -> void:
	var mech: Mechanisms = _w.mech
	if not mech.has_eye():
		return
	var e: Vector2 = _w.lay.eye_pos
	var x: float = e.x - _cx
	var y: float = e.y - _cy
	if x <= -20 or x >= W + 20 or y <= -30 or y >= H + 20:
		return
	var on: bool = mech.eye_on
	g.fill_style = Color("#7cff7a") if on else Gfx.rgba(255, 60 + sin(_t * 6) * 40, 40, 1)
	g.ell(x, y, 3, 2.5)
	g.rect(x - 1, y - 1, 2, 2, Color("#e8ffe0") if on else Color("#2a0606"))
	if not on and e.distance_to(_w.player.pos) < 90:
		g.stroke_style = Gfx.rgba(255, 200, 80, 0.4 + sin(_t * 6) * 0.3)
		g.line_width = 1
		g.stroke_arc(x, y, 7 + sin(_t * 6) * 1.5, 0, TAU)


func _exit(g: Gfx) -> void:
	if not _w.exit_open():
		return
	var ex: float = _w.lay.exit_pos.x - _cx
	var ey: float = _w.lay.exit_pos.y - _cy
	g.fill_style = Gfx.rgba(255, 220, 120, 0.25 + sin(_t * 4) * 0.1)
	g.ell(ex, ey, 14, 7)
	g.stroke_style = C_GOLD
	g.line_width = 1
	g.stroke_ellipse(ex, ey, 11 + sin(_t * 4) * 2, 5)
	g.tx("Salida", ex, ey - 20, Color("#ffd27a"), 8, 1)


func _telegraphs(g: Gfx) -> void:
	for t: Dictionary in _w.tels:
		var p: Vector2 = t["pos"]
		var mx: float = t["max"]
		var tt: float = t["t"]
		var r: float = t["r"]
		if mx < 0:
			var k: float = tt / -mx
			g.stroke_style = Gfx.rgba(255, 240, 180, 1 - k)
			g.line_width = 2
			g.stroke_ellipse(p.x - _cx, p.y - _cy, r * k + 2, (r * k + 2) * 0.6)
			continue
		var pa: float = 0.3 + 0.3 * sin(tt * 25)
		g.stroke_style = Gfx.rgba(255, 60, 30, pa + 0.3)
		g.line_width = 1
		for i: int in 12:
			var a: float = i * TAU / 12
			var x0: float = p.x - _cx + cos(a) * 10
			var y0: float = p.y - _cy - 8 + sin(a) * 8
			var x1: float = p.x - _cx + cos(a) * (10 + r * (tt / mx))
			var y1: float = p.y - _cy - 8 + sin(a) * (8 + r * 0.7 * (tt / mx))
			g.line(x0, y0, x1, y1)


func _feathers(g: Gfx) -> void:
	for f: Dictionary in _w.birds.feathers:
		if f["done"]:
			continue
		var fp: Vector2 = f["pos"]
		var fx: float = fp.x - _cx
		var fy: float = fp.y - _cy
		var prog: float = f["prog"]
		g.fill_style = Gfx.rgba(255, 240, 180, 0.25 + sin(_t * 3 + fp.x) * 0.1)
		g.ell(fx, fy - 4, 9, 7)
		var wob: float = _w.rng.randf_range(-0.2, 0.2) if prog > 0 else 0.0
		BirdsDraw.feather_ico(
			g,
			Vector2(fx, fy - 6 + sin(_t * 3) * 1.5 - prog * 4),
			f["sp"] as String,
			-0.6 + sin(_t * 2) * 0.15 + wob
		)
		if prog > 0:
			g.stroke_style = C_CREAM
			g.line_width = 2
			g.stroke_arc(fx, fy - 26, 5, -1.57, -1.57 + TAU * prog)


func _picks(g: Gfx) -> void:
	for pk: Dictionary in _w.mech.picks:
		var pp: Vector2 = pk["pos"]
		var px: float = pp.x - _cx
		var py: float = pp.y - _cy + sin(_t * 4 + pp.x) * 1
		g.rect(px - 2, py - 4, 4, 4, Color("#d8401c"))
		g.rect(px - 1, py - 5, 2, 1, Color("#3a7a30"))


## Enemigos, Etsa y personajes ordenados por y.
func _sorted(g: Gfx) -> void:
	var list: Array[Dictionary] = []
	for e: Enemy in _w.enemies.list:
		list.append({"y": e.pos.y, "e": e})
	list.append({"y": _w.player.pos.y, "p": true})
	for n: Dictionary in _w.mech.npcs:
		list.append({"y": (n["pos"] as Vector2).y, "n": n})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["y"] < b["y"])
	for it: Dictionary in list:
		if it.has("e"):
			var e: Enemy = it["e"]
			ActorsDraw.enemy(g, e, e.pos - Vector2(_cx, _cy), _t)
		elif it.has("p"):
			draw_player(g)
		else:
			var n: Dictionary = it["n"]
			ActorsDraw.npc(g, n, (n["pos"] as Vector2) - Vector2(_cx, _cy), _t, _w.mech.chest_seen)


## drawPlayerTop().
func draw_player(g: Gfx) -> void:
	var p: Player = _w.player
	var x: float = Gfx.r0(p.pos.x - _cx)
	var y: float = Gfx.r0(p.pos.y - _cy)
	g.fill_style = Gfx.rgba(0, 0, 0, 0.35)
	g.ell(x, y, 6, 2)
	if p.inv > 0 and p.dash <= 0 and floori(p.inv * 20) % 2 == 0:
		return
	var fr: Vector2i = etsa_frame(p)
	var f: int = fr.x
	var flip: bool = fr.y == 1
	var bob: int = p.bob()
	Sprites.draw_etsa(g, Vector2(x, y + bob), f, flip, p.hurt_flash > 0.15)
	var a: float = atan2(p.facing.y, p.facing.x)
	if p.weapon == 0 and f >= 5:
		g.stroke_style = Color("#563822")
		g.line_width = 1.5
		g.line(x, y - 18, x + cos(a) * 14, y - 18 + sin(a) * 14)
	if p.weapon == 1:
		var ex: float = 8 if p.slash > 0 else 0
		g.save()
		g.translate(x, y - 14)
		g.rotate(a)
		g.rect(-4 + ex, -1, 18, 2, Color("#7a4a24"))
		g.rect(14 + ex, -2, 4, 4, Color("#d8d0c0"))
		g.rect(-2 + ex, 1, 2, 3, Color("#e8262b"))
		g.rect(1 + ex, 1, 2, 3, Color("#2a74e8"))
		g.restore()
	var back: bool = p.facing.y < 0 and absf(p.facing.x) < absf(p.facing.y) * 0.8
	Sprites.draw_worn_collar(g, Vector2(x, y + bob), f, flip, back)
	if p.slash > 0:
		g.stroke_style = Gfx.rgba(255, 240, 200, p.slash * 6)
		g.line_width = 2
		g.stroke_arc(x, y - 12, 22, a - 1, a + 1)
	if p.shield_up:
		g.save()
		g.translate(x + p.facing.x * 9, y - 12 + p.facing.y * 7)
		g.rotate(a)
		g.fill_style = Color("#5a3418")
		g.ell(0, 0, 3, 9)
		for i: int in range(-6, 7, 3):
			g.rect(-1, i, 2, 1, Color("#b5201c") if (i / 3) % 2 != 0 else Color("#111111"))
		g.restore()
	var rf: float = _w.combat.reload_flash
	if Combat.manual_reload(_w.stage_id) and rf > 0:
		g.save()
		g.global_alpha = clampf(rf / 0.28, 0, 1)
		g.stroke_style = C_GOLD
		g.line_width = 1
		g.stroke_ellipse(x, y - 12, 10, 16)
		g.restore()


func _feather_shield(g: Gfx) -> void:
	var p: Player = _w.player
	for k: int in p.feather_shield:
		var a: float = p.anim * 3 + k * TAU / p.feather_shield
		BirdsDraw.feather_ico(
			g, Vector2(p.pos.x - _cx + cos(a) * 12, p.pos.y - 12 - _cy + sin(a) * 8), "guacamayo", a
		)


func _projectiles(g: Gfx) -> void:
	for pr: Projectile in _w.combat.projectiles:
		var px: float = pr.pos.x - _cx
		var py: float = pr.pos.y - _cy
		if pr.foe:
			g.rect(px - 2, py - 2, 4, 4, Color("#3a1050"))
			g.rect(px - 1, py - 1, 2, 2, Color("#e080ff"))
		else:
			g.save()
			g.translate(px, py)
			g.rotate(atan2(pr.vel.y, pr.vel.x))
			g.rect(-5, 0, 7, 1, Color("#e8dcc0"))
			g.rect(2, -1, 2, 2, Color("#8cff5a") if _w.run.poison > 0 else Color("#c04a3a"))
			g.restore()


func _particles(g: Gfx) -> void:
	var pp: ParticlePool = _w.particles
	for i: int in pp.count:
		g.save()
		g.global_alpha = clampf(pp.get_alpha(i), 0, 1)
		var pos: Vector2 = pp.get_position(i)
		var s: int = pp.get_size(i)
		g.rect(pos.x - _cx, pos.y - _cy, s, s, pp.get_color(i))
		g.restore()


## Copas encima de los personajes; si tapan a Etsa se transparentan.
func _canopies(g: Gfx) -> void:
	var p: Player = _w.player
	var mech: Mechanisms = _w.mech
	var hid: bool = false
	for c: Dictionary in painter.cans:
		var cp: Vector2 = c["pos"]
		var x: float = cp.x - _cx
		var y: float = cp.y - _cy
		if x < -30 or y < -30 or x > W + 30 or y > H + 30:
			continue
		var under: bool = (
			absf(p.pos.x - cp.x) < 22 and p.pos.y > cp.y - 28 and p.pos.y - 26 < cp.y + 8
		)
		hid = hid or under
		g.save()
		g.global_alpha = 0.35 if under else 1.0
		if c["palm"]:
			var id: int = c["id"]
			var fruit: bool = not mech.harvested.has(id)
			if id == mech.tut_palm_id:
				fruit = (_w.tutorial != null and _w.tutorial.step_i == 5 and not mech.picked_any)
			ActorsDraw.palm(g, x, y - 8, fruit, _w.reg)
		else:
			g.image(MapPainter.canopy(_w.reg, c["v"] as int), Gfx.r0(x - 18), Gfx.r0(y - 26))
		g.restore()
	if hid:
		g.save()
		g.global_alpha = 0.55
		draw_player(g)
		g.restore()
		g.stroke_style = Gfx.rgba(255, 246, 200, 0.55)
		g.line_width = 1
		g.stroke_ellipse(Gfx.r0(p.pos.x - _cx), Gfx.r0(p.pos.y - _cy) - 12, 8, 15)


## drawAmb(): ambiente del río.
func _ambience(g: Gfx) -> void:
	var m: String = (Stages.LCF[_w.stage_id] as Dictionary).get("mech", "")
	if m != "rio":
		return
	g.fill_style = Gfx.rgba(60, 120, 170, 0.07)
	g.fill_rect(0, 0, W, H)
	for i: int in 10:
		g.fill_style = Gfx.rgba(220, 240, 255, 0.06)
		g.ell(fmod(i * 67 + _t * 8, W + 60) - 30, (i * 41) % H, 24, 5)


func _floats(g: Gfx) -> void:
	var fp: FloatTextPool = _w.floats
	for i: int in fp.count:
		g.save()
		g.global_alpha = clampf(fp.get_alpha(i), 0, 1)
		g.tx(fp.get_text(i), fp.get_x(i) - _cx, fp.get_y(i) - _cy, fp.get_color(i), 8, 1)
		g.restore()


## drawZone(): nombre de la zona al entrar.
func _zone(g: Gfx) -> void:
	var rv: River = _w.river
	if rv.zone_t <= 0 or rv.zone_name.is_empty():
		return
	g.save()
	g.global_alpha = clampf(rv.zone_t / 0.5, 0, 1)
	var y: float = 17
	if _w.say_t > 0:
		y = 50 if _w.big_t > 0 else 40
	g.tx("· " + rv.zone_name + " ·", W / 2.0, y, Color("#d8f0c0"), 8, 1)
	g.restore()


## Indicaciones contextuales y flecha al objetivo.
func _hints(g: Gfx) -> void:
	var p: Player = _w.player
	var hint: String = _w.mech.hint(p, _w.birds.feathers, touch)
	if not hint.is_empty():
		g.tx(hint, p.pos.x - _cx, p.pos.y - _cy - 44, C_CREAM, 8, 1)
	var tg: Variant = null
	if _w.tutorial != null:
		tg = _w.tutorial.dove_pos
	elif _w.exit_open():
		tg = _w.lay.exit_pos
	else:
		var bd: float = 1e9
		for f: Dictionary in _w.birds.feathers:
			if not f["done"]:
				var d: float = (f["pos"] as Vector2).distance_to(p.pos)
				if d < bd:
					bd = d
					tg = f["pos"]
	if tg == null:
		return
	var tv: Vector2 = tg
	var tx3: float = tv.x - _cx
	var ty3: float = tv.y - _cy
	if tx3 < 8 or ty3 < 8 or tx3 > W - 8 or ty3 > H - 8:
		var a: float = atan2(ty3 - H / 2.0, tx3 - W / 2.0)
		var e2: Vector2 = edge_point(tx3, ty3)
		g.save()
		g.translate(e2.x, e2.y)
		g.rotate(a)
		g.fill_style = C_CREAM
		g.tri(6, 0, -4, -4, -4, 4)
		g.restore()


## Intervención de Yápankam: camino, flechas y la paloma que llega.
func _dove_reveal(g: Gfx) -> void:
	var b: BirdSystem = _w.birds
	if b.reveal_t <= 0:
		return
	var pal: float = b.reveal_t
	var mx: float = BirdSystem.DOVE_REVEAL
	var m: float = minf(clampf((mx - pal) / 0.8, 0, 1), clampf(pal / 0.8, 0, 1))
	for i: int in b.trail.size():
		var q: Vector2 = b.trail[i]
		g.fill_style = Gfx.rgba(255, 246, 200, 0.3 + 0.3 * sin(_t * 6 - i * 0.6))
		g.ell(q.x - _cx, q.y - _cy, 3, 2)
	for f: Dictionary in b.feathers:
		if not f["done"]:
			_reveal_arrow(g, f["pos"] as Vector2, C_GOLD)
	for n: Dictionary in _w.mech.npcs:
		if (n["k"] == "cofre" or n["k"] == "jaula") and not n["done"]:
			_reveal_arrow(g, n["pos"] as Vector2, Color("#5ae8d0"))
	if _w.mech.has_eye() and not _w.mech.eye_on:
		_reveal_arrow(g, _w.lay.eye_pos, Color("#ff8a4a"))
	var p: Player = _w.player
	BirdsDraw.bird(
		g,
		Vector2(
			p.pos.x - _cx + 16 - 150 * (1 - m), p.pos.y - _cy - 44 - 50 * (1 - m) + sin(_t * 3) * 2
		),
		"paloma",
		_t * 10,
		false,
		2
	)


func _reveal_arrow(g: Gfx, at: Vector2, c: Color) -> void:
	var tx3: float = at.x - _cx
	var ty3: float = at.y - _cy
	g.fill_style = c
	if tx3 >= 8 and ty3 >= 8 and tx3 <= W - 8 and ty3 <= H - 8:
		var b2: float = sin(_t * 6) * 2
		g.tri(tx3 - 4, ty3 - 34 + b2, tx3 + 4, ty3 - 34 + b2, tx3, ty3 - 28 + b2)
		return
	var a: float = atan2(ty3 - H / 2.0, tx3 - W / 2.0)
	var e2: Vector2 = edge_point(tx3, ty3)
	g.save()
	g.translate(e2.x, e2.y)
	g.rotate(a)
	g.tri(7, 0, -4, -5, -4, 5)
	g.restore()
