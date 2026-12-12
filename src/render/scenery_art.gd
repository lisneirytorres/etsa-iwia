class_name SceneryArt
extends RefCounted
## Elementos del escenario leídos de sus escenas en res://assets/escenario/, como los
## personajes (PixelSpriteBuilder): un nodo raíz, que el código pone en su lugar, y un
## hijo "Sprite" (AnimatedSprite2D) con una animación por variante (día, noche, ruina...).
## Del Sprite se usan los cuadros, la velocidad, position, scale, offset, centered y
## modulate. Los PNG originales salen de tools/hornear_escenario.gd.

const DIR := "res://assets/escenario/"
const CIELO := DIR + "cielo/cielo.tscn"
const ASTROS := DIR + "astros/astros.tscn"
const ARBOL := DIR + "arbol/arbol.tscn"
const ARBUSTO := DIR + "arbusto/arbusto.tscn"
const CASA := DIR + "casa/casa.tscn"
const FUEGO := DIR + "fuego/fuego.tscn"
const SUELO := DIR + "suelo/suelo.tscn"
const INTERIOR := DIR + "interior/interior.tscn"
const GUARIDA := DIR + "guarida/guarida.tscn"
const HAZ := DIR + "haz/haz.tscn"
## Objetos de los niveles (tools/hornear_aves_objetos.gd).
const OBJETOS := "res://assets/objetos/"
const COFRE := OBJETOS + "cofre/cofre.tscn"
const PALANCA := OBJETOS + "palanca/palanca.tscn"
const ALTAR := OBJETOS + "altar/altar.tscn"
const JAULA_PERICO := OBJETOS + "jaula_perico/jaula_perico.tscn"
const JAULA_AVES := OBJETOS + "jaula_aves/jaula_aves.tscn"
const PALMERA := OBJETOS + "palmera/palmera.tscn"
const CHONTADURO := OBJETOS + "chontaduro/chontaduro.tscn"
const DERRUMBE := OBJETOS + "derrumbe/derrumbe.tscn"
const RIO := OBJETOS + "rio/rio.tscn"
const NANKI := OBJETOS + "nanki/nanki.tscn"
const ESCUDO := OBJETOS + "escudo/escudo.tscn"
## Animaciones de CIELO por número de cielo (SC.sky).
const CIELOS: Array[String] = ["noche", "atardecer", "dia", "tormenta"]
## Alto del árbol tal como está dibujado en arbol.tscn (de la raíz a la copa).
const ARBOL_ALTO: int = 80


## Cuadro de `anim` en el instante t, según la velocidad y la duración de cada cuadro.
static func frame(scene: String, anim: String, t: float) -> Image:
	var imgs: Array[Image] = PixelSpriteBuilder.frames_of(scene, anim)
	var sf: SpriteFrames = PixelSpriteBuilder.look(scene)["frames"]
	var speed: float = sf.get_animation_speed(anim)
	if imgs.size() == 1 or speed <= 0.0:
		return imgs[0]
	var total: float = 0.0
	for i: int in imgs.size():
		total += sf.get_frame_duration(anim, i)
	var u: float = fposmod(t * speed, total)
	for i: int in imgs.size():
		u -= sf.get_frame_duration(anim, i)
		if u < 0.0:
			return imgs[i]
	return imgs[imgs.size() - 1]


## Dibuja el elemento con su nodo raíz en `at`. Lo que quede por debajo de `cut_y`
## (en pantalla) no se dibuja: así el tronco de un árbol termina en el suelo.
static func draw(
	g: Gfx, scene: String, anim: String, at: Vector2, t: float = 0.0, cut_y: float = INF
) -> void:
	var lk: Dictionary = PixelSpriteBuilder.look(scene)
	var img: Image = frame(scene, anim, t)
	var size := Vector2(img.get_size())
	var pos: Vector2 = lk["position"]
	var sc: Vector2 = lk["scale"]
	var top_left: Vector2 = lk["offset"]
	if lk["centered"]:
		top_left -= (size / 2).floor()
	var h: float = size.y
	if cut_y < INF and sc.y > 0.0:
		# Filas de la imagen que quedan por encima de cut_y, ya sin la escala del nodo.
		h = clampf(floorf((cut_y - at.y - pos.y) / sc.y - top_left.y), 0.0, size.y)
		if h <= 0.0:
			return
	g.save()
	g.translate(at.x + pos.x, at.y + pos.y)
	if sc != Vector2.ONE:
		g.scale(sc.x, sc.y)
	g.image_part(
		img, Rect2(0, 0, size.x, h), Rect2(top_left, Vector2(size.x, h)), lk["modulate"] as Color
	)
	g.restore()


## Dibuja otra imagen (por ejemplo, una silueta) con el Sprite de la escena.
static func draw_image(g: Gfx, scene: String, img: Image, at: Vector2) -> void:
	var lk: Dictionary = PixelSpriteBuilder.look(scene)
	var size := Vector2(img.get_size())
	var pos: Vector2 = lk["position"]
	var sc: Vector2 = lk["scale"]
	var top_left: Vector2 = lk["offset"]
	if lk["centered"]:
		top_left -= (size / 2).floor()
	g.save()
	g.translate(at.x + pos.x, at.y + pos.y)
	if sc != Vector2.ONE:
		g.scale(sc.x, sc.y)
	g.image_part(img, Rect2(Vector2.ZERO, size), Rect2(top_left, size), lk["modulate"] as Color)
	g.restore()


## Árbol de alto h con la base en (x, ground_y), cortado en el suelo.
static func tree(g: Gfx, anim: String, x: float, h: float, ground_y: float) -> void:
	draw(g, ARBOL, anim, Vector2(x, ground_y - h + ARBOL_ALTO), 0.0, ground_y)
