extends GdUnitTestSuite
## DOD-06: cada cadena de src/data/ aparece literalmente en el código del prototipo.
## Compara contra el texto crudo de etsa_iwia.tsx, sin usar el extractor.

const TSX_PATH: String = "res://recursos/prototipo/fuente/etsa_iwia.tsx"
## Cadenas de edits51 que la copia del .tsx del repo todavía no tiene (WHO.J, REQ-UI-014).
const EDITS51: Array[String] = ["Emboscado de corteza", "#e0b048"]

var _tsx: String = ""


func before() -> void:
	_tsx = FileAccess.get_file_as_string(TSX_PATH)


func _collect(value: Variant, out: PackedStringArray) -> void:
	match typeof(value):
		TYPE_STRING:
			out.append(value as String)
		TYPE_ARRAY:
			for item: Variant in value as Array:
				_collect(item, out)
		TYPE_DICTIONARY:
			var d: Dictionary = value
			for k: Variant in d:
				_collect(d[k], out)


static func _js_quoted(s: String) -> String:
	return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\n") + '"'


func _assert_all_in_tsx(values: Array) -> void:
	var strings := PackedStringArray()
	for v: Variant in values:
		_collect(v, strings)
	assert_int(strings.size()).is_greater(0)
	var missing := PackedStringArray()
	for s: String in strings:
		if not _tsx.contains(_js_quoted(s)) and not EDITS51.has(s):
			missing.append(s)
	assert_array(Array(missing)).is_empty()


func test_tsx_is_readable() -> void:
	assert_int(_tsx.length()).is_greater(100000)


func test_dod_06_texts_are_literal() -> void:
	_assert_all_in_tsx(
		[
			Texts.CODEX,
			Texts.CODEXT,
			Texts.WHO,
			Texts.TUT,
			Texts.TUTT,
			Texts.TUTB,
			Texts.INFO,
			Texts.INFOT,
			Texts.HELP,
			Texts.HELPT,
			Texts.CREDITS,
			Texts.TITLE_OPTS,
		]
	)


func test_dod_06_stage_birds_perks_shop_are_literal() -> void:
	_assert_all_in_tsx([Stages.LIST, Stages.LCF, Stages.LV, Birds.SPL, Birds.AB, Perks.LIST])
	_assert_all_in_tsx([Shop.LIST])
