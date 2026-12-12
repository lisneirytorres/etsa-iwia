# gdlint: disable=max-public-methods
extends Node
## Ganchos de prueba (window.__etsa, L3849): solo en builds de depuración (REQ-TEC-027…034,
## REQ-ALC-009). El release excluye res://debug/ y la escena principal solo carga este
## archivo si existe y el build es de depuración. Leer nunca cambia la partida (P-TEC-07).
## En la web se publica como window.__etsa con los nombres del prototipo (llamadas JSON).

## Nombre del prototipo -> método de aquí. P es una función (en el .tsx era un objeto).
const API: Dictionary = {
	"state": "state",
	"map": "map",
	"go": "go",
	"P": "player",
	"R": "run",
	"ents": "ents",
	"npcs": "npcs",
	"feas": "feas",
	"warp": "warp",
	"done": "done",
	"camp": "camp",
	"dove": "dove",
	"clearOv": "clear_ov",
	"tut": "tut",
	"tutGo": "tut_go",
	"tutSkip": "tut_skip",
	"cineSt": "cine_st",
	"cineTo": "cine_to",
	"touch": "touch",
	"touchLay": "touch_lay",
	"setTouch": "set_touch",
	"hl": "hl",
	"nl": "nl",
	"iwp": "iwp",
}

## Escena principal (game.gd).
var game: Node
var _js_cb: JavaScriptObject


func _ready() -> void:
	name = "DebugHooks"
	if OS.has_feature("web"):
		_install_web()


func _flow() -> GameFlow:
	return game.get("flow")


func _world() -> StageWorld:
	return game.get("world")


func _touch() -> TouchControls:
	return game.get("touch")


# ---------------------------------------------------------------- lectura
## nl(): plan de enemigos del nivel con nodos, emboscadas o subregiones y jaula (REQ-TEC-040).
func nl() -> Dictionary:
	var n: Nivel = game.get("nivel")
	return n.estado() if n != null else {}


## iwp(): posición, destino y destello de la segunda barra de Iwia (REQ-TEC-040).
func iwp() -> Dictionary:
	var p: PeleaIwia = game.get("pelea")
	if p == null:
		return {}
	return {"pos": p.iwia.pos, "tgt": p.iwia.objetivo, "bar2T": p.iwia.barra2_t}


## state(): escena, capa, etapa, vida, tiempo, entidades, tutorial, salida, plumas, nivel, aves.
func state() -> Dictionary:
	var f: GameFlow = _flow()
	var w: StageWorld = _world()
	var tut: Tutorial = w.tutorial if w != null else null
	return {
		"scene": f.scene,
		"ov": f.overlay,
		"stageI": f.stage_index,
		"hp": f.run.hp,
		"time": f.run.time,
		"ents": w.enemies.list.size() if w != null else 0,
		"tutStep": tut.step_i if tut != null else 0,
		"pend": tut.pending if tut != null else -1,
		"exitOpen": w.exit_open() if w != null else false,
		"feas": feas().map(func(x: Dictionary) -> bool: return x["done"]),
		"lvl": f.run.level,
		"birds": f.run.birds.duplicate(),
	}


## map(): casillas, tamaño, salida, personajes, troncos, cofre, ojo, punto seguro y arena.
func map() -> Dictionary:
	var w: StageWorld = _world()
	if w == null:
		return {}
	var lay: LevelLayout = w.lay
	var wave: Array = w.ambush.get("_wave")
	return {
		"M": Array(lay.map.tiles),
		"MW": lay.map.width,
		"MH": lay.map.height,
		"ex": [lay.exit_pos.x, lay.exit_pos.y],
		"npcs": w.mech.npcs.map(_npc_row),
		"logs": _plain(w.river.logs),
		"chs":
		w.mech.npcs.filter(func(n: Dictionary) -> bool: return n["k"] == "cofre").map(_npc_row),
		"eye": [lay.eye_pos.x, lay.eye_pos.y] if lay.eye_index >= 0 else [],
		"ls": [w.river.last_safe.x, w.river.last_safe.y],
		"arena":
		{"st": w.ambush.state, "x": lay.arena_pos.x, "y": lay.arena_pos.y, "n": wave.size()},
	}


static func _npc_row(n: Dictionary) -> Array:
	var p: Vector2 = n["pos"]
	return [p.x, p.y, n["k"]]


func player() -> Dictionary:
	var w: StageWorld = _world()
	if w == null:
		return {}
	var p: Player = w.player
	return {
		"x": p.pos.x,
		"y": p.pos.y,
		"weapon": p.weapon,
		"ammo": p.ammo,
		"inv": p.inv,
		"dash": p.dash,
		"stamina": p.stamina,
	}


func run() -> Dictionary:
	var r: RunState = _flow().run
	return {
		"lvl": r.level,
		"exp": r.exp,
		"hp": r.hp,
		"maxHp": r.max_hp,
		"cht": r.cht,
		"birds": r.birds.duplicate(),
		"ammoMax": r.ammo_max,
		"time": r.time,
		"revived": r.revived,
		"kills": r.kills,
		"dove": r.dove,
		"pk": r.pk.duplicate(),
	}


func ents() -> Array:
	var w: StageWorld = _world()
	if w == null:
		return []
	return w.enemies.list.map(
		func(e: Enemy) -> Dictionary:
			return {"k": e.kind, "x": e.pos.x, "y": e.pos.y, "hp": e.hp, "st": e.st}
	)


func npcs() -> Array:
	var w: StageWorld = _world()
	return _plain(w.mech.npcs) if w != null else []


func feas() -> Array:
	var w: StageWorld = _world()
	return _plain(w.birds.feathers) if w != null else []


func camp() -> Dictionary:
	var c: Camp = _flow().camp
	return {"campNew": c.new_birds.duplicate(), "offers": _plain(c.offers), "campSel": c.sel}


func cine_st() -> Dictionary:
	var f: GameFlow = _flow()
	var c: Cinematic = f.cinematic
	if c == null:
		return {}
	var ln: Dictionary = c.current_line()
	return {
		"cineId": c.id,
		"cineI": c.shot_i,
		"lineI": c.line_i,
		"lineT": c.line_t,
		"t": ln.get("t", ""),
		"amuFly": c.amu_fly,
		"amuDone": c.amu_done,
		"amuFlash": c.amu_flash,
		"amu": CineView.amu_worn(c, f.run),
		"collar": CineView.dove_collar_vis(c, f.run),
	}


func touch() -> Array:
	return (_touch().layout.ui()["buttons"] as Array).map(
		func(b: Dictionary) -> String: return b["id"]
	)


func touch_lay() -> Dictionary:
	var lay: TouchLayout = _touch().layout
	var u: Dictionary = lay.ui()
	var g: Rect2 = lay.game_rect()
	return {
		"jx": u.get("jx", 0.0),
		"jy": u.get("jy", 0.0),
		"jr": u.get("jr", 0.0),
		"x0": u["x0"],
		"y0": u["y0"],
		"x1": u["x1"],
		"y1": u["y1"],
		"cssW": lay.css_size.x,
		"cssH": lay.css_size.y,
		"rs": lay.right_safe(lay.css_size.x),
		"gx": g.position.x / lay.dpr,
		"gy": g.position.y / lay.dpr,
		"gw": g.size.x / lay.dpr,
		"gh": g.size.y / lay.dpr,
		"btns": _plain(u["buttons"]),
	}


func hl() -> String:
	var t: TouchControls = _touch()
	return t.layout.highlight_id(t.tut_step, t.hl_b, t.hl_t)


# ---------------------------------------------------------------- acciones
## go(i): empieza la etapa i con el progreso simulado (las 13 etapas).
func go(i: int) -> bool:
	if i < 0 or i >= Stages.LIST.size():
		return false
	var f: GameFlow = _flow()
	f.run = GameFlow.preset(i)
	f.go_stage(i)
	return true


func warp(x: float, y: float) -> void:
	var w: StageWorld = _world()
	if w != null:
		w.player.pos = Vector2(x, y)


func done() -> void:
	var w: StageWorld = _world()
	if w != null:
		w.done = true
	_flow().complete_stage()


func dove() -> void:
	var w: StageWorld = _world()
	if w != null:
		w.birds.call_dove(w.player, w.run, w.enemies.list, w.combat, w.mech)


func clear_ov() -> void:
	_flow().overlay = ""
	var w: StageWorld = _world()
	if w != null:
		w.say_t = 0.0
		w.big_t = 0.0


func tut(n: int) -> void:
	var w: StageWorld = _world()
	if w != null and w.tutorial != null:
		w.tutorial.step_i = n


func tut_go(n: int) -> void:
	var w: StageWorld = _world()
	if w != null and w.tutorial != null:
		w.tutorial.go_step(n)


func tut_skip() -> void:
	var w: StageWorld = _world()
	if w != null and w.tutorial != null:
		w.tutorial.skip(w.player, w.run)


func cine_to(si: int, li: int) -> void:
	var c: Cinematic = _flow().cinematic
	if c != null:
		c.cine_to(si, li)


func set_touch(v: bool) -> void:
	_touch().set_touch_on(v)


# ---------------------------------------------------------------- puente JSON / web
## Llama a un gancho por su nombre del prototipo con argumentos JSON; devuelve JSON.
func call_json(api_name: String, args_json: String) -> String:
	if not API.has(api_name):
		return JSON.stringify({"error": "gancho desconocido: " + api_name})
	var args: Variant = JSON.parse_string(args_json)
	var list: Array = args if args is Array else []
	var method: String = API[api_name]
	var fixed: Array = []
	# JSON trae todos los números como float: los enteros vuelven a int.
	for a: Variant in list:
		var whole: bool = a is float and (a as float) == roundf(a as float)
		fixed.append(int(a as float) if whole else a)
	return JSON.stringify(_plain(callv(method, fixed)))


## Vuelve tipos de Godot (Vector2, Color, objetos) en valores JSON.
static func _plain(v: Variant) -> Variant:
	if v is Vector2:
		var p: Vector2 = v
		return [p.x, p.y]
	if v is Color:
		return (v as Color).to_html(false)
	if v is Dictionary:
		var out: Dictionary = {}
		for k: Variant in (v as Dictionary).keys():
			out[str(k)] = _plain((v as Dictionary)[k])
		return out
	if v is Array:
		return (v as Array).map(_plain)
	if v is Object:
		return str(v)
	return v


func _install_web() -> void:
	_js_cb = JavaScriptBridge.create_callback(_on_js_call)
	var win: JavaScriptObject = JavaScriptBridge.get_interface("window")
	win.set("__etsaCall", _js_cb)
	var names: String = JSON.stringify(API.keys())
	JavaScriptBridge.eval(
		(
			(
				"(function(){var a={};%s.forEach(function(n){a[n]=function(){"
				+ "window.__etsaCall(n,JSON.stringify(Array.prototype.slice.call(arguments)));"
				+ "return JSON.parse(window.__etsaRet);};});window.__etsa=a;})();"
			)
			% names
		),
		true
	)


func _on_js_call(args: Array) -> void:
	var win: JavaScriptObject = JavaScriptBridge.get_interface("window")
	win.set("__etsaRet", call_json(str(args[0]), str(args[1])))
