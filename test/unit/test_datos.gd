extends GdUnitTestSuite
## REQ-TEC-047 a 049: los datos editables se leen de data/*.json; si falta un archivo o
## un campo tiene otro tipo, se usa el valor por defecto y se registra el error; si falta
## un archivo crítico, el juego lo avisa con un mensaje claro.

const PRUEBA: String = "user://datos_prueba/"


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(PRUEBA)


func after_test() -> void:
	Datos.reiniciar()


func _escribir(nombre: String, texto: String) -> void:
	var f := FileAccess.open(PRUEBA + nombre + ".json", FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func test_lee_un_valor_y_convierte_enteros() -> void:
	_escribir("tienda", '{"X": [1, 2.5, {"a": 3}]}')
	Datos.reiniciar(PRUEBA)
	var v: Variant = Datos.valor("tienda", "X", [])
	assert_array(v as Array).is_equal([1, 2.5, {"a": 3}])
	assert_int(typeof((v as Array)[0])).is_equal(TYPE_INT)


func test_req_tec_049_falta_el_archivo_usa_el_valor_por_defecto() -> void:
	Datos.reiniciar(PRUEBA + "nada/")
	assert_int(Datos.valor("tienda", "X", 7) as int).is_equal(7)
	assert_bool(Datos.errores.size() > 0).is_true()
	assert_bool(Datos.error_critico).is_false()


func test_req_tec_049_campo_de_otro_tipo_usa_el_valor_por_defecto() -> void:
	_escribir("tienda", '{"X": "texto"}')
	Datos.reiniciar(PRUEBA)
	assert_int(Datos.valor("tienda", "X", 7) as int).is_equal(7)
	assert_str(Datos.errores[0]).contains("tipo inválido")


func test_req_tec_049_falta_un_archivo_critico() -> void:
	Datos.reiniciar(PRUEBA + "nada/")
	Datos.valor("etapas", "LIST", [])
	assert_bool(Datos.error_critico).is_true()
	assert_str(Datos.MENSAJE_ERROR).contains("No se pudieron cargar los datos del juego")


func test_req_tec_048_los_datos_reales_no_tienen_errores() -> void:
	Datos.reiniciar()
	for a: String in ["aves", "etapas", "glifos", "mejoras", "personajes", "textos", "tienda"]:
		var d: Variant = Datos._archivo(a)
		assert_bool(d is Dictionary).override_failure_message(a).is_true()
	assert_array(Datos.errores).is_empty()
