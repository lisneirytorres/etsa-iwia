class_name RunState
extends RefCounted
## Datos de la partida (Run del prototipo, newRun() L509). snapshot() es la copia profunda
## que se guarda al entrar a cada etapa y se restaura al reintentar (REQ-JUG-014, P-JUG-05).

const AMMO_MAX_START: int = 8
const FIELDS: Array[String] = [
	"level",
	"exp",
	"hp",
	"max_hp",
	"cht",
	"birds",
	"party",
	"pk",
	"dmg",
	"crit",
	"pierce",
	"poison",
	"bleed",
	"burn",
	"ammo_max",
	"dash_mul",
	"shield",
	"bird_dmg",
	"time",
	"revived",
	"kills",
	"seen",
	"flags",
	"dove",
]

var level: int = 1
var exp: int = 0
var hp: float = 100.0
var max_hp: float = 100.0
var cht: int = 0
var birds: Array[String] = []
var party: Array[String] = []
var pk: Dictionary = {}
var dmg: float = 1.0
var crit: float = 0.08
var pierce: int = 0
var poison: int = 0
var bleed: int = 0
var burn: int = 0
var ammo_max: int = AMMO_MAX_START
var dash_mul: float = 1.0
var shield: float = 1.0
var bird_dmg: float = 1.0
var time: float = 0.0
var revived: int = 0
var kills: int = 0
var seen: Array[String] = []
var flags: Array[String] = []
var dove: int = 0


static func new_run() -> RunState:
	var r := RunState.new()
	# Vida de Etsa desde data/personajes.json (REQ-TEC-042).
	r.max_hp = Personajes.num(Personajes.ETSA, "vida", 100.0)
	r.hp = r.max_hp
	return r


func snapshot() -> RunState:
	var copy := RunState.new()
	for f: String in FIELDS:
		var v: Variant = get(f)
		if v is Array:
			copy.set(f, (v as Array).duplicate(true))
		elif v is Dictionary:
			copy.set(f, (v as Dictionary).duplicate(true))
		else:
			copy.set(f, v)
	return copy


func equals(other: RunState) -> bool:
	for f: String in FIELDS:
		if get(f) != other.get(f):
			return false
	return true


func has_bird(sp: String) -> bool:
	return birds.has(sp)


## grant(): agrega el ave una sola vez; el tucán suma 25 % de daño (L586).
func grant_bird(sp: String) -> void:
	if birds.has(sp):
		return
	birds.append(sp)
	if sp == "tucan":
		dmg += 0.25


func has_amulet() -> bool:
	return flags.has("amuleto")


## El reloj de partida nunca baja (P-JUG-07).
func add_time(dt: float) -> void:
	time += maxf(0.0, dt)
