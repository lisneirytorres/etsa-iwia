class_name Progression
extends RefCounted
## Experiencia, subidas de nivel y elección de mejoras (gainExp L591, applyPerk L592,
## openLvlUp L599, L3531). Las subidas pendientes viven aquí y no se pierden al cambiar
## de etapa (OBS-15, P-FLU-04).

const EXP_BASE: int = 30
const EXP_PER_LEVEL: int = 22
const HP_PER_LEVEL: float = 4.0
const HEAL_PER_LEVEL: float = 15.0
const OPTIONS: int = 3

var pending: int = 0
var options: Array[String] = []
var is_open: bool = false

var _ev: GameEvents
var _rng: GameRng


func _init(ev: GameEvents, rng: GameRng) -> void:
	_ev = ev
	_rng = rng


static func next_exp(run: RunState) -> int:
	return EXP_BASE + run.level * EXP_PER_LEVEL


static func perk_name(id: String) -> String:
	for p: Dictionary in Perks.LIST:
		if p["id"] == id:
			return p["n"]
	return id


static func perk_max(id: String) -> int:
	for p: Dictionary in Perks.LIST:
		if p["id"] == id:
			return p["max"]
	return 0


func gain_exp(run: RunState, n: int) -> void:
	run.exp += n
	while run.exp >= next_exp(run):
		run.exp -= next_exp(run)
		run.level += 1
		run.max_hp += HP_PER_LEVEL
		run.hp = minf(run.max_hp, run.hp + HEAL_PER_LEVEL)
		pending += 1


func open_level_up(run: RunState) -> void:
	var pool: Array[String] = []
	for p: Dictionary in Perks.LIST:
		var id: String = p["id"]
		if (run.pk.get(id, 0) as int) >= (p["max"] as int):
			continue
		if id == "dash" and not run.has_bird("ermitano"):
			continue
		if id == "bird" and not run.has_bird("halcon"):
			continue
		pool.append(id)
	options.clear()
	while options.size() < OPTIONS and pool.size() > 0:
		var i: int = _rng.pick_index(pool.size())
		options.append(pool[i])
		pool.remove_at(i)
	is_open = true
	_ev.tone(523.0, 0.15, "triangle", 0.05, 0.0)
	_ev.tone(784.0, 0.25, "triangle", 0.05, 0.0, 0.12)


func choose(i: int, run: RunState, p: Player) -> void:
	if not is_open or i < 0 or i >= options.size():
		return
	var id: String = options[i]
	apply_perk(id, run, p, _ev)
	pending = maxi(0, pending - 1)
	is_open = false
	_ev.tone(784.0, 0.2, "triangle", 0.05, 0.0)
	_ev.say(perk_name(id) + " ✓", 1.6)


static func apply_perk(id: String, run: RunState, p: Player, ev: GameEvents) -> void:
	run.pk[id] = (run.pk.get(id, 0) as int) + 1
	match id:
		"hp":
			run.max_hp += 20.0
			run.hp += 20.0
		"dmg":
			run.dmg += 0.12
		"crit":
			run.crit += 0.06
		"pierce":
			run.pierce += 1
		"poison":
			run.poison += 1
			ev.emit_event("codex", ["flechas"])
		"bleed":
			run.bleed = 1
		"burn":
			run.burn = 1
		"ammo":
			run.ammo_max += 3
			if p != null:
				p.ammo += 3
		"dash":
			run.dash_mul *= 0.8
		"bird":
			run.bird_dmg += 0.5
		"shield":
			run.shield += 0.6
