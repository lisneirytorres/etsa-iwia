class_name Rio
extends Node2D
## El río de la 4.1 con nodos (fase 3), con las reglas de River: troncos que bajan con la
## corriente y llevan a Etsa, caer al agua (daño y vuelta al último lugar seguro),
## nombres de zona y el agua animada (TopView._water).

signal zona(nombre: String)

const ESCENA_TRONCO: String = "res://assets/nivel/tronco.tscn"

var mapa: TileMapData
var etsa: EtsaBody
## Las zonas con nombre del nivel ({"pos", "r", "n"}, LevelLayout.zones).
var zonas: Array[Dictionary] = []
var es_rio: bool = true
var last_safe: Vector2 = Vector2.ZERO
var en_tronco: bool = false

var _caer_t: float = 0.0
var _zonas_vistas: Array[int] = []
var _t: float = 0.0


## Crea los troncos de LevelLayout.logs.
func preparar(layout: LevelLayout, cuerpo: EtsaBody) -> void:
	mapa = layout.map
	etsa = cuerpo
	zonas = layout.zones
	es_rio = (Stages.LCF[layout.stage_id] as Dictionary).get("mech", "") == "rio"
	last_safe = layout.player_start
	var escena: PackedScene = load(ESCENA_TRONCO)
	for lg: Dictionary in layout.logs:
		var t: Tronco = escena.instantiate()
		t.position = Vector2(lg["x"] as float, lg["y"] as float)
		t.alto = lg["h"]
		t.velocidad = lg["vy"]
		t.canoa = lg["c"]
		t.y_inicio = 2.0 * TileMapData.TS
		t.y_fin = (mapa.height - 2.0) * TileMapData.TS
		add_child(t)


func _cae(x: float, y: float) -> bool:
	var t: int = mapa.tile_at(x, y)
	# Casilla 8 = agua del río y 9 = vacío: si Etsa pisa una, se cae.
	return t == 8 or t == 9


func _physics_process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if etsa == null or mapa == null:
		return
	var p: Vector2 = etsa.global_position
	for i: int in zonas.size():
		var z: Dictionary = zonas[i]
		if not _zonas_vistas.has(i) and (z["pos"] as Vector2).distance_to(p) < (z["r"] as float):
			_zonas_vistas.append(i)
			zona.emit(z["n"] as String)
	en_tronco = false
	if es_rio:
		for t: Node in get_children():
			if t is Tronco and (t as Tronco).lleva(p):
				en_tronco = true
				etsa.move_and_collide(Vector2(0, (t as Tronco).velocidad * dt))
				break
	p = etsa.global_position
	var f: float = River.FALL_PROBE
	var hundiendo: bool = not en_tronco and _cae(p.x, p.y)
	if es_rio:
		hundiendo = hundiendo and _cae(p.x - f, p.y) and _cae(p.x + f, p.y)
	if hundiendo:
		_caer_t += dt
		if _caer_t > (River.FALL_DELAY_RIVER if es_rio else River.FALL_DELAY):
			caer()
		return
	_caer_t = 0.0
	# Casilla 11 = losa gris (trampa que se hunde): no es lugar seguro.
	var seco: bool = not en_tronco and mapa.tile_at(p.x, p.y) != 11
	seco = seco and not _cae(p.x - f, p.y) and not _cae(p.x + f, p.y)
	seco = seco and not _cae(p.x, p.y - f) and not _cae(p.x, p.y + f)
	if seco:
		last_safe = p


## River.fall(): un poco de daño y vuelta al último lugar seguro.
func caer() -> void:
	var p: Vector2 = etsa.global_position
	var agua: bool = mapa.tile_at(p.x, p.y) == 8
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.rafaga(14, River.COLOR_WATER if agua else River.COLOR_EARTH, p - Vector2(0, 4), 70.0)
		fx.ruido(0.3, 800.0 if agua else 200.0, 1.0, 0.05)
	etsa.inv = 0.0
	etsa.soplando = false
	var run: RunState = etsa.run
	var dano: float = maxf(
		River.FALL_DAMAGE_MIN, GameRng.js_round(run.max_hp * River.FALL_DAMAGE_FRACTION)
	)
	etsa.recibir_dano(dano, p)
	etsa.global_position = last_safe
	etsa.inv = maxf(etsa.inv, River.FALL_INV)
	_caer_t = 0.0
	if fx != null:
		var txt: String = "¡El río te arrastró!" if agua else "¡La losa se hundió!"
		fx.texto(txt, River.COLOR_FALL_TEXT, last_safe - Vector2(0, 34))


## TopView._water(): brillos en el agua baja y corriente en el río (solo lo visible).
func _draw() -> void:
	if mapa == null:
		return
	var vista: Rect2 = get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
	var ts: int = TileMapData.TS
	# TS = 16 px por casilla: píxeles / 16 = número de casilla.
	var x0: int = floori(vista.position.x / ts)
	var y0: int = floori(vista.position.y / ts)
	# Gfx.rgba(rojo, verde, azul de 0 a 255, alfa de 0 = invisible a 1 = opaco):
	# brillo dorado al 30 % sobre el agua baja (casilla 2).
	var col: Color = Gfx.rgba(220, 180, 110, 0.3)
	# Azul muy claro al 35 %: rayas de la corriente del río (casilla 8).
	var corriente: Color = Gfx.rgba(210, 235, 245, 0.35)
	for ty: int in range(maxi(y0, 0), mini(y0 + 14, mapa.height)):
		for tx: int in range(maxi(x0, 0), mini(x0 + 23, mapa.width)):
			var t: int = mapa.tile(tx, ty)
			if t == 2:
				var ph: float = fmod(_t * 12 + tx * 5 + ty * 3, 16)
				draw_rect(Rect2(tx * ts + ph, ty * ts + ((tx + ty) % 3) * 5 + 3, 3, 1), col)
			elif t == 8:
				for k: int in 2:
					var ph2: float = fmod(_t * 34 + k * 8 + tx * 5, 16)
					draw_rect(
						Rect2(tx * ts + ((tx * 5 + k * 7) % 12) + 1, ty * ts + ph2, 2, 3), corriente
					)
