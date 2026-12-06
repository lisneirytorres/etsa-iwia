extends GdUnitTestSuite
## REQ-TEC-014 a 017: audio sintetizado pre-renderizado.

var _s: Synth


func before_test() -> void:
	_s = auto_free(Synth.new())
	add_child(_s)


func _zero_crossings(x: PackedFloat32Array, from: int, to: int) -> int:
	var n: int = 0
	for i: int in range(from + 1, to):
		if (x[i - 1] < 0.0) != (x[i] < 0.0):
			n += 1
	return n


func test_req_tec_014_tone_length_and_tail() -> void:
	var x: PackedFloat32Array = Synth.render_tone(440.0, 0.2, "sine", 0.05, 0.0, 0.0)
	assert_int(x.size()).is_equal(roundi(0.25 * Synth.MIX_RATE))


func test_req_tec_014_delay_is_leading_silence() -> void:
	var x: PackedFloat32Array = Synth.render_tone(440.0, 0.1, "square", 0.05, 0.0, 0.5)
	var lead: int = roundi(0.5 * Synth.MIX_RATE)
	assert_int(x.size()).is_equal(lead + roundi(0.15 * Synth.MIX_RATE))
	for i: int in lead:
		assert_float(x[i]).is_equal(0.0)
	var peak: float = 0.0
	for i: int in range(lead, x.size()):
		peak = maxf(peak, absf(x[i]))
	assert_float(peak).is_greater(0.02)


func test_req_tec_014_sine_frequency() -> void:
	var x: PackedFloat32Array = Synth.render_tone(441.0, 1.0, "sine", 0.05, 0.0, 0.0)
	# 441 Hz -> 882 cruces por segundo; 0,5 s centrales -> ~441.
	var n: int = _zero_crossings(x, roundi(0.25 * Synth.MIX_RATE), roundi(0.75 * Synth.MIX_RATE))
	assert_int(n).is_between(437, 445)


func test_req_tec_014_slide_lowers_pitch() -> void:
	var x: PackedFloat32Array = Synth.render_tone(1400.0, 0.4, "sine", 0.05, -700.0, 0.0)
	var q: int = roundi(0.1 * Synth.MIX_RATE)
	var early: int = _zero_crossings(x, 0, q)
	var late: int = _zero_crossings(x, roundi(0.3 * Synth.MIX_RATE), roundi(0.4 * Synth.MIX_RATE))
	assert_int(late).is_less(early)


func test_req_tec_014_envelope_and_master() -> void:
	var x: PackedFloat32Array = Synth.render_tone(220.0, 0.5, "square", 0.1, 0.0, 0.0)
	var peak: float = 0.0
	for v: float in x:
		peak = maxf(peak, absf(v))
	assert_float(peak).is_equal_approx(0.1 * Synth.MASTER, 0.002)
	assert_float(absf(x[0])).is_less(0.001)
	assert_float(absf(x[x.size() - 1])).is_less(0.001)


func test_req_tec_014_noise_is_bounded_and_delayed() -> void:
	var x: PackedFloat32Array = Synth.render_noise(0.05, 3000.0, 2.0, 0.02, 0.1)
	var lead: int = roundi(0.1 * Synth.MIX_RATE)
	assert_int(x.size()).is_equal(lead + roundi(0.1 * Synth.MIX_RATE))
	assert_float(x[lead - 1]).is_equal(0.0)
	var energy: float = 0.0
	for i: int in range(lead, x.size()):
		assert_float(absf(x[i])).is_less(0.05)
		energy += x[i] * x[i]
	assert_float(energy).is_greater(0.0)


func test_wav_format() -> void:
	var w: AudioStreamWAV = Synth.to_wav(PackedFloat32Array([0.0, 1.0, -1.0]))
	assert_int(w.format).is_equal(AudioStreamWAV.FORMAT_16_BITS)
	assert_int(w.mix_rate).is_equal(Synth.MIX_RATE)
	assert_bool(w.stereo).is_false()
	assert_int(w.data.size()).is_equal(6)
	assert_int(w.data.decode_s16(2)).is_equal(32767)


func test_req_tec_015_silent_until_unlock() -> void:
	var ev := GameEvents.new()
	_s.attach(ev)
	ev.tone(660.0, 0.1, "sine", 0.04, 0.0)
	assert_int(_s.played).is_equal(0)
	_s.unlock()
	ev.tone(660.0, 0.1, "sine", 0.04, 0.0)
	assert_int(_s.played).is_equal(1)


func test_cache_returns_same_stream() -> void:
	_s.unlock()
	_s.tone(500.0, 0.06, "square", 0.03, -200.0, 0.0)
	var key: String = "t|%s|%s|%s|%s|%s|%s" % [500.0, 0.06, "square", 0.03, -200.0, 0.0]
	var first: AudioStreamWAV = _s.cached(key)
	assert_object(first).is_not_null()
	_s.tone(500.0, 0.06, "square", 0.03, -200.0, 0.0)
	assert_object(_s.cached(key)).is_same(first)
	assert_int(_s.played).is_equal(2)


func test_req_tec_016_mute_event() -> void:
	var ev := GameEvents.new()
	_s.attach(ev)
	_s.unlock()
	ev.emit_event("mute", [true])
	ev.emit_event("noise", [0.2, 400.0, 2.0, 0.04])
	ev.emit_event("thud", [0.07])
	assert_int(_s.played).is_equal(0)
	ev.emit_event("mute", [false])
	ev.emit_event("thud", [0.07])
	assert_int(_s.played).is_equal(2)


func test_req_tec_017_music_top_pattern() -> void:
	_s.unlock()
	# 16 pasos de 0,3 s con 0 aves: 4 notas triangulares (pasos 0,4,8,12) + 2 seno (6,14).
	for i: int in 16:
		_s.music(0.3, "top", 0, 0, [])
	assert_int(_s.played).is_equal(6)


func test_req_tec_017_music_title_and_cine() -> void:
	_s.unlock()
	for i: int in 16:
		_s.music(0.3, "title", 0, 0, [])
	assert_int(_s.played).is_equal(8)
	var c: Synth = auto_free(Synth.new())
	c.unlock()
	for i: int in 16:
		c.music(0.3, "cine", 0, 0, [])
	assert_int(c.played).is_equal(2)
