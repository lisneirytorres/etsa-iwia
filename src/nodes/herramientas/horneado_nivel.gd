class_name HorneadoNivel
extends RefCounted
## Arma las escenas de los niveles de la fase final (assets/niveles/) desde los mapas de
## texto de data/etapas.json, y pinta sus paletas y copas a PNG con el dibujo de antes
## (MapPainter), para que se vean igual. Lo usan el botón "Volver al mapa original" de
## MapaNivel y tools/hornear_niveles.gd.

const TS: int = TileMapData.TS
const DIR_TERRENO: String = "res://assets/niveles/terreno/"
const DIR_COPAS: String = "res://assets/niveles/copas/"
const REGIONES: Array[String] = ["baja", "alta"]
## Etapas que dan el color y la semilla de las paletas de cada región: la primera pinta las
## filas 0 a 2 y la segunda las filas 3 a 5 (con troncos bajos de pie).
const ETAPAS_PALETA: Array = [["b1", "b2"], ["a1", "a2"]]
const COPAS: int = 3


static func region_de(id: String) -> int:
	for e: Dictionary in Stages.LIST:
		if e["id"] == id:
			return e.get("reg", 0)
	return 0


static func ruta_paleta(reg: int) -> String:
	return DIR_TERRENO + "terreno_%s.png" % REGIONES[reg]


static func ruta_tile_set(reg: int) -> String:
	return DIR_TERRENO + "terreno_%s.tres" % REGIONES[reg]


static func ruta_copa(reg: int, v: int) -> String:
	return DIR_COPAS + "copa_%s_%d.png" % [REGIONES[reg], v]


## Paleta de una región: TIPOS columnas x FILAS filas de 16 x 16. Cada fila es otra
## pasada del pintor (otras manchas de pasto, otras flores...). El árbol y la palmera van
## solo con el tronco: la copa es aparte.
static func pintar_paleta(reg: int) -> Image:
	var ancho: int = Terreno.TIPOS
	var img: Image = Image.create_empty(ancho * TS, Terreno.FILAS * TS, false, Image.FORMAT_RGBA8)
	for parte: int in 2:
		# Muestra de 2 * ancho + 1 columnas y 7 filas: el tipo t va en la columna 2t + 1 de las
		# filas 1, 3 y 5, rodeado de pasto (algunos dibujos, como el vacío, se salen de su
		# casilla y mancharían a la vecina).
		var muestra := TileMapData.new(ancho * 2 + 1, 7)
		for y: int in 7:
			for t: int in ancho:
				var x: int = t * 2 + 1
				# En la segunda parte, troncos arriba y abajo: el tronco bajo sale de pie.
				var de_pie: bool = t == Terreno.TIPO_TRONCO and parte == 1
				muestra.set_tile(x, y, t if y % 2 == 1 or de_pie else 0)
		var id: String = ETAPAS_PALETA[reg][parte]
		var pintado: Image = MapPainter.new(muestra, id, reg).map_img
		for k: int in 3:
			for t: int in ancho:
				var desde := Rect2i((t * 2 + 1) * TS, (k * 2 + 1) * TS, TS, TS)
				img.blit_rect(pintado, desde, Vector2i(t * TS, (parte * 3 + k) * TS))
	return img


## Guarda las paletas y las copas como PNG. Después hay que importar (godot --import)
## antes de crear los TileSet.
static func guardar_pngs() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR_TERRENO))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR_COPAS))
	for reg: int in REGIONES.size():
		pintar_paleta(reg).save_png(ProjectSettings.globalize_path(ruta_paleta(reg)))
		for v: int in COPAS:
			MapPainter.canopy(reg, v).save_png(ProjectSettings.globalize_path(ruta_copa(reg, v)))


## Guarda el TileSet de cada región (con la paleta ya importada).
static func guardar_tile_sets() -> void:
	for reg: int in REGIONES.size():
		var textura: Texture2D = load(ruta_paleta(reg))
		ResourceSaver.save(Terreno.crear_tile_set(textura, Terreno.FILAS), ruta_tile_set(reg))


## Escena nueva de una etapa, ya armada desde su mapa de texto.
static func crear_escena(id: String) -> MapaNivel:
	var raiz := MapaNivel.new()
	raiz.name = (MapaNivel.ARCHIVOS[id] as String).capitalize().replace(" ", "")
	raiz.etapa_id = id
	var terreno := Terreno.new()
	terreno.name = "Terreno"
	terreno.tile_set = load(ruta_tile_set(region_de(id)))
	raiz.add_child(terreno)
	terreno.owner = raiz
	var marcas := Node2D.new()
	marcas.name = "Marcas"
	raiz.add_child(marcas)
	marcas.owner = raiz
	hornear(raiz)
	return raiz


## Pone en la escena el suelo y las marcas del mapa de texto (borra lo que hubiera).
static func hornear(raiz: MapaNivel) -> String:
	var id: String = raiz.etapa_id
	var reg: int = region_de(id)
	var gen: MapaTexto = MapaTexto.generar(id, reg)
	var mapa: TileMapData = gen.mapa
	# La copa de cada árbol, la misma que elegía el pintor del juego.
	var copas: Dictionary = {}
	for c: Dictionary in MapPainter.new(mapa, id, reg).cans:
		copas[c["id"]] = c["v"]
	var terreno: Terreno = raiz.terreno()
	terreno.clear()
	terreno.ancho = mapa.width
	terreno.alto = mapa.height
	for y: int in mapa.height:
		for x: int in mapa.width:
			var copa: int = copas.get(y * mapa.width + x, 0)
			terreno.poner(Vector2i(x, y), mapa.tile(x, y), Terreno.fila_para(mapa, x, y, copa))
	var marcas: Node = raiz.get_node("Marcas")
	for m: Node in marcas.get_children():
		m.free()
	_marca(raiz, "inicio", gen.inicio)
	_marca(raiz, "salida", gen.salida)
	for i: int in gen.plumas.size():
		_marca(raiz, "pluma", gen.plumas[i], i + 1)
	for m: Dictionary in gen.marcas:
		var tipo: Variant = MarcaNivel.LETRAS.find_key(m["c"])
		if tipo != null:
			_marca(raiz, tipo as String, Vector2i(m["x"] as int, m["y"] as int))
	return "Mapa de %d x %d con %d marcas" % [mapa.width, mapa.height, marcas.get_child_count()]


static func _marca(raiz: MapaNivel, tipo: String, c: Vector2i, numero: int = 1) -> void:
	var m := MarcaNivel.new()
	m.tipo = tipo
	m.numero = numero
	m.position = MapaTexto.centro(c)
	m.name = (tipo.capitalize() + (str(numero) if tipo == "pluma" else "")).replace(" ", "")
	raiz.get_node("Marcas").add_child(m, true)
	m.owner = raiz
