class_name NivelPrueba
extends Node2D
## La etapa 4.1 (Baja: Río crecido) con nodos de Godot. El mapa es el que está pintado en
## el nodo Terreno de la escena; lo pinta igual que el juego (MapPainter) y lo arma con nodos:
## - "Terreno": TileMapLayer que se pinta en el editor, con colisiones en paredes, dato
##   "velocidad" en agua y barro y casillas de caída que solo frenan a los enemigos.
## - "Obstaculos": árboles, rocas, palmeras y espinas que se arrastran en el editor.
##   El resto (plumas, salida, cofre...) lo sigue ubicando el generador (LevelLayout).
## - "Rio": troncos y canoas que bajan con la corriente; caer al agua.
## - "Objetos": plumas, salida, ojo de piedra, chontaduros, emboscada.
## - "Actores": Etsa, enemigos, cofre y palanca ordenados por profundidad.
## - "Copas": copas de árboles y palmeras por encima de los personajes.
## - "Efectos" (partículas, textos, temblor y sonidos), "Synth" (sonido y música) y "HUD".
## El flujo (pausa, derrota, subir de nivel, códice) es el GameFlow del juego actual, con
## la misma entrada (InputRouter) y la misma pausa al golpear (GameClock).
## Se abre con F6; el juego actual (main.tscn) no lo usa.

# TS = tamaño de una casilla del mapa en píxeles (16 x 16).
const TS: int = TileMapData.TS
const ESCENA_ENEMIGO: String = "res://assets/personajes/enemigo/enemigo.tscn"
const ESCENA_PLUMA: String = "res://assets/nivel/pluma.tscn"
const ESCENA_SALIDA: String = "res://assets/nivel/salida.tscn"
const ESCENA_NPC: String = "res://assets/nivel/npc.tscn"
const ESCENA_CHONTADURO: String = "res://assets/nivel/chontaduro.tscn"
const TEXTO_SELLADO: String = (
	"Sellado por espinas de Iwia: " + "dispara al ojo de piedra con la cerbatana"
)
const SEGUNDOS_REINICIO: float = 3.0

## Etapa de Stages.LIST (3 = 4.1 Baja: Río crecido).
@export var etapa: int = 3
## Semilla del mapa; -1 = al azar, como el juego.
@export var semilla: int = 1
## Colocar los enemigos de la etapa (los lazo que cuidan las plumas incluidos).
@export var con_enemigos: bool = true
## Pausa, derrota, subir de nivel, códice y pausa al golpear (las pruebas lo apagan).
@export var con_pantallas: bool = true

var layout: LevelLayout
var rng: GameRng
var run: RunState
var reg: int = 0
var pintor: MapPainter
var limites: Rect2
var ojo: Ojo
var salida: Salida
var emboscada: Emboscada
## La etapa terminó (Etsa llegó a la salida).
var superada: bool = false
## Sonido y música del juego actual (src/audio/synth.gd).
var synth: Synth
## Flujo del juego actual: capas de pausa, derrota, mejora y códice.
var flow: GameFlow
var router := InputRouter.new()
var reloj := GameClock.new()
## Entrada del cuadro (la lee Etsa).
var entrada: InputFrame = InputFrame.new()
## Tiempo de la etapa (sT del juego).
var s_t: float = 0.0
## Aviso de arriba (say) y cartel grande de la región.
var aviso: String = ""
var aviso_t: float = 0.0
var cartel: String = ""
var cartel_t: float = 0.0
var zona_nombre: String = ""
var zona_t: float = 0.0
## Muestra el contador de chontaduros (Mechanisms.cht_show).
var chonta_t: float = 0.0
## Llamada a Yápankam: tiempo de la revelación y camino abierto.
var paloma_t: float = 0.0
var camino: Array[Vector2] = []
var mundo_activo: bool = true

var _fin_t: float = 0.0
var _consejo_t: float = -1.0
var _dash_aviso_en: float = -99.0
var _refuerzo_t: float = Enemies.FIRST_SPAWN_AT
var _mundo_enemigos: EnemyWorld
var _buscador: Enemies
## Jugador del juego actual que pide Progression.choose() (la mejora "ammo" suma aquí).
var _jugador := Player.new()
## Copa elegida en cada Obstaculo: {índice de casilla: variante}.
var _copas: Dictionary = {}

@onready var fondo: Sprite2D = $Fondo
@onready var terreno: Terreno = $Terreno
@onready var obstaculos: Node2D = $Obstaculos
@onready var rio: Rio = $Rio
@onready var objetos: Node2D = $Objetos
@onready var actores: Node2D = $Actores
@onready var etsa: EtsaBody = $Actores/Etsa
@onready var camara: Camera2D = $Actores/Etsa/Camara
@onready var proyectiles: Node2D = $Proyectiles
@onready var copas: Copas = $Copas
@onready var efectos: Efectos = $Efectos
@onready var pantalla: Pantalla = $HUD/Pantalla


func _ready() -> void:
	add_to_group("nivel")
	# 320 x 180 ampliado por un factor entero, como el juego (que lo hace en game.gd).
	var ventana: Window = get_window()
	ventana.content_scale_size = Vector2i(Gfx.W, Gfx.H)
	ventana.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	ventana.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	ventana.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	rng = GameRng.new()
	if semilla >= 0:
		rng.set_seed(semilla)
	var info: Dictionary = Stages.LIST[etapa]
	var id: String = info["id"]
	reg = info.get("reg", 0)
	run = GameFlow.preset(etapa)
	flow = GameFlow.new(efectos.ev, rng, false)
	flow.run = run
	flow.checkpoint = run.snapshot()
	flow.stage_index = etapa
	flow.scene = "top"
	_jugador.ammo = 0
	flow.player = _jugador
	flow.stage_started.connect(func(_i: int) -> void: reiniciar())
	efectos.ev.event.connect(_al_evento)
	layout = LevelLayout.build(id, run, rng)
	_usar_mapa_del_terreno()
	var mapa: TileMapData = layout.map
	pintor = MapPainter.new(mapa, id, reg)
	for c: Dictionary in pintor.cans:
		c["v"] = _copas.get(c["id"], c["v"])
	fondo.texture = ImageTexture.create_from_image(pintor.map_img)
	var margen: float = EnemyAI.FLY_MARGIN
	# Rectángulo del mapa en píxeles (casillas * TS) con un margen en cada borde.
	limites = Rect2(margen, margen, mapa.width * TS - margen * 2, mapa.height * TS - margen * 2)
	etsa.position = layout.player_start
	etsa.terreno = terreno
	etsa.run = run
	etsa.municion = run.ammo_max
	etsa.recarga_manual = Combat.manual_reload(id)
	etsa.proyectiles = proyectiles
	etsa.entrada = entrada
	etsa.interactua.connect(_al_interactuar)
	etsa.dice.connect(decir)
	camara.limit_right = mapa.width * TS
	camara.limit_bottom = mapa.height * TS
	camara.reset_smoothing()
	efectos.camara = camara
	synth = Synth.new()
	synth.name = "Synth"
	add_child(synth)
	synth.attach(efectos.ev)
	rio.preparar(layout, etsa)
	rio.zona.connect(_al_entrar_zona)
	copas.preparar(pintor, reg, mapa.width, etsa)
	_mundo_enemigos = EnemyWorld.new()
	_mundo_enemigos.map = layout.map
	_mundo_enemigos.rng = rng
	_mundo_enemigos.player = Player.new()
	_mundo_enemigos.player.pos = layout.player_start
	_buscador = Enemies.new(_mundo_enemigos)
	colocar_objetos()
	if con_enemigos:
		colocar_enemigos()
	_entrada_a_la_etapa(id)


## El mapa del juego pasa a ser el que está pintado en el nodo Terreno. Si el Terreno está
## vacío, se pinta con el mapa generado.
func _usar_mapa_del_terreno() -> void:
	if terreno.ancho <= 0 or terreno.alto <= 0:
		terreno.escribir(layout.map)
	elif terreno.ancho != layout.map.width or terreno.alto != layout.map.height:
		push_warning(
			(
				"El Terreno mide %d x %d y el mapa generado %d x %d: plumas y objetos pueden quedar mal"
				% [terreno.ancho, terreno.alto, layout.map.width, layout.map.height]
			)
		)
	layout.map = terreno.leer()
	layout.gen.map = layout.map
	_copas = terreno.poner_obstaculos(obstaculos, layout.map)
	# Las espinas que sella el ojo de piedra son las que haya en el mapa (casilla 14).
	layout.gen.sealed_gates = PackedInt32Array()
	for i: int in layout.map.tiles.size():
		if layout.map.tiles[i] == 14:
			layout.gen.sealed_gates.append(i)
	terreno.poner_borde()
	# El dibujo lo hace Fondo (MapPainter); Terreno y Obstaculos no se ven en el juego.
	terreno.visible = false
	obstaculos.visible = false


## StageIntro.begin() y BirdSystem.begin_stage(): cartel "AMAZONÍA BAJA", aviso con las
## plumas, consejo a los 3,3 s y fichas del códice de la paloma y las aves.
func _entrada_a_la_etapa(id: String) -> void:
	var tarjeta: String = StageIntro.BIG_CARDS.get(id, "")
	if not tarjeta.is_empty():
		cartel = tarjeta
		cartel_t = StageIntro.BIG_CARD_SECONDS
	var re := RegEx.create_from_string("^[0-9.]+ ")
	var nombre: String = re.sub(Stages.LIST[etapa]["n"] as String, "")
	var texto: String = "%s — sopla %d plumas" % [nombre, Stages.LCF[id]["n"]]
	if Combat.manual_reload(id):
		texto += " · C: recargar"
	decir(texto, Tuning.TOAST_MAX_SECONDS)
	_consejo_t = StageIntro.TIP_DELAY if Stages.LV.has(id) else -1.0
	if run.has_amulet():
		efectos.ev.emit_event("codex", ["paloma"])
	if run.birds.size() > 0:
		efectos.ev.emit_event("codex", ["aves"])


## Plumas, salida, ojo de piedra, cofre, palanca y emboscada de LevelLayout.
func colocar_objetos() -> void:
	for f: Dictionary in layout.feathers:
		var pluma: Pluma = (load(ESCENA_PLUMA) as PackedScene).instantiate()
		pluma.position = f["pos"]
		pluma.especie = f["sp"]
		pluma.revivida.connect(_al_revivir)
		objetos.add_child(pluma)
	salida = (load(ESCENA_SALIDA) as PackedScene).instantiate()
	salida.position = layout.exit_pos
	salida.alcanzada.connect(_al_salir)
	objetos.add_child(salida)
	if layout.eye_index >= 0:
		ojo = Ojo.new()
		ojo.name = "Ojo"
		ojo.position = layout.eye_pos
		# El mapa guarda las casillas en una lista plana; de su número (índice) salen
		# columna x = índice % ancho (resto de dividir) y fila y = índice / ancho (entera).
		ojo.celda = Vector2i(
			layout.eye_index % layout.map.width, layout.eye_index / layout.map.width
		)
		ojo.activado.connect(_al_activar_ojo)
		objetos.add_child(ojo)
	for n: Dictionary in layout.npcs:
		var npc: Npc = (load(ESCENA_NPC) as PackedScene).instantiate()
		npc.tipo = n["k"]
		npc.name = (n["k"] as String).capitalize()
		npc.position = n["pos"]
		actores.add_child(npc)
	emboscada = Emboscada.new()
	emboscada.name = "Emboscada"
	emboscada.preparar(layout, self)
	objetos.add_child(emboscada)


## Enemies.begin_level(): n0 enemigos de la mezcla en lugares libres y los lazo
## alrededor de cada pluma (Stages.LZ).
func colocar_enemigos() -> void:
	var lc: Dictionary = Stages.LCF[layout.stage_id]
	for i: int in lc["n0"] as int:
		var lugar: Array = _buscador.free_spot(Enemies.INITIAL_MIN, Enemies.INITIAL_MAX)
		if lugar.is_empty():
			continue
		agregar_enemigo(Enemy.make(_tipo_al_azar(), lugar[0] as Vector2, etapa, reg, rng))
	var nz: int = Stages.LZ.get(layout.stage_id, 0)
	for fi: int in layout.feathers.size():
		var f: Vector2 = layout.feathers[fi]["pos"]
		for k: int in nz:
			var en := Vector2(f.x + rng.randf_range(-20, 20), f.y + rng.randf_range(-14, 14))
			var e: Enemy = Enemy.make("lazo", en, etapa, reg, rng)
			# cos y sin reparten a los lazo en un óvalo de 22 x 16 px alrededor de la pluma;
			# 2.4 es el ángulo (en radianes) entre un lazo y el siguiente.
			e.anchor = Vector2(f.x + cos(k * 2.4) * 22.0, f.y + sin(k * 2.4) * 16.0)
			e.ph = (k + fi) % 3
			e.t = k * 1.3
			agregar_enemigo(e)


func _tipo_al_azar() -> String:
	var mezcla: Array = Stages.LCF[layout.stage_id]["mix"]
	return mezcla[rng.pick_index(mezcla.size())]


func agregar_enemigo(datos: Enemy) -> EnemigoBody:
	var e: EnemigoBody = (load(ESCENA_ENEMIGO) as PackedScene).instantiate()
	e.datos = datos
	e.position = datos.pos
	e.run = run
	e.reg = reg
	e.etapa = etapa
	e.terreno = terreno
	e.limites = limites
	e.proyectiles = proyectiles
	e.murio.connect(_al_morir_enemigo)
	actores.add_child(e)
	return e


## Enemies._reinforce(): cada 6 s llega un enemigo si hay menos del tope (no con la
## salida abierta ni durante la emboscada).
func _refuerzos(dt: float) -> void:
	var lc: Dictionary = Stages.LCF[layout.stage_id]
	if not con_enemigos or (lc["cap"] as int) <= 0 or salida.abierta or emboscada.activa():
		return
	_refuerzo_t -= dt
	if _refuerzo_t > 0:
		return
	_refuerzo_t = lc["rate"]
	var vivos: int = 0
	for nodo: Node in get_tree().get_nodes_in_group("enemigos"):
		if (nodo as EnemigoBody).datos.kind != "lazo":
			vivos += 1
	if vivos >= (lc["cap"] as int):
		return
	_mundo_enemigos.player.pos = etsa.global_position
	var lugar: Array = _buscador.free_spot(Enemies.REINFORCE_MIN, Enemies.REINFORCE_MAX)
	if lugar.is_empty():
		return
	var en: Vector2 = lugar[0]
	agregar_enemigo(Enemy.make(_tipo_al_azar(), en, etapa, reg, rng))
	efectos.rafaga(10, Enemies.SPAWN_CLOUD, en - Vector2(0, 6), 50.0)


## Mechanisms.on_enemy_killed(): a veces queda un chontaduro.
func _al_morir_enemigo(e: EnemigoBody) -> void:
	if rng.randf() < Mechanisms.DROP_CHANCE:
		# call_deferred: lo hace al final del cuadro (añadir nodos en mitad de una colisión falla).
		soltar_chontaduro.call_deferred(e.global_position)


func soltar_chontaduro(pos: Vector2) -> void:
	var c: Chontaduro = (load(ESCENA_CHONTADURO) as PackedScene).instantiate()
	c.position = pos
	objetos.add_child(c)


## Casillas del mapa que cambiaron (ojo, palanca, emboscada, paloma): Terreno, fondo y copas.
func repintar(ids: PackedInt32Array) -> void:
	var mapa: TileMapData = layout.map
	for id: int in ids:
		# Índice -> (x, y) como en colocar_objetos.
		terreno.poner(Vector2i(id % mapa.width, id / mapa.width), mapa.tiles[id])
	pintor.repaint(ids)
	(fondo.texture as ImageTexture).update(pintor.map_img)
	copas.repintar(mapa, ids)


## Aviso arriba de la pantalla (say del juego, como mucho 3,2 s).
func decir(texto: String, segundos: float) -> void:
	aviso = texto
	aviso_t = minf(segundos, StageWorld.SAY_MAX)


## Eventos del juego actual que pide el flujo (Progression.choose dice la mejora, etc.).
func _al_evento(tipo: String, args: Array) -> void:
	match tipo:
		"say":
			decir(args[0] as String, args[1] as float)
		"hit_stop":
			if con_pantallas:
				reloj.request_hit_stop(args[0] as float)
		"cht_show":
			chonta_t = maxf(chonta_t, args[0] as float)
		"fullscreen":
			var completa: bool = (
				DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			)
			DisplayServer.window_set_mode(
				(
					DisplayServer.WINDOW_MODE_WINDOWED
					if completa
					else DisplayServer.WINDOW_MODE_FULLSCREEN
				)
			)


func ojo_pendiente() -> bool:
	return ojo != null and not ojo.activo


## Tecla E: cofre o palanca cercanos y, si no hay, cosechar palmeras (Mechanisms.interact).
func _al_interactuar() -> void:
	var p: Vector2 = etsa.global_position
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		var npc: Npc = nodo as Npc
		if npc.cerca(p):
			usar(npc)
			return
	for nodo: Node in get_tree().get_nodes_in_group("palmeras"):
		var palmera: Palmera = nodo as Palmera
		if palmera.lista(p):
			palmera.cosechar(run)


## Mechanisms.talk_npc() para el cofre y la palanca.
func usar(npc: Npc) -> void:
	if npc.tipo == "cofre" and ojo_pendiente():
		if not emboscada.activa():
			decir(TEXTO_SELLADO, 3.0)
		return
	npc.hecho = true
	if npc.tipo == "cofre":
		npc.visto = true
		run.cht += Mechanisms.CHEST_CHT
		chonta_t = Mechanisms.SHOW_AFTER_GIFT
		efectos.ev.emit_event("exp", [Mechanisms.CHEST_EXP])
		efectos.rafaga(16, Mechanisms.COLOR_GOLD, npc.global_position - Vector2(0, 6), 80.0)
		efectos.tono(523.0, 0.12, "triangle", 0.05, 0.0)
		efectos.tono(784.0, 0.2, "triangle", 0.05, 0.0, 0.1)
		decir("¡Cofre secreto! +3 chontaduros y 25 EXP", 2.6)
	elif npc.tipo == "palanca":
		var gen: MapGenResult = layout.gen
		for i: int in gen.shortcut_gates:
			layout.map.tiles[i] = gen.shortcut_open_tile
			# Centro de la casilla en píxeles: x * TS + 8 (8 = media casilla de 16 px).
			var en := Vector2((i % layout.map.width) * TS + 8, (i / layout.map.width) * TS + 8)
			# Color("#RRGGBB"): rojo, verde y azul en hexadecimal (00 a ff); es marrón claro.
			efectos.rafaga(3, Color("#c9a060"), en, 50.0)
		repintar(gen.shortcut_gates)
		efectos.tono(220.0, 0.3, "square", 0.04, -80.0)
		efectos.golpe_sordo(0.07)
		efectos.sacudir(5.0)
		decir(Mechanisms.SHORTCUT_SAY.get("rio", Mechanisms.SHORTCUT_SAY_DEFAULT) as String, 3.0)


## Mechanisms.hit_eye(): se abren las espinas que sellan el cofre.
func _al_activar_ojo() -> void:
	var gen: MapGenResult = layout.gen
	for i: int in gen.sealed_gates:
		layout.map.tiles[i] = gen.sealed_open_tile
	repintar(gen.sealed_gates)
	decir("¡Le diste al ojo de piedra! Las espinas del paso secreto se abrieron", 3.0)


## BirdSystem.revive(): experiencia, nota y, con todas las plumas, se abre la salida.
func _al_revivir(pluma: Pluma) -> void:
	run.revived += 1
	efectos.ev.emit_event("exp", [BirdSystem.REVIVE_EXP])
	var extra: int = Stages.CUTF.get(layout.stage_id, 0)
	if extra > 0 and plumas_pendientes() == 0:
		run.revived += extra
		efectos.ev.emit_event("exp", [BirdSystem.REVIVE_EXP * extra])
	# PEN = 8 notas; % 8 vuelve a la primera tras la octava; * 2.0 = una octava más aguda.
	efectos.tono((Tuning.PEN[run.revived % 8] as float) * 2.0, 0.6, "sine", 0.04, 0.0, 0.1)
	var nueva: bool = pluma.es_especie_nueva(run, layout.stage_id)
	decir(pluma.mensaje(run, layout.stage_id), Tuning.NEW_SPECIES_TOAST_SECONDS if nueva else 2.0)
	if plumas_pendientes() == 0 and not salida.abierta:
		salida.abrir()
		get_tree().create_timer(BirdSystem.EXIT_SAY_DELAY, false).timeout.connect(
			decir.bind(BirdSystem.EXIT_SAY, Tuning.TOAST_MAX_SECONDS)
		)


func plumas_pendientes() -> int:
	var n: int = 0
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		if not (nodo as Pluma).hecha:
			n += 1
	return n


func _al_salir() -> void:
	superada = true
	_fin_t = SEGUNDOS_REINICIO
	efectos.tono(523.0, 0.3, "triangle", 0.05, 0.0)
	efectos.tono(784.0, 0.4, "triangle", 0.05, 0.0, 0.15)
	decir("¡Etapa superada!", SEGUNDOS_REINICIO)
	efectos.rafaga(30, TopView.C_GOLD, etsa.global_position - Vector2(0, 12), 90.0)
	etsa.set_physics_process(false)


func _al_entrar_zona(nombre: String) -> void:
	zona_nombre = nombre
	zona_t = River.ZONE_SECONDS


## Pista sobre Etsa (Mechanisms.hint).
func ayuda() -> String:
	var p: Vector2 = etsa.global_position
	for nodo: Node in get_tree().get_nodes_in_group("npcs"):
		if (nodo as Npc).cerca(p):
			return (nodo as Npc).ayuda()
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		if (nodo as Pluma).cerca(etsa):
			return "Soplando..." if etsa.soplando else "Mantén E: soplar"
	for nodo: Node in get_tree().get_nodes_in_group("palmeras"):
		if (nodo as Palmera).lista(p):
			return "E: cosechar chontaduro"
	if ojo_pendiente() and not emboscada.activa():
		if ojo.global_position.distance_to(p) < Mechanisms.EYE_HINT_RADIUS:
			return "Dispara al ojo de piedra (clic o J)"
	return ""


## A dónde apunta la flecha del borde: la salida abierta o la pluma más cercana.
func objetivo() -> Variant:
	if salida.abierta:
		return salida.global_position
	var mejor: Variant = null
	var mejor_d: float = INF
	for nodo: Node in get_tree().get_nodes_in_group("plumas"):
		var pluma: Pluma = nodo as Pluma
		var d: float = pluma.global_position.distance_to(etsa.global_position)
		if not pluma.hecha and d < mejor_d:
			mejor_d = d
			mejor = pluma.global_position
	return mejor


## Teclado y ratón al InputRouter del juego (game.gd: _unhandled_input). El audio
## empieza con la primera tecla o clic (ensureAudio).
func _input(evento: InputEvent) -> void:
	if evento is InputEventKey or evento is InputEventMouseButton:
		synth.unlock()
	if evento is InputEventMouse:
		var pos: Vector2 = (evento as InputEventMouse).position
		if evento is InputEventMouseMotion:
			router.mouse_motion(pos)
			return
		if evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed:
			router.mouse_motion(pos)
	KeyCodes.feed(router, evento)


func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT:
		router.focus_lost()


## Un cuadro: entrada, flujo (capas y pausa al golpear) y, si toca, el mundo.
func _physics_process(delta: float) -> void:
	var dt: float = reloj.consume(delta) if con_pantallas else delta
	var f: InputFrame = router.build_frame(maxf(dt, 0.0))
	router.end_frame()
	if f.click:
		f.button = pantalla.boton_en(f.mouse_pos)
	var avanza: bool = dt > 0.0
	if con_pantallas:
		avanza = flow.update(dt, f) and dt > 0.0 and not superada
		if flow.scene != "top":
			reiniciar()
			return
	if not con_pantallas or avanza:
		entrada = f
	else:
		entrada = InputFrame.new()
	etsa.entrada = entrada
	_activar_mundo(avanza or not con_pantallas)
	if avanza or not con_pantallas:
		_paso_del_mundo(dt if con_pantallas else delta, f)
	if _jugador.ammo != 0:
		etsa.municion += _jugador.ammo
		_jugador.ammo = 0


func _paso_del_mundo(dt: float, f: InputFrame) -> void:
	s_t += dt
	run.add_time(dt)
	paloma_t = maxf(0.0, paloma_t - dt)
	if _consejo_t >= 0.0:
		_consejo_t -= dt
		if _consejo_t < 0.0:
			decir(Stages.LV[layout.stage_id]["tk"] as String, Tuning.TOAST_MAX_SECONDS)
	if (
		f.dash
		and not run.has_bird("ermitano")
		and s_t - _dash_aviso_en > StageWorld.DASH_HINT_EVERY
	):
		_dash_aviso_en = s_t
		decir(StageWorld.DASH_HINT, 2.2)
	if f.call_dove:
		LlamadaPaloma.llamar(self)
	_refuerzos(dt)


## Pausa del mundo durante las capas y la pausa al golpear (los efectos siguen).
func _activar_mundo(activo: bool) -> void:
	if activo == mundo_activo:
		return
	mundo_activo = activo
	# PROCESS_MODE_DISABLED congela esos nodos y sus hijos (no se mueven ni chocan);
	# PROCESS_MODE_INHERIT los deja funcionar como su padre (el nivel).
	var modo: ProcessMode = Node.PROCESS_MODE_INHERIT if activo else Node.PROCESS_MODE_DISABLED
	for nodo: Node in [rio, objetos, actores, proyectiles, copas]:
		nodo.process_mode = modo


func _process(dt: float) -> void:
	synth.music(dt, "top", reg, run.revived, run.birds)
	aviso_t -= dt
	cartel_t -= dt
	zona_t -= dt
	chonta_t -= dt
	if superada:
		_fin_t -= dt
		if _fin_t <= 0.0:
			superada = false
			reiniciar()


## Volver a empezar la etapa (Reiniciar, derrota o al terminar).
func reiniciar() -> void:
	set_physics_process(false)
	# call_deferred: recarga la escena al terminar el cuadro, no en mitad de él.
	get_tree().call_deferred("reload_current_scene")
