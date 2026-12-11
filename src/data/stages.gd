# gdlint: disable=max-line-length,max-file-lines,class-variable-name
class_name Stages
extends RefCounted
## Etapas, configuración de niveles y mapas de texto (STAGES, LCF, NL, cantidad_enemigos, LV, LZ, CUTF, CQ).
## Los valores se leen de res://data/etapas.json (contenido editable, REQ-TEC-041);
## los de abajo son los valores por defecto si el archivo falta o un campo no sirve (REQ-TEC-049).
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 408f5a8e77dbf5cdaf3f576fef6c0349328732e93feac8bf65dcd7734d62a280). No editar a mano.

const ARCHIVO: String = "etapas"

const DEF_LIST: Array = [
	{"id": "c1", "n": "Pesadilla (cinemática)", "k": "cine", "reg": 0},
	{"id": "tut", "n": "Tutorial", "k": "tut", "reg": 0},
	{"id": "c3", "n": "La verdad (cinemática)", "k": "cine", "reg": 0},
	{
		"id": "b1",
		"n": "Amazonía Baja · Nivel 1",
		"k": "lvl",
		"reg": 0,
		"sp": ["mirlo", "guacamayo"]
	},
	{
		"id": "b2",
		"n": "Amazonía Baja · Nivel 2",
		"k": "lvl",
		"reg": 0,
		"sp": ["ermitano", "vencejo"]
	},
	{"id": "b3", "n": "Amazonía Baja · Nivel 3", "k": "lvl", "reg": 0, "sp": ["carpintero"]},
	{
		"id": "mini",
		"n": "Nivel 4 · Mini jefe: Emboscado de corteza",
		"k": "mini",
		"reg": 0,
		"sp": ["halcon", "eufonia"]
	},
	{"id": "r1", "n": "Reflexión con las aves (cinemática)", "k": "cine", "reg": 0},
	{"id": "a1", "n": "Amazonía Alta · Nivel 5", "k": "lvl", "reg": 1, "sp": ["tucan", "hoacin"]},
	{"id": "a2", "n": "Amazonía Alta · Nivel 6 (meganivel)", "k": "lvl", "reg": 1},
	{"id": "c5", "n": "Encuentro con Iwia (cinemática)", "k": "cine", "reg": 1},
	{"id": "boss", "n": "Pelea con Iwia", "k": "boss", "reg": 1},
	{"id": "end", "n": "Final y créditos", "k": "cine", "reg": 1}
]

const DEF_LCF: Dictionary = {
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
		"w": 70,
		"h": 16,
		"seed": 11,
		"river": false,
		"dark": 0,
		"mix": ["sombra", "murci"],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 2,
		"mech": "puente"
	},
	"b2":
	{
		"w": 56,
		"h": 32,
		"seed": 23,
		"river": false,
		"dark": 0,
		"mix": ["sombra", "murci", "espinero"],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 2,
		"mech": "dash"
	},
	"b3":
	{
		"w": 46,
		"h": 24,
		"seed": 37,
		"river": false,
		"dark": 0.1,
		"mix": ["sombra", "murci", "espinero"],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 1,
		"mech": "embosc"
	},
	"mini":
	{
		"w": 28,
		"h": 20,
		"seed": 41,
		"river": false,
		"dark": 0.2,
		"mix": ["sombra"],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 0,
		"mech": "corteza"
	},
	"a1":
	{
		"w": 66,
		"h": 18,
		"seed": 53,
		"river": false,
		"dark": 0.15,
		"mix": ["sombra", "espinero", "guardian"],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 2,
		"mech": "derrumbe"
	},
	"a2":
	{
		"w": 44,
		"h": 44,
		"seed": 67,
		"river": false,
		"dark": 0.18,
		"mix": ["sombra", "espinero", "guardian"],
		"n0": 0,
		"cap": 0,
		"rate": 0,
		"npc": "",
		"n": 0,
		"mech": "mega"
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

const DEF_NL: Dictionary = {
	"b1":
	{
		"key": "nivel1",
		"map":
		[
			"######################################################################",
			"######################################################################",
			"#########################################~~~~#########################",
			"##.#.#..#.###############################~~~~.............bbbbbbbbb.##",
			"##,......#.b.~~~....b#w..........w#.....#~~~~...#.....2......,......##",
			"##......,....~~~...b.#............#......~~~~.,.......-.............##",
			"##...................#............#....#.~~~~.........-#..........#.##",
			"##.----------------------------------1---====-----------------------##",
			"##.S-------------------------------------====----------------------E##",
			"##...................#............#......~~~~...............,.......##",
			"##.,p................#............#......~~~~....................#..##",
			"##..........~~~......#............#......~~~~...,#p#........#.......##",
			"##.#...#....~~~......#w..........w#......~~~~..............,........##",
			"#########################################~~~~#########################",
			"######################################################################",
			"######################################################################"
		],
		"g":
		[
			{
				"n": "Parte 1, camino de entrada",
				"o": 1,
				"r": [11, 4, 20, 12],
				"w": 3,
				"mix": ["sombra"]
			},
			{
				"n": "Parte 2, tras el puente",
				"o": 3,
				"r": [47, 3, 65, 12],
				"w": 4,
				"mix": ["sombra", "murci", "sombra"]
			}
		],
		"a":
		[
			{
				"n": "Emboscada (sala cerrada)",
				"o": 2,
				"r": [23, 5, 32, 11],
				"gates": [[21, 7, 21, 8], [34, 7, 34, 8]],
				"waves": [5],
				"mix": ["sombra", "sombra", "murci"]
			}
		],
		"intro": "Nivel 1 — revive 2 aves y cruza el río por el puente",
		"tk":
		"Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir.",
		"tt":
		"Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir."
	},
	"b2":
	{
		"key": "nivel2",
		"map":
		[
			"########################################################",
			"########################################################",
			"##########################~~~~################~~~~~~~~##",
			"##..bbbbbbbbbbbbbbbbb.....~~~~oooooorrrrrooooo~~~~~~~~##",
			"##........................~~~~oooooorooorooooo~~~~~~~~##",
			"##........p.....,..b......~~~~ooooooo#Cooooooo~~~~~~~~##",
			"##.........................~~ooooooooooooooooo~~~~~~~~##",
			"##.-----------------------.~~ooooooooooooooooo~~~~~~~~##",
			"##.S------------------1---.~~oooooooooooooo2oo~~~~~~~~##",
			"##.....,......b..,.,.......~~ooooooooooooooooo~~~~~~~~##",
			"##..........b..............~~oooooooooo#oooooo~~~~~~~~##",
			"##....G...................~~~~~~~~~~ooo~~~~~~~~~~~~~~~##",
			"##........................~~~~~~~~~~~~~~~~~~~~~~~~~~~~##",
			"##..bbbbbbbbbbbbbbbbb.....~~~~~~~~~~~~~~~~~~~~~~~~~~~~##",
			"##########################~~~~~~~~~~...~~~~~~~~~~~~~~~##",
			"##########################~~~~w.....................w###",
			"##########################~~~~.......................###",
			"##########################~~~~.#.....................###",
			"##########################~~~~.......................###",
			"##########################~~~~.#...#.................###",
			"##########################~~~~.......................###",
			"##########################~~~~.......................###",
			"##########################~~~~.......................###",
			"##########################~~~~...#.....#..........#..###",
			"##########################~~~~.......................###",
			"##########################~~~~.......................###",
			"##########################~~~~w.....................w###",
			"##########################~~~~##########---#############",
			"##########################~~~~#######.........##########",
			"##########################~~~~#######bb..E..bb##########",
			"########################################################",
			"########################################################"
		],
		"g":
		[
			{
				"n": "Claro de inicio",
				"o": 1,
				"r": [7, 4, 19, 12],
				"w": 5,
				"mix": ["sombra", "murci", "sombra"]
			},
			{
				"n": "Isla del cofre",
				"o": 2,
				"r": [31, 5, 44, 10],
				"w": 2,
				"mix": ["espinero", "sombra"]
			}
		],
		"a":
		[
			{
				"n": "Emboscada de abajo",
				"o": 3,
				"r": [31, 16, 51, 25],
				"gates": [[36, 14, 38, 14], [40, 27, 42, 27]],
				"waves": [7],
				"mix": ["sombra", "murci", "espinero", "sombra"]
			}
		],
		"intro": "Nivel 2 — revive al ermitaño: te da el dash para cruzar el agua",
		"tk": "Sin puente: cruza el agua por el estrecho con dash (Espacio o Shift).",
		"tt": "Sin puente: cruza el agua por el estrecho tocando Dash.",
		"hint": [[25.6, 7.5, 0], [37, 10.7, 1]]
	},
	"b3":
	{
		"key": "nivel3",
		"map":
		[
			"##############################################",
			"##############################################",
			"###w#....#####################################",
			"###w#.E-.#####bbbbbbbbbbbbbbbbbbbbb###########",
			"###w#.--.####bbbbbbbbbbbbbbbbbbbbbbb#######w##",
			"###w#.--.###w.......................w######w##",
			"###w#.--...-.........................######w##",
			"###w#......-.........................######w##",
			"###w#......-.....#...LLL.......#.....#.....w##",
			"###w########.........................#.....w##",
			"###w########...L..................L..----..w##",
			"###w########...L........1.........L..----..w##",
			"###w########...L..................L..----..w##",
			"###w########.........................#.....w##",
			"###w########.....#.......LLL...#.....#.....w##",
			"###w########.........................#...p.w##",
			"###w########.........................#...,.w##",
			"###w########w.......................w#.....w##",
			"###w#########bbbbbbbbbbbbbbbbbbbbbbb##.,...w##",
			"###w##########bbbbbbbbbbbbbbbbbbbbb###.,S..w##",
			"###w##################################.....w##",
			"##############################################",
			"##############################################",
			"##############################################"
		],
		"g": [],
		"a":
		[
			{
				"n": "Gran emboscada",
				"o": 1,
				"r": [13, 5, 35, 17],
				"gates": [[37, 10, 37, 12], [11, 6, 11, 8]],
				"waves": [5, 7],
				"mix": ["sombra", "murci", "espinero", "sombra"]
			}
		],
		"intro": "Nivel 3 — la gran emboscada: dos oleadas",
		"tk":
		"Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con dash.",
		"tt":
		"Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con Dash."
	},
	"mini":
	{
		"key": "nivel4",
		"map":
		[
			"############################",
			"############################",
			"############################",
			"###.....,..............,.###",
			"###.,.E.............J....###",
			"###......................###",
			"###wwwwwwww......wwwwwwww###",
			"###......................###",
			"###......................###",
			"###..........K...........###",
			"###...T.............T....###",
			"###..........T...........###",
			"###......................###",
			"###......T.......T.......###",
			"###......................###",
			"###..T.......S........T..###",
			"###......................###",
			"############################",
			"############################",
			"############################"
		],
		"g": [],
		"a":
		[
			{
				"n": "Arena del mini jefe",
				"o": 1,
				"r": [3, 7, 24, 16],
				"gates": [[11, 6, 16, 6]],
				"waves": [],
				"mix": ["sombra"],
				"boss": true
			}
		],
		"intro": "",
		"tk": "",
		"tt": ""
	},
	"a1":
	{
		"key": "nivel5",
		"map":
		[
			"##################################################################",
			"##################################################################",
			"##################################################################",
			"##.......^^..#...............#...........#...............#...#..##",
			"##.......^^..#...............#.....1..^^.#............r..#..2...##",
			"##.......^^..#...............##.^^....^^.#...............#^^....##",
			"##.......^^..#...............#..^^.......#.r....r........#^^....##",
			"##.......^^..#..........r....#..^^.......#...............#..#...##",
			"##.S-----^^-----------------------------------------------------##",
			"##.------^^----------------------------------------------------E##",
			"##.......^^..#...............#...#..^^^..#...............#......##",
			"##.......^^..#............r..#.....#^^^..#......r........#..^^..##",
			"##...........#........r...r..#.^^........#...............#..^^..##",
			"##....#.#....#...............#.^^........#...............#.A....##",
			"##.......^^..#...............#....#......#...............#......##",
			"##################################################################",
			"##################################################################",
			"##################################################################"
		],
		"g":
		[
			{
				"n": "Camino central entre espinas",
				"o": 2,
				"r": [30, 3, 40, 14],
				"w": 4,
				"mix": ["espinero", "sombra", "guardian", "sombra"]
			}
		],
		"a":
		[
			{
				"n": "Derrumbe 1",
				"o": 1,
				"r": [15, 4, 27, 13],
				"gates": [[13, 8, 13, 9], [29, 8, 29, 9]],
				"waves": [6],
				"mix": ["sombra", "espinero", "murci", "sombra"],
				"slide": true
			},
			{
				"n": "Derrumbe 2",
				"o": 3,
				"r": [43, 4, 55, 13],
				"gates": [[41, 8, 41, 9], [57, 8, 57, 9]],
				"waves": [6],
				"mix": ["sombra", "espinero", "guardian", "murci"],
				"slide": true
			}
		],
		"intro": "Nivel 5 — derrumbes y espinas",
		"tk":
		"Las espinas del suelo hieren: rodéalas o crúzalas con dash. Al vencer la oleada, se deshace la tierra del derrumbe.",
		"tt":
		"Las espinas del suelo hieren: rodéalas o crúzalas con Dash. Al vencer la oleada, se deshace la tierra del derrumbe."
	},
	"a2":
	{
		"key": "nivel6",
		"map":
		[
			"############################################",
			"############################################",
			"##XX.............WWWWWWWWWW.............XX##",
			"##XXX............~~~~.E~~~~............XXX##",
			"##.XXX........................#.......XXX.##",
			"##..XXX..............................XXX..##",
			"##...XXX............................XXX...##",
			"##....XXX..........................XXX....##",
			"##.....XXX..............^^........XXX.....##",
			"##......XXX.............^^.......XXX......##",
			"##.......XXX.......#............XXX.......##",
			"##........XXX..................XXX........##",
			"##.........XXX................XXX.........##",
			"##..........XXX..............XXX..........##",
			"##...........XXX........#...XXX...........##",
			"##...r^^......XXX..........XXX.r.......r..##",
			"##....^^.......XXX........XXX.............##",
			"##..............XXX......XXX..............##",
			"##...............XXX....XXX...............##",
			"##................XXX..XXX................##",
			"##........r........XXXXXX.................##",
			"##.S................XXXX............r.....##",
			"##..................XXXX..................##",
			"##.................XXXXXX.................##",
			"##................XXX..XXX.........^^.....##",
			"##...........r...XXX....XXX........^^.....##",
			"##........r.....XXX......XXX...r..........##",
			"##.............XXX........XXX.............##",
			"##............XXX..........XXX............##",
			"##...........XXX............XXX...........##",
			"##..........XXX......#.......XXX..........##",
			"##.........XXX................XXX.........##",
			"##........XXX#.................XXX........##",
			"##.......XXX........#...........XXX.......##",
			"##......XXX...^^.................XXX......##",
			"##.....XXX....^^..................XXX.....##",
			"##....XXX..................^^......XXX....##",
			"##...XXX...................^^.......XXX...##",
			"##..XXX..............................XXX..##",
			"##.XXX.....................#..........XXX.##",
			"##XXX..................................XXX##",
			"##XX....................................XX##",
			"############################################",
			"############################################"
		],
		"g": [],
		"a":
		[
			{
				"n": "Subregión oeste",
				"o": 1,
				"r": [3, 4, 19, 39],
				"gates": [],
				"waves": [3],
				"mix": ["sombra", "espinero", "sombra"],
				"pre": true,
				"zone": 0,
				"open": [[12.5, 30.5, 2.6]]
			},
			{
				"n": "Subregión sur",
				"o": 2,
				"r": [4, 24, 39, 41],
				"gates": [],
				"waves": [3],
				"mix": ["sombra", "espinero", "guardian"],
				"pre": true,
				"zone": 1,
				"open": [[30.5, 30.5, 2.6]]
			},
			{
				"n": "Subregión este",
				"o": 3,
				"r": [24, 4, 41, 39],
				"gates": [],
				"waves": [3],
				"mix": ["espinero", "guardian", "sombra"],
				"pre": true,
				"zone": 2,
				"open": [[30.5, 12.5, 2.6]]
			},
			{
				"n": "Subregión norte",
				"o": 4,
				"r": [4, 2, 39, 19],
				"gates": [],
				"waves": [3],
				"mix": ["guardian", "espinero", "sombra", "espinero"],
				"pre": true,
				"zone": 3
			}
		],
		"intro": "Nivel 6 — meganivel: despeja las 4 subregiones",
		"tk":
		"Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan.",
		"tt":
		"Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan."
	}
}

const DEF_CANT: Dictionary = {
	"nivel1": 12, "nivel2": 14, "nivel3": 12, "nivel4": 1, "nivel5": 16, "nivel6": 12
}

const DEF_LV: Dictionary = {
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
		# gdlint: disable=max-line-length,max-file-lines,class-variable-name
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
			## Etapas, configuración de niveles y mapas de texto (STAGES, LCF, NL, cantidad_enemigos, LV, LZ, CUTF, CQ).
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
			## Los valores se leen de res://data/etapas.json (contenido editable, REQ-TEC-041);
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
			## los de abajo son los valores por defecto si el archivo falta o un campo no sirve (REQ-TEC-049).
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
		## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
		"ar": 3,
		"w": 60,
		"h": 18,
		"m": "pantano",
		"r":
		[
			## (sha256 408f5a8e77dbf5cdaf3f576fef6c0349328732e93feac8bf65dcd7734d62a280). No editar a mano.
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

const DEF_LZ: Dictionary = {}

const DEF_CUTF: Dictionary = {"b1": 1, "b2": 1, "b3": 1, "a1": 1, "a2": 1, "a3": 1}

const DEF_CQ: Dictionary = {"x0": 14, "x1": 27, "y0": 14, "y1": 33, "c0": 22, "c1": 23}

static var LIST: Array = Datos.valor(ARCHIVO, "LIST", DEF_LIST)

static var LCF: Dictionary = Datos.valor(ARCHIVO, "LCF", DEF_LCF)

static var NL: Dictionary = Datos.valor(ARCHIVO, "NL", DEF_NL)

static var CANT: Dictionary = Datos.valor(ARCHIVO, "CANT", DEF_CANT)

static var LV: Dictionary = Datos.valor(ARCHIVO, "LV", DEF_LV)

static var LZ: Dictionary = Datos.valor(ARCHIVO, "LZ", DEF_LZ)

static var CUTF: Dictionary = Datos.valor(ARCHIVO, "CUTF", DEF_CUTF)

static var CQ: Dictionary = Datos.valor(ARCHIVO, "CQ", DEF_CQ)
