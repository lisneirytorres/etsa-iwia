class_name BirdsDraw
extends RefCounted
## Aves pequeñas: bird(), featherIco() y birdSil() del prototipo, ahora con sprites. Cada
## especie tiene su carpeta en res://assets/personajes/aves/ con el ave (alas_abajo,
## alas_arriba y, en la paloma, las mismas con collar) y su pluma. Los PNG originales
## salen de tools/hornear_aves_objetos.gd. El collar de la paloma sigue a
## Sprites.dove_collar (doveCollarVis del .tsx).

const DIR := "res://assets/personajes/aves/"
const SIL_COLOR: Color = Color("#0c0806")
## Especie que se usa si una de data/aves.json todavía no tiene carpeta.
const SIN_CARPETA := "perico"

static var _existe: Dictionary = {}
static var _siluetas: Dictionary = {}


static func escena(k: String) -> String:
	var sp: String = _especie(k)
	return DIR + sp + "/" + sp + ".tscn"


static func escena_pluma(k: String) -> String:
	var sp: String = _especie(k)
	return DIR + sp + "/" + sp + "_pluma.tscn"


static func _especie(k: String) -> String:
	if not _existe.has(k):
		_existe[k] = ResourceLoader.exists(DIR + k + "/" + k + ".tscn")
	return k if _existe[k] else SIN_CARPETA


## Animación del ave: la garza no vuela; las demás alternan las alas con la fase fl.
static func animacion(k: String, fl: float) -> String:
	if _especie(k) == "garza":
		return "quieta"
	var anim: String = "alas_arriba" if sin(fl) > 0 else "alas_abajo"
	if _especie(k) == "paloma" and Sprites.dove_collar:
		anim += "_collar"
	return anim


## bird(x, y, k, fl, flip, s): ave de lado; fl es la fase del aleteo.
static func bird(g: Gfx, at: Vector2, k: String, fl: float, flip: bool, s: float) -> void:
	g.save()
	g.translate(Gfx.r0(at.x), Gfx.r0(at.y))
	g.scale(-s if flip else s, s)
	SceneryArt.draw(g, escena(k), animacion(k, fl), Vector2.ZERO)
	g.restore()


## featherIco(x, y, sp, a): pluma girada a.
static func feather_ico(g: Gfx, at: Vector2, sp: String, a: float) -> void:
	g.save()
	g.translate(Gfx.r0(at.x), Gfx.r0(at.y))
	g.rotate(a)
	SceneryArt.draw(g, escena_pluma(sp), "quieta", Vector2.ZERO)
	g.restore()


## birdSil(x, y, k): silueta oscura del ave (aves aún no rescatadas): el sprite con
## todo lo visible pintado de SIL_COLOR.
static func bird_sil(g: Gfx, at: Vector2, k: String) -> void:
	var ruta: String = escena(k)
	var anim: String = animacion(k, 0.0)
	var src: Image = SceneryArt.frame(ruta, anim, 0.0)
	var key: int = src.get_instance_id()
	if not _siluetas.has(key):
		var img: Image = src.duplicate()
		for y: int in img.get_height():
			for x: int in img.get_width():
				if img.get_pixel(x, y).a > 0.0:
					img.set_pixel(x, y, SIL_COLOR)
		_siluetas[key] = img
	SceneryArt.draw_image(g, ruta, _siluetas[key] as Image, Vector2(Gfx.r0(at.x), Gfx.r0(at.y)))
