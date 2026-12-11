class_name Mechanisms
extends RefCounted
## Objetos y mecanismos de la vista cenital: chontaduros caídos, palmeras de chonta,
## comer, cofre secreto, ojo de piedra, palanca del atajo y pista de interacción
## (talkNpc L1158, eat L1110, hitSw L2907, openShortcut L2913, L1315-L1321, L3017-L3022).

const TALK_RADIUS: float = 26.0
const FEATHER_RADIUS: float = 14.0
const PALM_RADIUS: float = 22.0
const PALM_FOOT_Y: float = 12.0
const PICK_RADIUS: float = 12.0
const PICK_LIFETIME: float = 20.0
const DROP_CHANCE: float = 0.2
const DROP_CHANCE_GUARDIAN: float = 0.6
const CHEST_REVEAL: float = Tuning.PEND_08_CHEST_REVEAL_PX
const EYE_HINT_RADIUS: float = 80.0
const EAT_HEAL: float = 30.0
const EAT_COOLDOWN: float = 1.0
const SHOW_AFTER_PICK: float = 3.0
const SHOW_AFTER_GIFT: float = 4.0
const CHEST_CHT: int = 3
const CHEST_EXP: int = 25
const COLOR_HARVEST: Color = Color("#ff8a4a")
const COLOR_GOLD: Color = Color("#ffd21a")
const COLOR_EYE: Color = Color("#7cff7a")
const SHORTCUT_SAY: Dictionary = {
	"rio": "¡Bajaste el puente! Ahora hay un atajo de vuelta",
	"ceibo": "¡Soltaste la liana! Ahora hay un atajo hacia abajo",
}
const SHORTCUT_SAY_DEFAULT: String = "¡Atajo abierto! Un camino de vuelta más corto"

var layout: LevelLayout
## {"pos": Vector2, "k": String, "done": bool}
var npcs: Array[Dictionary] = []
## {"pos": Vector2 (copa, y + 2), "id": int}
var palms: Array[Dictionary] = []
var harvested: Array[int] = []
## {"pos": Vector2, "t": float}
var picks: Array[Dictionary] = []
var tut_palm_id: int = -1
var chest_seen: bool = false
var eye_on: bool = false
var arena_active: bool = false
var cht_show: float = 0.0
var eat_cd: float = 0.0
## El tutorial usa tutPicked para avanzar.
var picked_any: bool = false

var _ev: GameEvents
var _rng: GameRng
var _mech: String = ""


func _init(lay: LevelLayout, ev: GameEvents, rng: GameRng) -> void:
	layout = lay
	_ev = ev
	_rng = rng
	_mech = (Stages.LCF[lay.stage_id] as Dictionary).get("mech", "")
	for n: Dictionary in lay.npcs:
		npcs.append({"pos": n["pos"], "k": n["k"], "done": false})
	var m: TileMapData = lay.map
	for y: int in m.height:
		for x: int in m.width:
			if m.tile(x, y) == 6:
				palms.append(
					{
						"pos": Vector2(x * TileMapData.TS + 8, y * TileMapData.TS + 2),
						"id": y * m.width + x
					}
				)


func has_eye() -> bool:
	return layout.eye_index >= 0


func _eye_pending() -> bool:
	return has_eye() and not eye_on


func on_enemy_killed(e: Enemy, stage_id: String) -> void:
	var chance: float = DROP_CHANCE_GUARDIAN if e.kind == "guardian" else DROP_CHANCE
	if _rng.randf() < chance and stage_id != "tut":
		drop_at(e.pos)


func drop_at(pos: Vector2) -> void:
	picks.append({"pos": pos, "t": 0.0})


## Yápankam también revela el cofre (REQ-OBJ-009).
func reveal_chest() -> void:
	if npcs.any(func(n: Dictionary) -> bool: return n["k"] == "cofre"):
		chest_seen = true


func step(dt: float, p: Player, run: RunState) -> void:
	cht_show -= dt
	eat_cd -= dt
	for pk: Dictionary in picks:
		pk["t"] = (pk["t"] as float) + dt
		if (pk["pos"] as Vector2).distance_to(p.pos) < PICK_RADIUS:
			pk["t"] = -99.0
			run.cht += 1
			cht_show = SHOW_AFTER_PICK
			picked_any = true
			_ev.tone(880.0, 0.08, "sine", 0.04, 300.0)
			_ev.emit_event("codex", ["chonta"])
	picks = picks.filter(
		func(pk: Dictionary) -> bool: return pk["t"] >= 0.0 and pk["t"] < PICK_LIFETIME
	)
	if not chest_seen:
		for n: Dictionary in npcs:
			if n["k"] == "cofre" and (n["pos"] as Vector2).distance_to(p.pos) < CHEST_REVEAL:
				chest_seen = true


## Tecla E: hablar con personajes u objetos y, si no hay ninguno, cosechar.
## E habla con quien esté cerca; G (cosechar) cosecha las palmeras (edits51: teclas separadas).
func interact(p: Player, run: RunState, touch: bool, cosechar: bool = false) -> void:
	if not cosechar:
		for n: Dictionary in npcs:
			if not n["done"] and (n["pos"] as Vector2).distance_to(p.pos) < TALK_RADIUS:
				talk_npc(n, run, touch)
				return
		return
	for c: Dictionary in palms:
		if _palm_ready(c, p):
			harvested.append(c["id"] as int)
			run.cht += 2
			cht_show = SHOW_AFTER_GIFT
			_ev.float_text("+2 chontaduro", COLOR_HARVEST, c["pos"] as Vector2)
			_ev.emit_event("codex", ["chonta"])
			_ev.tone(700.0, 0.1, "sine", 0.04, 300.0)


func _palm_ready(c: Dictionary, p: Player) -> bool:
	var id: int = c["id"]
	if id == tut_palm_id or harvested.has(id):
		return false
	return ((c["pos"] as Vector2) + Vector2(0, PALM_FOOT_Y)).distance_to(p.pos) < PALM_RADIUS


## talkNpc() para cofre y palanca; los diálogos con personas son de otras etapas.
func talk_npc(n: Dictionary, run: RunState, touch: bool) -> void:
	if n["done"]:
		return
	var k: String = n["k"]
	if (k == "cofre" or k == "jaula") and _eye_pending():
		if arena_active:
			return
		_ev.say(
			TextVariant.pick(
				"Sellado por espinas de Iwia: dispara al ojo de piedra con la cerbatana",
				"Sellado por espinas de Iwia: toca Atacar mirando al ojo de piedra",
				touch
			),
			3.0
		)
		return
	n["done"] = true
	if k == "cofre":
		chest_seen = true
		run.cht += CHEST_CHT
		cht_show = SHOW_AFTER_GIFT
		_ev.emit_event("exp", [CHEST_EXP])
		_ev.burst(16, COLOR_GOLD, (n["pos"] as Vector2) - Vector2(0, 6), 80.0)
		_ev.tone(523.0, 0.12, "triangle", 0.05, 0.0)
		_ev.tone(784.0, 0.2, "triangle", 0.05, 0.0, 0.1)
		_ev.say("¡Cofre secreto! +3 chontaduros y 25 EXP", 2.6)
	elif k == "palanca":
		open_shortcut()
	else:
		_ev.emit_event("npc", [k])


## eat() (L1110): tecla R o botón Comer. Devuelve true si Etsa comió.
func eat(p: Player, run: RunState, touch: bool) -> bool:
	if eat_cd > 0:
		return false
	if run.cht <= 0:
		_ev.say(
			TextVariant.pick(
				"No tienes chontaduros. Cosecha en las palmeras de chonta (E)",
				"No tienes chontaduros. Cosecha en las palmeras de chonta (toca Hablar)",
				touch
			),
			2.4
		)
		return false
	if run.hp >= run.max_hp:
		_ev.say("Ya tienes la vida llena", 1.4)
		return false
	run.cht -= 1
	cht_show = SHOW_AFTER_PICK
	eat_cd = EAT_COOLDOWN
	p.heal(EAT_HEAL, run, _ev)
	_ev.tone(660.0, 0.1, "sine", 0.04, 200.0)
	return true


## hitSw(): el dardo entró en la casilla del ojo de piedra.
func hit_eye() -> void:
	if not _eye_pending():
		return
	eye_on = true
	var gen: MapGenResult = layout.gen
	for i: int in gen.sealed_gates:
		layout.map.tiles[i] = gen.sealed_open_tile
	_ev.emit_event("repaint", [gen.sealed_gates])
	_ev.burst(16, COLOR_EYE, layout.eye_pos - Vector2(0, 8), 80.0)
	_ev.tone(660.0, 0.15, "triangle", 0.05, 0.0)
	_ev.tone(990.0, 0.3, "triangle", 0.05, 0.0, 0.12)
	_ev.shake(3.0)
	_ev.say("¡Le diste al ojo de piedra! Las espinas del paso secreto se abrieron", 3.0)


func open_shortcut() -> void:
	var gen: MapGenResult = layout.gen
	var w: int = layout.map.width
	for i: int in gen.shortcut_gates:
		layout.map.tiles[i] = gen.shortcut_open_tile
		var at := Vector2((i % w) * TileMapData.TS + 8, floori(float(i) / w) * TileMapData.TS + 8)
		_ev.burst(3, Color("#c9a060"), at, 50.0)
	_ev.emit_event("repaint", [gen.shortcut_gates])
	_ev.tone(220.0, 0.3, "square", 0.04, -80.0)
	_ev.emit_event("thud", [0.07])
	_ev.shake(5.0)
	_ev.say(SHORTCUT_SAY.get(_mech, SHORTCUT_SAY_DEFAULT) as String, 3.0)


## Pista sobre Etsa (REQ-OBJ-008). feathers: {"pos", "done"}.
func hint(p: Player, feathers: Array[Dictionary], touch: bool) -> String:
	var h: String = ""
	for n: Dictionary in npcs:
		if not n["done"] and (n["pos"] as Vector2).distance_to(p.pos) < TALK_RADIUS:
			h = _npc_hint(n["k"] as String, touch)
	if h.is_empty():
		for f: Dictionary in feathers:
			if not f["done"] and (f["pos"] as Vector2).distance_to(p.pos) < FEATHER_RADIUS:
				h = (
					"Soplando..."
					if p.blowing
					else TextVariant.pick("Mantén E: soplar", "Mantén Soplar", touch)
				)
	if h.is_empty():
		for c: Dictionary in palms:
			if _palm_ready(c, p):
				h = TextVariant.pick(
					"E: cosechar chontaduro", "Toca Hablar: cosechar chontaduro", touch
				)
	if h.is_empty() and _eye_pending() and not arena_active:
		if layout.eye_pos.distance_to(p.pos) < EYE_HINT_RADIUS:
			h = TextVariant.pick(
				"Dispara al ojo de piedra (clic o J)", "Toca Atacar mirando al ojo de piedra", touch
			)
	return h


static func _npc_hint(k: String, touch: bool) -> String:
	match k:
		"cofre":
			return TextVariant.pick("E: abrir cofre", "Toca Hablar: abrir cofre", touch)
		"jaula":
			return TextVariant.pick("E: liberar al ave", "Toca Hablar: liberar al ave", touch)
		"palanca":
			return TextVariant.pick("E: mover la palanca", "Toca Hablar: mover la palanca", touch)
	return TextVariant.pick("E: hablar", "Toca Hablar", touch)
