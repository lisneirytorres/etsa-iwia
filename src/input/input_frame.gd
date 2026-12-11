class_name InputFrame
extends RefCounted
## Entrada de un cuadro, ya traducida de teclado, mouse y táctil. La simulación solo lee
## esto (plan §2.1-2). "Pulsado" = flanco de este cuadro; "mantenido" = tecla abajo.

## Vector de movimiento normalizado (REQ-CTL-001, P-CTL-01).
var move: Vector2 = Vector2.ZERO
var mouse_pos: Vector2 = Vector2.ZERO
## Indicador de uso del mouse (mUsed): 2 al moverlo y baja 1 por segundo; con 2 s sin
## mover el mouse vuelve la puntería automática (REQ-CTL-003).
var mouse_used: float = 0.0
## Mantenidos.
var attack: bool = false
var shield: bool = false
## R mantenida: soplar la pluma y revivir al ave (REQ-CTL-007).
var blow: bool = false
var fast: bool = false
## Falso durante la guarda posterior a un diálogo (REQ-CTL-015, P-CTL-03).
var attack_allowed: bool = true
## Pulsados.
var weapon_switch: bool = false
## E: solo hablar (REQ-CTL-006).
var interact: bool = false
## F: abrir cofres y la jaula.
var open: bool = false
## G: cosechar chontaduro.
var harvest: bool = false
## Z: comer chontaduro.
var eat: bool = false
var call_dove: bool = false
var dash: bool = false
var pause: bool = false
var confirm: bool = false
var back: bool = false
var skip: bool = false
var menu_up: bool = false
var menu_down: bool = false
var mute: bool = false
## Teclas sueltas para menús y capas (cada pantalla del prototipo mira teclas distintas).
var enter: bool = false
var escape: bool = false
var space: bool = false
var menu_left: bool = false
var menu_right: bool = false
## 1, 2 o 3 (fila superior o teclado numérico); 0 si ninguna.
var digit: int = 0
## Botón de pantalla tocado o clicado (id del botón de la capa), o -1. Lo fija la
## presentación tras su prueba de impacto.
var button: int = -1
var click: bool = false
var focus_lost: bool = false
## Pelea lateral (12g): salto (W, ↑ o Espacio, pulsado), dash solo con Shift (pulsado),
## Soplo del Sol con X (pulsado) y bajar de una plataforma con S o ↓ (mantenido).
var jump: bool = false
var dash_shift: bool = false
var sun: bool = false
var down: bool = false

var _reload: bool = false


func _init(reload: bool = false) -> void:
	_reload = reload


## C pulsada, sin mirar la etapa (en la pelea lateral C también recarga, REQ-IWI-009).
func reload_hit() -> bool:
	return _reload


## C recarga a mano en los niveles, el mini jefe y la pelea (manRel; REQ-CMB-019).
func reload_pressed(stage_id: String) -> bool:
	return _reload and Combat.manual_reload(stage_id)
