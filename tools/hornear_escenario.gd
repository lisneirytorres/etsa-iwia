extends SceneTree
## Hornea los elementos del escenario de las cinemáticas a PNG editables en
## res://assets/escenario/ (cada uno con su .tres de SpriteFrames y su .tscn).
## Dibuja con el código original (el de antes de pasar a sprites), así que los PNG que
## salen son idénticos a lo que se veía. Solo hace falta para volver a los originales:
## OJO, pisa los PNG que hayan redibujado los compañeros.
## Uso (con ventana, no --headless: necesita dibujar de verdad):
##   godot --path . --script res://tools/hornear_escenario.gd
##   godot --headless --path . --import

const DIR := "res://assets/escenario/"
const G_Y: int = 126
## Periodo común de las llamas: sin(t*9) y sin(t*6) se repiten a la vez cada 2π/3 s.
const FUEGO_PERIODO: float = TAU / 3.0
const FUEGO_CUADROS: int = 24

const SKIES: Array = [
	["#07070f", "#3a0e10"], ["#24304a", "#e8945a"], ["#5aa8c8", "#d8ecc0"], ["#0e0e16", "#3a2838"]
]

var _vps: Array = []
var _wait: int = 4


func _initialize() -> void:
	# Cada elemento: carpeta, nombre del nodo raíz, ayuda del nodo, offset del Sprite,
	# tamaño de la imagen, raíz en el mundo para el dibujo original y animaciones
	# [nombre, velocidad, [Callable por cuadro]].
	_elemento(
		"cielo",
		"Cielo",
		"Fondo de 320 x 180. Una animación por cielo: noche, atardecer, dia, tormenta.",
		Vector2i(0, 0),
		Vector2i(320, 180),
		Vector2.ZERO,
		[
			["noche", 0.0, [_cielo.bind(0)]],
			["atardecer", 0.0, [_cielo.bind(1)]],
			["dia", 0.0, [_cielo.bind(2)]],
			["tormenta", 0.0, [_cielo.bind(3)]],
		]
	)
	_elemento(
		"astros",
		"Astros",
		"El nodo raíz es el centro del sol o de la luna.",
		Vector2i(-15, -15),
		Vector2i(30, 30),
		Vector2(100, 50),
		[
			["sol_atardecer", 0.0, [_astro.bind(Color("#ffd27a"), 13)]],
			["sol_dia", 0.0, [_astro.bind(Color("#fff6c8"), 13)]],
			["luna", 0.0, [_astro.bind(Color("#d8d8c8"), 8)]],
		]
	)
	var day0 := Color("#1a4a24")
	var day1 := Color("#2a6a30")
	var night0 := Color("#163820")
	_elemento(
		"arbol",
		"Arbol",
		(
			"El nodo raíz es la base del tronco de un árbol de 80 px. El juego lo sube o lo"
			+ " baja según el alto de cada árbol (68 a 92 px) y corta lo que queda bajo el"
			+ " suelo: por eso el tronco sigue 40 px más abajo. _1 y _2 son dos tonos."
		),
		Vector2i(-21, -94),
		Vector2i(47, 135),
		Vector2(100, G_Y),
		[
			["dia_1", 0.0, [_arbol.bind(day0, day1)]],
			["dia_2", 0.0, [_arbol.bind(day1, day0)]],
			["noche_1", 0.0, [_arbol.bind(night0, day0)]],
			["noche_2", 0.0, [_arbol.bind(day0, night0)]],
		]
	)
	var anims_arbusto: Array = []
	for vez: String in ["dia", "noche"]:
		var noche: bool = vez == "noche"
		var c1 := Color("#0c2416") if noche else Color("#14341e")
		var c2 := Color("#102c1a") if noche else Color("#1a4022")
		anims_arbusto.append([vez + "_chico_1", 0.0, [_arbusto.bind(c1, 16)]])
		anims_arbusto.append([vez + "_chico_2", 0.0, [_arbusto.bind(c2, 16)]])
		anims_arbusto.append([vez + "_mediano_1", 0.0, [_arbusto.bind(c1, 18)]])
		anims_arbusto.append([vez + "_grande_2", 0.0, [_arbusto.bind(c2, 20)]])
	_elemento(
		"arbusto",
		"Arbusto",
		(
			"El nodo raíz es el centro del arbusto. Tamaños: chico, mediano y grande;"
			+ " _1 y _2 son dos tonos."
		),
		Vector2i(-21, -14),
		Vector2i(42, 28),
		Vector2(100, 120),
		anims_arbusto
	)
	_elemento(
		"casa",
		"Casa",
		"Casa shuar (jea). El nodo raíz es el centro de la base, en el suelo.",
		Vector2i(-30, -31),
		Vector2i(60, 31),
		Vector2(100, 100),
		[["normal", 0.0, [_casa.bind(false)]], ["ruina", 0.0, [_casa.bind(true)]]]
	)
	var llamas: Array = []
	for k: int in FUEGO_CUADROS:
		llamas.append(_fuego.bind(k * FUEGO_PERIODO / FUEGO_CUADROS))
	_elemento(
		"fuego",
		"Fuego",
		"Llamas sobre el techo de una casa. El nodo raíz es el mismo que el de la casa.",
		Vector2i(-24, -36),
		Vector2i(50, 20),
		Vector2(100, 100),
		[["fuego", FUEGO_CUADROS / FUEGO_PERIODO, llamas]]
	)
	_elemento(
		"suelo",
		"Suelo",
		"Suelo de las cinemáticas: de y = 126 al borde de abajo (320 x 54).",
		Vector2i(0, 0),
		Vector2i(320, 54),
		Vector2(0, G_Y),
		[["suelo", 0.0, [_suelo]]]
	)
	_elemento(
		"interior",
		"Interior",
		"Interior de la casa (320 x 180). Las motas de luz de la puerta las pone el código.",
		Vector2i(0, 0),
		Vector2i(320, 180),
		Vector2.ZERO,
		[["interior", 0.0, [_interior]]]
	)
	_elemento(
		"guarida",
		"Guarida",
		"Rocas y huesos de la guarida de Iwia, encima del escenario (320 x 180).",
		Vector2i(0, 0),
		Vector2i(320, 180),
		Vector2.ZERO,
		[["guarida", 0.0, [_guarida]]]
	)
	_elemento(
		"haz",
		"Haz",
		(
			"Haz de luz sobre la paloma. El nodo raíz es la parte de arriba del haz. El código"
			+ " lo dibuja casi transparente (12 % y pulsando)."
		),
		Vector2i(-24, 0),
		Vector2i(51, 151),
		Vector2(200, 0),
		[["haz", 0.0, [_haz]]]
	)


func _elemento(
	carpeta: String,
	raiz: String,
	ayuda: String,
	off: Vector2i,
	size: Vector2i,
	en_mundo: Vector2,
	anims: Array
) -> void:
	var dir: String = DIR + carpeta + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var ext: PackedStringArray = []
	var bloques: PackedStringArray = []
	for a: Array in anims:
		var cuadros: Array = a[2]
		var refs: PackedStringArray = []
		for i: int in cuadros.size():
			var base: String = carpeta if a[0] == carpeta else "%s_%s" % [carpeta, a[0]]
			var png: String = "%s%s.png" % [dir, base]
			if cuadros.size() > 1:
				png = "%s%s_%02d.png" % [dir, base, i]
			_hornear(png, size, en_mundo + Vector2(off), cuadros[i] as Callable)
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
	_escribir(dir + carpeta + ".tres", tres)
	var primera: String = (anims[0] as Array)[0]
	var tscn: String = "[gd_scene format=3]\n\n"
	tscn += '[ext_resource type="SpriteFrames" path="%s" id="1"]\n\n' % (dir + carpeta + ".tres")
	tscn += '[node name="%s" type="Node2D"]\neditor_description = "%s"\n\n' % [raiz, ayuda]
	tscn += '[node name="Sprite" type="AnimatedSprite2D" parent="."]\ntexture_filter = 1\n'
	tscn += 'sprite_frames = ExtResource("1")\nanimation = &"%s"\n' % primera
	tscn += 'autoplay = "%s"\ncentered = false\noffset = Vector2(%d, %d)\n' % [primera, off.x, off.y]
	_escribir(dir + carpeta + ".tscn", tscn)


func _escribir(ruta: String, texto: String) -> void:
	var f := FileAccess.open(ProjectSettings.globalize_path(ruta), FileAccess.WRITE)
	f.store_string(texto)
	f.close()


## Prepara un SubViewport transparente del tamaño de la imagen; `esquina` es dónde cae
## su esquina de arriba a la izquierda en las coordenadas del dibujo original.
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
	print("Escenario horneado: %d imágenes en %s" % [_vps.size(), DIR])
	return true


# ------------------------------------------------ dibujos originales (scenery.gd)
func _cielo(g: Gfx, sky: int) -> void:
	var sk: Array = SKIES[sky]
	g.vgradient(Rect2(0, 0, 320, 180), 0, 140, Gfx.css(sk[0] as String), Gfx.css(sk[1] as String))


func _astro(g: Gfx, c: Color, r: int) -> void:
	g.fill_style = c
	g.ell(100, 50, r, r)


## cineTree con un tronco de 120 px (80 sobre el suelo y 40 debajo).
func _arbol(g: Gfx, c0: Color, c1: Color) -> void:
	var x: float = 100
	var top: float = G_Y - 80
	g.rect(x, top, 5, 120, Color("#2a1a10"))
	g.fill_style = c0
	g.ell(x + 2, top, 22, 13)
	g.fill_style = c1
	g.ell(x - 4, top - 4, 9, 4)


func _arbusto(g: Gfx, c: Color, r: int) -> void:
	g.fill_style = c
	g.ell(100, 120, r, r * 0.65)


## jea() sin el fuego.
func _casa(g: Gfx, ruin: bool) -> void:
	var x: float = 100
	var y: float = 100
	g.rect(x - 22, y - 14, 44, 14, Color("#3a281a") if ruin else Color("#6a4424"))
	var i: int = -20
	while i < 22:
		g.rect(x + i, y - 14, 1, 14, Color("#24180e") if ruin else Color("#4a2e18"))
		i += 4
	g.rect(x - 4, y - 10, 8, 10, Color("#120a06"))
	g.fill_style = Color("#4a3a20") if ruin else Color("#8a6a34")
	g.ell(x, y - 18, 28, 11)
	g.fill_style = Color("#3a2c18") if ruin else Color("#a8844a")
	g.ell(x, y - 21, 22, 7)
	i = -24
	while i < 24:
		var odd: bool = (i / 3) % 2 != 0
		g.rect(
			x + i, y - 12 + (1 if odd else 0), 2, 1, Color("#ffd21a") if odd else Color("#b5201c")
		)
		i += 3
	if ruin:
		g.fill_style = Color("#0a0a12")
		g.tri(x + 4, y - 29, x + 18, y - 26, x + 10, y - 14)


## Llamas de jea() en el instante t.
func _fuego(g: Gfx, t: float) -> void:
	var x: float = 100
	var y: float = 100
	for k: int in 5:
		var fx: float = x - 18 + k * 9
		var h: float = 8 + sin(t * 9 + k * 2) * 4 + (k % 2) * 4
		g.fill_style = Color("#ff6a1a")
		g.tri(fx - 4, y - 18, fx + 4, y - 18, fx + sin(t * 6 + k) * 2, y - 18 - h)
		g.fill_style = Color("#ffd21a")
		g.tri(fx - 2, y - 18, fx + 2, y - 18, fx, y - 18 - h * 0.55)


## _cine_ground() sin las casas ni el humo.
func _suelo(g: Gfx) -> void:
	g.rect(0, G_Y, 320, 180 - G_Y, Color("#24502a"))
	var rng := SeededRng.new(13)
	for i: int in 60:
		var gx: float = rng.next_range(0, 320)
		var gy: float = rng.next_range(G_Y, 178)
		g.rect(gx, gy, 2, 2, Color("#2e6232") if i % 2 else Color("#1c4222"))
	g.rect(0, G_Y + 10, 320, 6, Color("#5a4026"))


## _jea_inside(t, 248, 222, (16, 44)) sin las motas.
func _interior(g: Gfx) -> void:
	var door: int = 248
	g.rect(0, 0, 320, 180, Color("#4a3018"))
	var x: int = 0
	while x < 320:
		g.rect(x, 0, 1, 150, Color("#3a2410"))
		x += 7
	g.rect(0, 126, 320, 54, Color("#2e2014"))
	g.rect(0, 126, 320, 2, Color("#1a120a"))
	g.vgradient(Rect2(door, 60, 56, 66), 60, 126, Color("#e8945a"), Color("#ffd27a"))
	g.fill_style = Gfx.rgba(255, 210, 140, 0.12)
	g.tri(door, 126, door + 56, 126, 222, 180)
	g.rect(16, 116, 62, 8, Color("#a08050"))
	var i: int = 18
	while i < 16 + 62 - 2:
		g.rect(i, 117, 2, 6, Color("#806030"))
		i += 4
	g.rect(140, 40, 50, 2, Color("#5a3a1e"))
	g.rect(186, 39, 4, 4, Color("#c9b48c"))
	g.fill_style = Color("#5a3418")
	g.ell(44, 70, 10, 16)
	for k: int in 5:
		g.rect(44 - 6, 60 + k * 5, 12, 1, Color("#b5201c") if k % 2 else Color("#111"))


## Guarida de CineView._props() sin el relámpago.
func _guarida(g: Gfx) -> void:
	g.fill_style = Color("#16121a")
	g.tri(0, 160, 40, 120, 90, 160)
	g.tri(170, 160, 200, 132, 230, 160)
	for i: int in 6:
		g.rect(20 + i * 30, 156, 6, 2, Color("#c8bca8"))


## Haz de CineView._props(), opaco (el juego le pone la transparencia).
func _haz(g: Gfx) -> void:
	var bx: float = 200
	g.fill_style = Gfx.rgba(255, 250, 230, 1.0)
	g.tri(bx - 24, 0, bx + 26, 0, bx + 14, 150)
	g.tri(bx - 24, 0, bx - 14, 150, bx + 14, 150)
