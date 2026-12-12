# gdlint: disable=class-variable-name
class_name Personajes
extends RefCounted
## Parámetros de Etsa, los enemigos, el mini jefe y los obstáculos (REQ-TEC-042 y 045).
## Se leen de res://data/personajes.json; los de abajo son los valores de edits51 que se
## usan si el archivo falta o un campo no sirve (REQ-TEC-049).

const ARCHIVO: String = "personajes"

const DEF_ETSA: Dictionary = {"vida": 100, "velocidad": 72}
const DEF_ENEMIGOS: Dictionary = {
	"sombra": {"vida": 26, "velocidad": 30, "radio": 6, "dano": 10},
	"murci": {"vida": 16, "velocidad": 42, "radio": 5, "dano": 8},
	"espinero": {"vida": 34, "velocidad": 0, "radio": 6, "dano": 10},
	"guardian": {"vida": 90, "velocidad": 22, "radio": 8, "dano": 12, "dano_carga": 20},
	"jaguar":
	{
		"vida": 520,
		"velocidad": 50,
		"radio": 13,
		"dano": 14,
		"dano_embestida": 22,
		"dano_lengua": 16,
	},
	"lazo": {"vida": 14, "velocidad": 34, "radio": 5, "dano": 8},
}
const DEF_JEFE_CORTEZA: Dictionary = {"vida": 1500}
const DEF_OBSTACULOS: Dictionary = {
	"espinas_dano": 6, "derrumbe_dano": 12, "agua_vida": 0.06, "agua_minimo": 5
}

static var ETSA: Dictionary = Datos.valor(ARCHIVO, "ETSA", DEF_ETSA)
static var ENEMIGOS: Dictionary = Datos.valor(ARCHIVO, "ENEMIGOS", DEF_ENEMIGOS)
static var JEFE_CORTEZA: Dictionary = Datos.valor(ARCHIVO, "JEFE_CORTEZA", DEF_JEFE_CORTEZA)
static var OBSTACULOS: Dictionary = Datos.valor(ARCHIVO, "OBSTACULOS", DEF_OBSTACULOS)


## Un número de una tabla, con el valor por defecto si falta (JSON da int o float).
static func num(tabla: Dictionary, clave: String, defecto: float) -> float:
	var v: Variant = tabla.get(clave, defecto)
	if v is int:
		return float(v as int)
	return v as float if v is float else defecto


static func enemigo(k: String, clave: String) -> float:
	var t: Dictionary = ENEMIGOS.get(k, DEF_ENEMIGOS.get(k, {}))
	return num(t, clave, num(DEF_ENEMIGOS.get(k, {}) as Dictionary, clave, 0.0))


static func obstaculo(clave: String) -> float:
	return num(OBSTACULOS, clave, num(DEF_OBSTACULOS, clave, 0.0))


## Vuelve a leer el archivo (las pruebas cambian la carpeta de datos).
static func recargar() -> void:
	ETSA = Datos.valor(ARCHIVO, "ETSA", DEF_ETSA)
	ENEMIGOS = Datos.valor(ARCHIVO, "ENEMIGOS", DEF_ENEMIGOS)
	JEFE_CORTEZA = Datos.valor(ARCHIVO, "JEFE_CORTEZA", DEF_JEFE_CORTEZA)
	OBSTACULOS = Datos.valor(ARCHIVO, "OBSTACULOS", DEF_OBSTACULOS)
