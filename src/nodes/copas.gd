class_name Copas
extends Node2D
## Copas de los árboles y palmeras por encima de los personajes (versión con nodos, fase 3).
## Cada copa es un Sprite2D (o una Palmera) hijo de este nodo. Si una tapa a Etsa se
## vuelve transparente y Etsa se ve encima en silueta, como TopView._canopies().

# Opacidad de la copa cuando tapa a Etsa (0 = invisible, 1 = opaca).
const ALFA_ENCIMA: float = 0.35

var etsa: EtsaBody
var tapada: bool = false


## Crea un hijo por cada MapPainter.cans.
func preparar(pintor: MapPainter, reg: int, ancho: int, cuerpo: EtsaBody) -> void:
	etsa = cuerpo
	z_index = 10
	for c: Dictionary in pintor.cans:
		var pos: Vector2 = c["pos"]
		var id: int = c["id"]
		var nodo: Node2D
		if c["palm"]:
			var palmera := Palmera.new()
			palmera.casilla = id
			palmera.reg = reg
			nodo = palmera
		else:
			var copa := Sprite2D.new()
			copa.texture = Gfx.texture_of(MapPainter.canopy(reg, c["v"] as int))
			copa.centered = false
			# Mueve el dibujo 18 px a la izquierda y 26 px arriba: la copa queda sobre el tronco.
			copa.offset = Vector2(-18, -26)
			nodo = copa
		# id = y * ancho + x, así que id % ancho = columna (x) e id / ancho = fila (y).
		nodo.name = "Copa_%d_%d" % [id % ancho, id / ancho]
		nodo.position = pos
		nodo.set_meta("casilla", id)
		add_child(nodo)
	var silueta := Node2D.new()
	silueta.name = "Silueta"
	silueta.z_index = 1
	silueta.draw.connect(_dibujar_silueta.bind(silueta))
	add_child(silueta)


## Quita las copas de casillas que ya no son árbol ni palmera (MapPainter.repaint).
func repintar(mapa: TileMapData, ids: PackedInt32Array) -> void:
	for nodo: Node in get_children():
		if not nodo.has_meta("casilla"):
			continue
		var id: int = nodo.get_meta("casilla")
		var t: int = mapa.tiles[id]
		# Casillas 3 y 16 = árbol, 6 = palmera.
		if ids.has(id) and t != 3 and t != 16 and t != 6:
			nodo.queue_free()


static func tapa(copa: Vector2, pos: Vector2) -> bool:
	return absf(pos.x - copa.x) < 22 and pos.y > copa.y - 28 and pos.y - 26 < copa.y + 8


func _process(_dt: float) -> void:
	if etsa == null:
		return
	var p: Vector2 = etsa.global_position
	tapada = false
	for nodo: Node in get_children():
		if not nodo.has_meta("casilla"):
			continue
		var copa: Node2D = nodo as Node2D
		var encima: bool = tapa(copa.position, p)
		tapada = tapada or encima
		copa.modulate.a = ALFA_ENCIMA if encima else 1.0
	var silueta: Node2D = get_node_or_null("Silueta")
	if silueta != null:
		silueta.queue_redraw()


## Etsa a 0,55 de opacidad y un contorno crema encima de las copas.
func _dibujar_silueta(silueta: Node2D) -> void:
	if not tapada or etsa == null or not etsa.sprite.visible:
		return
	var s: AnimatedSprite2D = etsa.sprite
	var tex: Texture2D = s.sprite_frames.get_frame_texture(s.animation, s.frame)
	var p: Vector2 = etsa.global_position
	silueta.draw_set_transform(p, 0.0, s.scale)
	# Color(1, 1, 1, 0.55): blanco (no cambia los colores) al 55 % de opacidad.
	silueta.draw_texture(tex, s.offset, Color(1, 1, 1, 0.55))
	silueta.draw_set_transform(Vector2.ZERO)
	var g := Gfx.new(silueta)
	g.begin()
	g.stroke_style = Gfx.rgba(255, 246, 200, 0.55)
	g.line_width = 1
	g.stroke_ellipse(p.x, p.y - 12, 8, 15)
