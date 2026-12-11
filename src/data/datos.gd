class_name Datos
extends RefCounted
## Cargador único del contenido editable de res://data/*.json (REQ-TEC-041 a 049).
## Cada fachada (Stages, Texts, Birds, Perks, Shop, GlyphData) pide sus campos con valor().
## Si el archivo falta o un campo no tiene el tipo esperado: en depuración push_error con
## el archivo y el campo; en release se usa el valor por defecto en silencio. Si falta un
## archivo crítico, error_critico queda en true y el juego muestra MENSAJE_ERROR.

const CARPETA: String = "res://data/"
const CRITICOS: Array[String] = ["etapas", "textos"]
const MENSAJE_ERROR: String = (
	"No se pudieron cargar los datos del juego." + " Reinstala o verifica los archivos."
)

## Carpeta alternativa (las pruebas cargan una copia modificada de data/).
static var carpeta: String = CARPETA
static var error_critico: bool = false
## Errores vistos (archivo: campo), para las pruebas y el registro de depuración.
static var errores: Array[String] = []
static var _cache: Dictionary = {}


static func valor(archivo: String, campo: String, por_defecto: Variant) -> Variant:
	var datos: Variant = _archivo(archivo)
	if not datos is Dictionary:
		return por_defecto
	var d: Dictionary = datos
	if not d.has(campo):
		_error(archivo, campo, "falta el campo")
		return por_defecto
	var v: Variant = d[campo]
	if typeof(v) != typeof(por_defecto):
		_error(archivo, campo, "tipo inválido")
		return por_defecto
	return v


static func _archivo(archivo: String) -> Variant:
	if _cache.has(archivo):
		return _cache[archivo]
	var ruta: String = carpeta + archivo + ".json"
	var datos: Variant = null
	if FileAccess.file_exists(ruta):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
		if parsed is Dictionary:
			datos = enteros(parsed)
		else:
			_error(archivo, "", "JSON inválido")
	else:
		_error(archivo, "", "falta el archivo")
	if datos == null and CRITICOS.has(archivo):
		error_critico = true
	_cache[archivo] = datos
	return datos


## JSON no distingue enteros: los números sin decimales vuelven a ser int, como en el .tsx.
static func enteros(v: Variant) -> Variant:
	if v is float:
		var f: float = v
		return int(f) if f == floorf(f) and absf(f) < 1e15 else f
	if v is Array:
		var a: Array = []
		for x: Variant in v as Array:
			a.append(enteros(x))
		return a
	if v is Dictionary:
		var d: Dictionary = {}
		for k: Variant in (v as Dictionary).keys():
			d[k] = enteros((v as Dictionary)[k])
		return d
	return v


static func _error(archivo: String, campo: String, que: String) -> void:
	var texto: String = "%s.json%s: %s" % [archivo, (" · " + campo) if campo != "" else "", que]
	errores.append(texto)
	if OS.is_debug_build():
		push_error("Datos: " + texto)


## Vacía la caché (las pruebas cambian la carpeta y vuelven a leer).
static func reiniciar(nueva_carpeta: String = CARPETA) -> void:
	carpeta = nueva_carpeta
	_cache.clear()
	errores.clear()
	error_critico = false
