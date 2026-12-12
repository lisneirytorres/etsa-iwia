extends SceneTree
## Hornea los enemigos de la vista desde arriba a PNG editables en
## res://assets/personajes/enemigos/ (cada uno con su .tres de SpriteFrames y su .tscn).
## Dibuja con el código original (drawEnt y drawCorteza de antes de pasar a sprites), así
## que los PNG que salen son idénticos a lo que se veía. Solo hace falta para volver a los
## originales: OJO, pisa los PNG que hayan redibujado los compañeros.
## Uso (con ventana, no --headless: necesita dibujar de verdad):
##   godot --path . --script res://tools/hornear_enemigos.gd
##   godot --headless --path . --import

const DIR := "res://assets/personajes/enemigos/"
const C_SHADOW: Color = Color(0, 0, 0, 0.3)
const C_GOLD: Color = Color("#ffd21a")
## Cuadros por vuelta de las animaciones que se repiten.
const PASOS_SOMBRA: int = 8

var _vps: Array = []
var _wait: int = 4


func _initialize() -> void:
	# Cada enemigo: carpeta, tipo de Enemy, ayuda del nodo, esquina de la imagen respecto de
	# los pies, tamaño y animaciones [nombre, velocidad, [[estado, t] por cuadro]].
	var sombra: Array = []
	for i: int in PASOS_SOMBRA:
		sombra.append(["", i * (TAU / 8.0) / PASOS_SOMBRA])
	_enemigo(
		"sombra",
		"sombra",
		"El nodo raíz son los pies. camina: las 3 patas suben y bajan (una vuelta por 0,79 s).",
		Vector2i(-16, -20),
		Vector2i(32, 26),
		[["camina", PASOS_SOMBRA / (TAU / 8.0), sombra]]
	)
	# Alas arriba con sin(20 t) > 0; en t = π/6 y π/3 el cuerpo está a media altura.
	_enemigo(
		"murcielago",
		"murci",
		(
			"El nodo raíz es la sombra en el suelo; el juego sube y baja el cuerpo 2 px. "
			+ "alerta: a punto de lanzarse."
		),
		Vector2i(-16, -24),
		Vector2i(32, 30),
		[
			["vuela", 2.0 / (TAU / 20.0), [["", PI / 3.0], ["", PI / 6.0]]],
			["alerta", 2.0 / (TAU / 20.0), [["w", PI / 3.0], ["w", PI / 6.0]]],
		]
	)
	_enemigo(
		"espinero",
		"espinero",
		"El nodo raíz son los pies. carga: el ojo parpadea antes de disparar espinas.",
		Vector2i(-16, -20),
		Vector2i(32, 26),
		[["quieto", 0.0, [["", 0.0]]], ["carga", 20.0, [["w", 0.025], ["w", 0.075]]]]
	)
	_enemigo(
		"guardian",
		"guardian",
		(
			"El nodo raíz son los pies. carga: avisa y embiste (el juego lo hace temblar al "
			+ "avisar). expuesto: recibe x1,5."
		),
		Vector2i(-16, -40),
		Vector2i(32, 46),
		[
			["quieto", 0.0, [["", 0.0]]],
			["carga", 0.0, [["c", 0.0]]],
			["expuesto", 0.0, [["r", 0.0]]],
		]
	)
	var corre: Array = []
	for k: int in 4:
		corre.append(["lunge", k * PI / 48.0])
	_enemigo(
		"emboscado_corteza",
		"jaguar",
		(
			"Mini jefe. El nodo raíz son los pies; mira a la derecha (el juego lo da vuelta). "
			+ "corre: embestida y camuflaje. prepara: aviso de embestida. boca: aviso de "
			+ "lengua o zarzas. lengua: la lengua la dibuja el juego."
		),
		Vector2i(-40, -40),
		Vector2i(72, 46),
		[
			["acecha", 0.0, [["", 0.0]]],
			["corre", 4.0 / (TAU / 24.0), corre],
			["prepara", 0.0, [["lw", 0.0]]],
			["boca", 0.0, [["bw", 0.0]]],
			["lengua", 0.0, [["tongue", 0.0]]],
		]
	)


func _enemigo(
	carpeta: String, tipo: String, ayuda: String, off: Vector2i, size: Vector2i, anims: Array
) -> void:
	var dir: String = DIR + carpeta + "/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var e: Enemy = Enemy.make(tipo, Vector2.ZERO, 3, 0, GameRng.new())
	var ext: PackedStringArray = []
	var bloques: PackedStringArray = []
	for a: Array in anims:
		var cuadros: Array = a[2]
		var refs: PackedStringArray = []
		for i: int in cuadros.size():
			var png: String = "%s%s_%s.png" % [dir, carpeta, a[0]]
			if cuadros.size() > 1:
				png = "%s%s_%s_%02d.png" % [dir, carpeta, a[0], i]
			var c: Array = cuadros[i]
			_hornear(png, size, Vector2(off), _dibujo.bind(e, c[0] as String, c[1] as float))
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
	var raiz: String = carpeta.capitalize().replace(" ", "")
	var tscn: String = "[gd_scene format=3]\n\n"
	tscn += '[ext_resource type="SpriteFrames" path="%s" id="1"]\n\n' % (dir + carpeta + ".tres")
	tscn += '[node name="%s" type="Node2D"]\neditor_description = "%s"\n\n' % [raiz, ayuda]
	tscn += '[node name="Sprite" type="AnimatedSprite2D" parent="."]\ntexture_filter = 1\n'
	tscn += 'sprite_frames = ExtResource("1")\nanimation = &"%s"\n' % primera
	tscn += (
		'autoplay = "%s"\ncentered = false\noffset = Vector2(%d, %d)\n' % [primera, off.x, off.y]
	)
	_escribir(dir + carpeta + ".tscn", tscn)


func _escribir(ruta: String, texto: String) -> void:
	var f := FileAccess.open(ProjectSettings.globalize_path(ruta), FileAccess.WRITE)
	f.store_string(texto)
	f.close()


## Un cuadro: el enemigo con ese estado y ese tiempo, sin destello, barras ni marcas.
func _dibujo(g: Gfx, e: Enemy, st: String, t: float) -> void:
	e.st = st
	e.t = t
	e.flash = 0.0
	e.aim = Vector2.RIGHT
	e.face_left = false
	_enemy(g, e, t)


## Prepara un SubViewport transparente del tamaño de la imagen; `esquina` es dónde cae
## su esquina de arriba a la izquierda respecto de los pies del enemigo.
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
	print("Enemigos horneados: %d imágenes en %s" % [_vps.size(), DIR])
	return true


# ------------------------------------------------ dibujo original (drawEnt, drawCorteza)
func _enemy(g: Gfx, e: Enemy, t: float) -> void:
	var x: float = 0.0
	var y: float = 0.0
	g.fill_style = C_SHADOW
	g.ell(x, y, e.r + 1, 2)
	match e.kind:
		"sombra", "lazo":
			var c: Color = Color("#1a1024")
			g.rect(x - 5, y - 13, 10, 9, c)
			g.rect(x - 6, y - 10, 12, 6, c)
			for i: int in 3:
				g.rect(x - 5 + i * 4, y - 4 + sin(t * 8 + i) * 1, 2, 3, Color("#2a1a3a"))
			g.rect(x - 3, y - 10, 2, 2, Color("#ff3a2a"))
			g.rect(x + 1, y - 10, 2, 2, Color("#ff3a2a"))
		"murci":
			_bat(g, e, x, y)
		"espinero":
			var c2: Color = Color("#2a3a1e")
			g.rect(x - 6, y - 9, 12, 9, c2)
			g.rect(x - 4, y - 12, 8, 3, c2)
			g.rect(x - 7, y - 6, 1, 3, Color("#9a7aa0"))
			g.rect(x + 6, y - 6, 1, 3, Color("#9a7aa0"))
			g.rect(x - 1, y - 15, 2, 3, Color("#9a7aa0"))
			var eye: Color = Color("#5a1a3a")
			if e.st == "w":
				eye = C_GOLD if floori(e.t * 20) % 2 == 1 else Color("#ff4a2a")
			g.rect(x - 3, y - 10, 6, 3, eye)
		"guardian":
			_guardian(g, e, x, y)
		"jaguar":
			_corteza(g, x, y, e, t)


## Guardián de piedra (edits51 drawEnt): ojo rojo al avisar y embestir, amarillo cuando
## queda expuesto. El temblor del aviso lo pone el juego.
func _guardian(g: Gfx, e: Enemy, x: float, y: float) -> void:
	var c: Color = Color("#3a3836")
	g.rect(x - 8, y - 18, 16, 18, c)
	g.rect(x - 10, y - 14, 3, 8, c)
	g.rect(x + 7, y - 14, 3, 8, c)
	g.rect(x - 6, y - 18, 6, 3, Color("#3a6a40"))
	var ojo: Color = Color("#a02010")
	if e.st == "w" or e.st == "c":
		ojo = Color("#ff3a1a")
	elif e.st == "r":
		ojo = C_GOLD
	g.rect(x - 2, y - 13, 4, 3, ojo)
	if e.st == "r":
		g.tx("!", x, y - 30, C_GOLD, 8, 1)


func _bat(g: Gfx, e: Enemy, x: float, y: float) -> void:
	var fy: float = y - 14 + sin(e.t * 6) * 2
	var up: bool = sin(e.t * 20) > 0
	var c: Color = Color("#5a1a2a") if e.st == "w" else Color("#221428")
	g.rect(x - 2, fy - 2, 5, 4, c)
	if up:
		g.rect(x - 8, fy - 4, 6, 2, c)
		g.rect(x + 3, fy - 4, 6, 2, c)
	else:
		g.rect(x - 7, fy, 5, 2, c)
		g.rect(x + 3, fy, 5, 2, c)
	g.rect(x - 1, fy - 1, 1, 1, Color("#ff4a2a"))
	g.rect(x + 1, fy - 1, 1, 1, Color("#ff4a2a"))


## drawCorteza(): camaleón de corteza con cola en espiral, musgo, cresta y ojo amarillo,
## mirando a la derecha.
func _corteza(g: Gfx, x: float, y: float, e: Enemy, t: float) -> void:
	var st: String = e.st
	var b: Color = Color("#6a4424")
	var d: Color = Color("#3e2614")
	var hh: Color = Color("#8a6038")
	var g1: Color = Color("#4a8a30")
	var g2: Color = Color("#7ac04a")
	var k: Color = Color("#24140a")
	# Paso de las patas: rápido al embestir o camuflarse, lento al acechar.
	var paso: float = sin(t * 24) if st == "lunge" or st == "camo" else sin(t * 6) * 0.5
	var mandibula: int = 3 if st in ["bw", "tw", "tongue"] else 1
	var p: int = roundi(paso)
	g.save()
	g.translate(roundf(x), roundf(y))
	# Cola en espiral: 26 puntos con radio que se achica (8 - k * 0,27) y vuelta de 0,42 rad.
	for i: int in 26:
		var a: float = i * 0.42
		var rr: float = 8 - i * 0.27
		g.rect(
			roundf(-26 + cos(a + 3.2) * rr),
			roundf(-19 + sin(a + 3.2) * rr),
			2,
			2,
			d if i % 5 == 0 else b
		)
	g.rect(-24, -15, 8, 3, b)
	g.rect(-20, -14, 4, 2, d)
	g.rect(-9, -11, 3, 7 + p, d)
	g.rect(3, -11, 3, 7 - p, d)
	g.rect(-17, -21, 29, 11, k)
	g.rect(-16, -20, 27, 9, b)
	g.rect(-15, -21, 23, 2, hh)
	g.rect(-14, -12, 23, 2, d)
	for cx: int in [-12, -6, 0, 6]:
		g.rect(cx, -19, 1, 4, d)
		g.rect(cx + 1, -16, 1, 3, d)
	for sx: int in [-13, -7, -1, 5]:
		g.rect(sx, -24, 2, 3, hh)
		g.rect(sx, -26, 1, 2, d)
	g.rect(-15, -22, 9, 2, g1)
	g.rect(-5, -23, 7, 1, g2)
	g.rect(3, -22, 5, 1, g1)
	g.rect(-9, -20, 1, 9, g1)
	g.rect(-3, -19, 1, 6, g2)
	g.rect(-22, -16, 5, 1, g1)
	g.rect(-25, -21, 1, 4, g1)
	g.rect(10, -25, 15, 14, k)
	g.rect(11, -24, 13, 12, b)
	g.rect(11, -24, 13, 2, hh)
	g.rect(12, -29, 8, 4, b)
	g.rect(13, -32, 2, 3, hh)
	g.rect(17, -31, 2, 2, hh)
	g.rect(20, -28, 2, 3, d)
	# Ojo amarillo; casi blanco mientras prepara un ataque.
	var ojo: Color = Color("#fff6a0") if st in ["lw", "tw", "bw"] else C_GOLD
	g.rect(17, -22, 5, 4, k)
	g.rect(18, -21, 3, 2, ojo)
	g.rect(19, -21, 1, 2, k)
	g.rect(13, -15, 12, 2 + mandibula, k)
	for i: int in 5:
		g.rect(14 + i * 2, -15, 1, 2, Color("#f4ead8"))
		g.rect(15 + i * 2, -14 + mandibula, 1, 2, Color("#f4ead8"))
	g.rect(-14, -11, 3, 7 - p, b)
	g.rect(-16, -4, 7, 2, d)
	g.rect(-16, -3, 1, 2, Color("#e8dcc0"))
	g.rect(-12, -3, 1, 2, Color("#e8dcc0"))
	g.rect(8, -11, 3, 7 + p, b)
	g.rect(6, -4, 7, 2, d)
	g.rect(6, -3, 1, 2, Color("#e8dcc0"))
	g.rect(11, -3, 1, 2, Color("#e8dcc0"))
	g.restore()
