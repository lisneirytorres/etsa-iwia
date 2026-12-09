extends Node2D
## Capa de pantalla del nivel con nodos (fase 3): ambiente del río (tinte azul y niebla,
## TopView._ambience), la pista sobre Etsa ("Mantén E: soplar"...) y la flecha en el borde
## hacia la pluma más cercana o la salida (TopView._hints).

var _t: float = 0.0


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()


func _draw() -> void:
	var nivel: NivelPrueba = get_tree().get_first_node_in_group("nivel") as NivelPrueba
	if nivel == null or nivel.etsa == null or nivel.layout == null:
		return
	var w: float = Gfx.W
	var h: float = Gfx.H
	var g := Gfx.new(self)
	g.begin()
	if (Stages.LCF[nivel.layout.stage_id] as Dictionary).get("mech", "") == "rio":
		g.fill_style = Gfx.rgba(60, 120, 170, 0.07)
		g.fill_rect(0, 0, w, h)
		for i: int in 10:
			g.fill_style = Gfx.rgba(220, 240, 255, 0.06)
			g.ell(fmod(i * 67 + _t * 8, w + 60) - 30, (i * 41) % int(h), 24, 5)
	var a_pantalla: Transform2D = get_viewport().get_canvas_transform()
	var p: Vector2 = a_pantalla * nivel.etsa.global_position
	var pista: String = nivel.ayuda()
	if not pista.is_empty():
		g.tx(pista, p.x, p.y - 44, TopView.C_CREAM, 8, 1)
	var meta: Variant = nivel.objetivo()
	if meta == null:
		return
	var m: Vector2 = a_pantalla * (meta as Vector2)
	if m.x < 8 or m.y < 8 or m.x > w - 8 or m.y > h - 8:
		var borde: Vector2 = TopView.edge_point(m.x, m.y)
		g.save()
		g.translate(borde.x, borde.y)
		g.rotate(atan2(m.y - h / 2.0, m.x - w / 2.0))
		g.fill_style = TopView.C_CREAM
		g.tri(6, 0, -4, -4, -4, 4)
		g.restore()
