class_name Acompanantes
extends Node2D
## Aves que acompañan a Etsa en la vista desde arriba (fols de edits51, rebuildFols L1515 y
## updTop L1808): el halcón caza al enemigo más cercano y la eufonia cura. El hoacín solo
## acompaña (su olor que frena está en EnemigoBody).

const ESPECIES: Array[String] = ["halcon", "eufonia", "hoacin"]
const ALCANCE_HALCON: float = 100.0
const SUELTA_HALCON: float = 130.0
const DANO_HALCON: float = 8.0
const CURA_EUFONIA: float = 8.0
const ESPERA_EUFONIA: float = 8.0

## {sp, pos, fl, cd, tg (EnemigoBody o null)}
var aves: Array[Dictionary] = []
var nivel: Nivel
var _t: float = 0.0


func preparar(n: Nivel) -> void:
	nivel = n
	z_index = 13
	aves.clear()
	var i: int = 0
	for sp: String in n.run.birds:
		if ESPECIES.has(sp):
			var en: Vector2 = n.etsa.global_position + Vector2(-10 - i * 8, -20)
			aves.append({"sp": sp, "pos": en, "fl": float(i), "cd": 1.0 + i, "tg": null})
			i += 1


func paso(dt: float) -> void:
	_t += dt
	var etsa: EtsaBody = nivel.etsa
	var p: Vector2 = etsa.global_position
	for i: int in aves.size():
		var b: Dictionary = aves[i]
		b["fl"] = (b["fl"] as float) + dt * 16
		b["cd"] = (b["cd"] as float) - dt
		var pos: Vector2 = b["pos"]
		if b["sp"] != "halcon":
			# Vuela en óvalo sobre Etsa (14 × 5 px), y la sigue con suavidad (dt * 5).
			var a: float = _t * 1.2 + i * 2.1
			var meta := p + Vector2(cos(a) * 14, -28 + sin(a) * 5)
			b["pos"] = pos + (meta - pos) * minf(1.0, dt * 5)
			if b["sp"] == "eufonia" and b["cd"] <= 0 and nivel.run.hp < nivel.run.max_hp * 0.8:
				b["cd"] = ESPERA_EUFONIA
				etsa.curar(CURA_EUFONIA)
				BirdSystem.chirp(nivel.ev, "eufonia")
			continue
		var tg: EnemigoBody = _objetivo(b)
		if tg != null and tg.datos.dead:
			tg = null
		if tg != null and tg.global_position.distance_to(p) > SUELTA_HALCON:
			tg = null
		if tg == null and b["cd"] <= 0:
			var mejor: float = ALCANCE_HALCON
			for e: EnemigoBody in nivel.enemigos():
				var d: float = e.global_position.distance_to(p)
				if d < mejor:
					mejor = d
					tg = e
			if tg == null:
				b["cd"] = 0.4
		var a2: float = _t * 1.6 + i * 3.1
		var meta2: Vector2 = (
			tg.global_position - Vector2(0, 8)
			if tg != null
			else p + Vector2(cos(a2) * 16, -26 + sin(a2) * 6)
		)
		pos += (meta2 - pos) * minf(1.0, dt * (8.0 if tg != null else 5.0))
		b["pos"] = pos
		if tg != null and pos.distance_to(tg.global_position - Vector2(0, 8)) < 6:
			tg.recibir_golpe(DANO_HALCON * nivel.run.bird_dmg, Vector2.ZERO, "b")
			tg = null
			b["cd"] = 1.1
		b["tg"] = tg


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	for b: Dictionary in aves:
		var tg: EnemigoBody = _objetivo(b)
		var mira: float = tg.global_position.x if tg != null else nivel.etsa.global_position.x
		var pos: Vector2 = b["pos"]
		BirdsDraw.bird(g, pos, b["sp"] as String, b["fl"] as float, mira < pos.x, 1.0)


## El enemigo que persigue el halcón, o null si ya no existe (se liberó al morir).
func _objetivo(b: Dictionary) -> EnemigoBody:
	var v: Variant = b["tg"]
	if v == null or not is_instance_valid(v):
		b["tg"] = null
		return null
	return v as EnemigoBody
