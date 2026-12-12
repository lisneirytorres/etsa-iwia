extends SceneTree
## Hornea las aves (con su pluma) y los objetos de los niveles a PNG editables en
## res://assets/personajes/aves/ y res://assets/objetos/ (cada uno con su .tres de
## SpriteFrames y su .tscn). Dibuja con el código original (bird(), featherIco(), el cofre,
## la palanca, el altar, drawJaula(), drawPalm(), el chontaduro, el derrumbe, los troncos y
## canoas del río, el Nanki y el escudo de antes de pasar a
## sprites), así que los PNG que salen son idénticos a lo que se veía. Los colores de las
## aves salen de data/aves.json (BC). Solo hace falta para volver a los originales: OJO,
## pisa los PNG que hayan redibujado los compañeros.
## Uso (con ventana, no --headless: necesita dibujar de verdad):
##   godot --path . --script res://tools/hornear_aves_objetos.gd
##   godot --headless --path . --import

const AVES := "res://assets/personajes/aves/"
const OBJETOS := "res://assets/objetos/"
const C_GOLD: Color = Color("#ffd21a")
## Todas las aves caben en este rectángulo alrededor de su centro (cola de la paloma a la
## izquierda, pico del tucán a la derecha, cresta del hoacín arriba, patas de la garza).
const AVE_ESQUINA := Vector2i(-15, -10)
const AVE_TAM := Vector2i(26, 19)

var _vps: Array = []
var _wait: int = 4
var _collar: bool = false


func _initialize() -> void:
	var especies: Array = Birds.SPL.duplicate()
	especies.append_array(["perico", "paloma"])
	for sp: String in especies:
		var anims: Array = [
			["alas_abajo", 0.0, [_ave.bind(sp, -1.0)]],
			["alas_arriba", 0.0, [_ave.bind(sp, 1.0)]],
		]
		if sp == "paloma":
			anims.append(["alas_abajo_collar", 0.0, [_ave_collar.bind(-1.0)]])
			anims.append(["alas_arriba_collar", 0.0, [_ave_collar.bind(1.0)]])
		_elemento(
			AVES + sp + "/",
			sp,
			(
				"El nodo raíz es el centro del ave, mirando a la derecha (el juego la da "
				+ "vuelta y la escala). El juego alterna alas_abajo y alas_arriba al volar."
			),
			AVE_ESQUINA,
			AVE_TAM,
			anims
		)
		_pluma(sp)
	_elemento(
		AVES + "garza/",
		"garza",
		"La garza de Nivel 2: no vuela. El nodo raíz es su centro, mirando a la derecha.",
		AVE_ESQUINA,
		AVE_TAM,
		[["quieta", 0.0, [_garza]]]
	)
	_pluma("garza")
	_objetos()


## La pluma de cada ave va en su propia escena: el nodo raíz es la base del cañón.
func _pluma(sp: String) -> void:
	_elemento(
		AVES + sp + "/",
		sp + "_pluma",
		"Pluma del ave. El nodo raíz es la base del cañón; el juego la gira y la mece.",
		Vector2i(-3, -8),
		Vector2i(7, 14),
		[["quieta", 0.0, [_pluma_dibujo.bind(sp)]]]
	)


func _objetos() -> void:
	_elemento(
		OBJETOS + "cofre/",
		"cofre",
		"El nodo raíz es el pie del cofre. El brillo dorado y el ! los pone el juego.",
		Vector2i(-8, -10),
		Vector2i(16, 11),
		[["cerrado", 0.0, [_cofre.bind(false)]], ["abierto", 0.0, [_cofre.bind(true)]]]
	)
	_elemento(
		OBJETOS + "palanca/",
		"palanca",
		"El nodo raíz es el pie de la palanca. activada: después de tirar de ella.",
		Vector2i(-14, -16),
		Vector2i(28, 19),
		[["apagada", 0.0, [_palanca.bind(false)]], ["activada", 0.0, [_palanca.bind(true)]]]
	)
	_elemento(
		OBJETOS + "altar/",
		"altar",
		"El nodo raíz es el pie del altar. La llama turquesa y el ! los pone el juego.",
		Vector2i(-10, -21),
		Vector2i(20, 22),
		[["quieto", 0.0, [_altar]]]
	)
	_elemento(
		OBJETOS + "jaula_perico/",
		"jaula_perico",
		(
			"Jaula del perico. El nodo raíz es el pie; el perico y la sombra los pone el "
			+ "juego detrás de los barrotes."
		),
		Vector2i(-10, -25),
		Vector2i(20, 26),
		[["cerrada", 0.0, [_jaula_perico.bind(false)]], ["rota", 0.0, [_jaula_perico.bind(true)]]]
	)
	_elemento(
		OBJETOS + "jaula_aves/",
		"jaula_aves",
		(
			"Jaula del mini jefe con 6 aves. El nodo raíz es el pie; las aves, la sombra y "
			+ "el texto los pone el juego."
		),
		Vector2i(-16, -30),
		Vector2i(41, 34),
		[["cerrada", 0.0, [_jaula_aves.bind(false)]], ["abierta", 0.0, [_jaula_aves.bind(true)]]]
	)
	var anims: Array = []
	for reg: int in 2:
		for fruto: bool in [true, false]:
			var nombre: String = ("alta" if reg == 1 else "baja") + ("_fruto" if fruto else "")
			anims.append([nombre, 0.0, [_palmera.bind(fruto, reg)]])
	_elemento(
		OBJETOS + "palmera/",
		"palmera",
		"El nodo raíz es el pie de la palmera; las hojas salen 8 px más arriba. _fruto: con chontaduros.",
		Vector2i(-15, -23),
		Vector2i(30, 20),
		anims
	)
	_objetos_2()
	_elemento(
		OBJETOS + "chontaduro/",
		"chontaduro",
		"El nodo raíz es el pie del fruto; el juego lo hace flotar.",
		Vector2i(-2, -5),
		Vector2i(4, 5),
		[["quieto", 0.0, [_chontaduro]]]
	)


func _objetos_2() -> void:
	_elemento(
		OBJETOS + "derrumbe/",
		"derrumbe",
		(
			"Bloque que cae en los derrumbes. El nodo raíz es la esquina de arriba a la "
			+ "izquierda de su casilla de 32 px; la sombra y el aviso rojo los pone el juego."
		),
		Vector2i(2, 2),
		Vector2i(28, 26),
		[["roca", 0.0, [_derrumbe]]]
	)
	# Piezas de 12 px de ancho que el juego apila según el largo del tronco o la canoa.
	var tr: Callable = _tronco.bind(40.0, false)
	var ca: Callable = _tronco.bind(40.0, true)
	_elemento_piezas(
		"rio",
		(
			"Tronco y canoa del río en piezas. El nodo raíz es el centro del borde de arriba. "
			+ "Tronco: punta, cuerpo (se repite cada 7 px, la veta en la primera fila) y fin "
			+ "(2 filas). Canoa: proa, cuerpo (1 fila que se repite), banco (en la mitad) y popa."
		),
		[
			["tronco_punta", tr, 0, 5],
			["tronco_cuerpo", tr, 5, 7],
			["tronco_fin", tr, 6, 2],
			["canoa_proa", ca, 0, 7],
			["canoa_cuerpo", ca, 10, 1],
			["canoa_banco", ca, 20, 2],
			["canoa_popa", ca, 33, 7],
		]
	)
	_elemento(
		OBJETOS + "nanki/",
		"nanki",
		(
			"Lanza Nanki de Etsa. El nodo raíz es donde la toma; apunta a la derecha y el "
			+ "juego la gira. lateral: la de la pelea con Iwia."
		),
		Vector2i(-4, -2),
		Vector2i(22, 6),
		[["arriba", 0.0, [_nanki.bind(false)]], ["lateral", 0.0, [_nanki.bind(true)]]]
	)
	_elemento(
		OBJETOS + "escudo/",
		"escudo",
		"Escudo de Etsa. El nodo raíz es su centro; el juego lo gira hacia donde mira.",
		Vector2i(-4, -10),
		Vector2i(8, 20),
		[["quieto", 0.0, [_escudo]]]
	)


## Una animación por pieza: [nombre, dibujo, primera fila, filas].
func _elemento_piezas(nombre: String, ayuda: String, piezas: Array) -> void:
	var anims: Array = []
	for pz: Array in piezas:
		anims.append([pz[0], 0.0, [pz[1]], Vector2(-6, pz[2] as int), pz[3]])
	_elemento(OBJETOS + nombre + "/", nombre, ayuda, Vector2i(-6, 0), Vector2i(12, 7), anims)


func _elemento(
	dir: String, nombre: String, ayuda: String, off: Vector2i, size: Vector2i, anims: Array
) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var ext: PackedStringArray = []
	var bloques: PackedStringArray = []
	for a: Array in anims:
		var cuadros: Array = a[2]
		var refs: PackedStringArray = []
		for i: int in cuadros.size():
			var png: String = "%s%s_%s.png" % [dir, nombre, a[0]]
			if cuadros.size() > 1:
				png = "%s%s_%s_%02d.png" % [dir, nombre, a[0], i]
			# Una animación puede hornearse desde otro lugar del dibujo (piezas del tronco).
			var esquina: Vector2 = a[3] if a.size() > 3 else Vector2(off)
			var tam: Vector2i = Vector2i(size.x, a[4] as int) if a.size() > 4 else size
			_hornear(png, tam, esquina, cuadros[i] as Callable)
			ext.append('[ext_resource type="Texture2D" path="%s" id="%d"]' % [png, ext.size() + 1])
			refs.append('{\n"duration": 1.0,\n"texture": ExtResource("%d")\n}' % ext.size())
		bloques.append(
			(
				'{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}'
				% [", ".join(refs), a[0], str(snappedf(a[1] as float, 0.0001))]
			)
		)
	var tres: String = '[gd_resource type="SpriteFrames" format=3]\n\n'
	tres += "\n".join(ext) + "\n\n[resource]\nanimations = [" + ", ".join(bloques) + "]\n"
	_escribir(dir + nombre + ".tres", tres)
	var primera: String = (anims[0] as Array)[0]
	var raiz: String = nombre.capitalize().replace(" ", "")
	var tscn: String = "[gd_scene format=3]\n\n"
	tscn += '[ext_resource type="SpriteFrames" path="%s" id="1"]\n\n' % (dir + nombre + ".tres")
	tscn += '[node name="%s" type="Node2D"]\neditor_description = "%s"\n\n' % [raiz, ayuda]
	tscn += '[node name="Sprite" type="AnimatedSprite2D" parent="."]\ntexture_filter = 1\n'
	tscn += 'sprite_frames = ExtResource("1")\nanimation = &"%s"\n' % primera
	tscn += (
		'autoplay = "%s"\ncentered = false\noffset = Vector2(%d, %d)\n' % [primera, off.x, off.y]
	)
	_escribir(dir + nombre + ".tscn", tscn)


func _escribir(ruta: String, texto: String) -> void:
	var f := FileAccess.open(ProjectSettings.globalize_path(ruta), FileAccess.WRITE)
	f.store_string(texto)
	f.close()


## Prepara un SubViewport transparente del tamaño de la imagen; `esquina` es dónde cae
## su esquina de arriba a la izquierda respecto del nodo raíz.
func _hornear(png: String, size: Vector2i, esquina: Vector2, dibujo: Callable) -> void:
	var vp := SubViewport.new()
	vp.size = size
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var lienzo := Node2D.new()
	lienzo.position = -esquina
	vp.add_child(lienzo)
	var g := Gfx.new(lienzo)
	lienzo.draw.connect(
		func() -> void:
			g.begin()
			dibujo.call(g)
	)
	root.add_child(vp)
	_vps.append([vp, png])


func _process(_d: float) -> bool:
	_wait -= 1
	if _wait > 0:
		return false
	for e: Array in _vps:
		var vp: SubViewport = e[0]
		vp.get_texture().get_image().save_png(ProjectSettings.globalize_path(e[1] as String))
	print("Aves y objetos horneados: %d imágenes" % _vps.size())
	return true


# ------------------------------------------------------- dibujo original de las aves
static func _c(k: String, i: int) -> Color:
	return Gfx.css(((Birds.BC[k] as Array)[i]) as String)


## bird(x, y, k, fl): fl > 0 alas arriba (sin(fl) > 0 en el original).
func _ave(g: Gfx, k: String, fl: float) -> void:
	var up: bool = fl > 0
	var c0: Color = _c(k, 0)
	var c1: Color = _c(k, 1)
	var c2: Color = _c(k, 2)
	if up:
		_rs(g, [Rect2i(-3, -6, 3, 4), Rect2i(0, -5, 2, 3)], c1)
	else:
		_rs(g, [Rect2i(-3, 1, 3, 3), Rect2i(0, 1, 2, 2)], c1)
	_rs(g, [Rect2i(-4, -2, 7, 4), Rect2i(2, -4, 3, 3)], c0)
	g.rect(-7, -1, 3, 2, c1)
	g.rect(3, -3, 1, 1, Color.BLACK)
	_especie(g, k, up, [c0, c1, c2])


func _ave_collar(g: Gfx, fl: float) -> void:
	_collar = true
	_ave(g, "paloma", fl)
	_collar = false


func _rs(g: Gfx, rects: Array, col: Color) -> void:
	for r: Rect2i in rects:
		g.rect(r.position.x, r.position.y, r.size.x, r.size.y, col)


func _garza(g: Gfx) -> void:
	var c0: Color = _c("garza", 0)
	var c1: Color = _c("garza", 1)
	_rs(g, [Rect2i(-1, 2, 1, 6), Rect2i(1, 2, 1, 6)], c1)
	_rs(g, [Rect2i(-4, -2, 7, 5), Rect2i(2, -8, 2, 6), Rect2i(3, -9, 3, 2)], c0)
	g.rect(-4, -1, 4, 3, c1)
	g.rect(6, -8, 4, 1, _c("garza", 2))
	g.rect(4, -9, 1, 1, Color.BLACK)


func _especie(g: Gfx, k: String, up: bool, c: Array[Color]) -> void:
	match k:
		"guacamayo":
			g.rect(-3, 0, 6, 2, c[2])
			g.rect(-11, -1, 5, 1, c[0])
			g.rect(3, -2, 2, 1, Color("#f4f4f4"))
			g.rect(5, -3, 2, 2, Color("#111"))
		"mirlo":
			g.rect(-3, 0, 5, 2, c[2])
			g.rect(5, -3, 2, 1, Color("#111"))
		"vencejo":
			g.rect(-6, -8 if up else 2, 5, 2, c[1])
			g.rect(1, -7 if up else 2, 4, 2, c[1])
			_rs(g, [Rect2i(-9, -2, 2, 1), Rect2i(-9, 1, 2, 1)], c[1])
			g.rect(5, -3, 1, 1, Color("#333"))
		"ermitano":
			g.rect(-3, 0, 5, 2, c[2])
			g.rect(5, -3, 4, 1, Color("#222"))
			g.rect(9, -2, 1, 1, Color("#222"))
			g.rect(-10, -1, 3, 1, Color("#f0f0f0"))
		"carpintero":
			_rs(g, [Rect2i(1, -6, 3, 2), Rect2i(2, -4, 3, 2)], c[2])
			g.rect(1, -1, 3, 1, Color("#f0f0f0"))
			g.rect(-3, 0, 5, 2, Color("#d8c890"))
			_rs(g, [Rect2i(-2, 1, 1, 1), Rect2i(0, 1, 1, 1)], Color("#1a1a1a"))
			g.rect(5, -3, 2, 1, Color("#cfcfcf"))
			g.rect(3, -3, 1, 1, Color("#ffe08a"))
		"halcon":
			g.rect(3, -2, 2, 1, Color("#f0e8d8"))
			g.rect(-3, 0, 5, 2, c[2])
			g.rect(5, -3, 1, 2, Color("#e8c040"))
		"eufonia":
			g.rect(3, -4, 2, 1, Color("#ffd21a"))
			g.rect(-3, 0, 6, 2, c[2])
			g.rect(2, -1, 2, 1, Color("#ffd21a"))
			g.rect(5, -3, 1, 1, Color("#333"))
		"tucan":
			g.rect(2, -1, 2, 2, c[2])
			g.rect(5, -4, 5, 2, Color("#1a1a1a"))
			g.rect(5, -4, 5, 1, Color("#e8c020"))
			g.rect(5, -2, 4, 1, Color("#8a2a1a"))
			g.rect(3, -3, 1, 1, Color("#3a8ad8"))
			g.rect(-6, 1, 2, 1, Color("#d82a2a"))
		"hoacin":
			_rs(g, [Rect2i(2, -7, 1, 3), Rect2i(3, -8, 1, 3), Rect2i(4, -7, 1, 2)], c[2])
			g.rect(3, -3, 2, 2, Color("#3a7ad8"))
			g.rect(4, -3, 1, 1, Color("#e02a1a"))
			g.rect(-3, 0, 5, 2, Color("#d8b070"))
			g.rect(5, -2, 1, 1, Color("#555"))
		"perico":
			g.rect(-2, 0, 3, 1, c[2])
			g.rect(5, -3, 1, 2, Color("#f0e0b0"))
		"paloma":
			_paloma(g, c)
		_:
			g.rect(5, -3, 2, 1, c[2])


func _paloma(g: Gfx, c: Array[Color]) -> void:
	_rs(g, [Rect2i(1, -7, 1, 3), Rect2i(2, -9, 1, 4), Rect2i(3, -8, 1, 3)], Color.WHITE)
	_rs(g, [Rect2i(0, -8, 1, 1), Rect2i(4, -9, 1, 1)], Color("#eaf0f6"))
	g.rect(5, -3, 1, 1, Color("#c4b4aa"))
	if _collar:
		g.rect(2, 0, 3, 1, Color("#e8c860"))
		g.rect(3, 1, 1, 1, Color("#a8e0f0"))
	g.rect(-11, -1, 4, 2, c[0])
	g.rect(-13, 0, 2, 2, c[1])
	g.rect(-14, 2, 2, 1, c[0])
	g.rect(-12, 3, 1, 1, c[1])


## featherIco(): pluma sin girar, con la base del cañón en el origen.
func _pluma_dibujo(g: Gfx, sp: String) -> void:
	g.rect(0, -5, 1, 10, Color("#e8e0c8"))
	g.rect(-2, -5, 2, 7, _c(sp, 0))
	g.rect(1, -5, 2, 6, _c(sp, 2))
	g.rect(-1, -7, 3, 2, _c(sp, 1))


# ------------------------------------------------------ dibujo original de los objetos
func _cofre(g: Gfx, abierto: bool) -> void:
	g.rect(-7, -9, 14, 9, Color("#4a3018") if abierto else Color("#7a4a1e"))
	g.rect(-7, -9, 14, 2, Color("#a8702a"))
	g.rect(-1, -6, 2, 3, C_GOLD)


func _palanca(g: Gfx, activada: bool) -> void:
	g.rect(-4, -2, 8, 3, Color("#4a4844"))
	g.save()
	g.translate(0, -2)
	# 0,9 rad (unos 52°) hacia un lado o el otro.
	g.rotate(0.9 if activada else -0.9)
	g.rect(-1, -12, 2, 12, Color("#7a5228"))
	g.rect(-2, -14, 4, 3, Color("#b5201c"))
	g.restore()


func _altar(g: Gfx) -> void:
	g.rect(-9, -8, 18, 8, Color("#5a5a58"))
	g.rect(-6, -20, 12, 12, Color("#6a6a66"))
	g.rect(-4, -18, 8, 2, Color("#b5201c"))
	g.rect(-4, -14, 8, 1, C_GOLD)


## drawJaula() sin la sombra ni el perico.
func _jaula_perico(g: Gfx, rota: bool) -> void:
	var c: Color = Color("#4a3018") if rota else Color("#7a5228")
	g.rect(-9, -2, 18, 2, c)
	if rota:
		g.rect(-9, -6, 2, 4, c)
		g.rect(7, -7, 2, 5, c)
		g.rect(-2, -4, 2, 2, c)
		return
	g.rect(-9, -20, 18, 2, c)
	for i: int in range(-8, 9, 4):
		g.rect(i, -19, 1, 17, c)
	g.rect(-1, -24, 2, 4, c)


## Jaula del mini jefe sin la sombra, las aves ni el texto.
func _jaula_aves(g: Gfx, abierta: bool) -> void:
	g.rect(-15, 0, 30, 3, Color("#3a2614"))
	g.rect(-13, -25, 26, 3, Color("#6a4424"))
	g.rect(-15, -23, 30, 2, Color("#5a3a1e"))
	g.rect(-1, -29, 2, 4, Color("#5a3a1e"))
	for k: int in 7:
		var c: Color = Color("#5a3a1e") if abierta and k == 6 else Color("#a07a44")
		# 7 barrotes cada 4,6 px, redondeados al píxel.
		g.rect(-14 + roundf(k * 4.6), -21, 1, 21, c)
	if abierta:
		g.rect(15, -21, 1, 21, Color("#a07a44"))
		g.rect(15, -21, 9, 1, Color("#a07a44"))
		g.rect(15, -1, 9, 1, Color("#a07a44"))


## drawPalm() con el centro de las hojas 8 px sobre el pie.
func _palmera(g: Gfx, fruit: bool, reg: int) -> void:
	var x: float = 0.0
	var y: float = -8.0
	var is_reg: bool = reg == 1
	g.fill_style = Color("#2a6a50") if is_reg else Color("#2f7a34")
	# 7 hojas de 13 x 2 px repartidas en media vuelta (de -180° a 0°, una cada 30°).
	for i: int in 7:
		var a: float = -PI + i * PI / 6
		g.save()
		g.translate(x, y)
		g.rotate(a)
		g.fill_rect(0, -1, 13, 2)
		g.restore()
	g.fill_style = Color("#3a8a68") if is_reg else Color("#4a9a44")
	g.fill_rect(x - 2, y - 2, 4, 3)
	if fruit:
		g.rect(x - 3, y + 1, 2, 2, Color("#d8401c"))
		g.rect(x, y + 2, 2, 2, Color("#e85a1c"))
		g.rect(x + 2, y + 1, 2, 2, Color("#c8301c"))


func _chontaduro(g: Gfx) -> void:
	g.rect(-2, -4, 4, 4, Color("#d8401c"))
	g.rect(-1, -5, 2, 1, Color("#3a7a30"))


func _derrumbe(g: Gfx) -> void:
	g.rect(2, 2, 28, 26, Color("#4a3220"))
	g.rect(3, 3, 26, 8, Color("#8a6a40"))
	g.rect(8, 14, 6, 4, Color("#9a8a70"))
	g.rect(18, 18, 5, 3, Color("#3a2614"))


## TopView._mech_ground() sin la sombra: tronco o canoa de alto h.
func _tronco(g: Gfx, h: float, canoa: bool) -> void:
	if canoa:
		g.fill_style = Color("#5a3418")
		g.tri(-5, 6, 5, 6, 0, 0)
		g.tri(-5, h - 6, 5, h - 6, 0, h)
		g.rect(-5, 6, 10, h - 12, Color("#5a3418"))
		g.rect(-3, 7, 6, h - 14, Color("#2e1a0c"))
		g.rect(-3, h / 2, 6, 2, Color("#7a4a22"))
		return
	g.rect(-6, 0, 12, h, Color("#6a4424"))
	g.rect(-6, 0, 3, h, Color("#8a5a30"))
	var k: float = 5
	while k < h - 2:
		g.rect(-4, k, 9, 1, Color("#4a2c14"))
		k += 7
	g.rect(-6, 0, 12, 3, Color("#a8804a"))
	g.rect(-4, 1, 8, 1, Color("#6a4424"))


func _nanki(g: Gfx, lateral: bool) -> void:
	g.rect(-4, -1, 18, 2, Color("#7a4a24"))
	g.rect(14, -2, 4, 4, Color("#d8d0c0"))
	if not lateral:
		g.rect(-2, 1, 2, 3, Color("#e8262b"))
		g.rect(1, 1, 2, 3, Color("#2a74e8"))


func _escudo(g: Gfx) -> void:
	g.fill_style = Color("#5a3418")
	g.ell(0, 0, 3, 9)
	# Rayas cada 3 px, alternando rojo oscuro y negro.
	for i: int in range(-6, 7, 3):
		g.rect(-1, i, 2, 1, Color("#b5201c") if (i / 3) % 2 != 0 else Color("#111111"))
