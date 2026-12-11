# gdlint: disable=max-line-length,max-file-lines,class-variable-name
class_name Shop
extends RefCounted
## Ofertas del campamento (SHOP).
## Los valores se leen de res://data/tienda.json (contenido editable, REQ-TEC-041);
## los de abajo son los valores por defecto si el archivo falta o un campo no sirve (REQ-TEC-049).
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 408f5a8e77dbf5cdaf3f576fef6c0349328732e93feac8bf65dcd7734d62a280). No editar a mano.

const ARCHIVO: String = "tienda"

const DEF_LIST: Array = [
	{"id": "poison", "c": 4},
	{"id": "ammo", "c": 3},
	{"id": "shield", "c": 3},
	{"id": "hp", "c": 4},
	{"id": "bleed", "c": 3},
	{"id": "burn", "c": 4},
	{"id": "dmg", "c": 5}
]

static var LIST: Array = Datos.valor(ARCHIVO, "LIST", DEF_LIST)
