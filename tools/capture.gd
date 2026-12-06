extends SceneTree
## Capturas de la escena real a 320 x 180 (manual + capturas lado a lado, iteración 16).
## Uso: Godot --path . --script res://tools/capture.gd -- <carpeta de salida>

const SHOTS: Array = [
	["01_titulo", -1, ""],
	["02_pesadilla", 0, ""],
	["03_tutorial", 1, ""],
	["04_la_verdad", 2, ""],
	["05_rio_4_1", 3, ""],
	["06_pausa", 3, "pause"],
	["07_mis_aves", 3, "aves"],
	["08_campamento", 3, "camp"],
]

var _game: Node
var _out: String = "user://capturas"
var _i: int = -1
var _wait: int = 0


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	DirAccess.make_dir_recursive_absolute(_out)
	_game = (load("res://src/scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_game)
	_wait = 30


func _process(_delta: float) -> bool:
	_wait -= 1
	if _wait > 0:
		return false
	if _i >= 0:
		var vp: SubViewport = _game.get("_viewport")
		var path: String = "%s/%s.png" % [_out, SHOTS[_i][0]]
		vp.get_texture().get_image().save_png(path)
		print("captura: ", path)
	_i += 1
	if _i >= SHOTS.size():
		return true
	_setup(SHOTS[_i] as Array)
	_wait = 90
	return false


func _setup(shot: Array) -> void:
	var flow: GameFlow = _game.get("flow")
	var stage: int = shot[1]
	var extra: String = shot[2]
	if stage < 0:
		return
	flow.run = GameFlow.preset(stage)
	flow.go_stage(stage)
	flow.codex_q.clear()
	flow.run.seen.append_array(["nanki", "tantar", "chonta", "paloma", "aves"])
	match extra:
		"pause", "aves":
			flow.overlay = extra
		"camp":
			flow.complete_stage()
