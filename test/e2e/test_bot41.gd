# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Iteración 18: bots de punta a punta en la 4.1 (port de pruebas/bot41.js) sobre la escena
## principal real y DebugHooks. Métrica del prototipo: 5 de 5 terminan; ≈21 s el mediocre y
## ≈34 s el decent (DURACIONES.md). ALC-001, DOD-02, DOD-10.

const MAIN: String = "res://src/scenes/main.tscn"
const CAP: float = 80.0
const RUNS: int = 10
## Métrica de regresión de dificultad (DURACIONES.md: 5/5 a ≈21,2 s y 5/5 a ≈34,1 s):
## promedio de las partidas ganadas con un margen de ±30 %. Con 30 semillas el port da
## 29/30 (decent) y 24/30 (mediocre): se exige 9/10 y 7/10 (D-12).
const DECENT_S: float = 34.0
const MEDIOCRE_S: float = 21.0
const MARGIN: float = 0.3

var _game: Node


func before_test() -> void:
	_game = (load(MAIN) as PackedScene).instantiate()
	_game.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_game)
	auto_free(_game)


func _batch(skill: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i: int in RUNS:
		var bot := Bot41.new(_game, skill, 1000 + i)
		var r: Dictionary = bot.play(CAP)
		print(
			(
				"%s %d %s %s t=%.1f hpMin=%.0f caídas=%d bajas=%d"
				% [
					skill,
					i + 1,
					"GANA" if r["win"] else "PIERDE",
					r["reason"],
					r["time"],
					r["hpMin"],
					r["falls"],
					r["kills"]
				]
			)
		)
		out.append(r)
	return out


static func _avg_time(rs: Array[Dictionary]) -> float:
	var s: float = 0.0
	var n: int = 0
	for r: Dictionary in rs:
		if r["win"]:
			s += r["time"] as float
			n += 1
	return s / maxi(1, n)


static func _wins(rs: Array[Dictionary]) -> int:
	return rs.filter(func(r: Dictionary) -> bool: return r["win"]).size()


func test_decent_bots_finish_the_4_1(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var rs: Array[Dictionary] = _batch("decent")
	assert_int(_wins(rs)).override_failure_message(str(rs)).is_greater_equal(RUNS - 1)
	var avg: float = _avg_time(rs)
	print("decent promedio: %.1f s" % avg)
	assert_float(avg).is_between(DECENT_S * (1 - MARGIN), DECENT_S * (1 + MARGIN))


func test_mediocre_bots_finish_the_4_1(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var rs: Array[Dictionary] = _batch("mediocre")
	# El mediocre muere a veces (no retrocede y se mete al río), pero nunca se atasca.
	assert_int(_wins(rs)).override_failure_message(str(rs)).is_greater_equal(RUNS - 3)
	for r: Dictionary in rs:
		assert_str(r["reason"] as String).is_not_equal("timeout")
	var avg: float = _avg_time(rs)
	print("mediocre promedio: %.1f s" % avg)
	assert_float(avg).is_between(MEDIOCRE_S * (1 - MARGIN), MEDIOCRE_S * (1 + MARGIN))
