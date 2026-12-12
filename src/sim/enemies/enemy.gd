class_name Enemy
extends RefCounted
## Datos de un enemigo (Ent del prototipo) y su creación, mkEnt() (L977). La vida, la
## velocidad y el radio base salen de data/personajes.json (Personajes); las tablas de abajo
## son los valores de edits51 que usa la simulación antigua.

const HP_BASE: Dictionary = {
	"sombra": 26.0, "murci": 16.0, "espinero": 34.0, "guardian": 90.0, "jaguar": 520.0, "lazo": 14.0
}
const SPEED_BASE: Dictionary = {
	"sombra": 30.0, "murci": 42.0, "espinero": 0.0, "guardian": 22.0, "jaguar": 50.0, "lazo": 34.0
}
const RADIUS: Dictionary = {
	"sombra": 6.0, "murci": 5.0, "espinero": 6.0, "guardian": 8.0, "jaguar": 13.0, "lazo": 5.0
}
const TUTORIAL_STAGE: int = 1

var kind: String = ""
var pos: Vector2 = Vector2.ZERO
var knock: Vector2 = Vector2.ZERO
var hp: float = 1.0
var max_hp: float = 1.0
var r: float = 6.0
var spd: float = 0.0
var st: String = ""
var t: float = 0.0
var cd: float = 0.0
var hc: float = 0.0
var flash: float = 0.0
var poison_t: float = 0.0
var bleed_t: float = 0.0
var burn_t: float = 0.0
var dot: float = 0.0
var stun: float = 0.0
var mark: float = 0.0
var aim: Vector2 = Vector2.RIGHT
var anchor: Vector2 = Vector2.ZERO
var dead: bool = false
var elite: bool = false
var oc: float = 0.0
var ph: int = 0
## Emboscado de corteza: largo de la lengua, destino del camuflaje y si mira a la izquierda.
var tongue: float = 0.0
var camo_to: Vector2 = Vector2.ZERO
var face_left: bool = false
## Subregión del meganivel donde espera (-1 = ninguna; nlShoot).
var zone: int = -1


## mkEnt(k, x, y): vida y velocidad según región, élite y tutorial.
static func make(k: String, p: Vector2, stage_index: int, reg: int, rng: GameRng) -> Enemy:
	var e := Enemy.new()
	e.kind = k
	e.pos = p
	var late: bool = stage_index == 8 or stage_index == 9
	var elite_chance: float = 0.3 if stage_index == 9 else 0.2
	e.elite = late and rng.randf() < elite_chance and k != "jaguar" and k != "lazo"
	var m: float = (1.45 if reg != 0 else 1.0) * (1.6 if e.elite else 1.0)
	m *= 0.45 if stage_index == TUTORIAL_STAGE else 1.0
	m *= 1.2 if late else 1.0
	var vida: float = Personajes.enemigo(k, "vida")
	e.hp = vida if k == "jaguar" else vida * m
	e.max_hp = e.hp
	e.r = Personajes.enemigo(k, "radio")
	e.spd = Personajes.enemigo(k, "velocidad") * (1.15 if reg != 0 else 1.0)
	e.spd *= 0.5 if stage_index == TUTORIAL_STAGE else 1.0
	e.t = rng.randf_range(0.0, 1.0)
	e.cd = rng.randf_range(0.5, 2.0)
	return e


## Punto donde se mide el impacto (14 px sobre los pies si es murciélago, 6 si no).
func hit_point() -> Vector2:
	return pos - Vector2(0, 14 if kind == "murci" else 6)
