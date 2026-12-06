# gdlint: disable=max-line-length,max-file-lines
class_name Birds
extends RefCounted
## Aves: orden (SPL), nombres, nombres científicos y dones (AB) y colores (BC).
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 36366bc705ee219b0badca462d7f023d082d384cab9f5ab486e555a9197b66b9). No editar a mano.

const SPL: Array = [
	"guacamayo",
	"mirlo",
	"vencejo",
	"ermitano",
	"carpintero",
	"halcon",
	"eufonia",
	"tucan",
	"hoacin"
]

const AB: Dictionary = {
	"guacamayo":
	{
		# gdlint: disable=max-line-length,max-file-lines
		"n": "Guacamayo azul y amarillo",
		"sci": "Ara ararauna",
		"a": "Escudo de plumas",
		"d": "Escudo de plumas: aguanta 3 golpes"
	},
	"mirlo":
	{
		"n": "Mirlo piconegro",
		"sci": "Turdus ignobilis",
		"a": "Defensa",
		"d": "Defensa: recibes 25% menos daño"
	},
	"vencejo":
	{
		"n": "Vencejo de morete",
		"sci": "Tachornis squamata",
		"a": "Velocidad",
		"d": "Te mueves 20% más rápido"
	},
	"ermitano":
	{
		## Aves: orden (SPL), nombres, nombres científicos y dones (AB) y colores (BC).
		"n": "Ermitaño piquigrande",
		"sci": "Phaethornis malaris",
		"a": "Dash",
		"d": "Dash desbloqueado: Espacio o Shift"
	},
	"carpintero":
	{
		## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
		"n": "Carpintero crestirrojo",
		"sci": "Campephilus melanoleucos",
		"a": "Velocidad de ataque",
		"d": "Atacas y recargas más rápido"
	},
	"halcon":
	{
		## (sha256 36366bc705ee219b0badca462d7f023d082d384cab9f5ab486e555a9197b66b9). No editar a mano.
		"n": "Halcón cazamurciélagos",
		"sci": "Falco rufigularis",
		"a": "Ave cazadora",
		"d": "Vuela contigo y ataca sola"
	},
	"eufonia":
	{
		"n": "Eufonia ventrinaranja",
		"sci": "Euphonia xanthogaster",
		"a": "Frutos que curan",
		"d": "Te cura con frutos si te hieren"
	},
	"tucan":
	{
		"n": "Tucán goliblanco",
		"sci": "Ramphastos tucanus",
		"a": "Ataque",
		"d": "Ataque: tu daño sube 25%"
	},
	"hoacin":
	{
		"n": "Hoacín",
		"sci": "Opisthocomus hoazin",
		"a": "Olor que frena",
		"d": "Su olor frena enemigos; vas ágil"
	}
}

const BC: Dictionary = {
	"guacamayo": ["#2a6ad8", "#1d4fb0", "#ffc21a"],
	"mirlo": ["#7a5a3a", "#5a4028", "#a8865e"],
	"vencejo": ["#4a423c", "#2e2824", "#8a8078"],
	"ermitano": ["#6a7a3a", "#4a5a28", "#e8d8b8"],
	"carpintero": ["#1a1a1a", "#2a2a2a", "#e02a1a"],
	"halcon": ["#2a2a36", "#1a1a24", "#c0502a"],
	"eufonia": ["#1a2448", "#141a38", "#ffb21a"],
	"tucan": ["#141418", "#22222a", "#f4f4ee"],
	"hoacin": ["#7a5230", "#b0602a", "#e8c070"],
	"perico": ["#4ac04a", "#2a4ad8", "#ffd21a"],
	"paloma": ["#e8e8ee", "#b8bcc8", "#e07a8a"],
	"garza": ["#f0f0f0", "#c8d0d8", "#e8b020"]
}
