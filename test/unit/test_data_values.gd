extends GdUnitTestSuite
## REQ-ALC-002, 003 y 005, y valores clave de los datos copiados del prototipo.


func _stage(i: int) -> Dictionary:
	return Stages.LIST[i]


func test_req_alc_002_stage_names_are_literal() -> void:
	var names: Array = []
	for st: Dictionary in Stages.LIST:
		names.append(st["n"])
	(
		assert_array(names)
		. is_equal(
			[
				"Pesadilla (cinemática)",
				"Tutorial",
				"La verdad (cinemática)",
				"Amazonía Baja · Nivel 1",
				"Amazonía Baja · Nivel 2",
				"Amazonía Baja · Nivel 3",
				"Nivel 4 · Mini jefe: Emboscado de corteza",
				"Reflexión con las aves (cinemática)",
				"Amazonía Alta · Nivel 5",
				"Amazonía Alta · Nivel 6 (meganivel)",
				"Encuentro con Iwia (cinemática)",
				"Pelea con Iwia",
				"Final y créditos",
			]
		)
	)


func test_req_alc_001_stage_ids_in_order() -> void:
	var ids: Array = []
	for st: Dictionary in Stages.LIST:
		ids.append(st["id"])
	assert_array(ids).is_equal(
		["c1", "tut", "c3", "b1", "b2", "b3", "mini", "r1", "a1", "a2", "c5", "boss", "end"]
	)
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
	# Los niveles nuevos (Object.assign de LCF) mandan: b1 mide 70 x 16.
	assert_int(Stages.LCF["b1"]["w"]).is_equal(70)
	assert_int(Stages.LCF["a2"]["h"]).is_equal(44)
	assert_array(_stage(3)["sp"]).is_equal(["mirlo", "guacamayo"])
	assert_int(Stages.CANT["nivel2"]).is_equal(14)
	assert_int((Stages.NL["b1"]["map"] as Array).size()).is_equal(16)


func test_tutorial_texts_have_seven_steps() -> void:
	assert_int(Texts.TUT.size()).is_equal(7)
	assert_int(Texts.TUTT.size()).is_equal(7)
	assert_array(Texts.TUTB).is_equal(["joy", "atk", "q", "sh", "rv", "joy", "e"])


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
	# OBS-01 / REQ-FLU-010: edits51 quitó la tarjeta "AMAZONÍA BAJA" del final de La verdad.
	for shot: Dictionary in Texts.CINE["c3"]:
		assert_str(shot.get("card", "") as String).is_not_equal("AMAZONÍA BAJA")
	assert_int((Texts.CINE["r1"] as Array).size()).is_greater(0)
