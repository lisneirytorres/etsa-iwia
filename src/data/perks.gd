# gdlint: disable=max-line-length,max-file-lines,class-variable-name
class_name Perks
extends RefCounted
## Mejoras al subir de nivel (PERKS).
## Los valores se leen de res://data/mejoras.json (contenido editable, REQ-TEC-041);
## los de abajo son los valores por defecto si el archivo falta o un campo no sirve (REQ-TEC-049).
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 408f5a8e77dbf5cdaf3f576fef6c0349328732e93feac8bf65dcd7734d62a280). No editar a mano.

const ARCHIVO: String = "mejoras"

const DEF_LIST: Array = [
	{"id": "hp", "n": "Vida +20", "d": "Más vida máxima", "max": 9},
	{"id": "dmg", "n": "Fuerza +12%", "d": "Todo tu daño sube", "max": 9},
	{"id": "crit", "n": "Ojo de cazador", "d": "+6% de golpe crítico", "max": 5},
	{"id": "pierce", "n": "Dardo perforante", "d": "Atraviesa un enemigo más", "max": 3},
	{"id": "poison", "n": "Veneno", "d": "Dardos envenenan (o más fuerte)", "max": 3},
	{"id": "bleed", "n": "Nanki afilado", "d": "El Nanki causa sangrado", "max": 1},
	{"id": "burn", "n": "Dardo de brasa", "d": "Los dardos queman", "max": 1},
	{"id": "ammo", "n": "Carcaj grande", "d": "+3 dardos", "max": 3},
	{"id": "dash", "n": "Pies ligeros", "d": "El dash recarga 20% antes", "max": 3},
	{"id": "bird", "n": "Aves feroces", "d": "+50% daño de tus aves", "max": 3},
	{"id": "shield", "n": "Tantar firme", "d": "El escudo aguanta más", "max": 2}
]

static var LIST: Array = Datos.valor(ARCHIVO, "LIST", DEF_LIST)
