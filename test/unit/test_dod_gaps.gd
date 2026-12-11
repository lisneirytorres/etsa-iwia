# gdlint: disable=unused-argument,max-public-methods
extends GdUnitTestSuite
## Fase D: casos automáticos de la matriz 14 que no tenían prueba propia.
## REQ-TEC-001, 002, 022 y 024; REQ-CTL-004; REQ-JUG-018; REQ-CMB-015; REQ-OBJ-012 a 014;
## REQ-AVE-010, 016, 018 y 019; REQ-ENE-012; REQ-UI-002, 004 a 006, 008 a 010, 012, 015 y 017;
## REQ-FLU-018; REQ-RIO-011 y 018; REQ-CAM-004 y 010.

const MAIN: String = "res://src/scenes/main.tscn"
const FRAME: float = 1.0 / 60.0

var _g: Node
var _h: Object
var _flow: GameFlow


func before_test() -> void:
	_g = (load(MAIN) as PackedScene).instantiate()
	_g.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_g)
	auto_free(_g)
	(_g.get("rng") as GameRng).set_seed(11)
	_h = _g.get_node("DebugHooks")
	_flow = _g.get("flow")


func _run(sec: float) -> void:
	for i: int in maxi(1, int(sec / FRAME)):
		_g.call("_physics_process", FRAME)


func _start_41() -> StageWorld:
	_h.call("go", 3)
	_run(FRAME)
	_flow.codex_q.clear()
	_h.call("clear_ov")
	return _g.get("world")


func _hud(w: StageWorld) -> RecordingGfx:
	var g := RecordingGfx.new()
	g.begin()
	var tv: TopView = _g.get("top_view")
	tv.draw(g)
	var hud := HudView.new()
	hud.draw(g, w, tv.painter)
	OverlayView.draw(g, _flow, false)
	return g


func _texts_with(g: RecordingGfx, part: String) -> PackedStringArray:
	var out := PackedStringArray()
	for s: String in g.texts:
		if part in s:
			out.append(s)
	return out


# ---------------------------------------------------------------- 02 presentación
func test_tec_001_internal_buffer_is_320x180() -> void:
	var vp: SubViewport = _g.get("_viewport")
	assert_vector(Vector2(vp.size)).is_equal(Vector2(320, 180))
	assert_int(Gfx.W).is_equal(320)
	assert_int(Gfx.H).is_equal(180)


func test_tec_002_etsa_sprite_and_tile_size() -> void:
	var g := RecordingGfx.new()
	g.begin()
	Sprites.top_scene = true
	Sprites.amu_worn = false
	Sprites.draw_etsa(g, Vector2(100, 120), 0, false, false)
	var img: Dictionary = g.of("image")[0]
	assert_vector(img["size"] as Vector2).is_equal(Vector2(23, 32))
	assert_vector(img["at"] as Vector2).is_equal(Vector2(89, 89))
	assert_int(TileMapData.TS).is_equal(16)


func _ops_before_player(w: StageWorld, dy: float) -> int:
	var e: Enemy = w.enemies.list[0]
	e.pos = w.player.pos + Vector2(0, dy)
	var tv: TopView = _g.get("top_view")
	var g := RecordingGfx.new()
	g.begin()
	tv.draw(g)
	for i: int in g.calls.size():
		if (g.calls[i]["size"] as Vector2) == Vector2(23, 32):
			return i
	return -1


func test_tec_022_actors_are_drawn_by_depth(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	var above: int = _ops_before_player(w, -4)
	var below: int = _ops_before_player(w, 4)
	# Con la sombra debajo, se dibuja después de Etsa (encima): hay menos operaciones antes.
	assert_int(below).is_less(above)


func test_tec_024_camera_catches_up_and_centers(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.player.pos = Vector2(400, 120)
	var f := InputFrame.new()
	for i: int in 120:
		w.step(0.05, f)
	var want := Vector2(400 - 160, 120 - 10 - 90)
	assert_float(w.cam.distance_to(want)).is_less(1.0)


# ---------------------------------------------------------------- 03 controles
func test_ctl_004_touch_attack_aims_at_the_nearest_enemy(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	var e: Enemy = w.enemies.list[0]
	e.pos = w.player.pos + Vector2(-100, 0)
	var others: Array[Enemy] = [e]
	var aim: Vector2 = w.combat.aim_dir(w.player, 0.0, others, Vector2.ZERO, false)
	assert_float(aim.x).is_less(-0.99)


# ---------------------------------------------------------------- 04 y 05
func test_jug_018_the_clock_stops_in_the_pause(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_start_41()
	_run(1.0)
	var t0: float = _flow.run.time
	_flow.overlay = "pause"
	_run(30.0)
	assert_float(_flow.run.time).is_equal_approx(t0, 0.001)


func test_cmb_015_the_tantar_blocks_a_shadow(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	var p: Player = w.player
	p.shield_up = true
	p.facing = Vector2.RIGHT
	p.inv = 0.0
	p.stamina = Player.STAMINA_MAX
	var hp0: float = w.run.hp
	var hurt: bool = p.hurt(10.0, p.pos + Vector2(20, 0), w.run, "b1", w.ev)
	assert_bool(hurt).is_false()
	assert_float(w.run.hp).is_equal(hp0)
	assert_float(p.stamina).is_equal(Player.STAMINA_MAX - 12.0)


# ---------------------------------------------------------------- 06 objetos (mapa 4.1)
func test_obj_012_013_014_chest_ring_secret_path_and_eye(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	var m: TileMapData = w.lay.map
	var gen: MapGenResult = w.lay.gen
	assert_int(gen.sealed_gates.size()).is_greater(0)
	for i: int in gen.sealed_gates:
		assert_int(m.tiles[i]).is_equal(14)
		assert_bool(TileMapData.is_solid_tile(14)).is_true()
	var secret: int = 0
	for t: int in m.tiles:
		if t == 16:
			secret += 1
	assert_int(secret).is_greater(0)
	assert_bool(TileMapData.is_solid_tile(16)).is_false()
	assert_int(gen.eye_index).is_greater_equal(0)
	var ex: int = gen.eye_index % m.width
	var ey: int = gen.eye_index / m.width
	var gx: float = 0.0
	var gy: float = 0.0
	for i: int in gen.sealed_gates:
		gx += i % m.width
		gy += i / m.width
	gx /= gen.sealed_gates.size()
	gy /= gen.sealed_gates.size()
	var d: float = Vector2(ex, ey).distance_to(Vector2(gx, gy))
	assert_float(d).is_between(2.5, 7.0)
	var reach: bool = false
	for q: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var t: int = m.tile(ex + q.x, ey + q.y)
		if not TileMapData.is_solid_tile(t) and t != 8 and t != 9:
			reach = true
	assert_bool(reach).is_true()


# ---------------------------------------------------------------- 07 aves
func test_ave_010_skipping_the_truth_gives_the_amulet_and_3_calls(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_h.call("go", 2)
	_run(0.5)
	(_g.get("router") as InputRouter).key_event("Tab", true, false)
	_run(0.2)
	assert_int(_flow.stage_index).is_equal(3)
	assert_bool(_flow.run.has_amulet()).is_true()
	assert_int(_flow.run.dove).is_equal(3)


func test_ave_016_dove_slot_dims_without_calls(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.run.dove = 0
	var g: RecordingGfx = _hud(w)
	var dimmed: bool = false
	for c: Dictionary in g.calls:
		if is_equal_approx(c["alpha"] as float, 0.35):
			dimmed = true
	assert_bool(dimmed).is_true()


func test_ave_018_019_my_birds_pages(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.run.dove = 2
	w.run.birds.clear()
	_flow.overlay = "aves"
	_flow.av_page = 0
	var g: RecordingGfx = _hud(w)
	assert_bool(g.has_text("Yápankam, la paloma")).is_true()
	assert_bool(g.has_text("Llamadas a Yápankam: 2 de 3")).is_true()
	assert_int(_texts_with(g, "???").size()).is_equal(4)
	_flow.av_page = 1
	g = _hud(w)
	assert_bool(g.has_text("Pág. 2/2")).is_true()
	assert_int(_texts_with(g, "???").size()).is_equal(5)


# ---------------------------------------------------------------- 08 enemigos
## freeSpot() puede fallar en sus 40 intentos (igual que en el .tsx): se piden 3 enemigos
## y en la mayoría de las partidas aparecen los 3, siempre a 140 px o más de Etsa.
func test_ene_012_initial_spawn_in_the_4_1(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	assert_int(Stages.LCF["b1"]["n0"] as int).is_equal(3)
	var threes: int = 0
	for s: int in 20:
		(_g.get("rng") as GameRng).set_seed(100 + s)
		var w: StageWorld = _start_41()
		var n: int = 0
		for e: Enemy in w.enemies.list:
			if e.kind != "lazo":
				n += 1
				assert_float(e.pos.distance_to(w.lay.player_start)).is_greater_equal(140.0)
				assert_bool(e.kind in ["sombra", "murci"]).is_true()
		assert_int(n).is_less_equal(3)
		if n == 3:
			threes += 1
	assert_int(threes).is_greater_equal(10)


# ---------------------------------------------------------------- 09 HUD
func test_ui_002_clock_and_menu_button(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	assert_str(HudView.fmt(75.0)).is_equal("1:15")
	var g: RecordingGfx = _hud(w)
	assert_int(g.button_at(Vector2(10, 8))).is_equal(HudView.MENU_BUTTON)
	var f := InputFrame.new()
	f.click = true
	f.button = HudView.MENU_BUTTON
	_flow.update(0.016, f)
	assert_str(_flow.overlay).is_equal("pause")


func test_ui_004_005_006_panel_texts(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.run.max_hp = 100.0
	w.run.hp = 52.3
	w.player.ammo = 4
	w.run.ammo_max = 8
	w.player.weapon = 0
	w.run.level = 2
	var g: RecordingGfx = _hud(w)
	assert_bool(g.has_text("53/100")).is_true()
	assert_bool(g.has_text("4/8")).is_true()
	assert_bool(g.has_text("Nv 2")).is_true()


func test_ui_008_minimap_hides_the_chest_until_seen(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.mech.chest_seen = false
	var gold: int = 0
	var chest_dots: int = 0
	var chest: Vector2 = Vector2.ZERO
	for n: Dictionary in w.mech.npcs:
		if n["k"] == "cofre":
			chest = n["pos"]
	var g: RecordingGfx = _hud(w)
	for c: Dictionary in g.calls:
		if (
			c["op"] == "rect"
			and (c["color"] as Color) == HudView.C_GOLD
			and (c["at"] as Vector2).x > 260
		):
			gold += 1
		if c["op"] == "rect" and (c["color"] as Color) == Color("#5ae8d0"):
			chest_dots += 1
	assert_int(gold).is_greater(0)
	w.player.pos = chest
	w.mech.chest_seen = true
	var g2: RecordingGfx = _hud(w)
	var after: int = 0
	for c: Dictionary in g2.calls:
		if c["op"] == "rect" and (c["color"] as Color) == Color("#5ae8d0"):
			after += 1
	assert_int(after).is_greater(chest_dots)


func test_ui_009_feather_counter(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.birds.feathers[0]["done"] = true
	assert_bool(_hud(w).has_text("Plumas 1/2")).is_true()


## En el .tsx "¡El río te arrastró!" es un texto flotante (L2670), no un aviso: se prueba
## el aviso (say) con ese texto, que es lo que pide el requisito: arriba y 3,2 s como mucho.
func test_ui_010_notice_on_top_and_short(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.ev.say("¡El río te arrastró!", 5.0)
	assert_str(w.say_text).is_equal("¡El río te arrastró!")
	assert_float(w.say_t).is_equal(3.2)
	var g: RecordingGfx = _hud(w)
	assert_bool(g.has_text("¡El río te arrastró!")).is_true()


func test_ui_012_guide_arrow_points_to_offscreen_feather(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	w.cam = Vector2.ZERO
	w.player.pos = Vector2(60, 120)
	var g: RecordingGfx = _hud(w)
	var right: bool = false
	for c: Dictionary in g.of("tri"):
		if (c["at"] as Vector2).x > 290:
			right = true
	assert_bool(right).is_true()


func test_ui_015_codex_overlay_texts(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	_flow.run.seen.erase("nanki")
	_flow.codex("nanki")
	_run(FRAME * 2)
	assert_str(_flow.overlay).is_equal("codex")
	var g: RecordingGfx = _hud(w)
	assert_bool(g.has_text("Códice: Nanki (lanza)")).is_true()
	assert_bool(g.has_text("Enter para continuar")).is_true()


func test_ui_017_codex_queue_order_after_the_tutorial(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_h.call("go", 1)
	_run(FRAME)
	_flow.run.seen.clear()
	_flow.codex("nanki")
	_flow.codex("tantar")
	_flow.run.flags.append("amuleto")
	_flow.go_stage(3)
	_run(FRAME * 2)
	var order: Array[String] = []
	for i: int in 4:
		if _flow.overlay != "codex":
			break
		order.append(_flow.codex_k)
		_flow.overlay = ""
		_run(FRAME * 2)
	assert_array(order).contains_exactly(["nanki", "tantar", "paloma"])


# ---------------------------------------------------------------- 10, 12 y 13
func test_flu_018_cinematic_help_texts() -> void:
	_h.call("go", 0)
	_run(0.5)
	var g := RecordingGfx.new()
	g.begin()
	CineView.draw(g, 1, _flow.cinematic, _flow.run, _flow.s_t, false)
	assert_bool(g.has_text("Tab: saltar")).is_true()
	assert_bool(g.has_text("Shift »  Retroceso ◂  Tab saltar")).is_true()


func test_rio_011_second_river_low_crossing_is_cut(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	var m: TileMapData = w.lay.map
	var water: int = 0
	for y: int in [11, 12]:
		for x: int in range(37, 42):
			if m.tile(x, y) in [8, 9]:
				water += 1
	assert_int(water).is_greater(0)
	var blocked: bool = true
	for x: int in range(37, 42):
		var col_open: bool = true
		for y: int in [11, 12]:
			if not (m.tile(x, y) in [8, 9]) and not TileMapData.is_solid_tile(m.tile(x, y)):
				pass
			else:
				col_open = false
		if col_open:
			blocked = false
	assert_bool(blocked).is_true()


func test_rio_018_exit_ends_the_4_1_into_the_camp(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	for f: Dictionary in w.birds.feathers:
		w.birds.revive(f, w.player, w.run)
	_flow.codex_q.clear()
	_h.call("clear_ov")
	w.player.pos = w.lay.exit_pos
	for i: int in 20:
		if _flow.scene == "camp":
			break
		if _flow.overlay == "lvlup":
			(_g.get("router") as InputRouter).key_event("Digit1", true, false)
		elif _flow.overlay != "":
			_h.call("clear_ov")
		w.player.pos = w.lay.exit_pos
		_run(FRAME * 3)
	assert_str(_flow.scene).is_equal("camp")


func test_cam_004_level_up_text(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	var w: StageWorld = _start_41()
	_flow.run.level = 2
	_flow.overlay = "lvlup"
	_flow.progression.options.assign(["dmg", "hp", "spd"])
	var g: RecordingGfx = _hud(w)
	assert_bool(g.has_text("¡Nivel 2! Elige una mejora (1, 2, 3 o clic)")).is_true()


func test_cam_010_camp_screen(
	do_skip := true, skip_reason := "Retirada: 4.1 antigua (fase final, E5)"
) -> void:
	_start_41()
	_h.call("done")
	_run(FRAME * 2)
	assert_str(_flow.scene).is_equal("camp")
	var g := RecordingGfx.new()
	g.begin()
	CampView.draw(g, 0, _flow, false)
	CampView.draw(g, 1, _flow, false)
	assert_bool(g.has_text("Gasta chontaduros en mejoras")).is_true()
