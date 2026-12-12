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


## Nivel con nodos (niveles 1 a 6 y mini jefe); null en el tutorial, cinemáticas y pelea.
## Los ganchos de lectura y warp() lo usan cuando no hay StageWorld (REQ-TEC-028…031).
func _nivel() -> Nivel:
	var n: Nivel = game.get("nivel")
	return n if n != null and is_instance_valid(n) and n.is_inside_tree() else null


func _en_grupo(n: Nivel, grupo: String) -> Array[Node]:
	return n.get_tree().get_nodes_in_group(grupo)


static func _pos(nodo: Node2D) -> Array:
	return [nodo.global_position.x, nodo.global_position.y]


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
	var n: Nivel = _nivel() if w == null else null
	var tut: Tutorial = w.tutorial if w != null else null
	var abierta: bool = false
	if w != null:
		abierta = w.exit_open()
	elif n != null and n.salida != null:
		abierta = n.salida.abierta
	return {
		"scene": f.scene,
		"ov": f.overlay,
		"stageI": f.stage_index,
		"hp": f.run.hp,
		"time": f.run.time,
		"ents": ents().size(),
		"tutStep": tut.step_i if tut != null else 0,
		"pend": tut.pending if tut != null else -1,
		"exitOpen": abierta,
		"feas": feas().map(func(x: Dictionary) -> bool: return x["done"]),
		"lvl": f.run.level,
		"birds": f.run.birds.duplicate(),
	}


## map(): casillas, tamaño, salida, personajes, troncos, cofre, ojo, punto seguro y arena.
func map() -> Dictionary:
	var w: StageWorld = _world()
	if w == null:
		return _map_nivel(_nivel())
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


## map() del nivel con nodos: mismas claves; los troncos y el ojo son casillas del mapa
## (logs y eye vacíos) y "arena" es la del mini jefe.
func _map_nivel(n: Nivel) -> Dictionary:
	if n == null:
		return {}
	var filas: Array = _en_grupo(n, "npcs").map(
		func(x: Node) -> Array:
			var c: Npc = x as Npc
			return [c.global_position.x, c.global_position.y, c.tipo]
	)
	var arena: Dictionary = {}
	if n.mini and not n.ambs.is_empty():
		var a: Dictionary = n.ambs[0]
		var j: Vector2 = n.jaula.get("pos", Vector2.ZERO)
		arena = {"st": a["st"], "x": j.x, "y": j.y, "n": n.enemigos().size()}
	var seguro: Vector2 = n.get("_ultimo_seguro")
	return {
		"M": Array(n.mapa.tiles),
		"MW": n.mapa.width,
		"MH": n.mapa.height,
		"ex": _pos(n.salida),
		"npcs": filas,
		"logs": [],
		"chs": filas.filter(func(r: Array) -> bool: return r[2] == "cofre"),
		"eye": [],
		"ls": [seguro.x, seguro.y],
		"arena": arena,
	}


func player() -> Dictionary:
	var w: StageWorld = _world()
	if w == null:
		var n: Nivel = _nivel()
		if n == null or n.etsa == null:
			return {}
		var e: EtsaBody = n.etsa
		return {
			"x": e.global_position.x,
			"y": e.global_position.y,
			"weapon": e.arma,
			"ammo": e.municion,
			"inv": e.inv,
			"dash": e.dash,
			"stamina": e.estamina,
		}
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
	var lista: Array = []
	if w != null:
		lista = w.enemies.list
	else:
		var n: Nivel = _nivel()
		if n != null:
			lista = n.enemigos().map(func(b: EnemigoBody) -> Enemy: return b.datos)
	return lista.map(
		func(e: Enemy) -> Dictionary:
			return {"k": e.kind, "x": e.pos.x, "y": e.pos.y, "hp": e.hp, "st": e.st}
	)


## Personajes y objetos: {"pos", "k", "done"} como en el modelo de la vista desde arriba.
func npcs() -> Array:
	var w: StageWorld = _world()
	if w != null:
		return _plain(w.mech.npcs)
	var n: Nivel = _nivel()
	if n == null:
		return []
	return _en_grupo(n, "npcs").map(
		func(x: Node) -> Dictionary:
			var c: Npc = x as Npc
			return {"pos": c.global_position, "k": c.tipo, "done": c.hecho}
	)


## Plumas: {"pos", "sp", "done", "prog", "opt"} como en BirdSystem.
func feas() -> Array:
	var w: StageWorld = _world()
	if w != null:
		return _plain(w.birds.feathers)
	var n: Nivel = _nivel()
	if n == null:
		return []
	return _en_grupo(n, "plumas").map(
		func(x: Node) -> Dictionary:
			var p: Pluma = x as Pluma
			return {
				"pos": p.global_position,
				"sp": p.especie,
				"done": p.hecha,
				"prog": p.progreso,
				"opt": p.get_meta("opcional", false) as bool,
			}
	)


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
		return
	var n: Nivel = _nivel()
	if n != null and n.etsa != null:
		n.etsa.global_position = Vector2(x, y)
		n.etsa.velocity = Vector2.ZERO


func done() -> void:
	var w: StageWorld = _world()
	if w != null:
		w.done = true
	_flow().complete_stage()


func dove() -> void:
	var w: StageWorld = _world()
	if w != null:
		w.birds.call_dove(w.player, w.run, w.enemies.list, w.combat, w.mech)
		return
	var n: Nivel = _nivel()
	if n != null:
		n.llamar_paloma()


func clear_ov() -> void:
	_flow().overlay = ""
	var w: StageWorld = _world()
	if w != null:
		w.say_t = 0.0
		w.big_t = 0.0
		return
	var n: Nivel = _nivel()
	if n != null:
		n.aviso_t = 0.0
		n.cartel_t = 0.0
		n.cola.clear()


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
