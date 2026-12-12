# gdlint: disable=unused-argument
extends GdUnitTestSuite
## Pendiente C6: queda skipped hasta que se responda. Los pendientes 05 a 11 de Luis se
## cerraron el 2026-12-11 y se prueban en test_decisiones_cerradas.gd.
## do_skip y skip_reason los lee GdUnit4 (por eso se desactiva unused-argument).


func test_pend_c6_new_species_toast(
	do_skip: bool = true, skip_reason: String = "C6: aviso de especie nueva 3,4 s vs tope 3,2 s"
) -> void:
	fail("pendiente")


func test_pending_defaults_follow_prototype() -> void:
	assert_float(Tuning.NEW_SPECIES_TOAST_SECONDS).is_equal(Tuning.TOAST_MAX_SECONDS)
	assert_float(Tuning.CHEST_REVEAL_PX).is_equal(48.0)
	assert_int(Tuning.TUT_MIN.size()).is_equal(7)
	assert_int(Tuning.TUT_MAX.size()).is_equal(7)
