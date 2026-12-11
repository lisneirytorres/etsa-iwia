extends GdUnitTestSuite
## REQ-CAM-007 a 009 y 011 a 016; P-CAM-03.

const Fx := preload("res://test/support/sim_fixtures.gd")
const B1_INDEX := 3

var _run: RunState
var _ev: GameEvents
var _camp: Camp
var _p: Player


func before_test() -> void:
	_run = RunState.new_run()
	_ev = GameEvents.new()
	_p = Fx.player_at(0, 0)
	_camp = Camp.new(_ev)


func _idle(seconds: float) -> bool:
	var go: bool = false
	for i: int in roundi(seconds / 0.05):
		go = _camp.step(0.05, 0, false, -1, _run, _p) or go
	return go


func test_req_cam_007_008_arrival() -> void:
	_run.hp = 90.0
	var skip: bool = _camp.open(B1_INDEX, _run)
	assert_bool(skip).is_false()
	assert_array(_camp.new_birds).contains_exactly(["mirlo", "guacamayo"])
	assert_bool(_run.has_bird("guacamayo") and _run.has_bird("mirlo")).is_true()
	assert_float(_run.hp).is_equal(100.0)
	assert_int(_camp.next_stage).is_equal(4)
	for i: int in 4:
		var n: int = [0, 2, 4, 7][i]
		var args: Array = [
			(Tuning.PEN[n] as float) * 2.0, 0.3, "triangle", 0.035, 0.0, 0.1 + i * 0.14
		]
		assert_bool(_ev.has("tone", args)).is_true()
	assert_bool(_ev.has("tone", [1600.0, 0.1, "sine", 0.03, 300.0, 0.75])).is_true()
	assert_bool(_ev.has("tone", [900.0, 0.18, "sawtooth", 0.02, -400.0, 1.25])).is_true()


func test_req_cam_007_heal_40_percent() -> void:
	_run.hp = 20.0
	_camp.open(B1_INDEX, _run)
	assert_float(_run.hp).is_equal(60.0)


func test_req_cam_009_offers() -> void:
	_camp.open(B1_INDEX, _run)
	assert_int(_camp.offers.size()).is_equal(2)
	assert_str(_camp.offers[0]["id"]).is_equal("hp")
	assert_str(_camp.offers[1]["id"]).is_equal("poison")
	assert_str(_camp.row_text(0)).is_equal("Vida +20 — 4 chontaduros")
	assert_str(_camp.row_text(2)).is_equal("Continuar ▸ Amazonía Baja · Nivel 2")


func test_req_cam_013_initial_selection() -> void:
	_camp.open(B1_INDEX, _run)
	assert_int(_camp.sel).is_equal(2)
	_run = RunState.new_run()
	_run.cht = 5
	_camp.open(B1_INDEX, _run)
	assert_int(_camp.sel).is_equal(0)


func test_req_cam_013_no_new_birds() -> void:
	_run.grant_bird("guacamayo")
	_run.grant_bird("mirlo")
	assert_bool(_camp.open(B1_INDEX, _run)).is_true()
	_run.cht = 4
	assert_bool(_camp.open(B1_INDEX, _run)).is_false()
	assert_int(_camp.sel).is_equal(2)
	assert_bool(_idle(4.3)).is_false()
	assert_bool(_idle(0.3)).is_true()


func test_req_cam_014_p_cam_03_buy() -> void:
	_run.cht = 9
	_camp.open(B1_INDEX, _run)
	assert_bool(_camp.step(0.05, 0, true, -1, _run, _p)).is_false()
	assert_int(_run.cht).is_equal(9)
	_idle(0.45)
	_camp.step(0.05, 0, true, -1, _run, _p)
	assert_int(_run.cht).is_equal(5)
	assert_int(_run.pk["hp"] as int).is_equal(1)
	assert_float(_run.max_hp).is_equal(120.0)
	assert_str(_camp.row_text(0)).is_equal("✓ Vida +20 — 4 chontaduros")
	assert_bool(_ev.has("tone", [660.0, 0.1, "sine"])).is_true()
	assert_int(_camp.sel).is_equal(1)
	_camp.step(0.05, 0, false, 0, _run, _p)
	assert_int(_run.cht).is_equal(5)
	_camp.step(0.05, 0, false, 1, _run, _p)
	assert_int(_run.cht).is_equal(1)
	assert_int(_camp.sel).is_equal(2)
	assert_bool(_idle(0.6)).is_false()
	assert_bool(_idle(0.15)).is_true()


func test_req_cam_015_cannot_pay() -> void:
	_run.cht = 2
	_camp.open(B1_INDEX, _run)
	_idle(0.5)
	_camp.step(0.05, 0, false, 0, _run, _p)
	assert_int(_run.cht).is_equal(2)
	assert_bool(_ev.has("tone", [140.0, 0.15, "square"])).is_true()
	assert_bool(_run.pk.has("hp")).is_false()


func test_req_cam_016_navigate_and_continue() -> void:
	_camp.open(B1_INDEX, _run)
	_idle(0.5)
	_camp.step(0.05, 1, false, -1, _run, _p)
	assert_int(_camp.sel).is_equal(0)
	_camp.step(0.05, -1, false, -1, _run, _p)
	assert_int(_camp.sel).is_equal(2)
	assert_bool(_camp.step(0.05, 0, true, -1, _run, _p)).is_true()


func test_req_cam_011_thanks_lines() -> void:
	_camp.open(B1_INDEX, _run)
	assert_str(_camp.thanks_title()).is_equal("Las aves que salvaste te agradecen:")
	_run = RunState.new_run()
	_run.grant_bird("guacamayo")
	_run.grant_bird("mirlo")
	_run.cht = 4
	_camp.open(B1_INDEX, _run)
	assert_str(_camp.thanks_title()).is_equal("Tus aves y sus dones siguen contigo.")


## Un ave ganada a mitad del nivel (flag mg_<ave>) también se celebra en el campamento.
func test_req_ave_mid_stage_bird_is_celebrated() -> void:
	_run.grant_bird("mirlo")
	_run.flags.append("mg_mirlo")
	_camp.open(B1_INDEX, _run)
	assert_array(_camp.new_birds).contains_exactly(["mirlo", "guacamayo"])
	assert_bool(_run.flags.has("mg_mirlo")).is_false()
