# gdlint: disable=max-line-length,max-file-lines
class_name Texts
extends RefCounted
## Textos literales del prototipo (DOD-06): códices, cinemáticas, tutorial, ayuda y títulos.
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 36366bc705ee219b0badca462d7f023d082d384cab9f5ab486e555a9197b66b9). No editar a mano.

const CODEX: Dictionary = {
	"cueva":
	{
		"t": "La cueva (invento del juego)",
		"d":
		"Invento del equipo: esta cueva no sale en la leyenda de Etsa. Dato real (verifícalo): la Cueva de los Tayos, en Morona Santiago, la cuidan comunidades shuar y se llama así por los tayos o guácharos, aves nocturnas.",
		"g":
		"En el juego: avanza con tu antorcha, sigue las esporas luminosas hasta cada pluma y no te quedes bajo una estalactita cuando veas su sombra."
	},
	"cascada":
	{
		"t": "La gran cascada (invento del juego)",
		"d":
		"Invento del equipo: esta cascada no sale en la leyenda de Etsa. Dato real (verifícalo con fuentes shuar): las cascadas son lugares sagrados ligados a Arútam; aquí solo son un obstáculo y no se muestra ningún ritual.",
		"g":
		"En el juego: cruza el remanso por las piedras, sube por las cornisas, pasa tras la cortina de agua y llega a la cima. Cuidado con las rocas que arrastra."
	},
	"tantar":
	{
		"t": "Tantar (escudo)",
		"d":
		"Escudo shuar. Se usaba para protegerse durante la guerra y también con fines ceremoniales en los ritos.",
		"g":
		"En el juego: mantén clic derecho o F para bloquear. Si lo levantas justo a tiempo, devuelves las espinas."
	},
	"nanki":
	{
		"t": "Nanki (lanza)",
		"d":
		"Arma de guerra y de caza elaborada con chonta. En algunos casos se adorna con plumas de loro.",
		"g":
		"En el juego: arma cuerpo a cuerpo (Q para cambiar). Empuja a los enemigos y puede causar sangrado."
	},
	"flechas":
	{
		"t": "Flechas y dardos envenenados",
		"d":
		"Armas de madera usadas para la caza. Se envenenaban con anticipación y se secaban al fuego.",
		"g": "En el juego: tus dardos envenenan y hacen daño cada medio segundo (el número verde)."
	},
	"chonta":
	{
		"t": "Chonta y chontaduro",
		"d":
		"La chonta es una palmera. Su fruto rojizo, el chontaduro, es muy nutritivo y un alimento principal de los pueblos de la Amazonía.",
		"g": "En el juego: pulsa R para comer y curarte, o guárdalo para el campamento."
	},
	"tzantza":
	{
		"t": "Tzantza",
		"d":
		"La tzantza (cabeza reducida) es una tradición ancestral shuar de gran simbolismo, ligada a los enfrentamientos entre grupos. Se recuerda con respeto como parte de la historia de este pueblo.",
		"g": "En el juego no aparece como objeto, trofeo ni recompensa. Solo se menciona aquí."
	},
	"paloma":
	{
		"t": "Yápankam, la paloma",
		"d":
		"En la leyenda, la paloma Yápankam le cuenta a Etsa la verdad sobre Iwia. En la cultura shuar, Yápankam es la Paloma Ventriblanca (Columba cayennensis).",
		"g":
		"Con el amuleto, pulsa V para llamar a Yápankam. Puede ayudarte tres veces en toda la aventura."
	},
	"aves":
	{
		"t": "Las aves y sus dones",
		"d":
		"Las 9 aves del juego son especies reales de la Amazonía ecuatoriana. Que Etsa revive aves soplando sus plumas viene de la leyenda.",
		"g":
		"En el juego (invento): al terminar cada nivel, las aves que reviviste te dan un don permanente y te ayudan."
	}
}

const CODEXT: Dictionary = {
	"tantar":
	"En el juego: mantén Tantar para bloquear. Si lo levantas justo a tiempo, devuelves las espinas.",
	"nanki":
	"En el juego: arma cuerpo a cuerpo (toca Arma para cambiar). Empuja a los enemigos y puede causar sangrado.",
	"chonta": "En el juego: toca Chontaduro para comer y curarte, o guárdalo para el campamento.",
	"paloma":
	"Con el amuleto, toca Paloma para llamar a Yápankam. Puede ayudarte tres veces en toda la aventura."
}

const WHO: Dictionary = {
	"N": {"n": "Narrador", "c": "#c9b48c"},
	"E": {"n": "Etsa", "c": "#ffd21a"},
	"I": {"n": "Iwia", "c": "#ff6a4a"},
	"IE": {"n": "Iwia", "c": "#ff4a2a", "tag": "Enemigo"},
	"Y": {"n": "Yápankam", "c": "#e8eef4"},
	"Q": {"n": "???", "c": "#e8eef4"},
	"G": {"n": "Garza", "c": "#b8d8e8"},
	"A": {"n": "Espíritu ancestral", "c": "#5ae8d0"},
	"J": {"n": "Emboscado de corteza", "c": "#e0b048", "tag": "Enemigo"}
}

const CINE: Dictionary = {
	"c1":
	[
		{
			"bg": "sc",
			"s":
			{"sat": 1, "dark": 0.05, "birds": 0, "huts": 3, "fire": true, "sky": 0, "ruin": true},
			"iw": [252, 126, 2],
			"L":
			[
				{"w": "N", "t": "Cada noche, Etsa tenía el mismo sueño."},
				{"w": "N", "t": "La aldea ardía entre gritos, e Iwia avanzaba entre las casas."},
				{
					"w": "N",
					"t": "Plumas cayendo por todas partes, y ni un solo pájaro en el cielo."
				},
				{"w": "E", "t": "¡Mamá! ¡Papá! ¿Dónde están?"}
			]
		},
		{
			"bg": "jea",
			"etsa": [118, 126, 5],
			"L":
			[
				{"w": "E", "t": "Otra vez ese sueño..."},
				{
					"w": "N",
					"t":
					"Etsa era apenas un niño. Vivía con Iwia, el gigante que lo crio desde pequeño."
				}
			]
		},
		{
			"bg": "jea",
			"etsa": [100, 126, 0],
			"iw": [198, 126, 1],
			"L":
			[
				{"w": "E", "t": "Buenos días, padre Iwia."},
				{"w": "I", "t": "Etsa, tengo hambre."},
				{"w": "I", "t": "Ve a la selva. Tráeme aves."},
				{"w": "E", "t": "Sí, padre. Voy a buscar aves, vuelvo antes de que anochezca."}
			]
		},
		{
			"bg": "sc",
			"s":
			{
				"sat": 0.35,
				"dark": 0.35,
				"birds": 0,
				"huts": 0,
				"fire": false,
				"sky": 1,
				"ruin": false
			},
			"etsa": [88, 126, 1],
			"walk": true,
			"L":
			[
				{"w": "N", "t": "Etsa se internó en la selva, cada vez más lejos."},
				{"w": "N", "t": "Pero no se oía ningún canto, solo silencio y sombras."},
				{"w": "E", "t": "¿Por qué ya no cantan los pájaros?"}
			]
		},
		{
			"bg": "sc",
			"s":
			{
				"sat": 0.3,
				"dark": 0.55,
				"birds": 0,
				"huts": 0,
				"fire": false,
				"sky": 0,
				"ruin": false
			},
			"beam": true,
			"dove": [236, 86],
			"etsa": [86, 126, 0],
			"L":
			[
				{"w": "Q", "t": "Etsa..."},
				{"w": "E", "t": "¿Quién anda ahí?"},
				{
					"w": "N",
					"t":
					"Una paloma de pecho claro lo miró un instante y se perdió entre los árboles."
				}
			]
		},
		{"bg": "card", "card": "Pasaron muchos años...", "dur": 3.5, "L": []}
	],
	"c3":
	[
		{
			"bg": "sc",
			"s":
			{
				"sat": 0.7,
				"dark": 0.05,
				"birds": 0,
				"huts": 0,
				"fire": false,
				"sky": 1,
				"ruin": false
			},
			"dove": [236, 86],
			"etsa": [86, 126, 0],
			"L":
			[
				{"w": "Y", "t": "Al fin llegaste, Etsa. Soy Yápankam."},
				{"w": "Y", "t": "Ya eres un cazador. Es hora de que conozcas la verdad."},
				{"w": "E", "t": "¿Qué verdad?"}
			]
		},
		{
			"bg": "sc",
			"s":
			{"sat": 1, "dark": 0, "birds": 16, "huts": 3, "fire": false, "sky": 2, "ruin": false},
			"lab": "ANTES",
			"L":
			[
				{"w": "Y", "t": "Así era la selva antes: llena de cantos, de colores y de vida."},
				{"w": "Y", "t": "Aquí vivías con tus padres. Tu aldea era feliz."}
			]
		},
		{
			"bg": "sc",
			"s":
			{"sat": 1, "dark": 0.05, "birds": 0, "huts": 3, "fire": true, "sky": 0, "ruin": true},
			"iw": [252, 126, 2],
			"L":
			[
				# gdlint: disable=max-line-length,max-file-lines
				{
					"w": "Y",
					"t": "Iwia los mató. Luego te llevó con él y te crio como si fuera tu padre."
				}
			]
		},
		{
			"bg": "sc",
			"s":
			{"sat": 0, "dark": 0.15, "birds": 0, "huts": 3, "fire": false, "sky": 1, "ruin": true},
			"lab": "AHORA",
			"L":
			[
				{
					"w": "Y",
					"t": "Cada ave que le llevas, se la come. Por eso la selva está en silencio."
				},
				{"w": "E", "t": "Mis pesadillas no eran sueños... eran recuerdos."}
			]
		},
		{
			"bg": "sc",
			"s":
			{
				## Textos literales del prototipo (DOD-06): códices, cinemáticas, tutorial, ayuda y títulos.
				"sat": 0.7,
				"dark": 0.05,
				"birds": 0,
				"huts": 0,
				"fire": false,
				"sky": 1,
				"ruin": false
			},
			"dove": [236, 86],
			"etsa": [86, 126, 0],
			"L":
			[
				## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
				{
					"w": "Y",
					"t":
					"Pero las plumas todavía guardan el aliento de las aves. Sopla sobre ellas y volverán a vivir."
					## (sha256 36366bc705ee219b0badca462d7f023d082d384cab9f5ab486e555a9197b66b9). No editar a mano.
				},
				{
					"w": "E",
					"t": "Entonces devolveré las aves a la selva. Y Iwia pagará por lo que hizo."
				},
				{
					"w": "Y",
					# "amu" marca la línea que entrega el amuleto; su texto se puede cambiar.
					"amu": true,
					"t": "Lleva este amuleto. Cuando de verdad me necesites, llámame y vendré."
				},
				{"w": "N", "t": "Recibiste el amuleto de Yápankam."}
			]
		},
		{"bg": "card", "card": "AMAZONÍA BAJA", "dur": 2.5, "L": []}
	],
	"c5":
	[
		{
			"bg": "lair",
			"s":
			{
				"sat": 0.55,
				"dark": 0.1,
				"birds": 0,
				"huts": 0,
				"fire": false,
				"sky": 3,
				"ruin": false
			},
			"iw": [262, 126, 1],
			"etsa": [80, 126, 0],
			"L":
			[
				{
					"w": "N",
					"t":
					"Tras la gran cascada, en la cumbre, bajo un cielo de tormenta, Iwia esperaba."
				},
				{"w": "I", "t": "Volviste, hijo. ¿Dónde están mis aves?"},
				{"w": "E", "t": "No soy tu hijo. Mataste a mis padres."},
				{"w": "I", "t": "Te di techo y comida. Sin mí no eres nada."},
				{"w": "E", "t": "Me diste mentiras. Te comiste el canto de toda la selva."},
				{"w": "E", "t": "Te desprecio, Iwia. Y ya no te tengo miedo."},
				{"w": "IE", "t": "¡Entonces también te devoraré a ti!"}
			]
		}
	],
	"end":
	[
		{
			"bg": "sc",
			"s":
			{"sat": 1, "dark": 0, "birds": 20, "huts": 2, "fire": false, "sky": 2, "ruin": false},
			"etsa": [150, 126, 0],
			"dove": [196, 84],
			"L":
			[
				{"w": "N", "t": "Iwia cayó, y su sombra se deshizo con la luz del amanecer."},
				{"w": "N", "t": "Las aves que Etsa revivió volvieron a llenar el cielo."},
				{"w": "Y", "t": "Lo lograste, Etsa. Escucha: la selva canta otra vez."},
				{"w": "E", "t": "Que nunca vuelva el silencio."}
			]
		}
	]
}

const TUT: Array = [
	"Muévete con WASD o las flechas. Camina un poco para continuar.",
	"Apunta con el ratón y dispara a la sombra: clic izquierdo o J.",
	"Pulsa Q (o la rueda del ratón) para el Nanki y golpea a la sombra con J.",
	"Mantén clic derecho o F (Tantar) y bloquea una espina.",
	"Párate sobre la pluma y mantén E para soplarla y revivir al ave.",
	"Chontaduro: cómelo con R para curarte, o guárdalo para cambiarlo por mejoras en los campamentos de los siguientes niveles.",
	"Acércate a la paloma y pulsa E para hablar."
]

const TUTT: Array = [
	"Muévete con el joystick (abajo a la izquierda). Camina un poco para continuar.",
	"Toca Atacar para disparar a la sombra: apunta sola.",
	"Toca Arma para cambiar al Nanki y golpea a la sombra con Atacar.",
	"Mantén Tantar y bloquea una espina.",
	"Párate sobre la pluma y mantén Soplar para revivir al ave.",
	"Chontaduro: recógelo en la palma. Toca Chontaduro para curarte, o guárdalo para el campamento.",
	"Acércate a la paloma y toca Hablar."
]

const TUTB: Array = ["joy", "atk", "q", "sh", "e", "joy", "e"]

const INFO: Array = [
	[
		"CONTROLES (teclado y mouse)",
		"WASD o flechas: moverte",
		"Mouse: apuntar · Clic izq. o J: atacar",
		"Q o rueda: cambiar cerbatana / Nanki",
		"Espacio o Shift: dash (tras el nivel 4.2; lateral: Shift)",
		"Clic der. o F: Tantar (escudo). A tiempo = parada",
		"E: soplar pluma (mantener), hablar, cosechar",
		"V: llamar a Yápankam (3 llamadas) · R: comer chontaduro · En 4.1: C recarga la cerbatana",
		"X: Soplo del Sol (pelea final) · P/Esc: pausa · M: sonido",
		"Diálogo: Enter/Espacio/clic avanza · Shift: rápido",
		"Retroceso: línea anterior · Tab: saltar todo"
	],
	[
		"LEYENDA E INVENCIÓN",
		"De la tradición shuar: Iwia mató a los padres de Etsa",
		"y lo crio como suyo; se comía a las aves que Etsa cazaba.",
		"La paloma Yápankam le contó la verdad. Etsa revivió",
		"a las aves soplando sus plumas y venció a Iwia.",
		"",
		"Inventado: pesadilla, regiones, Jaguar, enemigos,",
		"monstruitos, garza, espíritu, Soplo del Sol, amuleto,",
		"la ayuda de Yápankam y los dones de las aves.",
		"Las 10 aves son especies reales (guiapuyo.com).",
		"Tantar, Nanki, dardos, chonta y tzantza: texto del equipo."
	]
]

const INFOT: Array = [
	"CONTROLES (pantalla táctil)",
	"Joystick (abajo a la izquierda): moverte",
	"Atacar: dispara al enemigo cercano (apunta solo)",
	"Arma: cambiar cerbatana / Nanki",
	"Tantar: escudo (mantener). A tiempo = parada",
	"Soplar/Hablar: mantén para soplar; toca para hablar",
	"Chontaduro: comer y curarte · Pausa: menú · En 4.1: Recargar",
	"Dash: esquivar (te lo da el ermitaño en el 4.2)",
	"Paloma: llamar a Yápankam (3 llamadas, con el amuleto)",
	"Pelea final: Salto, Dash y Soplo del Sol",
	"Diálogo: toca para avanzar · Saltar: omitir"
]

const HELP: Array = [
	{
		"t": "Movimiento y combate",
		"rows":
		[
			{"k": "WASD, flechas", "a": "moverte"},
			{"k": "Mouse", "a": "apuntar"},
			{"k": "Clic izq. o J", "a": "atacar"},
			{"k": "Q o rueda", "a": "cerbatana / Nanki"},
			{"k": "Espacio o Shift", "a": "dash (desde 4.2)"},
			{"k": "Clic der. o F", "a": "Tantar (parada)"}
		]
	},
	{
		"t": "Objetos y ayuda",
		"rows":
		[
			{"k": "E", "a": "soplar, hablar, cosechar"},
			{"k": "V", "a": "Yápankam (3 llamadas)"},
			{"k": "R", "a": "comer chontaduro"},
			{"k": "C", "a": "recargar", "only": "b1"},
			{"k": "X", "a": "Soplo del Sol (final)"}
		]
	},
	{
		"t": "Diálogo y menú",
		"rows":
		[
			{"k": "Enter, Espacio, clic", "a": "avanzar"},
			{"k": "Retroceso", "a": "línea anterior"},
			{"k": "Tab", "a": "saltar todo"},
			{"k": "P / Esc", "a": "pausa"},
			{"k": "M", "a": "sonido"},
			{"k": "Shift", "a": "diálogo rápido"}
		]
	}
]

const HELPT: Array = [
	{
		"t": "Movimiento y combate",
		"rows":
		[
			{"k": "Joystick", "a": "moverte"},
			{"k": "Atacar", "a": "disparar (apunta solo)"},
			{"k": "Arma", "a": "cerbatana / Nanki"},
			{"k": "Tantar", "a": "escudo (parada)"},
			{"k": "Dash", "a": "esquivar (desde 4.2)"}
		]
	},
	{
		"t": "Objetos y ayuda",
		"rows":
		[
			{"k": "Soplar", "a": "pluma (mantén)"},
			{"k": "Hablar", "a": "hablar, cosechar"},
			{"k": "Chontaduro", "a": "comer y curarte"},
			{"k": "Paloma", "a": "Yápankam (3 llamadas)"},
			{"k": "Recargar", "a": "cerbatana", "only": "b1"},
			{"k": "Salto, Soplo", "a": "pelea final"}
		]
	},
	{
		"t": "Diálogo y menú",
		"rows":
		[
			{"k": "Pausa", "a": "menú"},
			{"k": "Toca", "a": "avanzar diálogo"},
			{"k": "Saltar", "a": "omitir diálogo"}
		]
	}
]

const CREDITS: Array = [
	"ETSA Y EL DEMONIO IWIA",
	"Equipo Pluma viva",
	"",
	"Integrante 1 · Integrante 2",
	"Integrante 3 · Integrante 4",
	"",
	"ESPOL",
	"PyWeekend 19na edición",
	"",
	"Basado en la leyenda",
	'"Etsa y el demonio Iwia" (tradición shuar)',
	"",
	"DE LA LEYENDA",
	"Iwia mató a los padres de Etsa y lo crio como suyo.",
	"Iwia se comía a las aves; Etsa las cazaba para él.",
	"La paloma Yápankam le contó la verdad.",
	"Etsa revivió a las aves soplando sus plumas.",
	"Etsa venció a Iwia.",
	"",
	"INVENTADO PARA EL JUEGO",
	"La pesadilla, los años que pasan, las regiones,",
	"el Jaguar de Sombra, los enemigos y monstruitos,",
	"la garza, el espíritu ancestral, el Soplo del Sol,",
	"el amuleto y la ayuda de la paloma,",
	"y los dones y la ayuda de cada ave.",
	"",
	"LAS 10 AVES",
	"Especies reales de la Amazonía ecuatoriana:",
	"Guacamayo azul y amarillo · Mirlo piconegro",
	"Vencejo de morete · Ermitaño piquigrande",
	"Carpintero crestirrojo · Halcón cazamurciélagos",
	"Eufonia ventrinaranja · Tucán goliblanco",
	"Hoacín · Paloma ventriblanca (Yápankam)",
	"Fuente: guiapuyo.com (aves de la región amazónica)",
	"",
	"Arte, sonido y código hechos en código.",
	"Sin recursos de terceros.",
	"",
	"Gracias por jugar"
]

const TITLE_OPTS: Array = [
	"Jugar", "Elegir sección (para el equipo)", "Controles", "Leyenda e invención"
]
