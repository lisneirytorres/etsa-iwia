extends GdUnitTestSuite
## Escenario de las cinemáticas como sprites editables (assets/escenario/, SceneryArt).
## Como con los personajes, no se comparan los píxeles: los PNG se pueden redibujar.

## Animaciones que pide el código de cada escena.
const ANIMS: Dictionary = {
	SceneryArt.CIELO: ["noche", "atardecer", "dia", "tormenta"],
	SceneryArt.ASTROS: ["sol_atardecer", "sol_dia", "luna"],
	SceneryArt.ARBOL: ["dia_1", "dia_2", "noche_1", "noche_2"],
	SceneryArt.ARBUSTO:
	[
		"dia_chico_1",
		"dia_chico_2",
		"dia_mediano_1",
		"dia_grande_2",
		"noche_chico_1",
		"noche_chico_2",
		"noche_mediano_1",
		"noche_grande_2"
	],
	SceneryArt.CASA: ["normal", "ruina"],
	SceneryArt.FUEGO: ["fuego"],
	SceneryArt.SUELO: ["suelo"],
	SceneryArt.INTERIOR: ["interior"],
	SceneryArt.GUARIDA: ["guarida"],
	SceneryArt.HAZ: ["haz"],
}

var _g: RecordingGfx


func before_test() -> void:
	_g = RecordingGfx.new()
	_g.begin()


func test_every_scene_has_the_animations_the_game_asks_for() -> void:
	for scene: String in ANIMS:
		for anim: String in ANIMS[scene] as Array:
			var frames: Array[Image] = PixelSpriteBuilder.frames_of(scene, anim)
			assert_int(frames.size()).is_greater(0)
			assert_bool(frames[0].is_invisible()).is_false()
	assert_int(SceneryArt.CIELOS.size()).is_equal(4)


## El tronco se corta en el suelo, sea cual sea el alto del árbol.
func test_tree_ends_on_the_ground() -> void:
	for h: float in [68.0, 80.0, 92.0]:
		_g.begin()
		SceneryArt.tree(_g, "dia_1", 50, h, Scenery.GROUND_Y)
		var im: Dictionary = _g.of("image")[0]
		var bottom: float = (im["at"] as Vector2).y + (im["size"] as Vector2).y
		assert_float(bottom).is_equal(float(Scenery.GROUND_Y))


func test_fire_is_animated() -> void:
	var a: Image = SceneryArt.frame(SceneryArt.FUEGO, "fuego", 0.0)
	var b: Image = SceneryArt.frame(SceneryArt.FUEGO, "fuego", 0.3)
	assert_bool(a == b).is_false()
	# Da la vuelta: el último cuadro lleva otra vez al primero.
	var sf: SpriteFrames = PixelSpriteBuilder.look(SceneryArt.FUEGO)["frames"]
	var loop: float = sf.get_frame_count("fuego") / sf.get_animation_speed("fuego")
	assert_bool(SceneryArt.frame(SceneryArt.FUEGO, "fuego", loop) == a).is_true()


## Mover o teñir el nodo Sprite de una escena cambia cómo la dibuja el juego.
func test_node_changes_reach_the_game() -> void:
	var key: String = "look:" + SceneryArt.CASA
	var saved: Dictionary = PixelSpriteBuilder.look(SceneryArt.CASA)
	SceneryArt.draw(_g, SceneryArt.CASA, "normal", Vector2(100, 126))
	var before: Dictionary = _g.calls[0]
	var edited: Dictionary = saved.duplicate()
	edited["offset"] = (saved["offset"] as Vector2) + Vector2(5, -2)
	edited["modulate"] = Color(1, 0.5, 0.5)
	PixelSpriteBuilder._cache[key] = edited
	_g.begin()
	SceneryArt.draw(_g, SceneryArt.CASA, "normal", Vector2(100, 126))
	PixelSpriteBuilder._cache[key] = saved
	var moved: Vector2 = (_g.calls[0]["at"] as Vector2) - (before["at"] as Vector2)
	assert_vector(moved).is_equal(Vector2(5, -2))
	assert_bool((_g.calls[0]["color"] as Color).is_equal_approx(Color(1, 0.5, 0.5))).is_true()


## El haz de luz se ve casi transparente aunque su PNG sea opaco.
func test_beam_is_faint() -> void:
	var run := RunState.new_run()
	var c := Cinematic.new("c1", run, GameEvents.new())
	for si: int in c.shots.size():
		if c.shots[si].get("beam", false):
			c.cine_to(si, 0)
			break
	CineView.draw(_g, 1, c, run, 0.0, false)
	var faint: Array = _g.of("image").filter(
		func(d: Dictionary) -> bool: return (d["alpha"] as float) < 0.2
	)
	assert_int(faint.size()).is_greater(0)
	assert_float(_g.global_alpha).is_equal(1.0)
