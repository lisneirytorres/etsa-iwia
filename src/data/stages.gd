# gdlint: disable=max-line-length,max-file-lines
class_name Stages
extends RefCounted
## Etapas, configuración de niveles y mapas por zonas (STAGES, LCF, LV, LZ, CUTF, CQ).
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 36366bc705ee219b0badca462d7f023d082d384cab9f5ab486e555a9197b66b9). No editar a mano.

const LIST: Array = [
	{"id": "c1", "n": "1. Pesadilla (cinemática)", "k": "cine", "reg": 0},
	{"id": "tut", "n": "2. Tutorial: tras la paloma", "k": "tut", "reg": 0},
	{"id": "c3", "n": "3. La verdad (cinemática)", "k": "cine", "reg": 0},
	{"id": "b1", "n": "4.1 Baja: Río crecido", "k": "lvl", "reg": 0, "sp": ["guacamayo", "mirlo"]},
	{"id": "b2", "n": "4.2 Baja: La cueva", "k": "lvl", "reg": 0, "sp": ["vencejo", "ermitano"]},
	{"id": "b3", "n": "4.3 Baja: Ceibo gigante", "k": "lvl", "reg": 0, "sp": ["carpintero"]},
	{
		"id": "mini",
		"n": "Mini jefe: Jaguar de Sombra",
		"k": "mini",
		"reg": 0,
		"sp": ["halcon", "eufonia"]
	},
	{
		"id": "a1",
		"n": "4.4 Alta: Pantano del hoacín",
		"k": "lvl",
		"reg": 1,
		"sp": ["tucan", "hoacin"]
	},
	{"id": "a2", "n": "4.5 Alta: Trampas de Iwia", "k": "lvl", "reg": 1},
	{"id": "a3", "n": "4.6 Alta: La gran cascada", "k": "lvl", "reg": 1},
	{"id": "c5", "n": "5. Encuentro con Iwia (cinemática)", "k": "cine", "reg": 1},
	{"id": "boss", "n": "5. Pelea final: Iwia (vista lateral)", "k": "boss", "reg": 1},
	{"id": "end", "n": "Final y créditos", "k": "cine", "reg": 1}
]

const LCF: Dictionary = {
	"tut":
	{
		"w": 26,
		"h": 11,
		"seed": 3,
		"river": false,
		"dark": 0,
		"mix": [],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 0
	},
	"b1":
	{
		"w": 64,
		"h": 15,
		"seed": 11,
		"river": false,
		"dark": 0,
		"mix": ["sombra", "sombra", "murci"],
		"n0": 3,
		"cap": 4,
		"rate": 6,
		"npc": "",
		"n": 2,
		"mech": "rio"
	},
	"b2":
	{
		"w": 42,
		"h": 24,
		"seed": 23,
		"river": false,
		"dark": 0.56,
		"mix": ["sombra", "murci", "murci", "espinero"],
		"n0": 5,
		"cap": 7,
		"rate": 3.4,
		"npc": "garza",
		"n": 2,
		"mech": "cueva"
	},
	"b3":
	{
		"w": 22,
		"h": 46,
		"seed": 37,
		"river": false,
		"dark": 0.12,
		"mix": ["sombra", "murci", "espinero", "sombra"],
		"n0": 4,
		"cap": 7,
		"rate": 3,
		"npc": "",
		"n": 2,
		"mech": "ceibo"
	},
	"mini":
	{
		"w": 24,
		"h": 15,
		"seed": 41,
		"river": false,
		"dark": 0.3,
		"mix": [],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 0
	},
	"a1":
	{
		"w": 60,
		"h": 18,
		"seed": 53,
		"river": false,
		"dark": 0.18,
		"mix": ["sombra", "murci", "espinero", "guardian"],
		"n0": 7,
		"cap": 9,
		"rate": 3,
		"npc": "",
		"n": 2,
		"mech": "pantano"
	},
	"a2":
	{
		"w": 64,
		"h": 15,
		"seed": 67,
		"river": false,
		"dark": 0.22,
		"mix": ["murci", "espinero", "guardian", "sombra"],
		"n0": 7,
		"cap": 10,
		"rate": 2.6,
		"npc": "altar",
		"n": 2,
		"mech": "trampas"
	},
	"a3":
	{
		"w": 36,
		"h": 58,
		"seed": 79,
		"river": false,
		"dark": 0.12,
		"mix": ["guardian", "espinero", "murci", "sombra", "guardian"],
		"n0": 8,
		"cap": 10,
		"rate": 2.4,
		"npc": "",
		"n": 3,
		"mech": "cascada"
	}
}

const LV: Dictionary = {
	"b1":
	{
		"sc": [34, 11, 49, 12, 37, 11, 41, 12, 47, 12],
		"ar": 6,
		"w": 60,
		"h": 15,
		"m": "rio",
		"r":
		[
			[5, 7, 3],
			[12, 10, 2],
			[16, 7, 2],
			[25, 6, 2],
			[29, 10, 3],
			[29, 3, 1.5],
			[33, 8, 3],
			[44, 8, 2],
			[50, 4, 3],
			[53, 11, 3]
		],
		"k":
		[
			[0, 1, 3],
			[1, 2, 3],
			[2, 3, 3],
			[3, 4, 3],
			[4, 5, 1],
			[4, 6, 3],
			[6, 7, 3],
			[7, 8, 3],
			[8, 9, 3]
		],
		"f": [4, 8],
		"ex": 9,
		"sec": ["cofre", 5],
		"rv": [[19, 22], [37, 41]],
		"zn":
		{
			0: "Claro de la orilla",
			2: "Río crecido",
			4: "Pozas del claro",
			7: "Segundo brazo del río",
			8: "Escondite de las plumas",
			9: "Salida"
		},
		"tk": "Río crecido: cruza saltando de tronco en tronco. Si caes, vuelves a la orilla.",
		"tt": "Río crecido: pasa de tronco en tronco con el joystick. Si caes, vuelves a la orilla."
	},
	"b2":
	{
		"sc": [19, 4, 29, 5, 20, 4, 20, 5, 28, 4],
		"ar": 2,
		"w": 42,
		"h": 24,
		"m": "cueva",
		"r":
		[
			[4, 20, 3],
			[12, 19, 2],
			[12, 12, 3],
			[5, 5, 3],
			[16, 5, 2],
			[22, 11, 3],
			[33, 4, 3],
			[30, 13, 2],
			[24, 20, 2],
			[36, 19, 3]
		],
		"k":
		[
			[0, 1, 3],
			[1, 2, 3],
			[2, 3, 3],
			[3, 4, 2],
			[4, 5, 3],
			[5, 6, 2],
			[6, 7, 3],
			[7, 9, 2],
			[1, 8, 1]
		],
		"f": [3, 6],
		"ex": 9,
		"npc": 5,
		"sec": ["jaula", 8],
		"zn":
		{
			0: "Boca de la cueva",
			2: "Tragaluz",
			3: "Sala de las estalactitas",
			5: "Poza de la garza",
			6: "Raíces colgantes",
			8: "Jaula escondida",
			9: "Salida de la cueva"
		},
		"tk":
		"Cueva: sigue las esporas luminosas hasta cada pluma. Si ves una sombra en el suelo, ¡sal de ahí!",
		"tt":
		"Cueva: sigue las esporas luminosas hasta cada pluma. Si ves una sombra en el suelo, ¡sal de ahí!"
	},
	"b3":
	{
		"sc": [4, 11, 5, 24, 4, 16, 5, 17, 5, 12],
		"ar": 4,
		"w": 22,
		"h": 46,
		"m": "ceibo",
		"r":
		[
			[11, 42, 3],
			[11, 36, 2],
			[4, 33, 2.5],
			[5, 26, 2],
			[11, 24, 3],
			[18, 20, 2.5],
			[16, 14, 2],
			[10, 12, 2],
			[4, 8, 2.5],
			[18, 39, 1.5]
		],
		"k":
		[
			[0, 1, 3],
			[1, 2, 3],
			[2, 3, 3],
			[3, 4, 3],
			[4, 5, 3],
			[5, 6, 3],
			[6, 7, 3],
			[7, 8, 3],
			[1, 9, 1]
		],
		"f": [2, 5],
		"ex": 8,
		"sec": ["cofre", 9],
		"zn":
		{
			0: "Raíces del ceibo",
			2: "Rama baja",
			4: "Tronco",
			5: "Nido de epífitas",
			8: "Copa del ceibo"
		},
		"tk": "Ceibo gigante: sube por las ramas. ¡No pises el vacío!",
		"tt": "Ceibo gigante: sube por las ramas. ¡No pises el vacío!"
	},
	"a1":
	{
		"ar": 3,
		"w": 60,
		"h": 18,
		"m": "pantano",
		"r":
		[
			[4, 9, 3],
			[13, 4, 2.2],
			[20, 13, 3],
			[28, 6, 3],
			[35, 12, 3],
			[30, 15, 1.4],
			[43, 5, 2.2],
			[50, 13, 3]
		],
		"k": [[0, 1, 3], [1, 2, 3], [2, 3, 3], [3, 4, 3], [4, 6, 3], [6, 7, 3], [4, 5, 2]],
		"f": [2, 4],
		"ex": 7,
		"sec": ["jaula", 5],
		"hz": [1, 2, 3, 4, 6, 7],
		"zn":
		{
			# gdlint: disable=max-line-length,max-file-lines
			0: "Orilla del pantano",
			1: "Isla del hoacín",
			2: "Isla de los juncos",
			4: "Isla hundida",
			7: "Salida del pantano"
		},
		"tk": "Pantano: el lodo te frena. En las islas, el hoacín frena a los enemigos.",
		"tt": "Pantano: el lodo te frena. En las islas, el hoacín frena a los enemigos."
	},
	"a2":
	{
		"sc": [45, 3, 54, 4, 46, 3, 46, 4, 52, 4],
		"ar": 4,
		"w": 64,
		"h": 15,
		"m": "trampas",
		"r":
		[
			[4, 7, 3],
			[14, 7, 2.5],
			[22, 3, 2.2],
			[24, 11, 2.2],
			[33, 7, 3],
			[42, 3, 2.2],
			[44, 11, 2.5],
			[36, 12, 1.4],
			[52, 7, 2.5],
			[57, 3, 2.2]
		],
		"k":
		[
			## Etapas, configuración de niveles y mapas por zonas (STAGES, LCF, LV, LZ, CUTF, CQ).
			[0, 1, 3],
			[1, 2, 3],
			[1, 3, 3],
			[2, 4, 3],
			[3, 4, 3],
			[4, 5, 3],
			[4, 6, 3],
			[5, 8, 3],
			[6, 8, 3],
			[8, 9, 3],
			[4, 7, 1]
		],
		"f": [2, 6],
		"ex": 9,
		"npc": 4,
		"sec": ["cofre", 7],
		"cg": [1, 3, 5, 8],
		"zn":
		{
			## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
			0: "Entrada de piedra",
			1: "Patio de las jaulas",
			4: "Lugar de los ancestros",
			6: "Sala hundida",
			9: "Salida: escondite de Iwia"
		},
		"tk": "Trampas: no te quedes quieto en las losas grises ni en las jaulas.",
		"tt": "Trampas: no te quedes quieto en las losas grises ni en las jaulas."
	},
	"a3":
	{
		## (sha256 36366bc705ee219b0badca462d7f023d082d384cab9f5ab486e555a9197b66b9). No editar a mano.
		"ar": 3,
		"w": 36,
		"h": 58,
		"m": "cascada",
		"r":
		[
			[7, 53, 3],
			[22, 52, 2.5],
			[10, 37, 3],
			[7, 30, 3],
			[9, 22, 2.5],
			[4, 17, 1.5],
			[31, 22, 2.5],
			[31, 15, 2.5],
			[29, 9, 2.5],
			[21, 8, 2.5],
			[12, 8, 2]
		],
		"k":
		[
			[0, 1, 3],
			[2, 3, 3],
			[3, 4, 3],
			[4, 5, 1],
			[4, 6, 2],
			[6, 7, 3],
			[7, 8, 3],
			[8, 9, 3],
			[9, 10, 3]
		],
		"f": [1, 4, 7],
		"ex": 10,
		"sec": ["jaula", 5],
		"zn":
		{
			0: "Remanso de la orilla",
			1: "Banco de arena",
			2: "Pie de la cascada",
			3: "Cornisa mojada",
			4: "Tras la cortina",
			6: "Cara oculta de la cascada",
			7: "Cornisa alta",
			9: "Borde del río",
			10: "Cima de la cascada"
		},
		"tk":
		"Gran cascada: cruza el remanso por las piedras, sube por las cornisas y pasa tras la cortina de agua. ¡Cuidado con las rocas que arrastra!",
		"tt":
		"Gran cascada: cruza el remanso por las piedras, sube por las cornisas y pasa tras la cortina de agua. ¡Cuidado con las rocas que arrastra!"
	}
}

const LZ: Dictionary = {"b1": 2, "b2": 3, "b3": 3, "a1": 4, "a2": 5, "a3": 6}

const CUTF: Dictionary = {"b1": 1, "b2": 1, "b3": 1, "a1": 1, "a2": 1, "a3": 1}

const CQ: Dictionary = {"x0": 14, "x1": 27, "y0": 14, "y1": 33, "c0": 22, "c1": 23}
