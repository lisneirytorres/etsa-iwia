extends GdUnitTestSuite
## Prueba de humo del framework: confirma que GdUnit4 corre sin ventana.


func test_framework_runs() -> void:
	assert_int(1 + 1).is_equal(2)
