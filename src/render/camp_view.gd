class_name CampView
extends RefCounted
## Campamento (drawCamp L3448-L3466).

const W: int = Gfx.W
const H: int = Gfx.H
## SC(0.8, 0.25, 0, 1, false, 0, false).
const SCENE: Dictionary = {
	"sat": 0.8, "dark": 0.25, "birds": 0, "huts": 1, "fire": false, "sky": 0, "ruin": false
}


static func saturation() -> float:
	return Scenery.saturation(SCENE)


## layer 0: fondo; layer 1: oscuridad, fogata, aves y el panel.
static func draw(g: Gfx, layer: int, flow: GameFlow, touch: bool) -> void:
	var t: float = flow.s_t
	if layer == 0:
		Scenery.scenery(g, SCENE, t)
		return
	Scenery.scenery_dark(g, SCENE)
	_fire(g, t)
	var run: RunState = flow.run
	Sprites.draw_etsa(g, Vector2(36, 160), 0, false, false)
	for i: int in run.birds.size():
		BirdsDraw.bird(
			g,
			Vector2(14 + (i % 5) * 18, 100 + floori(i / 5.0) * 16 + sin(t * 2 + i) * 2),
			run.birds[i],
			t * 10 + i,
			i % 2 == 0,
			1
		)
	if run.has_amulet():
		BirdsDraw.bird(g, Vector2(84, 74 + sin(t * 2) * 2), "paloma", t * 8, true, 1)
	_panel(g, flow, touch)


static func _fire(g: Gfx, t: float) -> void:
	var fx: float = 60
	var fy: float = 150
	for i: int in 5:
		var h: float = 8 + sin(t * 9 + i) * 3
		g.fill_style = Color("#ffd21a") if i % 2 == 1 else Color("#ff6a1a")
		g.tri(fx - 6 + i * 3, fy, fx - 3 + i * 3, fy, fx - 4 + i * 3, fy - h)
	g.rect(fx - 9, fy, 18, 2, Color("#4a2e18"))
	g.fill_style = Gfx.rgba(255, 160, 60, 0.12)
	g.ell(fx, fy - 6, 50, 30)


static func _panel(g: Gfx, flow: GameFlow, touch: bool) -> void:
	var run: RunState = flow.run
	var camp: Camp = flow.camp
	var t: float = flow.s_t
	Sprites.frame_box(g, 104, 8, 212, 168)
	g.tx("Campamento", 210, 12, Color("#ffd27a"), 10, 1)
	var head: String = (
		"Nv %d · Vida %d/%d · Aves %d/10 · Tiempo %s"
		% [
			run.level,
			ceili(run.hp),
			roundi(run.max_hp),
			BirdSystem.count(run),
			HudView.fmt(run.time)
		]
	)
	g.tx(head, 210, 26, Color("#e8dcc0"), 8, 1)
	g.rect(110, 38, 4, 5, Color("#d8401c"))
	g.tx("Chontaduros: %d" % run.cht, 117, 36, Color("#ffb08a"), 8, 0)
	if camp.next_stage == 4:
		g.tx("Gasta chontaduros en mejoras", 310, 36, Color("#7cff7a"), 8, 2)
	var y0: float = 62
	g.tx(camp.thanks_title(), 110, 48, Color("#c9b48c"), 8, 0)
	if not camp.new_birds.is_empty():
		for i: int in camp.new_birds.size():
			var sp: String = camp.new_birds[i]
			var y: float = 60 + i * 20
			BirdsDraw.bird(g, Vector2(117, y + 6), sp, t * 12 + i, false, 1)
			var ab: Dictionary = Birds.AB[sp]
			g.tx(ab["n"] as String, 127, y, Color("#ffd27a"), 8, 0)
			var d: String = (
				"Dash desbloqueado: botón Dash" if touch and sp == "ermitano" else ab["d"] as String
			)
			g.tx(d, 127, y + 9, Color("#a8e8b0"), 8, 0)
		y0 = 64 + camp.new_birds.size() * 20
	var n: int = camp.offers.size() + 1
	for i: int in n:
		var y: float = y0 + i * 14
		if i == camp.sel:
			g.rect(108, y - 2, 204, 13, Gfx.rgba(181, 32, 28, 0.45))
		g.tx(
			camp.row_text(i), 114, y, Color("#ffd27a") if i == camp.sel else Color("#e8dcc0"), 8, 0
		)
		g.button(108, y - 2, 204, 14, i)
	var r2: String = "Se guarda tu progreso al empezar la siguiente etapa"
	if camp.sel < camp.offers.size():
		var id: String = camp.offers[camp.sel]["id"]
		r2 = _perk_desc(id)
	var lines: PackedStringArray = Gfx.wrap(r2, 196, 8)
	for i: int in lines.size():
		g.tx(lines[i], 112, 144 + i * 9, Color("#a8c8b0"), 8, 0)
	g.tx(
		TextVariant.pick("Enter confirmar · 1/2 comprar · ↑/↓ elegir", "Toca una opción", touch),
		210,
		164,
		Color("#a89878"),
		8,
		1
	)


static func _perk_desc(id: String) -> String:
	for p: Dictionary in Perks.LIST:
		if p["id"] == id:
			return p["d"]
	return (Perks.LIST[0] as Dictionary)["d"]
