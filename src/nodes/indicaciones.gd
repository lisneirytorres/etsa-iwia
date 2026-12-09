extends Node2D
## Capa de pantalla del nivel con nodos (fase 3): ambiente del río (tinte azul y niebla,
## TopView._ambience), la pista sobre Etsa ("Mantén E: soplar"...) y la flecha en el borde
## hacia la pluma más cercana o la salida (TopView._hints), la pantalla roja al recibir daño
## y la llegada de Yápankam con su camino y flechas (TopView._dove_reveal).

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
		# Gfx.rgba(rojo, verde, azul de 0 a 255, alfa de 0 = invisible a 1 = opaco):
		# tinte azul casi transparente (7 %) sobre toda la pantalla.
		g.fill_style = Gfx.rgba(60, 120, 170, 0.07)
		g.fill_rect(0, 0, w, h)
		for i: int in 10:
			# Blanco azulado al 6 %: bancos de niebla que se mueven despacio.
			g.fill_style = Gfx.rgba(220, 240, 255, 0.06)
			g.ell(fmod(i * 67 + _t * 8, w + 60) - 30, (i * 41) % int(h), 24, 5)
	if nivel.etsa.rojo > 0:
		# Rojo que se apaga según etsa.rojo (como mucho 50 % de opacidad).
		g.rect(0, 0, w, h, Gfx.rgba(255, 30, 30, nivel.etsa.rojo * 0.5))
	var a_pantalla: Transform2D = get_viewport().get_canvas_transform()
	_paloma(g, nivel, a_pantalla)
	if nivel.flow.overlay != "":
		return
	var p: Vector2 = a_pantalla * nivel.etsa.global_position
	var pista: String = nivel.ayuda()
	if not pista.is_empty():
		g.tx(pista, p.x, p.y - 44, TopView.C_CREAM, 8, 1)
	var meta: Variant = nivel.objetivo()
	if meta == null:
		return
	var m: Vector2 = a_pantalla * (meta as Vector2)
	# 8 px de margen: si la meta queda fuera de la pantalla (320x180), flecha al borde.
	if m.x < 8 or m.y < 8 or m.x > w - 8 or m.y > h - 8:
		var borde: Vector2 = TopView.edge_point(m.x, m.y)
		g.save()
		g.translate(borde.x, borde.y)
		g.rotate(atan2(m.y - h / 2.0, m.x - w / 2.0))
		g.fill_style = TopView.C_CREAM
		g.tri(6, 0, -4, -4, -4, 4)
		g.restore()


## TopView._dove_reveal(): puntos del camino abierto, flechas a plumas, cofre y ojo, y
## la paloma que llega volando.
func _paloma(g: Gfx, nivel: NivelPrueba, a_pantalla: Transform2D) -> void:
	var pal: float = nivel.paloma_t
	if pal <= 0:
		return
	var mx: float = BirdSystem.DOVE_REVEAL
	var m: float = minf(clampf((mx - pal) / 0.8, 0, 1), clampf(pal / 0.8, 0, 1))
	for i: int in nivel.camino.size():
		var q: Vector2 = a_pantalla * nivel.camino[i]
		g.fill_style = Gfx.rgba(255, 246, 200, 0.3 + 0.3 * sin(_t * 6 - i * 0.6))
		g.ell(q.x, q.y, 3, 2)
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		if not (nodo as Pluma).hecha:
			_flecha(g, a_pantalla * (nodo as Node2D).global_position, TopView.C_GOLD)
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		var npc: Npc = nodo as Npc
		if npc.tipo == "cofre" and not npc.hecho:
			# Color hex "#RRGGBB" (rojo, verde, azul, cada uno de 00 a ff):
			# turquesa = cofre; más abajo, naranja "#ff8a4a" = ojo de piedra.
			_flecha(g, a_pantalla * npc.global_position, Color("#5ae8d0"))
	if nivel.ojo_pendiente():
		_flecha(g, a_pantalla * nivel.ojo.global_position, Color("#ff8a4a"))
	var p: Vector2 = a_pantalla * nivel.etsa.global_position
	BirdsDraw.bird(
		g,
		Vector2(p.x + 16 - 150 * (1 - m), p.y - 44 - 50 * (1 - m) + sin(_t * 3) * 2),
		"paloma",
		_t * 10,
		false,
		2
	)


func _flecha(g: Gfx, en: Vector2, c: Color) -> void:
	var w: float = Gfx.W
	var h: float = Gfx.H
	g.fill_style = c
	if en.x >= 8 and en.y >= 8 and en.x <= w - 8 and en.y <= h - 8:
		var b: float = sin(_t * 6) * 2
		g.tri(en.x - 4, en.y - 34 + b, en.x + 4, en.y - 34 + b, en.x, en.y - 28 + b)
		return
	var borde: Vector2 = TopView.edge_point(en.x, en.y)
	g.save()
	g.translate(borde.x, borde.y)
	g.rotate(atan2(en.y - h / 2.0, en.x - w / 2.0))
	g.tri(7, 0, -4, -5, -4, 5)
	g.restore()
