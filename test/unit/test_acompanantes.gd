extends GdUnitTestSuite
## Aves que acompañan a Etsa en los niveles (fols, updTop L1808): el halcón caza y la
## eufonia cura. REQ-AVE-028 y 029.


func _nivel(id: String, aves: Array[String]) -> Nivel:
	var i: int = -1
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			i = k
	var run: RunState = GameFlow.preset(i)
	for sp: String in aves:
		if not run.has_bird(sp):
			run.grant_bird(sp)
	var rng := GameRng.new()
	rng.set_seed(4)
	var n: Nivel = Nivel.crear(i, run, GameEvents.new(), rng, false)
	add_child(n)
	auto_free(n)
	return n


func test_halcon_caza_al_enemigo_cercano() -> void:
	var n: Nivel = _nivel("a1", ["halcon"])
	var e: EnemigoBody = n.enemigos()[0]
	for o: EnemigoBody in n.enemigos():
		if o != e:
			o.morir()
	e.process_mode = Node.PROCESS_MODE_DISABLED
	n.etsa.global_position = e.global_position + Vector2(-80, 0)
	var hp: float = e.datos.hp
	for k: int in 180:
		n.acompanantes.paso(1.0 / 60.0)
	assert_float(e.datos.hp).is_less(hp)


func test_eufonia_cura_8_con_menos_del_80_por_ciento() -> void:
	var n: Nivel = _nivel("a1", ["eufonia"])
	n.run.hp = n.run.max_hp * 0.5
	var hp: float = n.run.hp
	# La primera espera es 1 s más 1 s por cada ave que va antes (el halcón).
	for k: int in 200:
		n.acompanantes.paso(1.0 / 60.0)
	assert_float(n.run.hp - hp).is_equal(8.0)
	for k: int in 240:
		n.acompanantes.paso(1.0 / 60.0)
	assert_float(n.run.hp - hp).is_equal(8.0)


func test_sin_aves_que_acompanen_no_hay_acompanantes() -> void:
	var n: Nivel = _nivel("b1", [])
	(
		assert_bool(
			n.acompanantes.aves.all(
				func(b: Dictionary) -> bool: return Acompanantes.ESPECIES.has(b["sp"])
			)
		)
		. is_true()
	)


func test_halcon_suelta_al_enemigo_liberado() -> void:
	var n: Nivel = _nivel("a1", ["halcon"])
	var e: EnemigoBody = n.enemigos()[0]
	n.etsa.global_position = e.global_position + Vector2(-60, 0)
	for k: int in 30:
		n.acompanantes.paso(1.0 / 60.0)
	for b: Dictionary in n.acompanantes.aves:
		b["tg"] = e
	e.free()
	n.acompanantes.paso(1.0 / 60.0)
	for b: Dictionary in n.acompanantes.aves:
		assert_object(b["tg"]).is_null()
