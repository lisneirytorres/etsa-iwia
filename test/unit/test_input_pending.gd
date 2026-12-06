# gdlint: disable=unused-argument
extends GdUnitTestSuite
## REQ-CTL-003 depende de PEND-09 (reposo del mouse); queda skipped.


func test_req_ctl_003_mouse_rest_returns_aim(
	do_skip: bool = true, skip_reason: String = "PEND-09: reposo del mouse (REQ-CTL-003)"
) -> void:
	fail("pendiente")
