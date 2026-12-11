# gdlint: disable=max-line-length,max-file-lines,class-variable-name
class_name Birds
extends RefCounted
## Aves: orden (SPL), nombres, nombres científicos y dones (AB) y colores (BC).
## Los valores se leen de res://data/aves.json (contenido editable, REQ-TEC-041);
## los de abajo son los valores por defecto si el archivo falta o un campo no sirve (REQ-TEC-049).
## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
## (sha256 408f5a8e77dbf5cdaf3f576fef6c0349328732e93feac8bf65dcd7734d62a280). No editar a mano.

const ARCHIVO: String = "aves"

const DEF_SPL: Array = [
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

const DEF_AB: Dictionary = {
	"guacamayo":
	{
		## Los valores se leen de res://data/aves.json (contenido editable, REQ-TEC-041);
		"n": "Guacamayo azul y amarillo",
		"sci": "Ara ararauna",
		"a": "Escudo de plumas",
		"d": "Escudo de plumas: aguanta 3 golpes"
	},
	"mirlo":
	{
		## los de abajo son los valores por defecto si el archivo falta o un campo no sirve (REQ-TEC-049).
		"n": "Mirlo piconegro",
		"sci": "Turdus ignobilis",
		"a": "Defensa",
		"d": "Defensa: recibes 25% menos daño"
	},
	"vencejo":
	{
		## GENERADO por tools/extract_data.py desde recursos/prototipo/fuente/etsa_iwia.tsx
		"n": "Vencejo de morete",
		"sci": "Tachornis squamata",
		"a": "Velocidad",
		"d": "Te mueves 20% más rápido"
	},
	"ermitano":
	{
		## (sha256 408f5a8e77dbf5cdaf3f576fef6c0349328732e93feac8bf65dcd7734d62a280). No editar a mano.
		"n": "Ermitaño piquigrande",
		"sci": "Phaethornis malaris",
		"a": "Dash",
		"d": "Dash desbloqueado: Espacio o Shift"
	},
	"carpintero":
	{
		"n": "Carpintero crestirrojo",
		"sci": "Campephilus melanoleucos",
		"a": "Velocidad de ataque",
		"d": "Atacas más rápido"
	},
	"halcon":
	{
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

const DEF_BC: Dictionary = {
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

static var SPL: Array = Datos.valor(ARCHIVO, "SPL", DEF_SPL)

static var AB: Dictionary = Datos.valor(ARCHIVO, "AB", DEF_AB)

static var BC: Dictionary = Datos.valor(ARCHIVO, "BC", DEF_BC)
