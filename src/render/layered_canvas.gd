class_name LayeredCanvas
extends Node2D
## Lienzo de 320 x 180 en dos capas con desaturación entre ellas: lo que el .tsx hacía con
## globalCompositeOperation "saturation" a mitad del cuadro (sceneryFx, L1554).
## painter: Callable(g: Gfx, layer: int) -> void; se llama con layer 0 (fondo) y 1 (resto).
## saturation: 1 = sin cambio; 0,7 = desatura el fondo un 30 %.

const SHADER: Shader = preload("res://src/render/desaturate.gdshader")

var painter: Callable = Callable()
var saturation: float = 1.0

var _back: Node2D
var _copy: BackBufferCopy
var _desat: ColorRect
var _front: Node2D
var _g_back: Gfx
var _g_front: Gfx


func _ready() -> void:
	_back = Node2D.new()
	_back.name = "Fondo"
	add_child(_back)
	_copy = BackBufferCopy.new()
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_copy)
	_desat = ColorRect.new()
	_desat.name = "Desaturar"
	_desat.size = Vector2(Gfx.W, Gfx.H)
	_desat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	_desat.material = mat
	add_child(_desat)
	_front = Node2D.new()
	_front.name = "Frente"
	add_child(_front)
	_g_back = Gfx.new(_back)
	_g_front = Gfx.new(_front)
	_back.draw.connect(_paint.bind(_g_back, 0))
	_front.draw.connect(_paint.bind(_g_front, 1))


## Pide un cuadro nuevo con la saturación indicada.
func refresh(sat: float) -> void:
	saturation = sat
	var on: bool = sat < 1.0
	_copy.visible = on
	_desat.visible = on
	(_desat.material as ShaderMaterial).set_shader_parameter("amount", 1.0 - clampf(sat, 0, 1))
	_back.queue_redraw()
	_front.queue_redraw()


func _paint(g: Gfx, layer: int) -> void:
	if not painter.is_valid():
		return
	g.begin()
	painter.call(g, layer)
