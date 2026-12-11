# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Fase D: propiedades de la matriz 14 que no tenían prueba que las citara.
## P-ALC-02, P-ALC-03, P-TEC-01, P-CTL-04, P-CMB-02, P-UI-01 y P-UI-02.
## Las de "release sin ganchos" las comprueba la CI (paso de humo sobre los .pck) y la de
## leyenda frente a invento es de revisión manual; ver recursos/plan/cierre/cierre-fase-d.md.

const MAIN: String = "res://src/scenes/main.tscn"
const FRAME: float = 1.0 / 60.0


func _scene() -> Node:
	var g: Node = (load(MAIN) as PackedScene).instantiate()
	g.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(g)
	auto_free(g)
	return g


## P-ALC-02: 10 aves (9 rescatables + Yápankam) y "Aves x/10" nunca pasa de 10.
func test_p_alc_02_ten_birds() -> void:
	assert_int(Birds.SPL.size()).is_equal(9)
	assert_bool(Birds.SPL.has("paloma")).is_false()
	var r := RunState.new_run()
	for sp: String in Birds.SPL:
		r.grant_bird(sp)
		r.grant_bird(sp)
	assert_int(r.birds.size() + 1).is_equal(10)


## P-ALC-03: el campamento de la 4.1 solo llega al completar la 4.1.
func test_p_alc_03_camp_only_after_the_4_1(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var g: Node = _scene()
	var h: Object = g.get_node("DebugHooks")
	var flow: GameFlow = g.get("flow")
	h.call("go", 3)
	for i: int in 600:
		g.call("_physics_process", FRAME)
		assert_str(flow.scene).is_not_equal("camp")
	h.call("done")
	g.call("_physics_process", FRAME)
	assert_str(flow.scene).is_equal("camp")


## P-TEC-01: el búfer interno mide 320 x 180 en todas las escenas.
func test_p_tec_01_buffer_size_in_every_scene(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var g: Node = _scene()
	var h: Object = g.get_node("DebugHooks")
	var flow: GameFlow = g.get("flow")
	var vp: SubViewport = g.get("_viewport")
	for i: int in [0, 1, 2, 3]:
		h.call("go", i)
		g.call("_physics_process", FRAME)
		assert_vector(Vector2(vp.size)).is_equal(Vector2(320, 180))
	h.call("done")
	g.call("_physics_process", FRAME)
	assert_str(flow.scene).is_equal("camp")
	assert_vector(Vector2(vp.size)).is_equal(Vector2(320, 180))


## P-CTL-04: el botón Paloma solo aparece con el amuleto.
func test_p_ctl_04_dove_button_needs_the_amulet() -> void:
	var lay := TouchLayout.new()
	lay.touch_on = true
	lay.scene = "top"
	lay.stage_id = "b1"
	lay.has_amulet = false
	var ids: Array = (lay.ui()["buttons"] as Array).map(
		func(b: Dictionary) -> String: return b["id"]
	)
	assert_array(ids).not_contains(["pal"])
	lay.has_amulet = true
	ids = (lay.ui()["buttons"] as Array).map(func(b: Dictionary) -> String: return b["id"])
	assert_array(ids).contains(["pal"])


## P-CMB-02: en la 4.1 los dardos no se recargan solos.
func test_p_cmb_02_no_auto_reload_in_the_4_1() -> void:
	var ev := GameEvents.new()
	var rng := GameRng.new()
	rng.set_seed(1)
	var c := Combat.new(ev, rng)
	c.begin_stage("b1")
	var p := Player.new()
	var r := RunState.new_run()
	p.ammo = 2
	for i: int in 600:
		c.step_ammo(p, r, 0.05, "b1")
	assert_int(p.ammo).is_equal(2)


## P-UI-01 (duración): ningún aviso de la vista desde arriba pasa de 3,2 s.
func test_p_ui_01_notices_never_exceed_3_2_s(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var g: Node = _scene()
	(g.get_node("DebugHooks") as Object).call("go", 3)
	var w: StageWorld = g.get("world")
	for d: float in [0.5, 2.6, 3.2, 4.0, 99.0]:
		w.ev.say("aviso", d)
		assert_float(w.say_t).is_less_equal(3.2)


## P-UI-02: cada códice se muestra como máximo una vez por partida.
func test_p_ui_02_each_codex_once() -> void:
	var ev := GameEvents.new()
	var rng := GameRng.new()
	var flow := GameFlow.new(ev, rng, false)
	flow.run = GameFlow.preset(3)
	flow.stage_index = 3
	flow.run.seen.clear()
	flow.codex("nanki")
	flow.codex("nanki")
	flow.codex("nanki")
	assert_int(flow.codex_q.count("nanki")).is_equal(1)
