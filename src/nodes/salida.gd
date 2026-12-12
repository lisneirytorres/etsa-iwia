@tool
class_name Salida
extends Area2D
## Salida del nivel (versión con nodos, fase 3): se abre al revivir todas las plumas y,
## abierta, termina la etapa cuando Etsa entra (StageWorld: EXIT_RADIUS 14).

signal alcanzada

var abierta: bool = false

var _t: float = 0.0


func _ready() -> void:
	# En el editor solo se dibuja, como si estuviera abierta (con @tool el script corre ahí).
	if Engine.is_editor_hint():
		set_process(false)
		queue_redraw()
		return
	collision_layer = 0
	# Capa 0: nadie lo detecta a él. Máscara Capas.ETSA (bit 2): solo detecta a Etsa.
	collision_mask = Capas.ETSA
	monitorable = false
	body_entered.connect(_al_entrar)


func abrir() -> void:
	abierta = true
	for cuerpo: Node2D in get_overlapping_bodies():
		_al_entrar(cuerpo)


func _al_entrar(cuerpo: Node2D) -> void:
	if abierta and cuerpo is EtsaBody:
		abierta = false
		alcanzada.emit()


func _process(dt: float) -> void:
	_t += dt
	queue_redraw()


## TopView._exit().
func _draw() -> void:
	if not abierta and not Engine.is_editor_hint():
		return
	var g := Gfx.new(self)
	g.begin()
	dibujar(g)


## Óvalo que late, aro dorado y el texto "Salida" (REQ-NIV-017).
func dibujar(g: Gfx) -> void:
	# Gfx.rgba(rojo, verde, azul de 0 a 255, alfa de 0 = invisible a 1 = opaco):
	# resplandor amarillo que late entre 15 % y 35 %.
	g.fill_style = Gfx.rgba(255, 220, 120, 0.25 + sin(_t * 4) * 0.1)
	g.ell(0, 0, 14, 7)
	g.stroke_style = TopView.C_GOLD
	g.line_width = 1
	g.stroke_ellipse(0, 0, 11 + sin(_t * 4) * 2, 5)
	# Texto amarillo dorado (hex "#RRGGBB"), tamaño 8, centrado (1).
	g.tx("Salida", 0, -20, Color("#ffd27a"), 8, 1)
