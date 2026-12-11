# gdlint: disable=unused-argument
extends GdUnitTestSuite
## DOD-02: corrida aleatoria larga de la 4.1 sobre la escena real. Teclas al azar (con
## semilla) durante 10 minutos de juego; al morir se reinicia. Comprueba invariantes de
## 01 a 13 en cada cuadro: P-TEC-02/03 (dt y pools), vida acotada, dardos acotados,
## Etsa dentro del mapa y el flujo en una escena conocida.

const MAIN: String = "res://src/scenes/main.tscn"
const GAME_SECONDS: float = 600.0
const FRAME: float = 1.0 / 60.0
const KEYS: Array[String] = [
	"KeyW",
	"KeyA",
	"KeyS",
	"KeyD",
	"KeyJ",
	"KeyE",
	"KeyQ",
	"KeyR",
	"KeyC",
	"KeyV",
	"Space",
	"KeyF",
	"KeyK"
]
const SCENES: Array[String] = ["top", "camp", "cine", "title"]


func test_ten_minutes_of_random_keys_in_the_4_1(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var g: Node = (load(MAIN) as PackedScene).instantiate()
	g.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(g)
	auto_free(g)
	(g.get("rng") as GameRng).set_seed(77)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var hooks: Object = g.get_node("DebugHooks")
	var router: InputRouter = g.get("router")
	var flow: GameFlow = g.get("flow")
	hooks.call("go", 3)
	var held: Dictionary = {}
	var t: float = 0.0
	var deaths: int = 0
	var bad: Array[String] = []
	while t < GAME_SECONDS and bad.is_empty():
		if rng.randf() < 0.2:
			var k: String = KEYS[rng.randi() % KEYS.size()]
			var down: bool = not held.get(k, false)
			held[k] = down
			router.key_event(k, down, false)
		if flow.overlay == "lvlup":
			router.key_event("Digit1", true, false)
		elif flow.overlay == "dead":
			deaths += 1
			hooks.call("go", 3)
		elif flow.overlay != "":
			hooks.call("clear_ov")
		if flow.scene != "top":
			hooks.call("go", 3)
		g.call("_physics_process", FRAME)
		t += FRAME
		var w: StageWorld = g.get("world")
		if w == null:
			continue
		if w.particles.count > ParticlePool.MAX_PARTICLES:
			bad.append("partículas %d" % w.particles.count)
		if w.floats.count > FloatTextPool.MAX_TEXTS:
			bad.append("textos %d" % w.floats.count)
		if w.run.hp < 0 or w.run.hp > w.run.max_hp:
			bad.append("vida %f / %f" % [w.run.hp, w.run.max_hp])
		if w.player.ammo < 0 or w.player.ammo > w.run.ammo_max:
			bad.append("dardos %d" % w.player.ammo)
		var size := Vector2(w.lay.map.width, w.lay.map.height) * TileMapData.TS
		if not Rect2(Vector2.ZERO, size).has_point(w.player.pos):
			bad.append("Etsa fuera del mapa %s" % w.player.pos)
		if not SCENES.has(flow.scene):
			bad.append("escena %s" % flow.scene)
	print("corrida larga: %.0f s de juego, %d muertes" % [t, deaths])
	assert_array(bad).override_failure_message(str(bad)).is_empty()
	assert_float(t).is_greater_equal(GAME_SECONDS)
