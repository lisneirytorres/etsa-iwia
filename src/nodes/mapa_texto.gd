class_name MapaTexto
extends RefCounted
## genNew() (L1288): arma el mapa de un nivel nuevo desde su mapa de texto (Stages.NL[id].map).
## Cada carácter es un tipo de casilla (NLT); las marcas (S inicio, E salida, 1-9 plumas, C
## cofre, G garza, A altar, J jaula, K mini jefe) quedan como pasto y se devuelven aparte.
## En la Amazonía Alta (reg 1) cada "#" tiene 30 % de ser roca, con la semilla del nivel
## (sr() de mulberry32, igual que la Page: mismo mapa en cada carga).

const TS: int = TileMapData.TS
## Carácter del mapa -> tipo de casilla (NLT L1282).
const NLT: Dictionary = {
	"#": 3,
	"T": 3,
	"r": 4,
	".": 0,
	"-": 1,
	"~": 8,
	"=": 12,
	"b": 5,
	",": 7,
	"p": 6,
	"o": 13,
	"^": 20,
	"L": 21,
	"X": 19,
	"w": 14,
	"m": 10,
	"W": 17,
}
## Probabilidad de que un árbol "#" sea roca en la Amazonía Alta.
const ROCA_ALTA: float = 0.3

var mapa: TileMapData
## Casillas (x, y) del inicio, la salida y las plumas en orden (1, 2, ...).
var inicio: Vector2i = Vector2i(3, 3)
var salida: Vector2i
var plumas: Array[Vector2i] = []
## Otras marcas: {"x": int, "y": int, "c": String}.
var marcas: Array[Dictionary] = []
## Casillas "T": árboles que el mini jefe puede romper (breakTree).
var arboles_rompibles: Array[Vector2i] = []


static func generar(id: String, reg: int) -> MapaTexto:
	var r := MapaTexto.new()
	var filas: Array = Stages.NL[id]["map"]
	var alto: int = filas.size()
	var ancho: int = (filas[0] as String).length()
	r.mapa = TileMapData.new(ancho, alto)
	r.salida = Vector2i(ancho - 3, 3)
	var sr := SeededRng.new(Stages.LCF[id]["seed"] as int)
	var por_numero: Dictionary = {}
	for y: int in alto:
		var fila: String = filas[y]
		for x: int in ancho:
			var ch: String = fila[x]
			var t: int = 0
			if NLT.has(ch):
				t = NLT[ch]
				if t == 3 and reg == 1 and ch == "#" and sr.next_float() < ROCA_ALTA:
					t = 4
				if ch == "T":
					r.arboles_rompibles.append(Vector2i(x, y))
			elif ch == "S":
				r.inicio = Vector2i(x, y)
			elif ch == "E":
				r.salida = Vector2i(x, y)
			elif ch >= "1" and ch <= "9":
				por_numero[int(ch)] = Vector2i(x, y)
			else:
				r.marcas.append({"x": x, "y": y, "c": ch})
			r.mapa.set_tile(x, y, t)
	var numeros: Array = por_numero.keys()
	numeros.sort()
	for n: int in numeros:
		r.plumas.append(por_numero[n])
	return r


## Centro en píxeles de una casilla (x * 16 + 8).
static func centro(c: Vector2i) -> Vector2:
	return Vector2(c.x * TS + TS / 2.0, c.y * TS + TS / 2.0)


## zoneOf() (L1287): subregión del meganivel según el lado del centro del mapa
## (0 oeste, 1 sur, 2 este, 3 norte).
static func zona_de(tx: int, ty: int, ancho: int, alto: int) -> int:
	var dx: float = tx - (ancho - 1) / 2.0
	var dy: float = ty - (alto - 1) / 2.0
	if absf(dx) > absf(dy):
		return 0 if dx < 0 else 2
	return 1 if dy > 0 else 3


## nlSplit() (L1311): reparte n entre pesos con el método del mayor resto.
static func repartir(n: int, pesos: Array) -> Array[int]:
	var total: float = 0.0
	for w: Variant in pesos:
		total += w as float
	if total == 0.0:
		total = 1.0
	var crudo: Array[float] = []
	var sale: Array[int] = []
	var usados: int = 0
	for w: Variant in pesos:
		var v: float = n * (w as float) / total
		crudo.append(v)
		sale.append(floori(v))
		usados += floori(v)
	var quedan: int = n - usados
	var orden: Array = []
	for i: int in crudo.size():
		orden.append([crudo[i] - floorf(crudo[i]), i])
	# Orden estable de mayor a menor resto (Array.sort de JS es estable).
	orden.sort_custom(
		func(a: Array, b: Array) -> bool:
			return (a[0] as float) > (b[0] as float) or (a[0] == b[0] and a[1] < b[1])
	)
	var k: int = 0
	while quedan > 0 and orden.size() > 0:
		sale[orden[k][1] as int] += 1
		quedan -= 1
		k = (k + 1) % orden.size()
	return sale
