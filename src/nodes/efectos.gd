class_name Efectos
extends Node2D
## Partículas, números y textos flotantes, anillos de aviso, aves que salen volando y temblor
## de cámara de la versión con nodos (fase 3). Usa los mismos ParticlePool, FloatTextPool y
## ScreenShake que el juego actual y dibuja como TopView (_particles, _floats,
## _telegraphs y los "flys"). Se busca con Efectos.de(nodo).

# Colores hexadecimales "#RRGGBB" (rojo, verde, azul de 00 a ff): crema casi blanco
# para el golpe normal y amarillo dorado para el crítico.
const COLOR_GOLPE: Color = Color("#f4ead8")
const COLOR_CRITICO: Color = Color("#ffd21a")

## Cámara a la que se le aplica el temblor.
var camara: Camera2D
var particulas := ParticlePool.new()
var textos: FloatTextPool
var temblor: ScreenShake
var rng := GameRng.new()
## Sonidos (tone, noise, thud) para el Synth del nivel, igual que en el juego actual.
var ev := GameEvents.new()
## {"pos", "r", "t", "max"}: max < 0 anillo que crece; > 0 aviso rojo de aparición.
var avisos: Array[Dictionary] = []
## {"k", "pos", "vel", "t"}: aves revividas que se van volando.
var aves: Array[Dictionary] = []

var _t: float = 0.0
var _offset_base: Vector2 = Vector2.ZERO


static func de(nodo: Node) -> Efectos:
	return nodo.get_tree().get_first_node_in_group("efectos") as Efectos


func _init() -> void:
	textos = FloatTextPool.new(rng)
	temblor = ScreenShake.new(rng)


func _ready() -> void:
	add_to_group("efectos")
	z_index = 20
	if camara != null:
		_offset_base = camara.offset


## burst() del juego: n partículas en todas direcciones.
func rafaga(n: int, color: Color, pos: Vector2, velocidad: float, gravedad: float = 0.0) -> void:
	for i: int in n:
		var a: float = rng.randf_range(0.0, TAU)
		var s: float = rng.randf_range(0.3, 1.0) * velocidad
		particulas.spawn(
			pos,
			Vector2(cos(a), sin(a)) * s,
			rng.randf_range(0.3, 0.7),
			color,
			1 if rng.randf() < 0.5 else 2,
			gravedad
		)


func texto(t: String, color: Color, pos: Vector2) -> void:
	textos.spawn(pos.x, pos.y, t, color)


func sacudir(fuerza: float) -> void:
	temblor.add(fuerza)


## Anillo crema que crece (max < 0) o aviso rojo de un enemigo que va a aparecer.
func aviso(pos: Vector2, radio: float, duracion: float) -> void:
	avisos.append({"pos": pos, "r": radio, "t": 0.0, "max": duracion})


## Franja roja que avisa una carga o un ataque en línea (tels con len de edits51).
func aviso_linea(pos: Vector2, ang: float, largo: float, duracion: float) -> void:
	avisos.append({"pos": pos, "r": 0.0, "t": 0.0, "max": duracion, "a": ang, "len": largo})


## StageWorld._revive_fx(): plumas de colores, anillo y el ave que sale volando.
func revivir(sp: String, pos: Vector2) -> void:
	var cols: Array = Birds.BC[sp]
	for i: int in 26:
		var a: float = rng.randf_range(0.0, TAU)
		var v: float = rng.randf_range(30.0, 120.0)
		var vel := Vector2(cos(a) * v, sin(a) * v - 30.0)
		particulas.spawn(
			pos - Vector2(0, 8),
			vel,
			rng.randf_range(0.5, 1.1),
			Color(cols[i % 3] as String),
			2,
			80.0
		)
	aviso(pos, 40.0, -0.3)
	aves.append(
		{
			"k": sp,
			"pos": pos - Vector2(0, 8),
			"vel": Vector2(rng.randf_range(-30, 30), -60),
			"t": 1.6
		}
	)


func _process(dt: float) -> void:
	_t += dt
	particulas.step(dt)
	textos.step(dt)
	temblor.step(dt)
	if camara != null:
		camara.offset = _offset_base + Vector2(temblor.offset())
	for a: Dictionary in avisos:
		a["t"] = (a["t"] as float) + dt
	avisos = avisos.filter(
		func(a: Dictionary) -> bool: return (a["t"] as float) < absf(a["max"] as float)
	)
	for ave: Dictionary in aves:
		ave["t"] = (ave["t"] as float) - dt
		var vel: Vector2 = ave["vel"]
		ave["pos"] = (ave["pos"] as Vector2) + vel * dt
		ave["vel"] = vel - Vector2(0, 30.0 * dt)
	aves = aves.filter(func(ave: Dictionary) -> bool: return (ave["t"] as float) > 0)
	queue_redraw()


func _draw() -> void:
	var g := Gfx.new(self)
	g.begin()
	_dibujar_avisos(g)
	for ave: Dictionary in aves:
		var vel: Vector2 = ave["vel"]
		BirdsDraw.bird(g, ave["pos"] as Vector2, ave["k"] as String, _t * 18, vel.x < 0, 1)
	for i: int in particulas.count:
		g.save()
		g.global_alpha = clampf(particulas.get_alpha(i), 0, 1)
		var p: Vector2 = particulas.get_position(i)
		var s: int = particulas.get_size(i)
		g.rect(p.x, p.y, s, s, particulas.get_color(i))
		g.restore()
	for i: int in textos.count:
		g.save()
		g.global_alpha = clampf(textos.get_alpha(i), 0, 1)
		g.tx(textos.get_text(i), textos.get_x(i), textos.get_y(i), textos.get_color(i), 8, 1)
		g.restore()


## TopView._telegraphs().
func _dibujar_avisos(g: Gfx) -> void:
	for a: Dictionary in avisos:
		var p: Vector2 = a["pos"]
		var mx: float = a["max"]
		var tt: float = a["t"]
		var r: float = a["r"]
		if mx < 0:
			var k: float = tt / -mx
			# rgba(rojo, verde, azul de 0 a 255, alfa de 0 a 1): crema que se desvanece.
			g.stroke_style = Gfx.rgba(255, 240, 180, 1 - k)
			g.line_width = 2
			g.stroke_ellipse(p.x, p.y, r * k + 2, (r * k + 2) * 0.6)
			continue
		var largo: float = a.get("len", 0.0)
		if largo > 0:
			g.save()
			g.translate(p.x, p.y - 6)
			g.rotate(a["a"] as float)
			# Franja roja que late (alfa 0 a 0,6) y crece hasta el largo del ataque.
			g.rect(
				0,
				-7,
				largo * minf(1, tt / mx + 0.3),
				14,
				Gfx.rgba(255, 40, 30, 0.3 + 0.3 * sin(tt * 25))
			)
			g.restore()
			continue
		# Rojo anaranjado que parpadea: sin() oscila entre -1 y 1, así el alfa va de 0,3 a 0,9.
		g.stroke_style = Gfx.rgba(255, 60, 30, 0.6 + 0.3 * sin(tt * 25))
		g.line_width = 1
		for i: int in 12:
			var ang: float = i * TAU / 12
			var k2: float = tt / mx
			g.line(
				p.x + cos(ang) * 10,
				p.y - 8 + sin(ang) * 8,
				p.x + cos(ang) * (10 + r * k2),
				p.y - 8 + sin(ang) * (8 + r * 0.7 * k2)
			)


## Sonidos del juego actual (GameEvents): los toca el Synth del nivel.
# freq en Hz (más alto = más agudo); onda: "sine" suave, "triangle" silbido, "square"
# áspero de videojuego, "sawtooth" zumbón; vol 0 a 1 (se usan ~0,02-0,06); desliz = Hz
# que sube (+) o baja (-) durante el sonido; retraso = segundos antes de empezar.
func tono(
	freq: float, dur: float, onda: String, vol: float, desliz: float, retraso: float = 0.0
) -> void:
	ev.tone(freq, dur, onda, vol, desliz, retraso)


# Ráfaga de ruido blanco (soplido, golpe de aire); freq y q eligen la zona del ruido.
func ruido(dur: float, freq: float, q: float, vol: float, retraso: float = 0.0) -> void:
	ev.emit_event("noise", [dur, freq, q, vol, retraso])


func golpe_sordo(v: float) -> void:
	ev.emit_event("thud", [v])


## Para nodos que pueden estar fuera del nivel (pruebas): no hace nada sin Efectos.
static func sonar(
	nodo: Node,
	freq: float,
	dur: float,
	onda: String,
	vol: float,
	desliz: float,
	retraso: float = 0.0
) -> void:
	if not nodo.is_inside_tree():
		return
	var fx: Efectos = de(nodo)
	if fx != null:
		fx.tono(freq, dur, onda, vol, desliz, retraso)
