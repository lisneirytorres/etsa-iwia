# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Pendientes de Luis (plan §1.3 C8): quedan como skipped con su ID hasta que se respondan.
## do_skip y skip_reason los lee GdUnit4 (por eso se desactiva unused-argument).
## Requisitos que dependen de cada pendiente (00-indice.md), para la matriz 14:
## PEND-05: REQ-FLU-003. PEND-06: REQ-FLU-025. PEND-07: REQ-UI-016 y 023, P-UI-04.
## PEND-08: REQ-OBJ-010. PEND-09: REQ-CTL-003 y 004. PEND-10: REQ-TUT-016 y 017.
## PEND-11: REQ-FLU-009.


func test_pend_05_locked_stage_grey(
	do_skip: bool = true, skip_reason: String = "PEND-05: gris de Elegir sección"
) -> void:
	fail("pendiente")


func test_pend_06_release_title_frame(
	do_skip: bool = true, skip_reason: String = "PEND-06: marco del título en release"
) -> void:
	fail("pendiente")


func test_pend_07_invented_codex_footer(
	do_skip: bool = true, skip_reason: String = "PEND-07: pie de los códices inventados"
) -> void:
	fail("pendiente")


func test_pend_08_sealed_chest_distance(
	do_skip: bool = true, skip_reason: String = "PEND-08: distancia del cofre sellado"
) -> void:
	fail("pendiente")


func test_pend_09_mouse_rest(
	do_skip: bool = true, skip_reason: String = "PEND-09: reposo del mouse"
) -> void:
	fail("pendiente")


func test_pend_10_tutorial_step_6(
	do_skip: bool = true, skip_reason: String = "PEND-10: paso 6 del tutorial"
) -> void:
	fail("pendiente")


func test_pend_11_pending_level_up(
	do_skip: bool = true, skip_reason: String = "PEND-11: subida pendiente entre etapas"
) -> void:
	fail("pendiente")


func test_pend_c6_new_species_toast(
	do_skip: bool = true, skip_reason: String = "C6: aviso de especie nueva 3,4 s vs tope 3,2 s"
) -> void:
	fail("pendiente")


func test_pending_defaults_follow_prototype() -> void:
	assert_float(Tuning.NEW_SPECIES_TOAST_SECONDS).is_equal(Tuning.TOAST_MAX_SECONDS)
	assert_float(Tuning.PEND_08_CHEST_REVEAL_PX).is_equal(48.0)
	assert_int(Tuning.TUT_MIN.size()).is_equal(7)
	assert_int(Tuning.TUT_MAX.size()).is_equal(7)
