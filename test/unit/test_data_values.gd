extends GdUnitTestSuite
## REQ-ALC-002, 003 y 005, y valores clave de los datos copiados del prototipo.


func _stage(i: int) -> Dictionary:
	return Stages.LIST[i]


func test_req_alc_002_stage_names_are_literal() -> void:
	var names: Array = []
	for i: int in 4:
		names.append(_stage(i)["n"])
	(
		assert_array(names)
		. is_equal(
			[
				"1. Pesadilla (cinemática)",
				"2. Tutorial: tras la paloma",
				"3. La verdad (cinemática)",
				"4.1 Baja: Río crecido",
			]
		)
	)


func test_req_alc_001_stage_ids_in_order() -> void:
	var ids: Array = []
	for st: Dictionary in Stages.LIST:
		ids.append(st["id"])
	assert_array(ids.slice(0, 5)).is_equal(["c1", "tut", "c3", "b1", "b2"])
	assert_int(Stages.LIST.size()).is_equal(13)


func test_req_alc_003_legend_facts_in_credits() -> void:
	var start: int = Texts.CREDITS.find("DE LA LEYENDA")
	(
		assert_array(Texts.CREDITS.slice(start + 1, start + 6))
		. is_equal(
			[
				"Iwia mató a los padres de Etsa y lo crio como suyo.",
				"Iwia se comía a las aves; Etsa las cazaba para él.",
				"La paloma Yápankam le contó la verdad.",
				"Etsa revivió a las aves soplando sus plumas.",
				"Etsa venció a Iwia.",
			]
		)
	)


func test_req_alc_003_info_page_is_legend_and_invention() -> void:
	var page: Array = Texts.INFO[1]
	assert_str(page[0]).is_equal("LEYENDA E INVENCIÓN")
	assert_int(page.size()).is_equal(11)


func test_req_alc_005_nine_species_in_order() -> void:
	(
		assert_array(Birds.SPL)
		. is_equal(
			[
				"guacamayo",
				"mirlo",
				"vencejo",
				"ermitano",
				"carpintero",
				"halcon",
				"eufonia",
				"tucan",
				"hoacin",
			]
		)
	)
	for sp: String in Birds.SPL:
		var ab: Dictionary = Birds.AB[sp]
		assert_bool(ab.has("n") and ab.has("sci")).is_true()
	assert_str(Birds.AB["guacamayo"]["sci"]).is_equal("Ara ararauna")


func test_levels_seeds_and_b1_width() -> void:
	assert_int(Stages.LCF["tut"]["seed"]).is_equal(3)
	assert_int(Stages.LCF["b1"]["seed"]).is_equal(11)
	# C10 / OBS-03: LV.b1 manda (60), aunque LCF.b1 diga 64.
	assert_int(Stages.LV["b1"]["w"]).is_equal(60)
	assert_array(_stage(3)["sp"]).is_equal(["guacamayo", "mirlo"])


func test_tutorial_texts_have_seven_steps() -> void:
	assert_int(Texts.TUT.size()).is_equal(7)
	assert_int(Texts.TUTT.size()).is_equal(7)
	assert_array(Texts.TUTB).is_equal(["joy", "atk", "q", "sh", "e", "joy", "e"])


func test_title_options_are_literal() -> void:
	assert_array(Texts.TITLE_OPTS).is_equal(
		["Jugar", "Elegir sección (para el equipo)", "Controles", "Leyenda e invención"]
	)


func test_perks_and_shop() -> void:
	assert_int(Perks.LIST.size()).is_equal(11)
	assert_str(Perks.LIST[0]["n"]).is_equal("Vida +20")
	for item: Dictionary in Shop.LIST:
		assert_bool(item.has("id") and item.has("c")).is_true()


func test_cine_c3_has_no_amazonia_baja_card_in_data_source() -> void:
	# OBS-01: la tarjeta "AMAZONÍA BAJA" existe en el prototipo; el flujo (it. 14) la omite.
	var last: Dictionary = Texts.CINE["c3"][-1]
	assert_str(last["card"]).is_equal("AMAZONÍA BAJA")
