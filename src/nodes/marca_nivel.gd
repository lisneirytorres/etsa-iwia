@tool
class_name MarcaNivel
extends Node2D
## Un punto del nivel que se mueve en el editor: dónde empieza Etsa, la salida, cada pluma,
## el cofre, la garza, el altar, la jaula y el mini jefe. Son hijos del nodo Marcas de la
## escena del nivel (assets/niveles/). Se pegan al centro de la casilla de 16 px más
## cercana. En el juego no se ven: el nivel pone ahí la pluma, la salida, el personaje...

const TS: int = TileMapData.TS
## Letra del mapa de texto de cada tipo (S inicio, E salida, C cofre, G garza, A altar,
## J jaula, K mini jefe; las plumas son números).
const LETRAS: Dictionary = {
	"inicio": "S",
	"salida": "E",
	"cofre": "C",
	"garza": "G",
	"altar": "A",
	"jaula": "J",
	"jefe": "K",
}
## Color del recuadro en el editor.
const COLORES: Dictionary = {
	"inicio": Color("#5ad85a"),
	"salida": Color("#ffd21a"),
	"pluma": Color("#7ad0ff"),
	"cofre": Color("#c8964a"),
	"garza": Color("#f0f0f0"),
	"altar": Color("#b07ae8"),
	"jaula": Color("#a07a44"),
	"jefe": Color("#e85a5a"),
}

@export_enum("inicio", "salida", "pluma", "cofre", "garza", "altar", "jaula", "jefe")
var tipo: String = "inicio":
	set(v):
		tipo = v
		queue_redraw()
## Orden de la pluma (1 = la primera ave de la etapa, 2 = la segunda...).
@export_range(1, 9) var numero: int = 1:
	set(v):
		numero = v
		queue_redraw()


func casilla() -> Vector2i:
	return Vector2i(floori(position.x / TS), floori(position.y / TS))


func letra() -> String:
	return str(numero) if tipo == "pluma" else LETRAS.get(tipo, "?")


func _ready() -> void:
	if Engine.is_editor_hint():
		set_notify_transform(true)


func _notification(que: int) -> void:
	if que == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		var pegada: Vector2 = MapaTexto.centro(casilla())
		if position != pegada:
			position = pegada


## Solo en el editor: un recuadro de color con la letra del mapa de texto.
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var col: Color = COLORES.get(tipo, Color.WHITE)
	draw_rect(Rect2(-7, -7, 14, 14), Color(col, 0.35))
	draw_rect(Rect2(-7, -7, 14, 14), col, false, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(-4, 4), letra(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
