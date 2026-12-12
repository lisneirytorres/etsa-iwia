class_name Chontaduro
extends Area2D
## Chontaduro en el suelo (versión con nodos, fase 3): lo sueltan algunos enemigos al morir
## y la emboscada al terminar. Etsa lo recoge al tocarlo; desaparece a los 20 s.

var vida: float = Mechanisms.PICK_LIFETIME

var _t: float = 0.0


func _ready() -> void:
	collision_layer = 0
	# Capa 0: nadie lo detecta a él. Máscara Capas.ETSA (bit 2): solo detecta a Etsa.
	collision_mask = Capas.ETSA
	monitorable = false
	body_entered.connect(_al_tocar)


func _al_tocar(cuerpo: Node2D) -> void:
	if cuerpo is EtsaBody and not is_queued_for_deletion():
		(cuerpo as EtsaBody).run.cht += 1
		var fx: Efectos = Efectos.de(self)
		if fx != null:
			# tono(Hz, segundos, onda, volumen, desliz en Hz, retraso en s):
			# 880 Hz agudo, onda sine (suave), sube 300 Hz: un "plin".
			fx.tono(880.0, 0.08, "sine", 0.04, 300.0)
			# Eventos del juego: abre la ficha "chonta" del códice y muestra el contador.
			fx.ev.emit_event("codex", ["chonta"])
			fx.ev.emit_event("cht_show", [Mechanisms.SHOW_AFTER_PICK])
		queue_free()


func _process(dt: float) -> void:
	_t += dt
	vida -= dt
	if vida <= 0.0:
		queue_free()
	queue_redraw()


## TopView._picks().
func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	# Flota 1 px arriba y abajo; cada fruto a su ritmo según dónde está.
	SceneryArt.draw(g, SceneryArt.CHONTADURO, "quieto", Vector2(0, sin(_t * 4 + global_position.x)))
