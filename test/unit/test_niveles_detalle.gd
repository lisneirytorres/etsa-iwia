extends GdUnitTestSuite
## Detalle de cada nivel con el nivel con nodos: entradas, grupos que ya esperan, oleadas,
## emboscadas, derrumbe 2, subregiones, consejo del dash, jaula del mini jefe y el gancho nl().
## REQ-NIV-003, 006, 009, 018; REQ-RIO-020 a 023; REQ-DSH-002, 003, 005; REQ-EMB-003;
## REQ-DER-002, 004, 005; REQ-MEG-007; REQ-MJF-004, 016, 019; REQ-TEC-040.

const DT: float = 1.0 / 60.0

var _rng := GameRng.new()
var _codices: Array[String] = []


func _indice(id: String) -> int:
	for k: int in Stages.LIST.size():
		if Stages.LIST[k]["id"] == id:
			return k
	return -1


func _nivel(id: String, run: RunState = null, con_flujo: bool = false) -> Nivel:
	var i: int = _indice(id)
	_rng.set_seed(13)
	var ev := GameEvents.new()
	_codices.clear()
	ev.event.connect(
		func(tipo: String, args: Array) -> void:
			if tipo == "codex":
				_codices.append(args[0] as String)
	)
	var n: Nivel = Nivel.crear(i, run if run != null else GameFlow.preset(i), ev, _rng, false)
	if con_flujo:
		n.flow = GameFlow.new(ev, _rng, false)
		n.flow.run = n.run
	add_child(n)
	auto_free(n)
	n.etsa.escudo_plumas = 0
	return n


func _pasos(n: Nivel, seg: float) -> void:
	# _process lleva los avisos y su cola, como en el juego.
	for k: int in roundi(seg / DT):
		n.paso(DT, InputFrame.new())
		n._process(DT)


func _en(n: Nivel, r: Array) -> int:
	var c: int = 0
	for e: EnemigoBody in n.enemigos():
		var t: Vector2i = Vector2i(
			floori(e.global_position.x / 16), floori(e.global_position.y / 16)
		)
		if t.x >= (r[0] as int) and t.x <= (r[2] as int) and t.y >= (r[1] as int):
			if t.y <= (r[3] as int):
				c += 1
	return c


func _entrar(n: Nivel, a: Dictionary) -> void:
	var r: Array = a["d"]["r"]
	n.etsa.global_position = MapaTexto.centro(
		Vector2i(((r[0] as int) + (r[2] as int)) / 2, ((r[1] as int) + (r[3] as int)) / 2)
	)
	n.paso(DT, InputFrame.new())


func test_nivel_1_grupos_sala_y_salida() -> void:
	var n: Nivel = _nivel("b1")
	assert_int(n.enemigos().size()).is_equal(7)
	assert_int(_en(n, [11, 4, 20, 12])).is_equal(3)
	assert_int(_en(n, [47, 3, 65, 12])).is_equal(4)
	assert_vector(n.salida.global_position).is_equal(MapaTexto.centro(Vector2i(67, 8)))
	var a: Dictionary = n.ambs[0]
	_entrar(n, a)
	assert_str(n.aviso).is_equal("¡Emboscada! Las espinas cerraron la sala: vence a los 5")
	# Oleada: el enemigo k aparece a 0,8 + 0,22·k s (el primero a 0,8 s, el quinto a 1,68 s).
	_pasos(n, 0.75)
	assert_int((a["ents"] as Array).size()).is_equal(0)
	_pasos(n, 0.1)
	assert_int((a["ents"] as Array).size()).is_equal(1)
	_pasos(n, 0.85)
	assert_int((a["ents"] as Array).size()).is_equal(5)
	for e: EnemigoBody in n.enemigos():
		e.morir()
	_pasos(n, 0.1)
	assert_str(n.aviso).starts_with("¡Emboscada superada! Las espinas se retiran")
	for p: Pluma in n.plumas_requeridas():
		p.revivir()
	_pasos(n, 1.5)
	assert_bool(n.salida.abierta).is_true()
	assert_str(n.etiqueta()[0] as String).is_equal("¡A la salida!")


func test_nivel_2_entrada_grupos_y_emboscada() -> void:
	var n: Nivel = _nivel("b2")
	_pasos(n, 0.1)
	assert_str(n.aviso).is_equal(
		"Nivel 2 — revive al ermitaño: te da el dash para cruzar el agua · C: recargar"
	)
	assert_bool(_codices.has("cueva")).is_true()
	assert_int(n.enemigos().size()).is_equal(7)
	assert_int(_en(n, [7, 4, 19, 12])).is_equal(5)
	assert_int(_en(n, [31, 5, 44, 10])).is_equal(2)
	_pasos(n, 3.3)
	assert_str(n.aviso).is_equal(
		"Sin puente: cruza el agua por el estrecho con dash (Espacio o Shift)."
	)
	_entrar(n, n.ambs[0])
	assert_str(n.aviso).is_equal("¡Emboscada! Las espinas cerraron la sala: vence a los 7")


func test_nivel_3_entrada_y_consejo_del_dash() -> void:
	var run: RunState = GameFlow.preset(_indice("b3"))
	run.grant_bird("ermitano")
	run.flags.erase("tipD")
	var n: Nivel = _nivel("b3", run)
	n.etsa.inv = 999.0
	_pasos(n, 3.45)
	assert_str(n.aviso).is_equal(
		(
			"Revive al carpintero en plena emboscada: atacarás más rápido. "
			+ "Salta los troncos con dash."
		)
	)
	_pasos(n, 5.3)
	assert_str(n.aviso).is_equal("El ermitaño te dio el dash: Espacio o Shift para esquivar")


func test_nivel_5_entrada_grupo_y_derrumbe_2() -> void:
	var n: Nivel = _nivel("a1")
	_pasos(n, 0.1)
	assert_str(n.cartel).is_equal("AMAZONÍA ALTA")
	assert_int(_en(n, [30, 3, 40, 14])).is_equal(4)
	assert_int(n.enemigos().size()).is_equal(4)
	n.etsa.inv = 999.0
	_pasos(n, 3.3)
	assert_str(n.aviso).starts_with("Las espinas del suelo hieren")
	var a: Dictionary = n.ambs[1]
	assert_str(a["d"]["n"] as String).is_equal("Derrumbe 2")
	_entrar(n, a)
	for y: int in [8, 9]:
		assert_int(n.mapa.tile(41, y)).is_equal(19)
		assert_int(n.mapa.tile(57, y)).is_equal(19)
	_pasos(n, 2.5)
	assert_int((a["ents"] as Array).size()).is_equal(6)


func test_nivel_6_entrada_y_subregion() -> void:
	var n: Nivel = _nivel("a2")
	_pasos(n, 0.05)
	assert_bool(_codices.has("cascada")).is_true()
	# Etsa empieza dentro de la subregión oeste: el aviso sale en el primer paso.
	assert_int(n.ambs[0]["st"] as int).is_equal(1)
	assert_str(n.aviso).is_equal("Subregión oeste: ¡despéjala rápido! (3 enemigos)")


func test_mini_jefe_dialogo_jaula_y_salida() -> void:
	var n: Nivel = _nivel("mini", null, true)
	var d: Dialogo = n.flow.dialog
	assert_object(d).is_not_null()
	assert_int(d.lines.size()).is_equal(4)
	assert_str(d.lines[0]["t"] as String).is_equal(
		"Crrrc... Huelo a plumas. Tú eres el cachorro de Iwia."
	)
	assert_bool(_codices.has("corteza")).is_true()
	d.on_end.call()
	assert_str(n.aviso).is_equal("¡Vence al Emboscado de corteza!")
	# Con el jefe vivo, F junto a la jaula no dice nada ni la abre.
	n.decir("", 0.0)
	n.etsa.global_position = n.jaula["pos"]
	var f := InputFrame.new()
	f.open = true
	n.paso(DT, f)
	assert_str(n.aviso).is_equal("")
	assert_bool(n.jaula["abierta"] as bool).is_false()
	for e: EnemigoBody in n.enemigos():
		if e.datos.kind == "jaguar":
			e.morir()
	_pasos(n, 2.0)
	assert_bool(n.salida.abierta).is_false()


func test_sin_textos_de_jaula_cerrada() -> void:
	for dir: String in ["res://src/", "res://data/"]:
		var pila: Array[String] = [dir]
		while not pila.is_empty():
			var d: String = pila.pop_back()
			for s: String in DirAccess.get_directories_at(d):
				pila.append(d + s + "/")
			for a: String in DirAccess.get_files_at(d):
				if a.ends_with(".gd") or a.ends_with(".json"):
					var txt: String = FileAccess.get_file_as_string(d + a)
					assert_bool(txt.contains("La jaula está cerrada")).is_false()
					assert_bool(txt.contains("Jaula cerrada: vence al jefe")).is_false()


func test_gancho_nl_del_nivel_1() -> void:
	var n: Nivel = _nivel("b1")
	var e: Dictionary = n.estado()
	assert_int(e["n"] as int).is_equal(12)
	assert_array(e["plan"] as Array).is_not_empty()
	assert_int((e["ambs"] as Array).size()).is_equal(1)
	assert_bool(e.has("cage") and e.has("ready")).is_true()
