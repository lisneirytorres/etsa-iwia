class_name EnemigoArte
extends RefCounted
## Enemigos de la vista desde arriba leídos de sus escenas en res://assets/personajes/enemigos/
## (una carpeta por enemigo con su escena, su SpriteFrames y sus PNG, como los personajes).
## Del nodo Sprite, el juego usa los cuadros, su velocidad, position, scale, offset y
## modulate. El estado del enemigo elige la animación (ver animacion()). Siguen en el
## código: el temblor del guardián, el vaivén del murciélago, el camuflaje, el destello
## blanco al recibir un golpe y la vuelta del mini jefe hacia donde mira.

const DIR := "res://assets/personajes/enemigos/"
## Carpeta de cada tipo de enemigo (el "lazo" antiguo usa el dibujo de la sombra).
const CARPETAS: Dictionary = {
	"sombra": "sombra",
	"lazo": "sombra",
	"murci": "murcielago",
	"espinero": "espinero",
	"guardian": "guardian",
	"jaguar": "emboscado_corteza",
}

static var _blancos: Dictionary = {}


static func escena(kind: String) -> String:
	var c: String = CARPETAS.get(kind, "sombra")
	return DIR + c + "/" + c + ".tscn"


## Animación según el estado: murciélago alerta (w); espinero carga (w); guardián carga
## (w, c) o expuesto (r); mini jefe corre (lunge, camo), prepara (lw), boca (bw, tw) o
## lengua (tongue).
static func animacion(e: Enemy) -> String:
	match e.kind:
		"murci":
			return "alerta" if e.st == "w" else "vuela"
		"espinero":
			return "carga" if e.st == "w" else "quieto"
		"guardian":
			if e.st == "w" or e.st == "c":
				return "carga"
			return "expuesto" if e.st == "r" else "quieto"
		"jaguar":
			match e.st:
				"lunge", "camo":
					return "corre"
				"lw":
					return "prepara"
				"bw", "tw":
					return "boca"
				"tongue":
					return "lengua"
			return "acecha"
	return "camina"


## Cuadro de la animación en el tiempo t, a la velocidad del SpriteFrames.
static func cuadro(e: Enemy, t: float) -> Image:
	var ruta: String = escena(e.kind)
	var anim: String = animacion(e)
	var cuadros: Array[Image] = PixelSpriteBuilder.frames_of(ruta, anim)
	var sf: SpriteFrames = PixelSpriteBuilder.look(ruta)["frames"]
	var vel: float = sf.get_animation_speed(anim)
	if vel <= 0.0 or cuadros.size() == 1:
		return cuadros[0]
	return cuadros[floori(t * vel) % cuadros.size()]


## Mira a la izquierda: hacia donde ataca o, si no ataca, hacia Etsa (solo el mini jefe).
static func mira_izquierda(e: Enemy) -> bool:
	if e.kind != "jaguar":
		return false
	if e.st in ["lunge", "lw", "tw", "tongue"]:
		return e.aim.x < 0
	return e.face_left


static func dibujar(g: Gfx, e: Enemy, at: Vector2, t: float, blanco: bool) -> void:
	var lk: Dictionary = PixelSpriteBuilder.look(escena(e.kind))
	var img: Image = cuadro(e, t)
	if blanco:
		img = _blanco(img)
	var mover := Vector2.ZERO
	if e.kind == "murci":
		# Vaivén del vuelo: 2 px arriba y abajo.
		mover.y = sin(e.t * 6) * 2
	elif e.kind == "guardian" and e.st == "w":
		# Tiembla mientras avisa que va a embestir.
		mover.x = randf() * 2.0 - 1.0
	g.save()
	if e.kind == "jaguar" and e.st == "camo":
		# Camuflado: casi invisible, titila entre 14 % y 30 % de opacidad.
		g.global_alpha = 0.22 + 0.08 * sin(t * 12)
	g.translate(Gfx.r0(at.x + mover.x), Gfx.r0(at.y + mover.y))
	if mira_izquierda(e):
		g.scale(-1, 1)
	var p: Vector2 = lk["position"]
	var s: Vector2 = lk["scale"]
	g.translate(p.x, p.y)
	if s != Vector2.ONE:
		g.scale(s.x, s.y)
	var off: Vector2 = lk["offset"]
	var mod: Color = lk["modulate"]
	if mod != Color.WHITE and not blanco:
		g.image_tinted(img, Rect2(off, Vector2(img.get_size())), mod)
	else:
		g.image(img, off.x, off.y)
	g.restore()


## Destello al recibir un golpe: lo que se ve del enemigo queda blanco; la sombra del
## suelo (casi transparente) no cambia.
static func _blanco(src: Image) -> Image:
	var k: int = src.get_instance_id()
	if not _blancos.has(k):
		var img: Image = src.duplicate()
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				# Más de la mitad de opaco: es el cuerpo, no la sombra.
				if c.a > 0.5:
					img.set_pixel(x, y, Color(1, 1, 1, c.a))
		_blancos[k] = img
	return _blancos[k]
