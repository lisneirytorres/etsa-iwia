class_name Synth
extends Node
## Audio sintetizado (REQ-TEC-014 a 017): port de ensureAudio(), tone(), noise(), thud() y
## music() del prototipo (L474-L505, L3556-L3564). Cada sonido se pre-renderiza a un
## AudioStreamWAV (16 bits, mono) con su retardo como silencio inicial, y se guarda en
## caché por parámetros. No suena nada hasta unlock() (primera interacción, REQ-TEC-015).

const MIX_RATE: int = 22050
## Volumen maestro del prototipo (master.gain = 0.7), horneado en las muestras.
const MASTER: float = 0.7
## Silencio del exponentialRamp (no puede llegar a 0).
const FLOOR: float = 0.0001
## o.stop(now + dur + 0.05): cola después de la envolvente.
const TAIL: float = 0.05
const MIN_SLIDE_FREQ: float = 30.0
const ATTACK_MAX: float = 0.02
const ATTACK_RATIO: float = 0.3
const NOISE_ATTACK_RATIO: float = 0.3
const NOISE_SEED: int = 7
const POOL_SIZE: int = 16
const CACHE_LIMIT: int = 512
## music(): paso de 0,3 s (0,22 en la vista lateral), ciclo de 16 pasos.
const MUSIC_STEP: float = 0.3
const MUSIC_STEP_SIDE: float = 0.22
const MUSIC_CYCLE: int = 16
const WAVES: Array[String] = ["sine", "square", "sawtooth", "triangle"]

var unlocked: bool = false
var muted: bool = false
## Sonidos que de verdad se mandaron a reproducir (para pruebas y depuración).
var played: int = 0

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _cache: Dictionary = {}
var _mus_t: float = 0.0
var _mus_step: int = 0
var _rng := RandomNumberGenerator.new()
## Eventos propios para los cantos de la música (no ensucian el registro del juego).
var _own_ev := GameEvents.new()


func _init() -> void:
	_own_ev.event.connect(_on_event)


func _ready() -> void:
	for i: int in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


## Escucha los sonidos que pide la simulación.
func attach(ev: GameEvents) -> void:
	if not ev.event.is_connected(_on_event):
		ev.event.connect(_on_event)


## ensureAudio(): se llama con la primera tecla, toque o clic.
func unlock() -> void:
	unlocked = true


func set_muted(on: bool) -> void:
	muted = on
	if on:
		for p: AudioStreamPlayer in _players:
			p.stop()


func _on_event(kind: String, args: Array) -> void:
	match kind:
		"tone":
			tone(
				args[0] as float,
				args[1] as float,
				args[2] as String,
				args[3] as float,
				args[4] as float,
				(args[5] as float) if args.size() > 5 else 0.0
			)
		"noise":
			noise(
				args[0] as float,
				args[1] as float,
				args[2] as float,
				args[3] as float,
				(args[4] as float) if args.size() > 4 else 0.0
			)
		"thud":
			thud(args[0] as float)
		"mute":
			set_muted(args[0] as bool)


# ---------------------------------------------------------------- reproducción
func tone(freq: float, dur: float, wave: String, vol: float, slide: float, delay: float) -> void:
	if not _can_play():
		return
	var key: String = "t|%s|%s|%s|%s|%s|%s" % [freq, dur, wave, vol, slide, delay]
	_play(key, func() -> PackedFloat32Array: return render_tone(freq, dur, wave, vol, slide, delay))


func noise(dur: float, freq: float, q: float, vol: float, delay: float) -> void:
	if not _can_play():
		return
	var key: String = "n|%s|%s|%s|%s|%s" % [dur, freq, q, vol, delay]
	_play(key, func() -> PackedFloat32Array: return render_noise(dur, freq, q, vol, delay))


## thud(v) (L507): golpe grave.
func thud(v: float) -> void:
	tone(55.0, 0.35, "sine", v, -20.0, 0.0)
	noise(0.25, 120.0, 1.0, v * 0.8, 0.0)


func _can_play() -> bool:
	return unlocked and not muted


func _play(key: String, render: Callable) -> void:
	var s: AudioStreamWAV = _cache.get(key, null)
	if s == null:
		s = to_wav(render.call() as PackedFloat32Array)
		if _cache.size() >= CACHE_LIMIT:
			_cache.clear()
		_cache[key] = s
	played += 1
	if _players.is_empty():
		return
	var p: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = s
	p.play()


## Stream en caché para un tono (las pruebas comparan identidad).
func cached(key: String) -> AudioStreamWAV:
	return _cache.get(key, null)


# ---------------------------------------------------------------- música
## music(dt) (L3556): un paso cada 0,3 s según la escena.
func music(dt: float, scene: String, reg: int, revived: int, birds: Array) -> void:
	_mus_t += dt
	var st: float = MUSIC_STEP_SIDE if scene == "side" else MUSIC_STEP
	if _mus_t < st:
		return
	_mus_t -= st
	var s: int = _mus_step % MUSIC_CYCLE
	_mus_step += 1
	var pen: Array[float] = Tuning.PEN
	match scene:
		"top":
			if s % 4 == 0:
				tone(pen[0] / (2.0 if reg != 0 else 1.0), 0.5, "triangle", 0.012, 0.0, 0.0)
			if s == 6 or s == 14:
				tone(pen[(revived + s) % 8], 0.25, "sine", 0.01, 0.0, 0.0)
			if revived > 0 and _rng.randf() < 0.02 + revived * 0.002:
				var pool: Array = birds if not birds.is_empty() else Birds.SPL
				BirdSystem.chirp(_own_ev, pool[_rng.randi() % pool.size()] as String)
		"side":
			if s % 4 == 0:
				tone(55.0, 0.2, "sawtooth", 0.02, -10.0, 0.0)
			if s == 6 or s == 14:
				tone(pen[2], 0.1, "square", 0.008, -40.0, 0.0)
		"cine", "camp":
			if s % 8 == 0:
				tone(pen[s % 3] / 2.0, 1.6, "sine", 0.012, 0.0, 0.0)
		"title", "credits":
			if s % 2 == 0:
				tone(pen[(s * 3) % 8], 0.4, "triangle", 0.01, 0.0, 0.0)


# ---------------------------------------------------------------- render puro
## Valor de exponentialRampToValueAtTime entre (t0, v0) y (t1, v1).
static func _exp_ramp(t: float, t0: float, v0: float, t1: float, v1: float) -> float:
	if t <= t0:
		return v0
	if t >= t1:
		return v1
	return v0 * pow(v1 / v0, (t - t0) / (t1 - t0))


## Envolvente: 0,0001 -> vol en `attack` -> 0,0001 en `dur`.
static func _env(t: float, attack: float, dur: float, vol: float) -> float:
	if t < attack:
		return _exp_ramp(t, 0.0, FLOOR, attack, vol)
	return _exp_ramp(t, attack, vol, dur, FLOOR)


static func _osc(wave: String, phase: float) -> float:
	var p: float = phase - floorf(phase)
	match wave:
		"square":
			return 1.0 if p < 0.5 else -1.0
		"sawtooth":
			return 2.0 * p - 1.0
		"triangle":
			return 4.0 * p - 1.0 if p < 0.5 else 3.0 - 4.0 * p
	return sin(TAU * p)


## tone(): muestras en [-1, 1] con el retardo como silencio inicial y la cola de 0,05 s.
static func render_tone(
	freq: float, dur: float, wave: String, vol: float, slide: float, delay: float
) -> PackedFloat32Array:
	var lead: int = roundi(maxf(0.0, delay) * MIX_RATE)
	var n: int = roundi((dur + TAIL) * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(lead + n)
	var f1: float = maxf(MIN_SLIDE_FREQ, freq + slide)
	var attack: float = minf(ATTACK_MAX, dur * ATTACK_RATIO)
	var phase: float = 0.0
	for i: int in n:
		var t: float = float(i) / MIX_RATE
		var f: float = _exp_ramp(t, 0.0, freq, dur, f1) if slide != 0.0 else freq
		out[lead + i] = _osc(wave, phase) * _env(t, attack, dur, vol) * MASTER
		phase += f / MIX_RATE
	return out


## noise(): ruido blanco por un pasabanda (biquad RBJ, ganancia 0 dB en el pico).
static func render_noise(
	dur: float, freq: float, q: float, vol: float, delay: float
) -> PackedFloat32Array:
	var lead: int = roundi(maxf(0.0, delay) * MIX_RATE)
	var n: int = roundi((dur + TAIL) * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(lead + n)
	var w0: float = TAU * minf(freq, MIX_RATE * 0.49) / MIX_RATE
	var alpha: float = sin(w0) / (2.0 * maxf(0.0001, q))
	var a0: float = 1.0 + alpha
	var b0: float = alpha / a0
	var b2: float = -alpha / a0
	var a1: float = -2.0 * cos(w0) / a0
	var a2: float = (1.0 - alpha) / a0
	var rng := RandomNumberGenerator.new()
	rng.seed = NOISE_SEED
	var x1: float = 0.0
	var x2: float = 0.0
	var y1: float = 0.0
	var y2: float = 0.0
	var attack: float = dur * NOISE_ATTACK_RATIO
	for i: int in n:
		var x: float = rng.randf() * 2.0 - 1.0
		var y: float = b0 * x + b2 * x2 - a1 * y1 - a2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		var t: float = float(i) / MIX_RATE
		out[lead + i] = y * _env(t, attack, dur, vol) * MASTER
	return out


## Muestras [-1, 1] -> AudioStreamWAV de 16 bits mono.
static func to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i: int in samples.size():
		data.encode_s16(i * 2, clampi(roundi(samples[i] * 32767.0), -32768, 32767))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = MIX_RATE
	s.stereo = false
	s.data = data
	return s
