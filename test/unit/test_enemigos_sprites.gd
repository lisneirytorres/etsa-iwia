extends GdUnitTestSuite
## Enemigos como sprites editables (assets/personajes/enemigos/): cada estado elige su
## animación, los cuadros salen del SpriteFrames y el destello blanco no toca la sombra.

const ANIMS: Dictionary = {
	"sombra": ["camina"],
	"murci": ["vuela", "alerta"],
	"espinero": ["quieto", "carga"],
	"guardian": ["quieto", "carga", "expuesto"],
	"jaguar": ["acecha", "corre", "prepara", "boca", "lengua"],
}


func _enemigo(kind: String, st: String = "") -> Enemy:
	var e: Enemy = Enemy.make(kind, Vector2.ZERO, 3, 0, GameRng.new())
	e.st = st
	return e


func test_cada_enemigo_tiene_su_escena_y_sus_animaciones() -> void:
	for kind: String in ANIMS:
		var sf: SpriteFrames = PixelSpriteBuilder.look(EnemigoArte.escena(kind))["frames"]
		for anim: String in ANIMS[kind]:
			(
				assert_bool(sf.has_animation(anim))
				. override_failure_message(kind + " " + anim)
				. is_true()
			)
			assert_int(sf.get_frame_count(anim)).is_greater(0)


func test_el_estado_elige_la_animacion() -> void:
	assert_str(EnemigoArte.animacion(_enemigo("murci", "w"))).is_equal("alerta")
	assert_str(EnemigoArte.animacion(_enemigo("espinero", "w"))).is_equal("carga")
	assert_str(EnemigoArte.animacion(_enemigo("guardian", "c"))).is_equal("carga")
	assert_str(EnemigoArte.animacion(_enemigo("guardian", "r"))).is_equal("expuesto")
	assert_str(EnemigoArte.animacion(_enemigo("jaguar", "camo"))).is_equal("corre")
	assert_str(EnemigoArte.animacion(_enemigo("jaguar", "tw"))).is_equal("boca")
	assert_str(EnemigoArte.animacion(_enemigo("jaguar", "tongue"))).is_equal("lengua")
	assert_str(EnemigoArte.animacion(_enemigo("lazo"))).is_equal("camina")


func test_los_cuadros_avanzan_con_la_velocidad_del_sprite_frames() -> void:
	var e: Enemy = _enemigo("sombra")
	var sf: SpriteFrames = PixelSpriteBuilder.look(EnemigoArte.escena("sombra"))["frames"]
	var paso: float = 1.0 / sf.get_animation_speed("camina")
	assert_object(EnemigoArte.cuadro(e, 0.0)).is_not_same(EnemigoArte.cuadro(e, paso * 1.5))
	var n: int = sf.get_frame_count("camina")
	assert_object(EnemigoArte.cuadro(e, 0.0)).is_same(EnemigoArte.cuadro(e, paso * n + 0.001))


func test_el_mini_jefe_mira_hacia_donde_ataca() -> void:
	var e: Enemy = _enemigo("jaguar", "lunge")
	e.aim = Vector2.LEFT
	assert_bool(EnemigoArte.mira_izquierda(e)).is_true()
	e.st = ""
	e.face_left = false
	assert_bool(EnemigoArte.mira_izquierda(e)).is_false()


func test_el_destello_blanco_deja_la_sombra() -> void:
	var img: Image = Image.create_empty(2, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color("#1a1024"))
	img.set_pixel(1, 0, Color(0, 0, 0, 0.3))
	var blanco: Image = EnemigoArte._blanco(img)
	assert_object(blanco.get_pixel(0, 0)).is_equal(Color.WHITE)
	assert_float(blanco.get_pixel(1, 0).r).is_equal(0.0)


func test_el_enemigo_del_nivel_se_dibuja_con_su_sprite() -> void:
	var g := RecordingGfx.new()
	g.begin()
	ActorsDraw.enemy(g, _enemigo("guardian", "r"), Vector2(50, 50), 0.0)
	var imgs: Array[Dictionary] = g.of("image")
	assert_int(imgs.size()).is_equal(1)
	# El offset del Sprite (-16, -40) pone la esquina de la imagen respecto de los pies.
	var lk: Dictionary = PixelSpriteBuilder.look(EnemigoArte.escena("guardian"))
	assert_vector(imgs[0]["at"] as Vector2).is_equal(Vector2(50, 50) + (lk["offset"] as Vector2))
