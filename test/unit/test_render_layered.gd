extends GdUnitTestSuite
## LayeredCanvas dibuja de verdad (Gfx sobre CanvasItem) en un SubViewport de 320 x 180.

var _calls: Array[int] = []
var _cine: Cinematic
var _run: RunState
var _flow: GameFlow


func _paint(g: Gfx, layer: int) -> void:
	_calls.append(layer)
	if _cine != null:
		CineView.draw(g, layer, _cine, _run, 1.0, false)
	else:
		MenuView.draw_title(g, layer, _flow, false)
	g.fill_style = Color.RED
	g.fill_arc(10, 10, 5, 0, PI)
	g.stroke_style = Color.WHITE
	g.stroke_ellipse(20, 20, 6, 4)
	g.stroke_arc(30, 30, 5, 0, PI)
	g.line(0, 0, 5, 5)


func _host() -> LayeredCanvas:
	var vp := SubViewport.new()
	vp.size = Vector2i(Gfx.W, Gfx.H)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var lc := LayeredCanvas.new()
	vp.add_child(lc)
	add_child(vp)
	auto_free(vp)
	lc.painter = _paint
	return lc


func before_test() -> void:
	_calls.clear()
	_run = RunState.new_run()
	var rng := GameRng.new()
	rng.set_seed(1)
	_flow = GameFlow.new(GameEvents.new(), rng, false)
	_cine = null


func test_cinematic_draws_both_layers_with_desaturation() -> void:
	var lc: LayeredCanvas = _host()
	_cine = Cinematic.new("c3", _run, GameEvents.new())
	_cine.cine_to(3, 0)
	lc.refresh(CineView.saturation(_cine))
	await await_idle_frame()
	await await_idle_frame()
	assert_bool(_calls.has(0)).is_true()
	assert_bool(_calls.has(1)).is_true()
	assert_float(lc.saturation).is_equal(0.0)


func test_title_draws_without_errors() -> void:
	var lc: LayeredCanvas = _host()
	lc.refresh(MenuView.saturation(_flow))
	await await_idle_frame()
	await await_idle_frame()
	assert_int(_calls.size()).is_greater_equal(2)
