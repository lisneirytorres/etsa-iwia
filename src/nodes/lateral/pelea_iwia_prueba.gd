extends Node2D
## Prueba manual de la pelea con Iwia (abrir pelea_iwia_prueba.tscn y pulsar F6): crea una
## partida como "Elegir sección" de la pelea final y maneja la escena con InputRouter, igual
## que nivel_prueba.gd. Al ganar o caer, R vuelve a empezar.

const ESCENA: PackedScene = preload("res://src/nodes/lateral/pelea_iwia.tscn")
## Índice de "boss" en Stages.LIST.
const ETAPA_JEFE: int = 11

var router := InputRouter.new()
var reloj := GameClock.new()
var ev := GameEvents.new()
var rng := GameRng.new()
var run: RunState
var synth: Synth
var pelea: PeleaIwia
var ganada: bool = false


func _ready() -> void:
	ev.record = false
	ev.event.connect(_al_evento)
	synth = Synth.new()
	synth.name = "Synth"
	add_child(synth)
	synth.attach(ev)
	_empezar()


func _empezar() -> void:
	if pelea != null:
		pelea.queue_free()
	ganada = false
	run = GameFlow.preset(ETAPA_JEFE)
	pelea = ESCENA.instantiate() as PeleaIwia
	add_child(pelea)
	pelea.preparar(run, ev, rng, false)
	pelea.completada.connect(func() -> void: ganada = true)


func _al_evento(tipo: String, args: Array) -> void:
	if tipo == "hit_stop":
		reloj.request_hit_stop(args[0] as float)
	elif tipo == "guard":
		router.start_guard()


func _input(evento: InputEvent) -> void:
	if evento is InputEventKey or evento is InputEventMouseButton:
		synth.unlock()
	if evento is InputEventMouseMotion:
		router.mouse_motion((evento as InputEventMouseMotion).position)
		return
	if evento is InputEventMouseButton and (evento as InputEventMouseButton).pressed:
		router.mouse_motion((evento as InputEventMouseButton).position)
	KeyCodes.feed(router, evento)


func _physics_process(delta: float) -> void:
	var dt: float = reloj.consume(delta)
	var f: InputFrame = router.build_frame(maxf(dt, 0.0))
	router.end_frame()
	if (ganada or run.hp <= 0) and Input.is_physical_key_pressed(KEY_R):
		_empezar()
		return
	if dt > 0.0 and not ganada and run.hp > 0:
		pelea.paso(dt, f)
		synth.music(dt, "side", 1, run.revived, run.birds)
