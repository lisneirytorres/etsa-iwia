class_name LlamadaPaloma
extends RefCounted
## La llamada a Yápankam (tecla V) de la 4.1 con nodos, sobre los nodos del nivel.

const TS: int = TileMapData.TS


## BirdSystem.call_dove(): tecla V. Yápankam cura, calma a los enemigos cercanos, mata a
## los lazo, revela el cofre y abre un camino hacia la pluma más cercana o la salida.
static func llamar(n: NivelPrueba) -> void:
	var run: RunState = n.run
	var efectos: Efectos = n.efectos
	var etsa: EtsaBody = n.etsa
	if not run.has_amulet():
		n.decir("Aún no tienes el amuleto de Yápankam", 1.8)
		return
	if run.dove <= 0:
		n.decir("Ya llamaste a Yápankam tres veces", 2.0)
		return
	run.dove -= 1
	n.paloma_t = BirdSystem.DOVE_REVEAL
	BirdSystem.chirp(efectos.ev, "paloma")
	efectos.tono(523.0, 0.6, "triangle", 0.05, 0.0)
	efectos.tono(659.0, 0.6, "triangle", 0.05, 0.0, 0.12)
	efectos.tono(784.0, 0.9, "triangle", 0.05, 0.0, 0.24)
	efectos.sacudir(6.0)
	etsa.curar(BirdSystem.DOVE_HEAL)
	for espina: Node in n.get_tree().get_nodes_in_group("espinas"):
		espina.queue_free()
	var p: Vector2 = etsa.global_position
	for nodo: Node in n.get_tree().get_nodes_in_group("enemigos"):
		var e: EnemigoBody = nodo as EnemigoBody
		var d: float = e.global_position.distance_to(p)
		if e.datos.kind == "lazo" and d < BirdSystem.DOVE_LAZO_RADIUS:
			e.morir()
		elif d < BirdSystem.DOVE_STUN_RADIUS:
			e.datos.stun = maxf(e.datos.stun, BirdSystem.DOVE_STUN)
			e.recibir_golpe(BirdSystem.DOVE_DAMAGE, Vector2.ZERO, "a")
	efectos.aviso(p, BirdSystem.DOVE_STUN_RADIUS, -0.6)
	for nodo: Node in n.get_tree().get_nodes_in_group("npcs"):
		if (nodo as Npc).tipo == "cofre":
			(nodo as Npc).visto = true
	abrir_camino(n)
	n.decir(BirdSystem._dove_message(run.dove), 3.0)


## BirdSystem.open_path(): bloques de 2 x 2 en línea hasta la pluma más cercana o la
## salida; nunca abre espinas (14) ni el ojo de piedra (15).
static func abrir_camino(n: NivelPrueba) -> void:
	var layout: LevelLayout = n.layout
	var etsa: EtsaBody = n.etsa
	var meta: Vector2 = layout.exit_pos
	var mejor: float = 1e9
	var p: Vector2 = etsa.global_position
	for nodo: Node in n.get_tree().get_nodes_in_group("plumas"):
		var pluma: Pluma = nodo as Pluma
		var d: float = pluma.global_position.distance_to(p)
		if not pluma.hecha and d < mejor:
			mejor = d
			meta = pluma.global_position
	var m: TileMapData = layout.map
	# Píxeles -> casilla: dividir entre TS (16) y redondear hacia abajo (floori).
	var x0: int = floori(p.x / TS)
	var y0: int = floori(p.y / TS)
	var x1: int = floori(meta.x / TS)
	var y1: int = floori(meta.y / TS)
	var pasos: int = maxi(maxi(absi(x1 - x0), absi(y1 - y0)), 1)
	var abiertas := PackedInt32Array()
	n.camino.clear()
	for i: int in pasos + 1:
		# Avanza en línea recta de (x0, y0) a (x1, y1): fracción i / pasos del recorrido.
		var x: int = GameRng.js_round(x0 + float((x1 - x0) * i) / pasos)
		var y: int = GameRng.js_round(y0 + float((y1 - y0) * i) / pasos)
		# Centro de la casilla en píxeles (+8 = media casilla de 16 px).
		n.camino.append(Vector2(x * TS + 8, y * TS + 8))
		for dy: int in 2:
			for dx: int in 2:
				var xx: int = x + dx
				var yy: int = y + dy
				# No toca las 2 filas y columnas del borde del mapa.
				if xx <= 1 or yy <= 1 or xx >= m.width - 2 or yy >= m.height - 2:
					continue
				# (x, y) -> índice en la lista plana de casillas: fila * ancho + columna.
				var id: int = yy * m.width + xx
				var t: int = m.tiles[id]
				# Sólidas -> 1 (suelo de tierra), salvo 14 (espinas) y 15 (ojo de piedra).
				if TileMapData.is_solid_tile(t) and t != 14 and t != 15:
					m.tiles[id] = 1
					abiertas.append(id)
	if abiertas.size() > 0:
		n.repintar(abiertas)
