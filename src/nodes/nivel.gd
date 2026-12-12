# gdlint: disable=max-file-lines
class_name Nivel
extends Node2D
## Nivel genérico de la fase final con nodos de Godot (edits51: genNew, initNew, updNew,
## loadLevel, talkNpc, revive, callDove). Todo sale de los datos: el mapa de texto
## (Stages.NL[id].map, leído por MapaTexto), los grupos de enemigos, las emboscadas,
## derrumbes y subregiones, y la cantidad de enemigos (Stages.CANT). Sirve para los
## niveles 1, 2, 3, 5 y 6 y para la arena del mini jefe.
## Lo crea game.gd dentro del SubViewport; game.gd llama a paso() en cada cuadro en que
## el mundo avanza (sin capas abiertas) y lo congela con process_mode en las demás.

signal completada

const TS: int = TileMapData.TS
const ESCENA_ETSA: String = "res://assets/personajes/etsa/etsa.tscn"
const ESCENA_ENEMIGO: String = "res://assets/personajes/enemigo/enemigo.tscn"
const ESCENA_PLUMA: String = "res://assets/nivel/pluma.tscn"
const ESCENA_SALIDA: String = "res://assets/nivel/salida.tscn"
const ESCENA_NPC: String = "res://assets/nivel/npc.tscn"
const ESCENA_CHONTADURO: String = "res://assets/nivel/chontaduro.tscn"
## Arena del mini jefe donde se camufla y aparecen las escoltas ([x0, y0, x1, y1]).
const ARENA_JEFE: Array = [4, 8, 23, 15]
const SALIDA_ABIERTA: String = "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
## Color de la tierra que cae y se deshace.
const C_TIERRA: Color = Color("#8a6a40")

var etapa: int = 0
var id: String = ""
var info: Dictionary = {}
var datos: Dictionary = {}
var lc: Dictionary = {}
var reg: int = 0
var mini: bool = false
var run: RunState
var ev: GameEvents
var rng: GameRng
var tactil: bool = false
## Flujo del juego (diálogos con opciones); null en las pruebas.
var flow: GameFlow
var mapa: TileMapData
var gen: MapaTexto
var terreno: Terreno
## Minimapa: 1 px por casilla (lo dibuja el HUD).
var mini_img: Image
var objetos: Node2D
var actores: Node2D
var proyectiles: Node2D
## Halcón, eufonia y hoacín que siguen a Etsa (fols).
var acompanantes: Acompanantes
var copas: Copas
var efectos: Efectos
var etsa: EtsaBody
var camara: Camera2D
var salida: Salida
var entrada: InputFrame = InputFrame.new()
## Tiempo de la etapa (sT).
var s_t: float = 0.0
## Avisos: el de arriba (say), la cola (sayQ) y el cartel grande de la región.
var aviso: String = ""
var aviso_t: float = 0.0
var cola: Array[Array] = []
var cartel: String = ""
var cartel_t: float = 0.0
var chonta_t: float = 0.0
## Emboscadas, derrumbes y subregiones (AmbS de edits51).
var ambs: Array[Dictionary] = []
var n_enemigos: int = 0
var plan: PackedStringArray = []
## Líneas que el build de depuración escribe en la consola al empezar (REQ-NIV-004).
var registro: PackedStringArray = []
## Jaula del mini jefe: {"pos", "abierta", "t", "pedida"}; vacía si no hay.
var jaula: Dictionary = {}
var jefe_muerto: bool = false
var cofre_visto: bool = false
var terminado: bool = false
## Botón táctil que se resalta (hlB) y por cuánto.
var resaltar: String = ""
var resaltar_t: float = 0.0
## Llamada a Yápankam: revelación (pal) y camino abierto.
var paloma_t: float = 0.0
var camino: Array[Vector2] = []

var _ultimo_seguro: Vector2 = Vector2.ZERO
var _caida_t: float = 0.0
var _bloqueo: float = -99.0
var _esperas: Array[Dictionary] = []
var _jefe: Enemy


## loadLevel() para una etapa de Stages.NL (niveles nuevos y mini jefe).
static func crear(
	i: int, r: RunState, eventos: GameEvents, azar: GameRng, en_tactil: bool
) -> Nivel:
	var n := Nivel.new()
	n.etapa = i
	n.run = r
	n.ev = eventos
	n.rng = azar
	n.tactil = en_tactil
	n.name = "Nivel"
	return n


static func es_de_datos(i: int) -> bool:
	return Stages.NL.has(Stages.LIST[i]["id"])


func _ready() -> void:
	add_to_group("nivel")
	info = Stages.LIST[etapa]
	id = info["id"]
	datos = Stages.NL[id]
	lc = Stages.LCF[id]
	reg = info.get("reg", 0)
	mini = id == "mini"
	# El mapa sale de la escena del nivel (assets/niveles/), que se edita a mano.
	var escena: MapaNivel = MapaNivel.cargar(id)
	gen = escena.leer()
	mapa = gen.mapa
	terreno = escena.terreno()
	escena.remove_child(terreno)
	escena.free()
	_armar_nodos()
	_colocar_objetos()
	_iniciar_grupos()
	_entrada()


func _armar_nodos() -> void:
	mini_img = Image.create_empty(mapa.width, mapa.height, false, Image.FORMAT_RGBA8)
	for i: int in mapa.tiles.size():
		_minimapa(i)
	# El Terreno de la escena es el suelo que se ve (PNG de assets/niveles/terreno/) y
	# también pone las colisiones, el agua y el barro.
	terreno.poner_borde()
	add_child(terreno)
	objetos = Node2D.new()
	objetos.name = "Objetos"
	add_child(objetos)
	actores = Node2D.new()
	actores.name = "Actores"
	actores.y_sort_enabled = true
	add_child(actores)
	proyectiles = Node2D.new()
	proyectiles.name = "Proyectiles"
	proyectiles.z_index = 12
	add_child(proyectiles)
	etsa = (load(ESCENA_ETSA) as PackedScene).instantiate()
	etsa.run = run
	etsa.terreno = terreno
	etsa.etapa_id = id
	etsa.recarga_manual = Combat.manual_reload(id)
	etsa.proyectiles = proyectiles
	etsa.entrada = entrada
	etsa.position = MapaTexto.centro(gen.inicio)
	etsa.dice.connect(decir)
	actores.add_child(etsa)
	camara = Camera2D.new()
	camara.name = "Camara"
	# La cámara mira 10 px arriba de los pies y sigue a Etsa suave (camX += ... dt * 8).
	camara.offset = Vector2(0, -10)
	camara.position_smoothing_enabled = true
	camara.position_smoothing_speed = 8.0
	camara.limit_left = 0
	camara.limit_top = 0
	camara.limit_right = mapa.width * TS
	camara.limit_bottom = mapa.height * TS
	etsa.add_child(camara)
	camara.make_current()
	copas = Copas.new()
	copas.name = "Copas"
	add_child(copas)
	copas.preparar_desde(terreno, mapa, reg, etsa)
	efectos = Efectos.new()
	efectos.name = "Efectos"
	efectos.ev = ev
	efectos.camara = camara
	add_child(efectos)
	acompanantes = Acompanantes.new()
	acompanantes.name = "Acompanantes"
	add_child(acompanantes)
	acompanantes.preparar(self)
	add_child(DibujoFunc.con(_dibujar_encima, 14))
	_oscuridad()
	_ultimo_seguro = etsa.position
	ev.event.connect(_al_evento)


## Oscuridad del nivel (lc.dark): todo se oscurece y la luz rodea a Etsa, las plumas y la
## salida abierta. CanvasModulate oscurece; cada PointLight2D devuelve el color.
func _oscuridad() -> void:
	var oscuro: float = lc.get("dark", 0.0)
	if oscuro <= 0:
		return
	var cm := CanvasModulate.new()
	# rgba(4, 6, 12, dark) encima de la escena equivale a multiplicar por (1 - dark).
	cm.color = Color(1.0 - oscuro, 1.0 - oscuro, 1.0 - oscuro + 0.02)
	add_child(cm)
	_luz(etsa, Vector2(0, -12), 80.0, oscuro)


func _luz(padre: Node2D, en: Vector2, radio: float, fuerza: float) -> PointLight2D:
	var luz := PointLight2D.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	# Centro (0,5; 0,5) y borde (1; 0,5): degradado redondo de 128 px.
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	luz.texture = tex
	luz.texture_scale = radio * 2.0 / 128.0
	luz.energy = fuerza
	luz.position = en
	padre.add_child(luz)
	return luz


## Plumas, salida, palmeras (en Copas), cofre, garza, altar y la jaula del mapa.
func _colocar_objetos() -> void:
	var especies: Array = info.get("sp", [])
	for i: int in gen.plumas.size():
		var sp: String = "perico"
		if i < especies.size():
			sp = especies[i]
		elif run.birds.size() > 0:
			sp = run.birds[rng.pick_index(run.birds.size())]
		_poner_pluma(MapaTexto.centro(gen.plumas[i]), sp, false)
	salida = (load(ESCENA_SALIDA) as PackedScene).instantiate()
	salida.position = MapaTexto.centro(gen.salida)
	salida.alcanzada.connect(_al_salir)
	objetos.add_child(salida)
	if lc.get("dark", 0.0) > 0:
		_luz(salida, Vector2.ZERO, 36.0, lc["dark"] as float).visible = false
	for m: Dictionary in gen.marcas:
		var en: Vector2 = MapaTexto.centro(Vector2i(m["x"] as int, m["y"] as int))
		match m["c"]:
			"C":
				_poner_npc("cofre", en)
			"G":
				_poner_npc("garza", en)
			"A":
				_poner_npc("altar", en)
			"J":
				jaula = {"pos": en, "abierta": false, "t": 0.0, "pedida": false}
				var dib: DibujoFunc = DibujoFunc.con(_dibujar_jaula)
				dib.position = en
				actores.add_child(dib)
			"K":
				gen.set_meta("jefe", en)


func _poner_pluma(en: Vector2, sp: String, opcional: bool) -> Pluma:
	var p: Pluma = (load(ESCENA_PLUMA) as PackedScene).instantiate()
	p.especie = sp
	p.position = en
	p.set_meta("opcional", opcional)
	p.revivida.connect(_al_revivir)
	objetos.add_child(p)
	if lc.get("dark", 0.0) > 0:
		_luz(p, Vector2.ZERO, 30.0, lc["dark"] as float)
	return p


func _poner_npc(tipo: String, en: Vector2) -> Npc:
	var npc: Npc = (load(ESCENA_NPC) as PackedScene).instantiate()
	npc.tipo = tipo
	npc.position = en
	actores.add_child(npc)
	if tipo == "cofre" and id == "b2":
		npc.visto = true
	return npc


## initNew(): reparte los enemigos del nivel entre grupos y oleadas (nlSplit) y los pone.
func _iniciar_grupos() -> void:
	n_enemigos = maxi(0, floori(Stages.CANT.get(datos["key"], 0) as float))
	var orden: Array[Dictionary] = []
	var defs: Array = datos["a"]
	for i: int in defs.size():
		var d: Dictionary = defs[i]
		var cnt: Array[int] = []
		for _w: Variant in d["waves"]:
			cnt.append(0)
		(
			ambs
			. append(
				{
					"d": d,
					"i": i,
					"st": 0,
					"wave": 0,
					"cnt": cnt,
					"ents": [] as Array[Enemy],
					"pend": [] as Array[Dictionary],
					"tiles": PackedInt32Array(),
					"orig": [],
					"chunks": PackedInt32Array(),
					"corig": [],
					"falls": [] as Array[Dictionary],
					"sl_t": 1.2,
					"nx_t": 0.0,
				}
			)
		)
	var items: Array[Dictionary] = []
	if not mini:
		for g: Dictionary in datos["g"]:
			items.append({"w": g["w"], "g": g})
		for ai: int in defs.size():
			var olas: Array = (defs[ai] as Dictionary)["waves"]
			for vi: int in olas.size():
				items.append({"w": olas[vi], "a": ai, "v": vi})
	var pesos: Array = []
	for it: Dictionary in items:
		pesos.append(it["w"])
	var cnts: Array[int] = MapaTexto.repartir(0 if mini else n_enemigos, pesos)
	for k: int in items.size():
		var it: Dictionary = items[k]
		var n: int = cnts[k]
		if it.has("g"):
			var g: Dictionary = it["g"]
			var mezcla: Array = g["mix"]
			for j: int in n:
				var sp: Variant = lugar_libre_r(g["r"] as Array, -1, 90.0)
				if sp != null:
					agregar_enemigo(mezcla[j % mezcla.size()] as String, sp as Vector2, -1)
			var r: Array = g["r"]
			orden.append(
				{
					"o": g["o"],
					"t":
					"%s: %d (ya esperan en x%d-%d, y%d-%d)" % [g["n"], n, r[0], r[2], r[1], r[3]]
				}
			)
		else:
			var a: Dictionary = ambs[it["a"] as int]
			var v: int = it["v"]
			(a["cnt"] as Array[int])[v] = n
			orden.append(
				{
					"o": ((a["d"] as Dictionary)["o"] as float) + v * 0.1,
					"t": _linea_emboscada(a["d"] as Dictionary, v, n)
				}
			)
	for a: Dictionary in ambs:
		var d: Dictionary = a["d"]
		if not d.get("pre", false):
			continue
		var zona: int = d.get("zone", -1)
		var mezcla: Array = d["mix"]
		for j: int in (a["cnt"] as Array[int])[0]:
			var sp: Variant = lugar_libre_r(d["r"] as Array, zona, 90.0)
			if sp != null:
				var e: Enemy = agregar_enemigo(
					mezcla[j % mezcla.size()] as String, sp as Vector2, zona
				)
				(a["ents"] as Array[Enemy]).append(e)
		a["wave"] = 1
	if mini:
		_iniciar_jefe(orden)
	orden.sort_custom(
		func(x: Dictionary, y: Dictionary) -> bool: return (x["o"] as float) < (y["o"] as float)
	)
	for q: Dictionary in orden:
		plan.append(q["t"] as String)
	var ene: String = "enemigo" if n_enemigos == 1 else "enemigos"
	registro = [
		"Ok, este nivel tiene %d %s, los ubico de acuerdo a esto" % [n_enemigos, ene],
		(
			"[%s] cantidad_enemigos.%s = %d\n- " % [info["n"], datos["key"], n_enemigos]
			+ "\n- ".join(plan)
		),
	]
	if OS.is_debug_build():
		for linea: String in registro:
			print(linea)


## Línea del reparto de una oleada: "{emboscada}[, oleada k]: n (modo)".
func _linea_emboscada(d: Dictionary, v: int, n: int) -> String:
	var ola: String = ", oleada %d" % (v + 1) if (d["waves"] as Array).size() > 1 else ""
	var modo: String = "salen al entrar y las espinas cierran la sala"
	if d.get("pre", false):
		modo = "ya esperan dentro de la subregión"
	elif d.get("slide", false):
		modo = "salen al entrar y cae tierra"
	return "%s%s: %d (%s)" % [d["n"], ola, n, modo]


func _iniciar_jefe(orden: Array[Dictionary]) -> void:
	var en: Vector2 = gen.get_meta("jefe", MapaTexto.centro(Vector2i(14, 9)))
	_jefe = agregar_enemigo("jaguar", en, -1)
	_jefe.hp = Personajes.num(Personajes.JEFE_CORTEZA, "vida", 1500.0)
	_jefe.max_hp = _jefe.hp
	var escoltas: int = maxi(0, n_enemigos - 1)
	for j: int in escoltas:
		var sp: Variant = lugar_libre_r(ARENA_JEFE, -1, 70.0)
		if sp != null:
			agregar_enemigo("sombra", sp as Vector2, -1)
	orden.append(
		{"o": 1.0, "t": "Emboscado de corteza (mini jefe): 1, arriba al centro de la arena"}
	)
	if escoltas > 0:
		orden.append({"o": 2.0, "t": "escoltas: %d" % escoltas})
	if not ambs.is_empty():
		_cerrar(ambs[0], true)


## Cartel grande, aviso de entrada, consejo a los 3,3 s, fichas del códice y, en el mini
## jefe, el diálogo con el Emboscado de corteza.
func _entrada() -> void:
	if mini:
		_codice("corteza")
		var lineas: Array = [
			{"w": "J", "t": "Crrrc... Huelo a plumas. Tú eres el cachorro de Iwia."},
			{"w": "J", "t": "Soy corteza y sombra. Nadie cruza a la Amazonía Alta."},
			{"w": "E", "t": "Suelta a esas aves. Voy a devolverle el canto a la selva."},
			{
				"w": "N",
				"t":
				(
					"Escóndete tras los árboles: si te embiste y choca con uno, "
					+ "lo rompe y queda aturdido."
				)
			},
		]
		abrir_dialogo(lineas, func() -> void: decir("¡Vence al Emboscado de corteza!", 2.5))
		return
	cartel = {"b1": "AMAZONÍA BAJA", "a1": "AMAZONÍA ALTA"}.get(id, "")
	cartel_t = 2.6 if not cartel.is_empty() else 0.0
	decir((datos["intro"] as String) + (" · Recargar" if tactil else " · C: recargar"), 3.2)
	var tk: String = datos.get("tt" if tactil else "tk", "")
	if not tk.is_empty():
		_despues(
			3.3,
			func() -> void:
				if not salida.abierta:
					decir_en_cola(tk, 5.0)
		)
	if run.has_amulet():
		_codice("paloma")
	if run.birds.size() > 0:
		_codice("aves")
	if id == "b2":
		_codice("cueva")
	if id == "a2":
		_codice("cascada")
	if run.has_bird("ermitano") and not run.flags.has("tipD"):
		run.flags.append("tipD")
		_despues(
			8.6,
			func() -> void:
				decir_b(
					"El ermitaño te dio el dash: Espacio o Shift para esquivar",
					"El ermitaño te dio el Dash: toca Dash para esquivar",
					"jmp",
					3.6
				)
		)


# ---------------------------------------------------------------- enemigos
func agregar_enemigo(tipo: String, en: Vector2, zona: int) -> Enemy:
	var d: Enemy = Enemy.make(tipo, en, etapa, reg, rng)
	d.zone = zona
	var e: EnemigoBody = (load(ESCENA_ENEMIGO) as PackedScene).instantiate()
	e.datos = d
	e.position = en
	e.run = run
	e.reg = reg
	e.etapa = etapa
	e.terreno = terreno
	e.rng = rng
	e.nivel = self
	var margen: float = 20.0
	e.limites = Rect2(margen, margen, mapa.width * TS - margen * 2, mapa.height * TS - margen * 2)
	e.proyectiles = proyectiles
	e.murio.connect(_al_morir_enemigo)
	actores.add_child(e)
	return d


func enemigos() -> Array[EnemigoBody]:
	var out: Array[EnemigoBody] = []
	for nodo: Node in get_tree().get_nodes_in_group("enemigos"):
		var e: EnemigoBody = nodo as EnemigoBody
		if e != null and not e.datos.dead:
			out.append(e)
	return out


## killE(): a veces un chontaduro (el guardián más seguido) y, si es el jefe, gana.
func _al_morir_enemigo(e: EnemigoBody) -> void:
	var prob: float = 0.6 if e.datos.kind == "guardian" else 0.2
	if rng.randf() < prob:
		_soltar_chontaduro.call_deferred(e.global_position)
	if e.datos.kind != "jaguar":
		return
	jefe_muerto = true
	efectos.sacudir(10.0)
	for otro: EnemigoBody in enemigos():
		if otro != e:
			efectos.rafaga(8, Color("#1a1024"), otro.global_position, 60.0)
			otro.datos.dead = true
			otro.queue_free()
	decir(
		TextVariant.pick(
			"¡Venciste al Emboscado de corteza! Ve a la jaula y ábrela con F",
			"¡Venciste al Emboscado de corteza! Ve a la jaula y toca Abrir",
			tactil
		),
		3.4
	)
	run.cht += 3
	chonta_t = 4.0


func _soltar_chontaduro(en: Vector2) -> void:
	var c: Node2D = (load(ESCENA_CHONTADURO) as PackedScene).instantiate()
	c.position = en
	objetos.add_child(c)


## nlShoot(): 0 no dispara, 1 normal, 2 por encima del muro de tierra (meganivel).
func puede_disparar(e: Enemy) -> int:
	if lc.get("mech", "") != "mega" or e.zone < 0:
		return 1
	var c: Vector2i = _celda(etsa.global_position)
	var pz: int = MapaTexto.zona_de(c.x, c.y, mapa.width, mapa.height)
	if e.zone == pz:
		return 1
	if (e.zone + 2) % 4 == pz:
		return 0
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if mapa.tile(c.x + dx, c.y + dy) == 19:
				return 2
	return 0


## breakTree(): la embestida del jefe rompe los árboles de la casilla de enfrente.
func romper_arbol(en: Vector2) -> void:
	var c0: Vector2i = _celda(en)
	var ids := PackedInt32Array()
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var x: int = c0.x + dx
			var y: int = c0.y + dy
			if (
				x > 2
				and y > 6
				and x < mapa.width - 3
				and y < mapa.height - 3
				and mapa.tile(x, y) == 3
			):
				mapa.set_tile(x, y, 0)
				ids.append(y * mapa.width + x)
				for k: int in 18:
					var col: Array = ["#6a4424", "#3e2614", "#8a6038", "#4a8a30"]
					efectos.particulas.spawn(
						Vector2(x * TS + 8, y * TS + 4),
						Vector2(rng.randf_range(-90, 90), rng.randf_range(-110, -20)),
						0.8,
						Color(col[rng.pick_index(4)] as String),
						2,
						220.0
					)
	if not ids.is_empty():
		repintar(ids)
		efectos.ruido(0.5, 500.0, 0.8, 0.07)
		efectos.texto("¡Rompió un árbol!", Color("#e0b048"), en - Vector2(0, 34))


# ---------------------------------------------------------------- mapa
func _celda(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TS), floori(p.y / TS))


func casilla_en(p: Vector2) -> int:
	var c: Vector2i = _celda(p)
	return mapa.tile(c.x, c.y)


func _caida(p: Vector2) -> bool:
	var t: int = casilla_en(p)
	return t == 8 or t == 9


## boxHit(): alguna esquina del cuadrado de lado 2r toca una casilla sólida.
func _choca(p: Vector2, r: float) -> bool:
	for q: Vector2 in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
		if TileMapData.is_solid_tile(casilla_en(p + q)):
			return true
	return false


## nlFree(): un lugar libre al azar en el rectángulo r (casillas), en la zona z (-1 =
## cualquiera) y a más de min_p píxeles de Etsa.
func lugar_libre_r(r: Array, z: int, min_p: float) -> Variant:
	for i: int in 120:
		var tx: int = floori(rng.randf_range(r[0] as float, (r[2] as float) + 1))
		var ty: int = floori(rng.randf_range(r[1] as float, (r[3] as float) + 1))
		if tx < 2 or ty < 2 or tx >= mapa.width - 2 or ty >= mapa.height - 2:
			continue
		var t: int = mapa.tile(tx, ty)
		var en := Vector2(tx * TS + 8, ty * TS + 8)
		if TileMapData.is_solid_tile(t) or t in [8, 9, 20, 21, 12] or _choca(en, 6):
			continue
		if z >= 0 and MapaTexto.zona_de(tx, ty, mapa.width, mapa.height) != z:
			continue
		if en.distance_to(etsa.global_position) < min_p:
			continue
		return en
	return null


## Para el jefe (Rect2i con posición y tamaño-1, como [x0, y0, x1, y1]).
func lugar_libre(r: Rect2i, z: int, min_p: float) -> Variant:
	return lugar_libre_r([r.position.x, r.position.y, r.end.x, r.end.y], z, min_p)


## freeSpot(): lugar libre a entre a y b píxeles de Etsa.
func _lugar_cerca(a: float, b: float) -> Variant:
	for i: int in 60:
		var ang: float = rng.randf_range(0, TAU)
		var en: Vector2 = etsa.global_position + Vector2.from_angle(ang) * rng.randf_range(a, b)
		if not _choca(en, 6) and not _caida(en):
			return en
	return null


## Casillas que cambiaron: Terreno, minimapa y copas.
func repintar(ids: PackedInt32Array) -> void:
	for i: int in ids:
		var x: int = i % mapa.width
		var y: int = i / mapa.width
		terreno.poner(Vector2i(x, y), mapa.tiles[i], Terreno.fila_para(mapa, x, y))
		_minimapa(i)
	Gfx.refresh(mini_img)
	copas.repintar(mapa, ids)


func _minimapa(i: int) -> void:
	var c := Color(MapPainter.mini_color(mapa.tiles[i], reg))
	mini_img.set_pixel(i % mapa.width, i / mapa.width, c)


# ---------------------------------------------------------------- emboscadas
## closeAmb(): las puertas se cierran con espinas (o tierra si es derrumbe).
func _cerrar(a: Dictionary, quieto: bool = false) -> void:
	a["st"] = 1
	var tiles := PackedInt32Array()
	var orig: Array = []
	var d: Dictionary = a["d"]
	for r: Array in d["gates"]:
		for y: int in range(r[1] as int, (r[3] as int) + 1):
			for x: int in range(r[0] as int, (r[2] as int) + 1):
				var i: int = y * mapa.width + x
				tiles.append(i)
				orig.append(mapa.tiles[i])
				mapa.tiles[i] = 19 if d.get("slide", false) else 14
	a["tiles"] = tiles
	a["orig"] = orig
	repintar(tiles)
	if not quieto:
		efectos.sacudir(6.0)
		efectos.ruido(0.5, 300.0, 1.0, 0.06)
		efectos.tono(110.0, 0.6, "sawtooth", 0.05, 60.0)


## spawnWave(): la oleada aparece con aviso rojo, uno tras otro.
func _oleada(a: Dictionary) -> void:
	var cnt: Array[int] = a["cnt"]
	var w: int = a["wave"]
	var n: int = cnt[w] if w < cnt.size() else 0
	var d: Dictionary = a["d"]
	var mezcla: Array = d["mix"]
	for k: int in n:
		var sp: Variant = lugar_libre_r(d["r"] as Array, -1, 56.0)
		if sp == null:
			continue
		# Cada enemigo sale 0,22 s después del anterior.
		var t: float = 0.8 + k * 0.22
		(a["pend"] as Array[Dictionary]).append({"pos": sp, "t": t, "k": mezcla[k % mezcla.size()]})
		efectos.aviso(sp as Vector2, 16.0, t)
	a["wave"] = w + 1


## openAmb(): se abre la sala, se deshace la tierra y se abren los círculos de tierra.
func _abrir(a: Dictionary) -> void:
	a["st"] = 2
	var tiles: PackedInt32Array = a["tiles"]
	var orig: Array = a["orig"]
	for k: int in tiles.size():
		mapa.tiles[tiles[k]] = orig[k]
	repintar(tiles)
	var chunks: PackedInt32Array = a["chunks"]
	var corig: Array = a["corig"]
	for k: int in chunks.size():
		var i: int = chunks[k]
		mapa.tiles[i] = corig[k]
		efectos.rafaga(
			6, C_TIERRA, Vector2((i % mapa.width) * TS + 8, (i / mapa.width) * TS + 8), 60.0
		)
	repintar(chunks)
	a["chunks"] = PackedInt32Array()
	a["corig"] = []
	a["falls"] = [] as Array[Dictionary]
	var d: Dictionary = a["d"]
	for o: Array in d.get("open", []):
		var ids := PackedInt32Array()
		var ox: float = o[0]
		var oy: float = o[1]
		var orad: float = o[2]
		for y: int in range(floori(oy - orad), ceili(oy + orad) + 1):
			for x: int in range(floori(ox - orad), ceili(ox + orad) + 1):
				var dentro: bool = x > 1 and y > 1 and x < mapa.width - 2 and y < mapa.height - 2
				if dentro and mapa.tile(x, y) == 19 and Vector2(x - ox, y - oy).length() <= orad:
					mapa.set_tile(x, y, 1)
					ids.append(y * mapa.width + x)
					efectos.rafaga(5, C_TIERRA, Vector2(x * TS + 8, y * TS + 8), 70.0)
		repintar(ids)
		efectos.aviso(Vector2(ox * TS + 8, oy * TS + 8), 40.0, -0.6)
	if d.get("boss", false):
		return
	ev.emit_event("exp", [20])
	_soltar_chontaduro(etsa.global_position + Vector2(12, 0))
	efectos.tono(523.0, 0.2, "triangle", 0.05, 0.0)
	efectos.tono(784.0, 0.3, "triangle", 0.05, 0.0, 0.12)
	var ultima: bool = listo()
	var texto: String = "¡Emboscada superada! Las espinas se retiran"
	if d.get("pre", false):
		texto = (
			"¡Despejaste las 4 subregiones! Ve a la salida"
			if ultima
			else "¡Subregión despejada! La tierra se abrió hacia la siguiente"
		)
	elif d.get("slide", false):
		texto = "¡Oleada vencida! La tierra del derrumbe se deshace"
	decir(texto, 2.8)


## pushOut(): saca de la tierra a quien quedó dentro (anillos de 10 px).
func _empujar_afuera(cuerpo: Node2D) -> void:
	var p: Vector2 = cuerpo.global_position
	if not _choca(p, 4):
		return
	for rr: int in range(1, 6):
		for k: int in 8:
			var a: float = k * TAU / 8
			var q: Vector2 = p + Vector2(cos(a), sin(a)) * rr * 10
			if not _choca(q, 5) and not _caida(q):
				cuerpo.global_position = q
				return


## updSlide(): cada 1,9 s cae un bloque de tierra de 2 x 2 casillas (máximo 24 casillas)
## que tarda 1,1 s en llegar y hiere 12 si Etsa está debajo.
func _derrumbe(a: Dictionary, dt: float) -> void:
	a["sl_t"] = (a["sl_t"] as float) - dt
	var caidas: Array[Dictionary] = a["falls"]
	var chunks: PackedInt32Array = a["chunks"]
	if (a["sl_t"] as float) <= 0 and chunks.size() < 24:
		a["sl_t"] = 1.9
		var r: Array = (a["d"] as Dictionary)["r"]
		for i: int in 40:
			var x: int = floori(rng.randf_range((r[0] as float) + 1, r[2] as float))
			var y: int = floori(rng.randf_range((r[1] as float) + 1, r[3] as float))
			var ok: bool = true
			for dy: int in range(-1, 3):
				for dx: int in range(-1, 3):
					var t: int = mapa.tile(x + dx, y + dy)
					if TileMapData.is_solid_tile(t) or t == 8:
						ok = false
			var cerca: bool = caidas.any(
				func(f: Dictionary) -> bool:
					return absi((f["x"] as int) - x) < 4 and absi((f["y"] as int) - y) < 4
			)
			var centro := Vector2(x * TS + 16, y * TS + 16)
			if not ok or cerca or centro.distance_to(etsa.global_position) < 44:
				continue
			caidas.append({"x": x, "y": y, "t": 0.0})
			efectos.ruido(0.4, 250.0, 1.0, 0.04)
			break
	for f: Dictionary in caidas:
		f["t"] = (f["t"] as float) + dt
		if (f["t"] as float) < 1.1:
			continue
		var fx: int = f["x"]
		var fy: int = f["y"]
		var ids := PackedInt32Array()
		for dy: int in 2:
			for dx: int in 2:
				var i: int = (fy + dy) * mapa.width + fx + dx
				ids.append(i)
				chunks.append(i)
				(a["corig"] as Array).append(mapa.tiles[i])
				mapa.tiles[i] = 19
		a["chunks"] = chunks
		repintar(ids)
		efectos.sacudir(5.0)
		efectos.golpe_sordo(0.08)
		efectos.rafaga(14, C_TIERRA, Vector2(fx * TS + 16, fy * TS + 16), 90.0)
		var p: Vector2 = etsa.global_position
		if p.x > fx * TS - 4 and p.x < fx * TS + 36 and p.y > fy * TS - 4 and p.y < fy * TS + 36:
			etsa.recibir_dano(
				Personajes.obstaculo("derrumbe_dano"), Vector2(fx * TS + 16, fy * TS + 16)
			)
		_empujar_afuera(etsa)
		for e: EnemigoBody in enemigos():
			_empujar_afuera(e)
	a["falls"] = caidas.filter(func(f: Dictionary) -> bool: return (f["t"] as float) < 1.1)


## nlReady(): todas las emboscadas, derrumbes y subregiones superadas.
func listo() -> bool:
	return ambs.all(func(a: Dictionary) -> bool: return a["st"] == 2)


func _vivos(a: Dictionary) -> int:
	return (a["ents"] as Array[Enemy]).filter(func(e: Enemy) -> bool: return not e.dead).size()


## nlLabel(): texto y color del panel de arriba.
func etiqueta() -> Array:
	var req: Array[Pluma] = plumas_requeridas()
	var hechas: int = req.filter(func(p: Pluma) -> bool: return p.hecha).size()
	for a: Dictionary in ambs:
		if a["st"] == 1 and not (a["d"] as Dictionary).get("boss", false):
			var cnt: Array[int] = a["cnt"]
			var n: int = _vivos(a) + (a["pend"] as Array).size()
			for k: int in range(a["wave"] as int, cnt.size()):
				n += cnt[k]
			var txt: String = (
				"Subregión %d/4 · quedan %d" % [(a["i"] as int) + 1, n]
				if (a["d"] as Dictionary).get("pre", false)
				else "Emboscada · quedan %d" % n
			)
			return [txt, Color("#ff8a6a")]
	if salida.abierta:
		return ["¡A la salida!", Color("#ffd27a")]
	if lc.get("mech", "") == "mega":
		var hechos: int = ambs.filter(func(a: Dictionary) -> bool: return a["st"] == 2).size()
		return ["Subregiones %d/%d" % [hechos, ambs.size()], Color("#f4ead8")]
	if hechas >= req.size() and not listo():
		return ["Falta una emboscada", Color("#ffb08a")]
	return ["Plumas %d/%d" % [hechas, req.size()], Color("#f4ead8")]


func plumas_requeridas() -> Array[Pluma]:
	var out: Array[Pluma] = []
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		var p: Pluma = nodo as Pluma
		if p != null and not (p.get_meta("opcional", false) as bool):
			out.append(p)
	return out


# ---------------------------------------------------------------- cuadro
## Un cuadro del mundo (updTop + updNew de edits51). f es la entrada del cuadro.
func paso(dt: float, f: InputFrame) -> void:
	if terminado:
		return
	entrada = f
	etsa.entrada = f
	s_t += dt
	run.add_time(dt)
	resaltar_t -= dt
	paloma_t = maxf(0.0, paloma_t - dt)
	for w: Dictionary in _esperas:
		w["t"] = (w["t"] as float) - dt
	var listas: Array[Dictionary] = _esperas.filter(
		func(w: Dictionary) -> bool: return (w["t"] as float) <= 0
	)
	_esperas = _esperas.filter(func(w: Dictionary) -> bool: return (w["t"] as float) > 0)
	for w: Dictionary in listas:
		(w["f"] as Callable).call()
	_teclas(f)
	acompanantes.paso(dt)
	_reglas(dt)


func _process(dt: float) -> void:
	aviso_t -= dt
	cartel_t -= dt
	chonta_t -= dt
	if aviso_t <= 0 and not cola.is_empty():
		var q: Array = cola.pop_front()
		decir(q[0] as String, q[1] as float)


func _teclas(f: InputFrame) -> void:
	var p: Vector2 = etsa.global_position
	if f.dash and not run.has_bird("ermitano") and s_t - _bloqueo > 2.5:
		_bloqueo = s_t
		decir("Aún no tienes dash: te lo dará el ermitaño (nivel 2)", 2.2)
	if f.call_dove:
		llamar_paloma()
	var pluma_cerca: Pluma = _pluma_cerca()
	if f.interact:
		var n: Npc = _npc_cerca(false)
		if n != null:
			usar(n)
			return
		if _npc_cerca(true) != null or _jaula_cerca():
			_consejo("E es para hablar. Para abrir, pulsa F", "Para abrir, toca Abrir", "f")
		elif _palmera_cerca() != null:
			_consejo(
				"E es para hablar. Para cosechar, pulsa G", "Para cosechar, toca Cosechar", "g"
			)
		elif pluma_cerca != null:
			_consejo(
				"E es para hablar. Para revivir el ave, mantén R",
				"Para revivir el ave, mantén Revivir",
				"rv"
			)
	if f.open:
		var n: Npc = _npc_cerca(true)
		if n != null:
			usar(n)
			return
		if _jaula_cerca():
			if jefe_muerto:
				jaula["pedida"] = true
		elif _npc_cerca(false) != null:
			_consejo("F es para abrir. Para hablar, pulsa E", "Para hablar, toca Hablar", "e")
		elif _palmera_cerca() != null:
			_consejo("F es para abrir. Para cosechar, pulsa G", "Para cosechar, toca Cosechar", "g")
	if f.harvest:
		var palmera: Palmera = _palmera_cerca()
		if palmera != null:
			palmera.cosechar(run)
			efectos.ruido(0.12, 1400.0, 1.2, 0.03)
		elif _npc_cerca(true) != null or _jaula_cerca():
			_consejo("G es para cosechar. Para abrir, pulsa F", "Para abrir, toca Abrir", "f")
		elif _npc_cerca(false) != null:
			_consejo("G es para cosechar. Para hablar, pulsa E", "Para hablar, toca Hablar", "e")
	if p.distance_to(salida.global_position) < 14 and salida.abierta:
		_al_salir()


func _consejo(teclado: String, toque: String, boton: String) -> void:
	if s_t - _bloqueo > 1.6:
		_bloqueo = s_t
		decir_b(teclado, toque, boton, 2.2)


func _npc_cerca(abre: bool) -> Npc:
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		var n: Npc = nodo as Npc
		if n != null and n.se_abre() == abre and n.cerca(etsa.global_position):
			return n
	return null


func _jaula_cerca() -> bool:
	return (
		not jaula.is_empty()
		and not jaula["abierta"]
		and (jaula["pos"] as Vector2).distance_to(etsa.global_position) < 40
	)


func _palmera_cerca() -> Palmera:
	for nodo: Node in get_tree().get_nodes_in_group("palmeras"):
		var palmera: Palmera = nodo as Palmera
		if palmera != null and palmera.lista(etsa.global_position):
			return palmera
	return null


func _pluma_cerca() -> Pluma:
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		var pl: Pluma = nodo as Pluma
		if pl != null and pl.cerca(etsa):
			return pl
	return null


## updNew(): caer al agua, espinas del suelo, emboscadas, jaula y salida.
func _reglas(dt: float) -> void:
	var p: Vector2 = etsa.global_position
	if etsa.dash <= 0 and _caida(p):
		_caida_t += dt
		if _caida_t > 0.12:
			_caer()
	else:
		_caida_t = 0.0
		var borde: bool = false
		for q: Vector2 in [Vector2(-5, 0), Vector2(5, 0), Vector2(0, -5), Vector2(0, 5)]:
			borde = borde or _caida(p + q)
		if etsa.dash <= 0 and not borde:
			_ultimo_seguro = p
	if casilla_en(p) == 20 and etsa.dash <= 0 and etsa.inv <= 0:
		if etsa.recibir_dano(Personajes.obstaculo("espinas_dano"), p + Vector2(0, 4)):
			efectos.texto("¡Espinas!", Color("#ff8a6a"), p - Vector2(0, 40))
	var c: Vector2i = _celda(p)
	for a: Dictionary in ambs:
		_regla_emboscada(a, c, dt)
	if not jaula.is_empty():
		jaula["t"] = (jaula["t"] as float) + dt
		if not jaula["abierta"] and jefe_muerto and jaula["pedida"]:
			_abrir_jaula()
	if not salida.abierta and info["k"] == "lvl" and _plumas_listas() and listo():
		_abrir_salida(0.0)


func _regla_emboscada(a: Dictionary, c: Vector2i, dt: float) -> void:
	var d: Dictionary = a["d"]
	var r: Array = d["r"]
	var zona: int = d.get("zone", -1)
	var dentro: bool = (
		c.x >= (r[0] as int)
		and c.x <= (r[2] as int)
		and c.y >= (r[1] as int)
		and c.y <= (r[3] as int)
	)
	dentro = dentro and (zona < 0 or MapaTexto.zona_de(c.x, c.y, mapa.width, mapa.height) == zona)
	var jefe: bool = d.get("boss", false)
	if a["st"] == 0 and dentro and not jefe:
		if d.get("pre", false):
			a["st"] = 1
			decir("%s: ¡despéjala rápido! (%d enemigos)" % [d["n"], _vivos(a)], 2.4)
		else:
			_cerrar(a)
			_oleada(a)
			var total: int = 0
			for n: int in a["cnt"]:
				total += n
			decir(
				(
					"¡Derrumbe! La tierra cierra el paso: vence a la oleada"
					if d.get("slide", false)
					else "¡Emboscada! Las espinas cerraron la sala: vence a los %d" % total
				),
				3.0
			)
	if a["st"] != 1:
		return
	var pend: Array[Dictionary] = a["pend"]
	for q: Dictionary in pend:
		q["t"] = (q["t"] as float) - dt
		if (q["t"] as float) <= 0:
			var en: Vector2 = q["pos"]
			(a["ents"] as Array[Enemy]).append(agregar_enemigo(q["k"] as String, en, -1))
			efectos.rafaga(12, Color("#2a1040"), en - Vector2(0, 6), 60.0)
	a["pend"] = pend.filter(func(q: Dictionary) -> bool: return (q["t"] as float) > 0)
	if d.get("slide", false):
		_derrumbe(a, dt)
	var hecho: bool = jefe_muerto if jefe else ((a["pend"] as Array).is_empty() and _vivos(a) == 0)
	if not hecho:
		return
	var olas: Array = d["waves"]
	if not jefe and (a["wave"] as int) < olas.size():
		a["nx_t"] = (a["nx_t"] as float) + dt
		if (a["nx_t"] as float) > 1.2:
			a["nx_t"] = 0.0
			_oleada(a)
			var cnt: Array[int] = a["cnt"]
			decir("¡Segunda oleada! Vienen %d más" % cnt[(a["wave"] as int) - 1], 2.4)
	else:
		_abrir(a)


## fallP(): el agua arrastra a Etsa al último lugar seguro y le quita un 6 % de vida.
func _caer() -> void:
	var p: Vector2 = etsa.global_position
	var agua: bool = casilla_en(p) == 8
	efectos.rafaga(14, Color("#a8d0e0") if agua else Color("#2a1a10"), p - Vector2(0, 4), 70.0)
	efectos.ruido(0.3, 800.0 if agua else 200.0, 1.0, 0.05)
	etsa.inv = 0.0
	etsa.soplando = false
	var pct: float = Personajes.obstaculo("agua_vida")
	etsa.recibir_dano(maxf(Personajes.obstaculo("agua_minimo"), roundf(run.max_hp * pct)), p)
	etsa.global_position = _ultimo_seguro
	etsa.inv = maxf(etsa.inv, 1.0)
	_caida_t = 0.0
	efectos.texto(
		"¡El río te arrastró!" if agua else "¡La losa se hundió!",
		Color("#8ac8ff"),
		_ultimo_seguro - Vector2(0, 34)
	)


func _plumas_listas() -> bool:
	return plumas_requeridas().all(func(p: Pluma) -> bool: return p.hecha)


func _abrir_salida(espera: float) -> void:
	salida.abrir()
	for hijo: Node in salida.get_children():
		if hijo is PointLight2D:
			(hijo as PointLight2D).visible = true
	if espera <= 0:
		decir_en_cola(SALIDA_ABIERTA, 3.0)
	else:
		_despues(espera, func() -> void: decir_en_cola(SALIDA_ABIERTA, 3.2))


## La jaula del mini jefe se abre: vuelan las aves y se abre la salida.
func _abrir_jaula() -> void:
	jaula["abierta"] = true
	salida.abrir()
	var en: Vector2 = jaula["pos"]
	var deco: Array = ["perico", "perico", "mirlo", "guacamayo", "vencejo", "perico", "carpintero"]
	for i: int in deco.size():
		efectos.aves.append(
			{
				"k": deco[i],
				"pos": en + Vector2(rng.randf_range(-8, 8), -10),
				"vel": Vector2(rng.randf_range(-60, 60), -40 - i * 8),
				"t": 2.4
			}
		)
	for k: String in ["halcon", "eufonia"]:
		efectos.aves.append(
			{
				"k": k,
				"pos": en - Vector2(0, 10),
				"vel": Vector2(rng.randf_range(-20, 20), -30),
				"t": 2.6
			}
		)
	BirdSystem.chirp(ev, "halcon")
	efectos.rafaga(20, Color("#ffd21a"), en - Vector2(0, 10), 80.0)
	_despues(
		1.6,
		func() -> void:
			decir(
				(
					"¡La jaula se abrió! Solo el halcón y la eufonia te darán sus dones; "
					+ "las demás aves vuelven a la selva"
				),
				4.2
			)
	)


func _al_salir() -> void:
	if terminado:
		return
	terminado = true
	efectos.tono(523.0, 0.3, "triangle", 0.05, 0.0)
	efectos.tono(784.0, 0.4, "triangle", 0.05, 0.0, 0.15)
	completada.emit()


# ---------------------------------------------------------------- aves
## revive(): experiencia, mensaje y dones inmediatos del ermitaño y el carpintero.
func _al_revivir(pl: Pluma) -> void:
	run.revived += 1
	etsa.soplando = false
	ev.emit_event("exp", [20])
	var extra: int = Stages.CUTF.get(id, 0)
	if extra > 0 and _plumas_listas():
		run.revived += extra
		ev.emit_event("exp", [20 * extra])
	# PEN = 8 notas; % 8 vuelve a la primera; * 2 = una octava más aguda.
	efectos.tono((Tuning.PEN[run.revived % 8] as float) * 2.0, 0.6, "sine", 0.04, 0.0, 0.1)
	var sp: String = pl.especie
	var nuevas: Array = info.get("sp", [])
	if sp in ["perico", "paloma", "garza"] or not Birds.AB.has(sp):
		decir("¡Un %s vuelve a volar!" % sp, 2.0)
	elif sp in ["ermitano", "carpintero"] and nuevas.has(sp) and not run.has_bird(sp):
		run.grant_bird(sp)
		run.flags.append("mg_" + sp)
		if sp == "ermitano":
			run.flags.append("tipD")
			decir_b(
				"¡El ermitaño te dio el DASH ya mismo! Espacio o Shift: cruza el agua por el estrecho",
				"¡El ermitaño te dio el DASH ya mismo! Toca Dash: cruza el agua por el estrecho",
				"jmp",
				4.0
			)
		else:
			decir("¡El carpintero te da velocidad de ataque ya mismo!", 3.2)
	elif nuevas.has(sp) and not run.has_bird(sp):
		var ab: Dictionary = Birds.AB[sp]
		decir("¡%s revivió! Al final del nivel te dará: %s" % [ab["n"], ab["a"]], 3.4)
	else:
		decir("¡Un %s vuelve a volar!" % (Birds.AB[sp]["n"] as String).to_lower(), 2.0)
	if _plumas_listas() and info["k"] == "lvl" and not salida.abierta and listo():
		_abrir_salida(1.2)


## callDove(): Yápankam cura, aturde y abre un atajo hacia la pluma más cercana.
func llamar_paloma() -> void:
	if not run.has_amulet():
		decir("Aún no tienes el amuleto de Yápankam", 1.8)
		return
	if run.dove <= 0:
		decir("Ya llamaste a Yápankam tres veces", 2.0)
		return
	run.dove -= 1
	paloma_t = 12.0
	BirdSystem.chirp(ev, "paloma")
	efectos.tono(523.0, 0.6, "triangle", 0.05, 0.0)
	efectos.tono(659.0, 0.6, "triangle", 0.05, 0.0, 0.12)
	efectos.tono(784.0, 0.9, "triangle", 0.05, 0.0, 0.24)
	efectos.sacudir(6.0)
	etsa.curar(40.0)
	for nodo: Node in get_tree().get_nodes_in_group("espinas"):
		nodo.queue_free()
	var p: Vector2 = etsa.global_position
	for e: EnemigoBody in enemigos():
		var d: float = e.global_position.distance_to(p)
		if e.datos.kind == "lazo" and d < 240:
			e.morir()
		elif d < 160:
			e.datos.stun = maxf(e.datos.stun, 4.0)
			e.recibir_golpe(120.0 if e.datos.kind == "jaguar" else 60.0, Vector2.ZERO, "a")
	efectos.aviso(p, 160.0, -0.6)
	cofre_visto = true
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		(nodo as Npc).visto = true
	if info["k"] == "lvl":
		_atajo()
	var quedan: String = "Te quedan %d llamadas." % run.dove
	if run.dove == 1:
		quedan = "Te queda 1 llamada."
	elif run.dove <= 0:
		quedan = "Ya no te quedan llamadas."
	decir("Yápankam te ayudó. " + quedan, 3.0)


## shortcut(): abre un camino recto (2 casillas de ancho) hasta la pluma más cercana o la
## salida; no abre espinas (14), tierra (19) ni troncos (21).
func _atajo() -> void:
	var p: Vector2 = etsa.global_position
	var meta: Vector2 = salida.global_position
	var mejor: float = INF
	for pl: Pluma in plumas_requeridas():
		var d: float = pl.global_position.distance_to(p)
		if not pl.hecha and d < mejor:
			mejor = d
			meta = pl.global_position
	var c0: Vector2i = _celda(p)
	var c1: Vector2i = _celda(meta)
	var n: int = maxi(maxi(absi(c1.x - c0.x), absi(c1.y - c0.y)), 1)
	var ids := PackedInt32Array()
	camino.clear()
	for i: int in n + 1:
		var x: int = roundi(c0.x + (c1.x - c0.x) * float(i) / n)
		var y: int = roundi(c0.y + (c1.y - c0.y) * float(i) / n)
		camino.append(Vector2(x * TS + 8, y * TS + 8))
		for dy: int in 2:
			for dx: int in 2:
				var xx: int = x + dx
				var yy: int = y + dy
				var t: int = mapa.tile(xx, yy)
				var dentro: bool = (
					xx > 1 and yy > 1 and xx < mapa.width - 2 and yy < mapa.height - 2
				)
				if dentro and TileMapData.is_solid_tile(t) and not t in [14, 19, 21]:
					mapa.set_tile(xx, yy, 1)
					ids.append(yy * mapa.width + xx)
	if not ids.is_empty():
		repintar(ids)


# ---------------------------------------------------------------- personajes
## talkNpc(): cofre (F), garza y altar (E, con opciones).
func usar(n: Npc) -> void:
	if n.hecho:
		return
	n.hecho = true
	var en: Vector2 = n.global_position
	match n.tipo:
		"cofre":
			n.visto = true
			run.cht += 3
			chonta_t = 4.0
			ev.emit_event("exp", [25])
			efectos.rafaga(16, Color("#ffd21a"), en - Vector2(0, 6), 80.0)
			efectos.tono(523.0, 0.12, "triangle", 0.05, 0.0)
			efectos.tono(784.0, 0.2, "triangle", 0.05, 0.0, 0.1)
			decir("¡Cofre secreto! +3 chontaduros y 25 EXP", 2.6)
		"garza":
			_hablar_garza(en)
		"altar":
			_hablar_altar()


func _hablar_garza(en: Vector2) -> void:
	var lineas: Array = [
		{"w": "G", "t": "Etsa... Iwia me lastimó el ala. Llevo días sin comer."},
		{
			"w": "G",
			"t": "¿Me ayudarás?",
			"ch": ["Darle un chontaduro", "Preguntarle por Iwia", "Seguir mi camino"]
		},
	]
	var elegir := func(c: int) -> Array:
		if c == 0:
			if run.cht > 0:
				run.cht -= 1
				chonta_t = 3.0
				ev.emit_event("exp", [30])
				run.flags.append("garza")
				_poner_pluma(en + Vector2(22, 4), "guacamayo", true)
				return [
					{
						"w": "G",
						"t":
						(
							"¡Gracias! Te diré un secreto: escondí una pluma de guacamayo. "
							+ "Está aquí, a mi lado."
						)
					},
					{"w": "N", "t": "Ganaste 30 de EXP y una pluma extra."},
				]
			return [
				{
					"w": "G",
					"t":
					(
						"No tienes chontaduros... Cosecha en las palmeras de chonta "
						+ ("tocando Cosechar" if tactil else "con G")
						+ ". Igual, gracias."
					)
				}
			]
		if c == 1:
			ev.emit_event("exp", [10])
			return [
				{
					"w": "G",
					"t":
					(
						"Iwia vive en lo alto de la Amazonía. "
						+ "Sus sirvientes le temen al canto de las aves."
					)
				},
				{"w": "G", "t": "Mientras más aves revivas, más te ayudarán contra él."},
			]
		return [
			{"w": "E", "t": "Lo siento, tengo prisa."},
			{"w": "G", "t": "...Entiendo. Cuídate, Etsa."},
		]
	abrir_dialogo(lineas, func() -> void: pass, elegir)


func _hablar_altar() -> void:
	var lineas: Array = [
		{
			"w": "A",
			"t": "Este es un lugar de los antiguos. Aquí se guarda la memoria de tu pueblo."
		},
		{
			"w": "A",
			"t": "¿Qué buscas aquí, joven?",
			"ch":
			[
				"Honrar el lugar en silencio",
				"Buscar algo de valor",
				"Preguntar por la historia del lugar"
			]
		},
	]
	var elegir := func(c: int) -> Array:
		if c == 0:
			Progression.apply_perk("hp", run, etsa_jugador(), ev)
			return [
				{"w": "A", "t": "Tu respeto te honra. Que tu Tantar te proteja."},
				{"w": "N", "t": "Bendición: +20 de vida máxima."},
			]
		if c == 1:
			run.cht += 4
			chonta_t = 4.0
			for i: int in 4:
				var sp: Variant = _lugar_cerca(60.0, 120.0)
				if sp != null:
					agregar_enemigo("sombra", sp as Vector2, -1)
			return [
				{"w": "A", "t": "Quien viene a saquear no entiende nada..."},
				{"w": "N", "t": "Encontraste 4 chontaduros, pero las sombras despertaron."},
			]
		ev.emit_event("exp", [25])
		return [
			{
				"w": "A",
				"t":
				(
					"Aquí los antiguos recordaban a sus guerreros y sus ritos, "
					+ "como el de la tzantza."
				)
			},
			{"w": "A", "t": "Escucha con respeto. Es parte de la historia de tu pueblo."},
		]
	abrir_dialogo(lineas, func() -> void: _codice("tzantza"), elegir)


## Jugador del juego actual que piden las mejoras (la de dardos suma aquí).
func etsa_jugador() -> Player:
	var pl := Player.new()
	pl.ammo = etsa.municion
	return pl


## Diálogo con retratos y opciones (capa "dialog" del flujo). Sin flujo (pruebas), la
## primera opción se elige sola y se cierra.
func abrir_dialogo(lineas: Array, al_final: Callable, al_elegir: Callable = Callable()) -> void:
	if flow != null and flow.has_method("open_dialog"):
		flow.call("open_dialog", lineas, al_final, al_elegir)
		return
	if al_elegir.is_valid():
		al_elegir.call(0)
	al_final.call()


# ---------------------------------------------------------------- avisos
func decir(texto: String, segundos: float) -> void:
	aviso = texto
	aviso_t = minf(segundos, 3.2)


func decir_en_cola(texto: String, segundos: float) -> void:
	if aviso_t > 0.05:
		cola.append([texto, segundos])
	else:
		decir(texto, segundos)


func decir_b(teclado: String, toque: String, boton: String, segundos: float) -> void:
	decir(toque if tactil else teclado, segundos)
	if tactil:
		resaltar = boton
		resaltar_t = segundos


func _despues(segundos: float, f: Callable) -> void:
	_esperas.append({"t": segundos, "f": f})


func _codice(k: String) -> void:
	ev.emit_event("codex", [k])


func _al_evento(tipo: String, args: Array) -> void:
	match tipo:
		"say":
			decir(args[0] as String, args[1] as float)
		"cht_show":
			chonta_t = maxf(chonta_t, args[0] as float)


func _exit_tree() -> void:
	if ev != null and ev.event.is_connected(_al_evento):
		ev.event.disconnect(_al_evento)


# ---------------------------------------------------------------- dibujo
## Derrumbes que caen, flechas DASH del nivel 2 y el camino de Yápankam.
func _dibujar_encima(g: Gfx) -> void:
	if run.has_bird("ermitano"):
		for h: Array in datos.get("hint", []):
			var x: float = roundf((h[0] as float) * TS)
			var y: float = roundf((h[1] as float) * TS)
			# Late entre 10 % y 100 % de opacidad.
			var c: Color = Gfx.rgba(255, 246, 200, 0.55 + 0.45 * sin(s_t * 5))
			if (h[2] as int) == 0:
				g.rect(x - 6, y, 12, 2, c)
				g.rect(x + 4, y - 2, 2, 6, c)
				g.rect(x + 6, y - 1, 1, 4, c)
			else:
				g.rect(x, y - 6, 2, 12, c)
				g.rect(x - 2, y + 4, 6, 2, c)
				g.rect(x - 1, y + 6, 4, 1, c)
			g.tx("DASH", x, y - 14, Color("#fff6c8"), 8, 1)
	for a: Dictionary in ambs:
		for f: Dictionary in a["falls"]:
			var k: float = clampf((f["t"] as float) / 1.1, 0, 1)
			var x: float = (f["x"] as int) * TS
			var y: float = (f["y"] as int) * TS
			g.fill_style = Gfx.rgba(0, 0, 0, 0.2 + 0.35 * k)
			g.ell(x + 16, y + 18, 8 + 10 * k, 4 + 5 * k)
			g.stroke_style = Gfx.rgba(255, 120, 60, 0.4 + 0.4 * sin(s_t * 20))
			g.line_width = 1
			g.stroke_rect(x + 0.5, y + 0.5, 31, 31)
			# El bloque cae desde 140 px arriba, frenando al final ((1 - k)²).
			var fy: float = y - (1 - k) * (1 - k) * 140
			g.rect(x + 2, fy + 2, 28, 26, Color("#4a3220"))
			g.rect(x + 3, fy + 3, 26, 8, C_TIERRA)
			g.rect(x + 8, fy + 14, 6, 4, Color("#9a8a70"))
			g.rect(x + 18, fy + 18, 5, 3, Color("#3a2614"))
	if paloma_t > 0 and camino.size() > 1:
		g.save()
		g.global_alpha = clampf(paloma_t / 2.0, 0, 1)
		for i: int in camino.size():
			if i % 2 == 0:
				var q: Vector2 = camino[i]
				g.rect(q.x - 1, q.y - 1, 2, 2, Color("#fff6c8"))
		g.restore()


## drawNewG(): la jaula con las aves del mini jefe.
func _dibujar_jaula(g: Gfx) -> void:
	if jaula.is_empty():
		return
	var abierta: bool = jaula["abierta"]
	g.fill_style = Gfx.rgba(0, 0, 0, 0.3)
	g.ell(0, 3, 17, 4)
	g.rect(-15, 0, 30, 3, Color("#3a2614"))
	g.rect(-13, -25, 26, 3, Color("#6a4424"))
	g.rect(-15, -23, 30, 2, Color("#5a3a1e"))
	g.rect(-1, -29, 2, 4, Color("#5a3a1e"))
	if not abierta:
		var sps: Array = ["perico", "halcon", "guacamayo", "eufonia", "mirlo", "perico"]
		for i: int in sps.size():
			# 3 aves por fila, 9 px de separación; saltan 1 px de vez en cuando.
			var salto: float = -1.0 if sin(s_t * 5 + i) > 0.6 else 0.0
			var at := Vector2(-9 + (i % 3) * 9, -13 + (i / 3) * 9 + salto)
			BirdsDraw.bird(g, at, sps[i] as String, s_t * 3 + i, i % 2 == 0, 1)
	for k: int in 7:
		var c: Color = Color("#5a3a1e") if abierta and k == 6 else Color("#a07a44")
		g.rect(-14 + roundf(k * 4.6), -21, 1, 21, c)
	if abierta:
		g.rect(15, -21, 1, 21, Color("#a07a44"))
		g.rect(15, -21, 9, 1, Color("#a07a44"))
		g.rect(15, -1, 9, 1, Color("#a07a44"))
	else:
		g.tx("Jaula", 0, -38, Color("#ffd27a"), 8, 1)


## Lo que piden las pruebas y los ganchos de depuración (api.nl de edits51).
func estado() -> Dictionary:
	var lista: Array = []
	for a: Dictionary in ambs:
		(
			lista
			. append(
				{
					"n": (a["d"] as Dictionary)["n"],
					"st": a["st"],
					"wave": a["wave"],
					"cnt": a["cnt"],
					"alive": _vivos(a),
					"pend": (a["pend"] as Array).size(),
					"chunks": (a["chunks"] as PackedInt32Array).size(),
					"r": (a["d"] as Dictionary)["r"],
					"zone": (a["d"] as Dictionary).get("zone", -1),
				}
			)
		)
	return {
		"n": n_enemigos,
		"plan": plan,
		"ambs": lista,
		"ready": listo(),
		"exit": salida.abierta,
		"boss_dead": jefe_muerto,
		"cage": jaula.duplicate(),
	}
