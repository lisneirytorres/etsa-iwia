@tool
class_name Pluma
extends Area2D
## Pluma de un ave en el suelo (versión con nodos, fase 3). Etsa la revive soplando:
## manteniendo E dentro de su Area2D durante 1,2 s (BirdSystem.BLOW_SECONDS).
## Si deja de soplar, el progreso baja. Al revivir sale el ave volando.

signal revivida(pluma: Pluma)

## Especie del ave (Birds.BC): guacamayo, mirlo, perico...
@export var especie: String = "perico":
	set(v):
		especie = v
		queue_redraw()

var progreso: float = 0.0
var hecha: bool = false

var _soplada: bool = false
var _t: float = 0.0
var _rng := GameRng.new()


func _ready() -> void:
	# En el editor solo se dibuja (con @tool el script corre también ahí).
	if Engine.is_editor_hint():
		set_physics_process(false)
		queue_redraw()
		return
	add_to_group("plumas")
	collision_layer = 0
	# Capa 0: nadie lo detecta a él. Máscara Capas.ETSA (bit 2): solo detecta a Etsa.
	collision_mask = Capas.ETSA
	monitorable = false


func cerca(cuerpo: Node2D) -> bool:
	return not hecha and overlaps_body(cuerpo)


## Etsa sopla durante dt segundos.
func soplar(dt: float) -> void:
	if hecha:
		return
	_soplada = true
	var antes: float = progreso
	progreso = minf(1.0, progreso + dt / BirdSystem.BLOW_SECONDS)
	var pasos: float = BirdSystem.BLOW_STEPS
	var fx: Efectos = Efectos.de(self) if is_inside_tree() else null
	if fx != null and floori(progreso * pasos) != floori(antes * pasos):
		# ruido(segundos, Hz, q, volumen): soplido que sube de 900 a 1800 Hz con el progreso.
		fx.ruido(0.2, 900.0 + progreso * 900.0, 1.2, 0.04)
	if progreso >= 1.0:
		revivir()


func revivir() -> void:
	if hecha:
		return
	hecha = true
	var fx: Efectos = Efectos.de(self)
	if fx != null:
		fx.revivir(especie, global_position)
		fx.sacudir(3.0)
		BirdSystem.chirp(fx.ev, especie)
	revivida.emit(self)
	queue_redraw()


## BirdSystem._is_new_species(): un ave de la etapa que Etsa aún no tiene.
func es_especie_nueva(run: RunState, etapa_id: String) -> bool:
	var nuevas: Array = LevelLayout.stage_info(etapa_id).get("sp", [])
	return (
		not BirdSystem.PLAIN_NAMES.has(especie)
		and nuevas.has(especie)
		and not run.has_bird(especie)
	)


## Mensaje al revivir (BirdSystem._revive_message).
func mensaje(run: RunState, etapa_id: String = "b1") -> String:
	if BirdSystem.PLAIN_NAMES.has(especie) or not Birds.AB.has(especie):
		return "¡Un %s vuelve a volar!" % especie
	var ab: Dictionary = Birds.AB[especie]
	if es_especie_nueva(run, etapa_id):
		return "¡%s revivió! Al final del nivel te dará: %s" % [ab["n"], ab["a"]]
	return "¡Un %s vuelve a volar!" % (ab["n"] as String).to_lower()


func _physics_process(dt: float) -> void:
	_t += dt
	if not _soplada and progreso > 0.0:
		progreso = maxf(0.0, progreso - dt)
	_soplada = false
	queue_redraw()


## TopView._feathers().
func _draw() -> void:
	if hecha:
		return
	var g := Gfx.new(self)
	g.begin()
	# Gfx.rgba(rojo, verde, azul de 0 a 255, alfa de 0 = invisible a 1 = opaco):
	# brillo crema que late entre 15 % y 35 % con sin().
	g.fill_style = Gfx.rgba(255, 240, 180, 0.25 + sin(_t * 3 + global_position.x) * 0.1)
	g.ell(0, -4, 9, 7)
	var temblor: float = _rng.randf_range(-0.2, 0.2) if progreso > 0 else 0.0
	BirdsDraw.feather_ico(
		g,
		Vector2(0, -6 + sin(_t * 3) * 1.5 - progreso * 4),
		especie,
		-0.6 + sin(_t * 2) * 0.15 + temblor
	)
	if progreso > 0:
		g.stroke_style = TopView.C_CREAM
		g.line_width = 2
		# Arco de progreso: empieza arriba (-1.57 rad = -90°); TAU = vuelta entera.
		g.stroke_arc(0, -26, 5, -1.57, -1.57 + TAU * progreso)
