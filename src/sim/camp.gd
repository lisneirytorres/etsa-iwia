class_name Camp
extends RefCounted
## Campamento tras un nivel (completeStage L628, updCamp L3467, thanks L503).

const HEAL_FRACTION: float = 0.4
const OFFERS: int = 2
const OFFER_STRIDE: int = 3
const LOCK: float = 0.45
const AUTO_EXIT: float = 4.0
const GO_DELAY: float = 0.7
const THANKS_NOTES: Array[int] = [0, 2, 4, 7]

var new_birds: Array[String] = []
## {"id": String, "c": int}
var offers: Array[Dictionary] = []
var bought: Array[String] = []
var sel: int = 0
var next_stage: int = 0

var _ev: GameEvents
var _lock: float = 0.0
var _auto: float = 0.0
var _go: float = 0.0


func _init(ev: GameEvents) -> void:
	_ev = ev


## Devuelve true si no hay nada que mostrar y se pasa directo a la siguiente etapa.
func open(stage_index: int, run: RunState) -> bool:
	var st: Dictionary = Stages.LIST[stage_index]
	new_birds.clear()
	# Las aves ganadas a mitad de la etapa (el ermitaño al revivirlo) traen la marca mg_<ave>.
	for sp: String in st.get("sp", []) as Array:
		if not run.has_bird(sp) or run.flags.has("mg_" + sp):
			new_birds.append(sp)
	for f: String in run.flags.duplicate():
		if f.begins_with("mg_"):
			run.flags.erase(f)
	for sp: String in new_birds:
		run.grant_bird(sp)
	thanks(_ev, new_birds)
	next_stage = stage_index + 1
	bought.clear()
	run.hp = minf(run.max_hp, run.hp + run.max_hp * HEAL_FRACTION)
	var pool: Array[Dictionary] = []
	for s: Dictionary in Shop.LIST:
		var id: String = s["id"]
		if Progression.perk_max(id) > 0 and (run.pk.get(id, 0) as int) < Progression.perk_max(id):
			pool.append(s)
	offers.clear()
	var k: int = stage_index
	while offers.size() < OFFERS and pool.size() > 0:
		var j: int = k % pool.size()
		offers.append(pool[j])
		pool.remove_at(j)
		k += OFFER_STRIDE
	_lock = LOCK
	_go = 0.0
	var fa: int = _first_affordable(run)
	if new_birds.is_empty():
		sel = offers.size()
		_auto = AUTO_EXIT
	else:
		sel = fa if fa >= 0 else offers.size()
		_auto = 0.0
	return new_birds.is_empty() and fa < 0


## Melodía de agradecimiento (REQ-CAM-008).
static func thanks(ev: GameEvents, birds: Array[String]) -> void:
	if birds.is_empty():
		return
	for i: int in THANKS_NOTES.size():
		var f: float = (Tuning.PEN[THANKS_NOTES[i]] as float) * 2.0
		ev.tone(f, 0.3, "triangle", 0.035, 0.0, 0.1 + i * 0.14)
	for i: int in birds.size():
		BirdSystem.chirp(ev, birds[i], 0.75 + i * 0.5)
		BirdSystem.chirp(ev, birds[i], 1.0 + i * 0.5)


func _first_affordable(run: RunState) -> int:
	for i: int in offers.size():
		if not bought.has(offers[i]["id"] as String) and run.cht >= (offers[i]["c"] as int):
			return i
	return -1


## nav: -1 arriba, 1 abajo. pick: fila tocada o tecla 1/2 (-1 si ninguna).
## Devuelve true cuando hay que pasar a la siguiente etapa.
func step(dt: float, nav: int, confirm: bool, pick: int, run: RunState, p: Player) -> bool:
	run.add_time(dt)
	_lock -= dt
	var n: int = 1 + offers.size()
	if nav != 0:
		sel = (sel + n + nav) % n
		_auto = 0.0
	var act: bool = confirm
	if pick >= 0 and pick < n:
		sel = pick
		act = true
		_auto = 0.0
	if _go > 0:
		_go -= dt
		if _go <= 0:
			return true
	if _auto > 0 and _lock <= 0:
		_auto -= dt
		if _auto <= 0:
			return true
	if not act or _lock > 0:
		return false
	if sel >= offers.size():
		return true
	var o: Dictionary = offers[sel]
	var id: String = o["id"]
	if bought.has(id):
		return false
	if run.cht >= (o["c"] as int):
		run.cht -= o["c"] as int
		bought.append(id)
		Progression.apply_perk(id, run, p, _ev)
		_ev.tone(660.0, 0.1, "sine", 0.04, 300.0)
		var nx: int = _first_affordable(run)
		sel = nx if nx >= 0 else offers.size()
		_auto = 0.0
		if nx < 0:
			_go = GO_DELAY
	else:
		_ev.tone(140.0, 0.15, "square", 0.03, 0.0)
	return false


func row_text(i: int) -> String:
	if i >= offers.size():
		return "Continuar ▸ " + ((Stages.LIST[next_stage] as Dictionary)["n"] as String)
	var o: Dictionary = offers[i]
	var mark: String = "✓ " if bought.has(o["id"] as String) else ""
	return "%s%s — %d chontaduros" % [mark, Progression.perk_name(o["id"] as String), o["c"]]


func thanks_title() -> String:
	if new_birds.is_empty():
		return "Tus aves y sus dones siguen contigo."
	return "Las aves que salvaste te agradecen:"
