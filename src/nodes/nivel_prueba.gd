class_name NivelPrueba
extends Node2D
## La etapa 4.1 (Baja: Río crecido) con nodos de Godot (fases 1, 2 y 3). Genera el mapa con
## el mismo código del juego (LevelLayout), lo pinta igual (MapPainter) y lo arma con nodos:
## - "Terreno": TileMapLayer con colisiones en paredes, dato "velocidad" en agua y barro y
##   casillas de caída que solo frenan a los enemigos.
## - "Rio": troncos y canoas que bajan con la corriente; caer al agua.
## - "Objetos": plumas, salida, ojo de piedra, cofre, palanca, chontaduros, emboscada.
## - "Actores": Etsa y enemigos ordenados por profundidad.
## - "Copas": copas de árboles y palmeras por encima de los personajes.
## - "Efectos" y "HUD".
## Se abre con F6; el juego actual (main.tscn) no lo usa.

## Celdas del atlas de Terreno.
const CELDA_PARED := Vector2i(0, 0)
const CELDA_AGUA := Vector2i(1, 0)
const CELDA_BARRO := Vector2i(2, 0)
const CELDA_CAIDA := Vector2i(3, 0)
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

var layout: LevelLayout
var rng: GameRng
var run: RunState
var reg: int = 0
var pintor: MapPainter
var terreno: TileMapLayer
var limites: Rect2
var ojo: Ojo
var salida: Salida
var emboscada: Emboscada
## La etapa terminó (Etsa llegó a la salida).
var superada: bool = false

var _mensaje_t: float = 0.0
var _zona_t: float = 0.0
var _fin_t: float = 0.0

@onready var fondo: Sprite2D = $Fondo
@onready var rio: Rio = $Rio
@onready var objetos: Node2D = $Objetos
@onready var actores: Node2D = $Actores
@onready var etsa: EtsaBody = $Actores/Etsa
@onready var camara: Camera2D = $Actores/Etsa/Camara
@onready var proyectiles: Node2D = $Proyectiles
@onready var copas: Copas = $Copas
@onready var efectos: Efectos = $Efectos
@onready var estado: Label = $HUD/Estado
@onready var mensaje: Label = $HUD/Mensaje
@onready var zona: Label = $HUD/Zona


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
	layout = LevelLayout.build(id, run, rng)
	var mapa: TileMapData = layout.map
	pintor = MapPainter.new(mapa, id, reg)
	fondo.texture = ImageTexture.create_from_image(pintor.map_img)
	terreno = crear_terreno(mapa)
	add_child(terreno)
	move_child(terreno, fondo.get_index() + 1)
	var margen: float = EnemyAI.FLY_MARGIN
	limites = Rect2(margen, margen, mapa.width * TS - margen * 2, mapa.height * TS - margen * 2)
	etsa.position = layout.player_start
	etsa.terreno = terreno
	etsa.run = run
	etsa.municion = run.ammo_max
	etsa.recarga_manual = Combat.manual_reload(id)
	etsa.proyectiles = proyectiles
	etsa.murio.connect(_al_morir_etsa)
	etsa.interactua.connect(_al_interactuar)
	etsa.dice.connect(decir)
	camara.limit_right = mapa.width * TS
	camara.limit_bottom = mapa.height * TS
	camara.reset_smoothing()
	efectos.camara = camara
	rio.preparar(layout, etsa)
	rio.zona.connect(_al_entrar_zona)
	copas.preparar(pintor, reg, mapa.width, etsa)
	colocar_objetos()
	if con_enemigos:
		colocar_enemigos()
	var lv: Dictionary = Stages.LV.get(id, {})
	decir("%s — sopla %d plumas" % [info["n"], layout.feathers.size()], 3.0)
	if lv.has("tk"):
		get_tree().create_timer(3.3).timeout.connect(decir.bind(lv["tk"] as String, 3.0))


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
	var mundo := EnemyWorld.new()
	mundo.map = layout.map
	mundo.rng = rng
	mundo.player = Player.new()
	mundo.player.pos = layout.player_start
	var buscador := Enemies.new(mundo)
	var mezcla: Array = lc["mix"]
	for i: int in lc["n0"] as int:
		var lugar: Array = buscador.free_spot(Enemies.INITIAL_MIN, Enemies.INITIAL_MAX)
		if lugar.is_empty():
			continue
		var tipo: String = mezcla[rng.pick_index(mezcla.size())]
		agregar_enemigo(Enemy.make(tipo, lugar[0] as Vector2, etapa, reg, rng))
	var nz: int = Stages.LZ.get(layout.stage_id, 0)
	for fi: int in layout.feathers.size():
		var f: Vector2 = layout.feathers[fi]["pos"]
		for k: int in nz:
			var en := Vector2(f.x + rng.randf_range(-20, 20), f.y + rng.randf_range(-14, 14))
			var e: Enemy = Enemy.make("lazo", en, etapa, reg, rng)
			e.anchor = Vector2(f.x + cos(k * 2.4) * 22.0, f.y + sin(k * 2.4) * 16.0)
			e.ph = (k + fi) % 3
			e.t = k * 1.3
			agregar_enemigo(e)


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


## Mechanisms.on_enemy_killed(): a veces queda un chontaduro.
func _al_morir_enemigo(e: EnemigoBody) -> void:
	if rng.randf() < Mechanisms.DROP_CHANCE:
		soltar_chontaduro.call_deferred(e.global_position)


func soltar_chontaduro(pos: Vector2) -> void:
	var c: Chontaduro = (load(ESCENA_CHONTADURO) as PackedScene).instantiate()
	c.position = pos
	objetos.add_child(c)


## Casillas del mapa que cambiaron (ojo, palanca, emboscada): Terreno, fondo y copas.
func repintar(ids: PackedInt32Array) -> void:
	var mapa: TileMapData = layout.map
	for id: int in ids:
		var celda := Vector2i(id % mapa.width, id / mapa.width)
		var atlas: Vector2i = celda_de(mapa.tiles[id])
		if atlas.x < 0:
			terreno.erase_cell(celda)
		else:
			terreno.set_cell(celda, 0, atlas)
	pintor.repaint(ids)
	(fondo.texture as ImageTexture).update(pintor.map_img)
	copas.repintar(mapa, ids)


## Mensaje arriba de la pantalla (say del juego).
func decir(texto: String, segundos: float) -> void:
	mensaje.text = texto
	_mensaje_t = minf(segundos, 3.2)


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
		efectos.rafaga(16, Mechanisms.COLOR_GOLD, npc.global_position - Vector2(0, 6), 80.0)
		decir("¡Cofre secreto! +3 chontaduros", 2.6)
	elif npc.tipo == "palanca":
		var gen: MapGenResult = layout.gen
		for i: int in gen.shortcut_gates:
			layout.map.tiles[i] = gen.shortcut_open_tile
			var en := Vector2((i % layout.map.width) * TS + 8, (i / layout.map.width) * TS + 8)
			efectos.rafaga(3, Color("#c9a060"), en, 50.0)
		repintar(gen.shortcut_gates)
		efectos.sacudir(5.0)
		decir(Mechanisms.SHORTCUT_SAY.get("rio", Mechanisms.SHORTCUT_SAY_DEFAULT) as String, 3.0)


## Mechanisms.hit_eye(): se abren las espinas que sellan el cofre.
func _al_activar_ojo() -> void:
	var gen: MapGenResult = layout.gen
	for i: int in gen.sealed_gates:
		layout.map.tiles[i] = gen.sealed_open_tile
	repintar(gen.sealed_gates)
	decir("¡Le diste al ojo de piedra! Las espinas del paso secreto se abrieron", 3.0)


## BirdSystem.revive(): con todas las plumas se abre la salida.
func _al_revivir(pluma: Pluma) -> void:
	run.revived += 1
	decir(pluma.mensaje(run), 2.6)
	if plumas_pendientes() == 0 and not salida.abierta:
		salida.abrir()
		get_tree().create_timer(BirdSystem.EXIT_SAY_DELAY).timeout.connect(
			decir.bind(BirdSystem.EXIT_SAY, 3.2)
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
	decir("¡Etapa superada!", SEGUNDOS_REINICIO)
	efectos.rafaga(30, TopView.C_GOLD, etsa.global_position - Vector2(0, 12), 90.0)
	etsa.set_physics_process(false)


func _al_entrar_zona(nombre: String) -> void:
	zona.text = "· " + nombre + " ·"
	_zona_t = River.ZONE_SECONDS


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


func texto_estado() -> String:
	var arma: String = "Cerbatana %d/%d" % [etsa.municion, run.ammo_max]
	if etsa.arma == 1:
		arma = "Nanki"
	var plumas: String = "¡A la salida!"
	if not salida.abierta:
		var total: int = layout.feathers.size()
		plumas = "Plumas %d/%d" % [total - plumas_pendientes(), total]
	return "Vida %d/%d  %s  Chonta %d  %s" % [run.hp, run.max_hp, arma, run.cht, plumas]


func _process(dt: float) -> void:
	_mensaje_t -= dt
	_zona_t -= dt
	mensaje.visible = _mensaje_t > 0.0
	zona.visible = _zona_t > 0.0
	zona.modulate.a = clampf(_zona_t / 0.5, 0, 1)
	zona.position.y = 40.0 if mensaje.visible else 17.0
	estado.text = texto_estado()
	if superada:
		_fin_t -= dt
		if _fin_t <= 0.0:
			superada = false
			get_tree().call_deferred("reload_current_scene")


func _al_morir_etsa() -> void:
	get_tree().call_deferred("reload_current_scene")


## Celda del atlas para una casilla del mapa (-1 = ninguna).
static func celda_de(t: int) -> Vector2i:
	if TileMapData.is_solid_tile(t):
		return CELDA_PARED
	if t == 2:
		return CELDA_AGUA
	if t == 10:
		return CELDA_BARRO
	if t == 8 or t == 9:
		return CELDA_CAIDA
	return Vector2i(-1, -1)


## TileMapLayer invisible con paredes (colisión para todos), agua y barro (dato
## "velocidad") y casillas de caída (colisión solo para enemigos).
## Rodea el mapa de paredes: fuera del mapa todo es sólido, como en TileMapData.
static func crear_terreno(mapa: TileMapData) -> TileMapLayer:
	var capa := TileMapLayer.new()
	capa.name = "Terreno"
	capa.tile_set = crear_tile_set()
	for y: int in range(-1, mapa.height + 1):
		for x: int in range(-1, mapa.width + 1):
			var atlas: Vector2i = celda_de(mapa.tile(x, y))
			if atlas.x >= 0:
				capa.set_cell(Vector2i(x, y), 0, atlas)
	return capa


static func crear_tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TS, TS)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, Capas.PAREDES)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(1, Capas.CAIDA)
	ts.set_physics_layer_collision_mask(1, 0)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "velocidad")
	ts.set_custom_data_layer_type(0, TYPE_FLOAT)
	var atlas := TileSetAtlasSource.new()
	var img := Image.create_empty(TS * 4, TS, false, Image.FORMAT_RGBA8)
	atlas.texture = ImageTexture.create_from_image(img)
	atlas.texture_region_size = Vector2i(TS, TS)
	ts.add_source(atlas, 0)
	var mitad: float = TS / 2.0
	var cuadrado := PackedVector2Array(
		[
			Vector2(-mitad, -mitad),
			Vector2(mitad, -mitad),
			Vector2(mitad, mitad),
			Vector2(-mitad, mitad)
		]
	)
	for celda: Vector2i in [CELDA_PARED, CELDA_AGUA, CELDA_BARRO, CELDA_CAIDA]:
		atlas.create_tile(celda)
		atlas.get_tile_data(celda, 0).set_custom_data("velocidad", 1.0)
	var pared: TileData = atlas.get_tile_data(CELDA_PARED, 0)
	pared.add_collision_polygon(0)
	pared.set_collision_polygon_points(0, 0, cuadrado)
	var caida: TileData = atlas.get_tile_data(CELDA_CAIDA, 0)
	caida.add_collision_polygon(1)
	caida.set_collision_polygon_points(1, 0, cuadrado)
	atlas.get_tile_data(CELDA_AGUA, 0).set_custom_data("velocidad", Player.WATER_SPEED_MULT)
	atlas.get_tile_data(CELDA_BARRO, 0).set_custom_data("velocidad", Player.MUD_SPEED_MULT)
	return ts
