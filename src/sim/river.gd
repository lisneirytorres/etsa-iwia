class_name River
extends RefCounted
## Mecánicas de nivel de la 4.1 (updMech L2677-L2701, fallP L2665): nombres de zona,
## troncos y canoas que bajan con la corriente, caer al río y última posición segura.

const RIDE_X: float = 12.0
const RIDE_Y_PAD: float = 6.0
const FALL_DELAY_RIVER: float = 0.3
const FALL_DELAY: float = 0.12
const FALL_PROBE: float = 5.0
const FALL_DAMAGE_MIN: float = 5.0
const FALL_DAMAGE_FRACTION: float = 0.06
const FALL_INV: float = 1.0
const ZONE_SECONDS: float = 2.6
const COLOR_WATER: Color = Color("#a8d0e0")
const COLOR_EARTH: Color = Color("#2a1a10")
const COLOR_FALL_TEXT: Color = Color("#8ac8ff")

## {"x", "y", "h", "vy", "c"}
var logs: Array[Dictionary] = []
var on_log: bool = false
var last_safe: Vector2 = Vector2.ZERO
var zone_name: String = ""
var zone_t: float = 0.0
var rv_y0: float = 0.0
var rv_y1: float = 0.0

var _lay: LevelLayout
var _ev: GameEvents
var _mech: String = ""
var _fall_t: float = 0.0
var _zones_seen: Array[int] = []


func _init(lay: LevelLayout, ev: GameEvents) -> void:
	_lay = lay
	_ev = ev
	_mech = (Stages.LCF[lay.stage_id] as Dictionary).get("mech", "")
	for lg: Dictionary in lay.logs:
		logs.append(lg.duplicate())
	last_safe = lay.player_start
	rv_y0 = 2.0 * TileMapData.TS
	rv_y1 = (lay.map.height - 2.0) * TileMapData.TS


func _falls(x: float, y: float) -> bool:
	var t: int = _lay.map.tile_at(x, y)
	return t == 8 or t == 9


func step(dt: float, p: Player, run: RunState) -> void:
	zone_t -= dt
	for i: int in _lay.zones.size():
		var z: Dictionary = _lay.zones[i]
		if not _zones_seen.has(i) and (z["pos"] as Vector2).distance_to(p.pos) < (z["r"] as float):
			_zones_seen.append(i)
			zone_name = z["n"]
			zone_t = ZONE_SECONDS
	on_log = false
	for lg: Dictionary in logs:
		lg["y"] = (lg["y"] as float) + (lg["vy"] as float) * dt
		if (lg["y"] as float) > rv_y1:
			lg["y"] = rv_y0 - (lg["h"] as float)
	if _mech == "rio" and p.dash <= 0:
		for lg: Dictionary in logs:
			var top: float = lg["y"]
			var inside_y: bool = p.pos.y >= top - RIDE_Y_PAD
			inside_y = inside_y and p.pos.y <= top + (lg["h"] as float) + RIDE_Y_PAD
			if absf(p.pos.x - (lg["x"] as float)) <= RIDE_X and inside_y:
				on_log = true
				var dy: float = (lg["vy"] as float) * dt
				if not _lay.map.box_hit(p.pos.x, p.pos.y + dy, Player.FEET_RADIUS):
					p.pos.y += dy
				break
	var x: float = p.pos.x
	var y: float = p.pos.y
	var sinking: bool = p.dash <= 0 and not on_log and _falls(x, y)
	if _mech == "rio":
		sinking = sinking and _falls(x - FALL_PROBE, y) and _falls(x + FALL_PROBE, y)
	if sinking:
		_fall_t += dt
		if _fall_t > (FALL_DELAY_RIVER if _mech == "rio" else FALL_DELAY):
			fall(p, run)
		return
	_fall_t = 0.0
	var dry: bool = not on_log and p.dash <= 0 and _lay.map.tile_at(x, y) != 11
	dry = dry and not _falls(x - FALL_PROBE, y) and not _falls(x + FALL_PROBE, y)
	dry = dry and not _falls(x, y - FALL_PROBE) and not _falls(x, y + FALL_PROBE)
	if dry:
		last_safe = p.pos


## fallP(): daño pequeño y vuelta a la última posición segura.
func fall(p: Player, run: RunState) -> void:
	var water: bool = _lay.map.tile_at(p.pos.x, p.pos.y) == 8
	_ev.burst(14, COLOR_WATER if water else COLOR_EARTH, p.pos - Vector2(0, 4), 70.0)
	_ev.emit_event("noise", [0.3, 800.0 if water else 200.0, 1.0, 0.05])
	p.inv = 0.0
	p.blowing = false
	var dmg: float = maxf(FALL_DAMAGE_MIN, GameRng.js_round(run.max_hp * FALL_DAMAGE_FRACTION))
	p.hurt(dmg, p.pos, run, _lay.stage_id, _ev)
	p.pos = last_safe
	p.inv = maxf(p.inv, FALL_INV)
	_fall_t = 0.0
	var txt: String = "¡El río te arrastró!"
	if not water:
		txt = "¡Caíste de la rama!" if _mech == "ceibo" else "¡La losa se hundió!"
	_ev.float_text(txt, COLOR_FALL_TEXT, p.pos - Vector2(0, 34))
