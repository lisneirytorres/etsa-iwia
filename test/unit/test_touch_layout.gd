extends GdUnitTestSuite
## REQ-TEC-003…007 (escala, canaletas, vertical) y REQ-CTL-017…024 (táctil).


func _lay(size: Vector2, touch: bool, scene: String = "top", stage: String = "b1") -> TouchLayout:
	var l := TouchLayout.new()
	l.css_size = size
	l.touch_on = touch
	l.scene = scene
	l.stage_id = stage
	return l


func _ids(l: TouchLayout) -> Array[String]:
	var out: Array[String] = []
	for b: Dictionary in l.ui()["buttons"] as Array:
		out.append(b["id"] as String)
	return out


func test_req_tec_004_integer_scale_on_desktop() -> void:
	var b: Dictionary = _lay(Vector2(1280, 720), false).scale_box()
	assert_float(b["k"] as float).is_equal(4.0)
	assert_float(b["ox"] as float).is_equal(0.0)
	var c: Dictionary = _lay(Vector2(1000, 700), false).scale_box()
	assert_float(c["k"] as float).is_equal(3.0)
	assert_float(c["ox"] as float).is_equal(20.0)
	assert_float(c["oy"] as float).is_equal(80.0)


func test_req_tec_005_fractional_scale_when_tight() -> void:
	var b: Dictionary = _lay(Vector2(700, 380), false).scale_box()
	assert_float(b["k"] as float).is_not_equal(floorf(b["k"] as float))


func test_req_tec_006_gutters_800x360() -> void:
	var l := _lay(Vector2(800, 360), true)
	assert_vector(TouchLayout.touch_need(800)).is_equal(Vector2(112, 112))
	assert_float(TouchLayout.right_safe(800)).is_equal(48.0)
	var b: Dictionary = l.scale_box()
	# La canaleta derecha crece a 128 px para que los 8 botones quepan separados (D-26):
	# 2 columnas de radio 26 con 12 px entre ellas, más 12 px de márgenes. Quedan
	# 800 - 48 - 112 - 128 = 512 px para el juego.
	assert_float(b["k"] as float).is_equal_approx(512.0 / 320.0, 0.0001)
	assert_float(b["ox"] as float).is_equal(112.0)
	assert_float(b["oy"] as float).is_equal(floorf((360.0 - 180.0 * 512.0 / 320.0) / 2.0))


func test_req_tec_007_vertical_only_in_touch() -> void:
	assert_bool(_lay(Vector2(360, 800), true).vertical()).is_true()
	assert_bool(_lay(Vector2(360, 800), false).vertical()).is_false()
	assert_bool(_lay(Vector2(800, 360), true).vertical()).is_false()


func test_to_game_maps_screen_to_internal_pixels() -> void:
	var l := _lay(Vector2(1280, 720), false)
	assert_vector(l.to_game(Vector2(640, 360))).is_equal(Vector2(160, 90))
	assert_vector(l.to_game(Vector2(0, 0))).is_equal(Vector2(0, 0))


func test_req_ctl_019_buttons_in_4_1_with_amulet() -> void:
	var l := _lay(Vector2(800, 360), true)
	l.has_amulet = true
	l.manual_reload = true
	assert_array(_ids(l)).contains_exactly(
		["p", "atk", "sh", "rv", "e", "f", "g", "q", "pal", "r", "rel"]
	)
	var labels: Array[String] = []
	for b: Dictionary in l.ui()["buttons"] as Array:
		labels.append(b["l"] as String)
	assert_array(labels).contains(["Revivir", "Hablar", "Abrir", "Cosechar", "Comer", "Pausa"])


func test_req_ctl_019_tutorial_has_skip_and_no_reload() -> void:
	var l := _lay(Vector2(800, 360), true, "top", "tut")
	assert_array(_ids(l)).contains_exactly(
		["p", "skip", "atk", "sh", "rv", "e", "f", "g", "q", "r"]
	)
	l.has_dash = true
	assert_array(_ids(l)).contains_exactly(
		["p", "skip", "atk", "jmp", "sh", "rv", "e", "f", "g", "q", "r"]
	)


func test_req_ctl_022_skip_in_cinematics_and_dialogs() -> void:
	assert_array(_ids(_lay(Vector2(800, 360), true, "cine"))).contains_exactly(["skip"])
	var d := _lay(Vector2(800, 360), true)
	d.overlay = "dialog"
	assert_array(_ids(d)).contains_exactly(["skip"])
	assert_array(_ids(_lay(Vector2(800, 360), true, "title"))).is_empty()
	assert_array(_ids(_lay(Vector2(800, 360), true, "camp"))).is_empty()
	var p := _lay(Vector2(800, 360), true)
	p.overlay = "pause"
	assert_array(_ids(p)).is_empty()


func test_req_ctl_020_min_radius_on_small_phone() -> void:
	for size: Vector2 in [Vector2(640, 320), Vector2(800, 360), Vector2(1280, 720)]:
		var l := _lay(size, true)
		l.has_amulet = true
		l.manual_reload = true
		l.has_dash = true
		for b: Dictionary in l.ui()["buttons"] as Array:
			assert_float(b["r"] as float).is_greater_equal(22.0)
		assert_float(l.ui()["jr"] as float).is_greater_equal(22.0)


func test_attack_is_the_biggest_button() -> void:
	var l := _lay(Vector2(1280, 720), true)
	var r_atk: float = 0.0
	var r_q: float = 0.0
	for b: Dictionary in l.ui()["buttons"] as Array:
		if b["id"] == "atk":
			r_atk = b["r"]
		if b["id"] == "q":
			r_q = b["r"]
	assert_float(r_atk).is_greater_equal(r_q)


func test_buttons_stay_right_of_the_game() -> void:
	var l := _lay(Vector2(800, 360), true)
	var g: Rect2 = l.game_rect()
	for b: Dictionary in l.ui()["buttons"] as Array:
		if b["id"] != "p":
			assert_float(b["x"] as float).is_greater(g.end.x)
	assert_float(l.ui()["jx"] as float).is_less(g.position.x)


func test_req_ctl_020_hit_radius_is_1_2() -> void:
	var l := _lay(Vector2(800, 360), true)
	var b: Dictionary = (l.ui()["buttons"] as Array)[0]
	var c := Vector2(b["x"] as float, b["y"] as float)
	var r: float = b["r"]
	assert_str(l.hit(c)["id"] as String).is_equal(b["id"] as String)
	assert_str(l.hit(c + Vector2(r * 1.15, 0))["id"] as String).is_equal(b["id"] as String)
	assert_bool(l.hit(Vector2(400, 180)).is_empty()).is_true()


func test_req_ctl_018_joystick_zone_and_drag() -> void:
	var l := _lay(Vector2(800, 360), true)
	assert_bool(l.in_joystick_zone(Vector2(100, 200))).is_true()
	assert_bool(l.in_joystick_zone(Vector2(700, 200))).is_false()
	(
		assert_bool(_lay(Vector2(800, 360), true, "title").in_joystick_zone(Vector2(100, 200)))
		. is_false()
	)
	var small: Dictionary = TouchLayout.joystick_drag(Vector2(100, 100), Vector2(104, 100), 40)
	assert_vector(small["tilt"] as Vector2).is_equal(Vector2(0.1, 0))
	assert_vector(small["base"] as Vector2).is_equal(Vector2(100, 100))
	var far: Dictionary = TouchLayout.joystick_drag(Vector2(100, 100), Vector2(180, 100), 40)
	assert_vector(far["tilt"] as Vector2).is_equal(Vector2(1, 0))
	assert_vector(far["base"] as Vector2).is_equal(Vector2(140, 100))


func test_req_ctl_024_highlight() -> void:
	var l := _lay(Vector2(800, 360), true, "top", "tut")
	assert_str(l.highlight_id(2, "", 0.0)).is_equal(Texts.TUTB[2])
	var b := _lay(Vector2(800, 360), true)
	assert_str(b.highlight_id(-1, "e", 0.2)).is_equal("e")
	assert_str(b.highlight_id(-1, "e", 0.0)).is_equal("")


## En celulares los botones no se tocan: queda al menos 8 px entre bordes (12 px, menos
## lo que Atacar tiene de más) y el juego no tapa la columna de botones.
func test_buttons_never_touch_on_phones() -> void:
	var tams: Array[Vector2] = [
		Vector2(568, 320),
		Vector2(640, 360),
		Vector2(667, 375),
		Vector2(740, 360),
		Vector2(800, 360),
		Vector2(844, 390),
		Vector2(915, 412),
		Vector2(1024, 768)
	]
	for scene: String in ["top", "side"]:
		for size: Vector2 in tams:
			var l := _lay(size, true, scene)
			l.has_amulet = true
			l.manual_reload = true
			l.has_dash = true
			var bs: Array = l.ui()["buttons"]
			var g: Rect2 = l.game_rect()
			for i: int in bs.size():
				var a: Dictionary = bs[i]
				var pa := Vector2(a["x"] as float, a["y"] as float)
				if a["id"] != "p":
					assert_float(pa.x - (a["r"] as float)).is_greater(g.end.x)
				for j: int in range(i + 1, bs.size()):
					var b: Dictionary = bs[j]
					var d: float = pa.distance_to(Vector2(b["x"] as float, b["y"] as float))
					(
						assert_float(d - (a["r"] as float) - (b["r"] as float))
						. override_failure_message(
							"%s %s: %s y %s" % [scene, size, a["id"], b["id"]]
						)
						. is_greater_equal(8.0)
					)


func test_a_touch_between_two_buttons_picks_the_nearest() -> void:
	var l := _lay(Vector2(800, 360), true)
	var bs: Array = l.ui()["buttons"]
	var atk: Dictionary = bs[1]
	var vecino: Dictionary = bs[2]
	var pa := Vector2(atk["x"] as float, atk["y"] as float)
	var pv := Vector2(vecino["x"] as float, vecino["y"] as float)
	# Un poco más cerca del vecino que de Atacar.
	var toque: Vector2 = pa.lerp(pv, 0.55)
	assert_str(l.hit(toque)["id"] as String).is_equal(vecino["id"] as String)
