class_name GameFlow
extends RefCounted
## Flujo del juego: título, elegir sección, páginas de información, etapas con punto
## de guardado, campamento, créditos y capas (update L3565-L3600, updOverlay L3525,
## goStage/startStage/restartStage/completeStage L619-L640, codex L589, preset L604).

signal stage_started(index: int)

const PAUSE_BUTTON: int = 99
const PAUSE_OPTIONS: int = 6
const PAUSE_AVES: int = 5
const DEAD_INPUT_DELAY: float = 0.5
const CREDITS_CLICK_DELAY: float = 2.0
# gdlint: disable=class-variable-name
## Opciones del título (TITLE_TXT): 0 Jugar, 1 Elegir sección (solo depuración),
## 2 Controles y 3 Leyenda e invención.
static var OPT_PLAY: String = Texts.TITLE_OPTS[0]
static var OPT_SELECT: String = Texts.TITLE_OPTS[1]
static var OPT_CONTROLS: String = Texts.TITLE_OPTS[2]
static var OPT_LEGEND: String = Texts.TITLE_OPTS[3]
# gdlint: enable=class-variable-name

var release: bool = false
## title, select, info, cine, top, side, camp, credits
var scene: String = "title"
var menu_sel: int = 0
var info_page: int = 0
## "", dialog, codex, lvlup, pause, aves, dead.
var overlay: String = ""
var av_page: int = 0
var muted: bool = false
var run: RunState
var checkpoint: RunState
var stage_index: int = 0
var progression: Progression
var camp: Camp
var player: Player
var cinematic: Cinematic
var codex_q: Array[String] = []
var codex_later: Array[String] = []
var codex_k: String = ""
## Diálogo abierto en la capa "dialog" (dlg), o null.
var dialog: Dialogo
## Tiempo de la escena o de la capa actual (sT).
var s_t: float = 0.0

var _ev: GameEvents


func _init(ev: GameEvents, rng: GameRng, is_release: bool) -> void:
	_ev = ev
	release = is_release
	run = RunState.new_run()
	checkpoint = run.snapshot()
	progression = Progression.new(ev, rng)
	camp = Camp.new(ev)
	ev.event.connect(_on_event)


func _on_event(kind: String, args: Array) -> void:
	if kind == "exp":
		progression.gain_exp(run, args[0] as int)
	elif kind == "codex":
		codex(args[0] as String)


func title_options() -> Array[String]:
	if release:
		return [OPT_PLAY, OPT_CONTROLS, OPT_LEGEND]
	return [OPT_PLAY, OPT_SELECT, OPT_CONTROLS, OPT_LEGEND]


## preset(): progreso simulado de "Elegir sección" (REQ-FLU-004).
static func preset(i: int) -> RunState:
	var r := RunState.new_run()
	var lv: int = 0
	for k: int in i:
		var kind: String = Stages.LIST[k]["k"]
		if kind == "lvl" or kind == "mini" or kind == "tut":
			lv += 1
	r.revived = maxi(0, lv * 3 - 2)
	r.level = 1 + floori(lv * 1.2)
	r.max_hp = 100.0 + (r.level - 1) * 4.0 + (20.0 if lv >= 4 else 0.0)
	r.hp = r.max_hp
	r.dmg = 1.0 + (0.12 if lv >= 3 else 0.0) + (0.24 if lv >= 6 else 0.0)
	r.cht = 2 + lv
	if lv >= 3:
		r.poison = 1
		r.pk["poison"] = 1
		r.seen.append("flechas")
	if lv >= 5:
		r.pierce = 1
		r.pk["pierce"] = 1
	if lv >= 1:
		r.seen.append_array(["nanki", "tantar"])
	if lv >= 2:
		r.seen.append("chonta")
	for k: int in i:
		for sp: String in (Stages.LIST[k] as Dictionary).get("sp", []) as Array:
			r.grant_bird(sp)
	if i > 2:
		r.flags.append("amuleto")
		r.dove = 3
	if i > 3:
		r.seen.append_array(["paloma", "aves"])
	return r


func codex(k: String) -> void:
	if run.seen.has(k):
		return
	run.seen.append(k)
	if Stages.LIST[stage_index]["id"] == "tut":
		codex_later.append(k)
	else:
		codex_q.append(k)


## openDlg(): abre un diálogo sobre la etapa; ocupa la capa aunque haya códice o mejora
## en cola. on_choice(c) devuelve las líneas que siguen a la opción elegida.
func open_dialog(
	lines: Array, on_end: Callable, on_choice: Callable = Callable(), auto: bool = false
) -> void:
	dialog = Dialogo.new(lines, on_end, on_choice, auto)
	dialog.ev = _ev
	overlay = "dialog"


func go_stage(i: int) -> void:
	checkpoint = run.snapshot()
	start_stage(i)


## startStage(): inicio limpio (REQ-FLU-009). Las subidas pendientes se conservan.
func start_stage(i: int) -> void:
	stage_index = i
	var st: Dictionary = Stages.LIST[i]
	overlay = ""
	dialog = null
	codex_q.clear()
	s_t = 0.0
	# Paso 6 del tutorial sin comer: al entrar al Nivel 1, Etsa empieza con la vida llena.
	if st["id"] == "b1" and run.flags.has("tutFull"):
		run.hp = run.max_hp
		run.flags.erase("tutFull")
	if st["k"] != "cine" and st["id"] != "tut" and not codex_later.is_empty():
		codex_q.append_array(codex_later)
		codex_later.clear()
	scene = "cine" if st["k"] == "cine" else ("side" if st["k"] == "boss" else "top")
	cinematic = Cinematic.new(st["id"] as String, run, _ev) if scene == "cine" else null
	stage_started.emit(i)


func restart_stage() -> void:
	run = checkpoint.snapshot()
	start_stage(stage_index)


func complete_stage() -> void:
	var st: Dictionary = Stages.LIST[stage_index]
	if st["id"] == "tut":
		if not run.seen.has("chonta"):
			run.seen.append("chonta")
		codex_later.erase("chonta")
	if st["k"] == "lvl" or st["k"] == "mini":
		if camp.open(stage_index, run):
			go_stage(camp.next_stage)
		else:
			scene = "camp"
			s_t = 0.0
		return
	if stage_index + 1 < Stages.LIST.size():
		go_stage(stage_index + 1)
	else:
		scene = "credits"
		s_t = 0.0


## Un cuadro del flujo. Devuelve true si el mundo de la etapa debe avanzar.
func update(dt: float, f: InputFrame) -> bool:
	s_t += dt
	if f.mute:
		muted = not muted
		_ev.emit_event("mute", [muted])
	match scene:
		"title":
			_update_title(f)
		"select":
			_update_select(f)
		"info":
			if f.enter or f.escape or f.space or f.click:
				_to_title(title_options().find(OPT_LEGEND if info_page == 1 else OPT_CONTROLS))
		"credits":
			if f.enter or f.escape or (f.click and s_t > CREDITS_CLICK_DELAY):
				_to_title(0)
		"cine":
			cinematic.step(dt, f)
			if cinematic.finished:
				# endCine(): guarda de 0,25 s para que Enter no se filtre al juego.
				_ev.emit_event("guard", [])
				complete_stage()
		"camp":
			# updCamp() L4095-L4096: la subida pendiente se elige al entrar (PEND-11 cerrado).
			if overlay == "lvlup":
				_update_overlay(dt, f)
				return false
			if progression.pending > 0:
				progression.open_level_up(run)
				overlay = "lvlup"
				return false
			var pick: int = f.digit - 1 if f.digit in [1, 2] else f.button
			var nav: int = -1 if f.menu_up else (1 if f.menu_down else 0)
			if camp.step(dt, nav, f.confirm, pick, run, player):
				go_stage(camp.next_stage)
		"top", "side":
			return _update_play(dt, f)
	return false


func _to_title(sel: int) -> void:
	scene = "title"
	overlay = ""
	dialog = null
	menu_sel = maxi(0, sel)


func _update_title(f: InputFrame) -> void:
	var opts: Array[String] = title_options()
	var n: int = opts.size()
	if f.menu_up:
		menu_sel = (menu_sel + n - 1) % n
	if f.menu_down:
		menu_sel = (menu_sel + 1) % n
	var c: int = menu_sel if (f.enter or f.space) else f.button
	if c < 0 or c >= n:
		return
	match opts[c]:
		OPT_PLAY:
			run = RunState.new_run()
			go_stage(0)
		OPT_SELECT:
			scene = "select"
			menu_sel = 0
		OPT_CONTROLS:
			scene = "info"
			info_page = 0
		OPT_LEGEND:
			scene = "info"
			info_page = 1


func _update_select(f: InputFrame) -> void:
	if release:
		_to_title(0)
		return
	var n: int = Stages.LIST.size()
	if f.menu_up:
		menu_sel = (menu_sel + n - 1) % n
	if f.menu_down:
		menu_sel = (menu_sel + 1) % n
	if f.escape:
		_to_title(1)
		return
	var c: int = menu_sel if (f.enter or f.space) else f.button
	if c >= 0 and c < n:
		run = preset(c)
		go_stage(c)


## Orden de capas (REQ-UI-018): capa abierta, pausa, códice, mejora; y si no, el mundo.
func _update_play(dt: float, f: InputFrame) -> bool:
	if overlay != "":
		_update_overlay(dt, f)
		return false
	if run.hp <= 0:
		run.hp = 0.0
		overlay = "dead"
		s_t = 0.0
		_ev.tone(110.0, 1.0, "sawtooth", 0.06, -60.0)
		return false
	if f.pause or f.focus_lost or f.button == PAUSE_BUTTON:
		overlay = "pause"
		menu_sel = 0
		return false
	if not codex_q.is_empty():
		codex_k = codex_q.pop_front()
		overlay = "codex"
		return false
	if progression.pending > 0:
		progression.open_level_up(run)
		overlay = "lvlup"
		return false
	return true


func _update_overlay(dt: float, f: InputFrame) -> void:
	match overlay:
		"dialog":
			if dialog == null:
				overlay = ""
				return
			dialog.step(dt, f)
			if dialog.closed:
				_close_dialog()
		"codex":
			if f.confirm or f.click:
				overlay = ""
		"lvlup":
			var c: int = f.digit - 1 if f.digit > 0 else f.button
			if c >= 0 and c < progression.options.size():
				progression.choose(c, run, player)
				overlay = ""
		"pause":
			_update_pause(f)
		"aves":
			if f.menu_left or f.button == 1:
				av_page = 0
			if f.menu_right or f.button == 2:
				av_page = 1
			if f.enter or f.escape or f.pause or f.back or f.button == 0:
				overlay = "pause"
				menu_sel = PAUSE_AVES
		"dead":
			if (f.enter or f.click) and s_t > DEAD_INPUT_DELAY:
				restart_stage()
			elif f.escape:
				_to_title(0)


## close(): la capa se libera antes de on_end para que pueda abrir otro diálogo.
func _close_dialog() -> void:
	var d: Dialogo = dialog
	overlay = ""
	dialog = null
	if not run.flags.has("kh"):
		run.flags.append("kh")
	_ev.emit_event("guard", [])
	if d.on_end.is_valid():
		d.on_end.call()


func _update_pause(f: InputFrame) -> void:
	if f.menu_left:
		menu_sel = (menu_sel + PAUSE_OPTIONS - 1) % PAUSE_OPTIONS
	if f.menu_right:
		menu_sel = (menu_sel + 1) % PAUSE_OPTIONS
	if f.menu_down:
		menu_sel = PAUSE_AVES
	if f.menu_up and menu_sel == PAUSE_AVES:
		menu_sel = 0
	var c: int = menu_sel if f.enter else f.button
	if f.pause:
		c = 0
	match c:
		0:
			overlay = ""
		1:
			restart_stage()
		2:
			_ev.emit_event("fullscreen", [])
		3:
			muted = not muted
			_ev.emit_event("mute", [muted])
		4:
			_to_title(0)
		5:
			overlay = "aves"
			av_page = 0
