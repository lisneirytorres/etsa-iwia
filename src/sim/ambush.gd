class_name Ambush
extends RefCounted
## Emboscada (updArena L2920): al entrar a la sala se cierra con espinas hasta vencer
## a todos los enemigos, que aparecen con aviso rojo.

const ENTER_MARGIN: float = 0.8
const RING_IN: float = 0.3
const RING_OUT: float = 1.6
const SPAWN_INSET: float = 1.2
const SPAWN_Y_SQUASH: float = 0.8
const FIRST_SPAWN: float = 0.9
const SPAWN_STEP: float = 0.35
const ANGLE_OFFSET: float = 0.4
const TELEGRAPH_RADIUS: float = 16.0
const CLEAR_EXP: int = 20

## 0 esperando, 1 activa, 2 terminada (o el nivel no tiene emboscada).
var state: int = 2
var tiles: PackedInt32Array = PackedInt32Array()
var _orig: PackedInt32Array = PackedInt32Array()
## {"pos": Vector2, "t": float}
var _pend: Array[Dictionary] = []
var _wave: Array[Enemy] = []
var _lay: LevelLayout
var _w: EnemyWorld
var _en: Enemies
var _mech: Mechanisms


func _init(lay: LevelLayout, w: EnemyWorld, en: Enemies, mech: Mechanisms) -> void:
	_lay = lay
	_w = w
	_en = en
	_mech = mech
	state = lay.arena_state


func is_active() -> bool:
	return state == 1


func step(dt: float) -> void:
	var r: float = _lay.arena_radius
	var center: Vector2 = _lay.arena_pos
	var ts: float = TileMapData.TS
	if state == 0 and _w.player.pos.distance_to(center) < (r - ENTER_MARGIN) * ts:
		_close(center, r)
	if state != 1:
		return
	for p: Dictionary in _pend:
		p["t"] = (p["t"] as float) - dt
		if (p["t"] as float) <= 0:
			var mix: Array = (Stages.LCF[_lay.stage_id]["mix"] as Array).filter(
				func(k: String) -> bool: return k != "espinero"
			)
			var e: Enemy = _en.spawn(
				mix[_w.rng.pick_index(mix.size())] as String, p["pos"] as Vector2
			)
			_wave.append(e)
			_w.ev.burst(12, Color("#2a1040"), (p["pos"] as Vector2) - Vector2(0, 6), 60.0)
	_pend = _pend.filter(func(p: Dictionary) -> bool: return (p["t"] as float) > 0)
	if _pend.is_empty() and _wave.all(func(e: Enemy) -> bool: return e.dead):
		_open(center)


func _close(center: Vector2, r: float) -> void:
	state = 1
	_mech.arena_active = true
	var m: TileMapData = _lay.map
	var cx: int = floori(center.x / TileMapData.TS)
	var cy: int = floori(center.y / TileMapData.TS)
	var rr: int = ceili(r + 2.0)
	for y: int in range(cy - rr, cy + rr + 1):
		for x: int in range(cx - rr, cx + rr + 1):
			if x < 2 or y < 2 or x >= m.width - 2 or y >= m.height - 2:
				continue
			var i: int = y * m.width + x
			var t: int = m.tiles[i]
			var d: float = sqrt(float((x - cx) * (x - cx) + (y - cy) * (y - cy)))
			var free: bool = not TileMapData.is_solid_tile(t) and t != 8 and t != 9
			if d > r + RING_IN and d <= r + RING_OUT and free:
				tiles.append(i)
				_orig.append(t)
				m.tiles[i] = 14
	_w.ev.emit_event("repaint", [tiles])
	var n: int = 2 if _lay.stage_id == "b1" else 3 + _w.reg
	var dist: float = (r - SPAWN_INSET) * TileMapData.TS
	for k: int in n:
		var ang: float = (k * 6.283) / n + ANGLE_OFFSET
		var at := center + Vector2(cos(ang) * dist, sin(ang) * dist * SPAWN_Y_SQUASH)
		var t0: float = FIRST_SPAWN + k * SPAWN_STEP
		_pend.append({"pos": at, "t": t0})
		_w.ev.emit_event("telegraph", [at, TELEGRAPH_RADIUS, t0])
	_w.ev.shake(6.0)
	_w.ev.emit_event("noise", [0.5, 300.0, 1.0, 0.06])
	_w.ev.tone(110.0, 0.6, "sawtooth", 0.05, 60.0)
	_w.ev.say("¡Emboscada! Las espinas cerraron la zona: vence a todos para salir", 3.0)


func _open(center: Vector2) -> void:
	state = 2
	_mech.arena_active = false
	for k: int in tiles.size():
		_lay.map.tiles[tiles[k]] = _orig[k]
	_w.ev.emit_event("repaint", [tiles])
	_w.ev.emit_event("exp", [CLEAR_EXP])
	_mech.drop_at(center)
	_w.ev.burst(20, Color("#ffd21a"), center - Vector2(0, 8), 90.0)
	_w.ev.tone(523.0, 0.2, "triangle", 0.05, 0.0)
	_w.ev.tone(784.0, 0.3, "triangle", 0.05, 0.0, 0.12)
	_w.ev.say("¡Zona despejada! Las espinas se retiran", 2.6)
