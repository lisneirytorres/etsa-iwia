extends RefCounted
## Lectura de los archivos de referencia de test/golden/.

const GOLDEN_DIR: String = "res://test/golden/"


static func load_json(file_name: String) -> Variant:
	var path: String = GOLDEN_DIR + file_name
	var text: String = FileAccess.get_file_as_string(path)
	assert(not text.is_empty(), "No se pudo leer " + path)
	return JSON.parse_string(text)
