extends Control
## Escena principal (createGame L258, frame L3833, update L3565, render L3602): une la
## entrada, el flujo, el mundo de la etapa, el dibujo a 320 x 180, el audio y el táctil.
## El juego se pinta en un SubViewport que se escala (entero en escritorio, fraccional en
## táctil); los controles táctiles van fuera, en pantalla (REQ-TEC-003/004, CTL-017).

const W: int = Gfx.W
const H: int = Gfx.H
## Ganchos de prueba: solo existen en depuración; el release excluye res://debug/.
const DEBUG_HOOKS: String = "res://debug/debug_hooks.gd"
const ESCENA_PELEA: String = "res://src/nodes/lateral/pelea_iwia.tscn"

var ev: GameEvents
var rng: GameRng
var flow: GameFlow
var router: InputRouter
var clock: GameClock
var world: StageWorld
var top_view: TopView
var hud: HudView
var synth: Synth
var touch: TouchControls
## Nivel con nodos de la fase final (niveles de datos y mini jefe); null en las demás.
var nivel: Nivel
## Pelea final con Iwia en vista lateral (escena "side"); null en las demás.
var pelea: PeleaIwia

var _viewport: SubViewport
var _screen: LayeredCanvas
var _display: TextureRect
var _btns: Array[Dictionary] = []
var _mouse_game: Vector2 = Vector2(160, 90)
var _mouse_used: float = 0.0
var _nivel_avanza: bool = false


func _ready() -> void:
	# La raíz no consume el mouse: los clics deben llegar a _unhandled_input.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ev = GameEvents.new()
	ev.record = false
	rng = GameRng.new()
	rng.set_seed(int(Time.get_ticks_usec() & 0x7FFFFFFF))
	router = InputRouter.new()
	clock = GameClock.new()
	flow = GameFlow.new(ev, rng, not OS.is_debug_build())
	flow.stage_started.connect(_on_stage_started)
	ev.event.connect(_on_event)
	hud = HudView.new()
	_build_nodes()
	synth = Synth.new()
	add_child(synth)
	synth.attach(ev)
	touch = TouchControls.new()
	touch.router = router
	add_child(touch)
	_attach_debug_hooks()


func _attach_debug_hooks() -> void:
	if not OS.is_debug_build() or not ResourceLoader.exists(DEBUG_HOOKS):
		return
	var hooks: Node = (load(DEBUG_HOOKS) as GDScript).new()
	hooks.set("game", self)
	add_child(hooks)


func _build_nodes() -> void:
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(W, H)
	_viewport.disable_3d = true
	_viewport.canvas_item_default_texture_filter = (
		Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	# El HUD y las pantallas van en una capa propia: la cámara del nivel no los mueve.
	var capa := CanvasLayer.new()
	capa.name = "Pantalla"
	capa.layer = 10
	_viewport.add_child(capa)
	_screen = LayeredCanvas.new()
	_screen.painter = _paint
	capa.add_child(_screen)
	_display = TextureRect.new()
	_display.texture = _viewport.get_texture()
	_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_display.stretch_mode = TextureRect.STRETCH_SCALE
	_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_display)


func _on_stage_started(i: int) -> void:
	_drop_world()
	if flow.scene == "side":
		pelea = (load(ESCENA_PELEA) as PackedScene).instantiate()
		_viewport.add_child(pelea)
		pelea.preparar(flow.run, ev, rng, touch.is_touch_on())
		flow.player = Player.new()
		pelea.completada.connect(func() -> void: flow.complete_stage.call_deferred())
		return
	if flow.scene != "top":
		return
	if Nivel.es_de_datos(i):
		nivel = Nivel.crear(i, flow.run, ev, rng, touch.is_touch_on())
		nivel.flow = flow
		flow.player = Player.new()
		# Diferido: completar la etapa libera este nivel, que está emitiendo la señal.
		nivel.completada.connect(func() -> void: flow.complete_stage.call_deferred())
		_viewport.add_child(nivel)
		return
	world = StageWorld.create(i, flow.run, ev, rng, touch.is_touch_on())
	flow.player = world.player
	world.completed.connect(flow.complete_stage)
	top_view = TopView.new(world)


func _drop_world() -> void:
	if world != null:
		world.dispose()
	if top_view != null:
		top_view.dispose()
	world = null
	top_view = null
	if nivel != null:
		nivel.queue_free()
		_viewport.remove_child(nivel)
	nivel = null
	_nivel_avanza = false
	if pelea != null:
		pelea.queue_free()
		_viewport.remove_child(pelea)
	pelea = null


func _on_event(kind: String, args: Array) -> void:
	match kind:
		"hit_stop":
			clock.request_hit_stop(args[0] as float)
		"guard":
			router.start_guard()
		"fullscreen":
			var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN
			)


# ---------------------------------------------------------------- entrada
func _unhandled_input(event: InputEvent) -> void:
	synth.unlock()
	if event is InputEventMouse:
		var r: Rect2 = touch.game_rect()
		var pos: Vector2 = (event as InputEventMouse).position
		var game_pos: Vector2 = (pos - r.position) * Vector2(W, H) / r.size if r.size.x > 0 else pos
		if event is InputEventMouseMotion:
			router.mouse_motion(game_pos)
			return
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			router.mouse_motion(game_pos)
	KeyCodes.feed(router, event)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		router.focus_lost()


# ---------------------------------------------------------------- cuadro
## Todo el cuadro corre en el paso de física (60 por segundo): así Etsa y los enemigos
## con nodos leen la misma entrada una sola vez por cuadro.
func _physics_process(delta: float) -> void:
	var raw: float = minf(0.05, maxf(0.0, delta))
	var tut_step: int = -1
	if world != null and world.tutorial != null:
		tut_step = world.tutorial.step_i
	var sid: String = Stages.LIST[flow.stage_index]["id"]
	touch.sync(
		flow.scene,
		flow.overlay,
		sid,
		flow.run.has_bird("ermitano"),
		flow.run.has_amulet(),
		Combat.manual_reload(sid)
	)
	touch.tut_step = tut_step
	touch.step(raw)
	if touch.is_touch_on() and world != null:
		world.touch = true
	_place_display()
	_nivel_avanza = false
	if not touch.is_vertical():
		var dt: float = clock.consume(raw)
		if dt > 0.0 or not clock.is_frozen():
			_update(dt)
	# Al pasar al campamento, a los créditos o al título, el nivel o la pelea se van.
	if (nivel != null and flow.scene != "top") or (pelea != null and flow.scene != "side"):
		_drop_world()
	if nivel != null:
		# El mundo con nodos se congela con las capas, la pausa al golpear o el giro.
		nivel.process_mode = (
			Node.PROCESS_MODE_INHERIT if _nivel_avanza else Node.PROCESS_MODE_DISABLED
		)
	synth.set_muted(flow.muted)
	var reg: int = world.reg if world != null else (nivel.reg if nivel != null else 0)
	if pelea != null:
		reg = 1
	synth.music(raw, flow.scene, reg, flow.run.revived, flow.run.birds)
	router.end_frame()
	_screen.refresh(_saturation())


func _update(dt: float) -> void:
	var f: InputFrame = router.build_frame(dt)
	_mouse_game = f.mouse_pos
	_mouse_used = f.mouse_used
	if f.click:
		f.button = _button_at(f.mouse_pos)
	if world != null and flow.scene == "top":
		world.step_fx(dt)
		if world.combat.reload_hold and touch.is_touch_on():
			touch.hl("rel", 0.3)
	if nivel != null and nivel.resaltar_t > 0 and touch.is_touch_on():
		# sayB(): el nivel pide resaltar el botón del que habla el mensaje.
		touch.hl(nivel.resaltar, nivel.resaltar_t)
		nivel.resaltar_t = 0.0
	var step_world: bool = flow.update(dt, f)
	if step_world and world != null and not world.done:
		world.step(dt, f)
	if step_world and pelea != null and flow.scene == "side":
		pelea.paso(dt, f)
	if step_world and nivel != null and flow.scene == "top" and dt > 0.0:
		_nivel_avanza = true
		nivel.paso(dt, f)


func _button_at(p: Vector2) -> int:
	var found: int = -1
	for b: Dictionary in _btns:
		var r := Rect2(b["x"] as float, b["y"] as float, b["w"] as float, b["h"] as float)
		if r.has_point(p):
			found = b["id"]
	return found


func _place_display() -> void:
	var r: Rect2 = touch.game_rect()
	if r.size.x <= 0:
		var win: Vector2 = get_viewport_rect().size
		var k: float = maxf(1.0, floorf(minf(win.x / W, win.y / H)))
		r = Rect2((win - Vector2(W, H) * k) / 2.0, Vector2(W, H) * k)
	_display.position = r.position
	_display.size = r.size


func _saturation() -> float:
	match flow.scene:
		"title", "credits":
			return MenuView.saturation(flow)
		"camp":
			return CampView.saturation()
		"cine":
			return CineView.saturation(flow.cinematic) if flow.cinematic != null else 1.0
	return 1.0


# ---------------------------------------------------------------- dibujo
func _paint(g: Gfx, layer: int) -> void:
	if Datos.error_critico:
		# REQ-TEC-049: sin los datos del juego no se puede jugar; se avisa en pantalla.
		if layer == 1:
			g.clear(Color.BLACK)
			var ln: PackedStringArray = Gfx.wrap(Datos.MENSAJE_ERROR, 280, 8)
			for i: int in ln.size():
				g.tx(ln[i], W / 2.0, 80 + i * 10, Color("#f4ead8"), 8, 1)
		return
	var on: bool = touch.is_touch_on()
	var got: Array[Dictionary] = []
	match flow.scene:
		"title":
			got = MenuView.draw_title(g, layer, flow, on)
		"select":
			if layer == 1:
				got = MenuView.draw_select(g, flow, on)
		"info":
			if layer == 1:
				MenuView.draw_info(g, flow, on)
		"credits":
			MenuView.draw_credits(g, layer, flow, on)
		"cine":
			if flow.cinematic != null:
				CineView.draw(g, layer, flow.cinematic, flow.run, flow.s_t, on)
		"camp":
			CampView.draw(g, layer, flow, on)
			if layer == 1 and flow.overlay == "lvlup":
				OverlayView.draw(g, flow, on)
		"top":
			if layer == 1:
				_paint_top(g, on)
		"side":
			# La pelea se dibuja sola (con su HUD); aquí solo el botón Menú y las capas.
			if layer == 1:
				g.button(2, 2, 32, 12, HudView.MENU_BUTTON)
				OverlayView.draw(g, flow, on)
	if layer == 1:
		for b: Dictionary in got:
			g.button(
				b["x"] as float, b["y"] as float, b["w"] as float, b["h"] as float, b["id"] as int
			)
		_btns.clear()
		for b: Dictionary in g.btns:
			var r: Rect2 = b["rect"]
			_btns.append(
				{"x": r.position.x, "y": r.position.y, "w": r.size.x, "h": r.size.y, "id": b["id"]}
			)


func _paint_top(g: Gfx, on: bool) -> void:
	if nivel != null and nivel.is_inside_tree():
		NivelHud.draw(g, nivel, flow, on, _mouse_game, _mouse_used)
		OverlayView.draw(g, flow, on)
		return
	if world == null or top_view == null:
		g.clear(Color.BLACK)
		return
	Sprites.top_scene = true
	Sprites.amu_worn = flow.run.has_amulet()
	Sprites.amu_flash = 0.0
	Sprites.dove_collar = not flow.run.has_amulet()
	var open: bool = flow.overlay != ""
	top_view.touch = on
	top_view.overlay_open = open
	top_view.draw(g)
	hud.touch = on
	hud.overlay_open = open
	hud.muted = flow.muted
	hud.mouse_pos = _mouse_game
	hud.mouse_used = _mouse_used
	hud.draw(g, world, top_view.painter)
	OverlayView.draw(g, flow, on)
	var sid: String = world.stage_id
	if Combat.manual_reload(sid) and world.combat.reload_hold and open:
		g.tx("Recargar" if on else "C: recargar", 50, 4, Color("#ffd21a"), 8, 0)
