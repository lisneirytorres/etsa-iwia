class_name LateralDatos
extends RefCounted
## Constantes y estructuras pequeñas de la pelea lateral con Iwia (escena "side" del
## prototipo): GR, IWX y PLAT (L495, L825) y las listas de updSide() (shocks, rocks,
## sweeps, marks, falls, orbs, projs, asts, flys, parts, flos).

const W: int = 320
const H: int = 180
## Suelo de la vista lateral (GR).
const GR: float = 160.0
## Pie de Iwia al empezar (IWX); la otra posición es IWX + 24.
const IWX: float = 246.0
## Plataformas de un sentido: (x, y, ancho).
const PLAT: Array[Vector3] = [Vector3(14, 128, 58), Vector3(84, 102, 58), Vector3(150, 130, 44)]


## Onda del golpe al suelo.
class Onda:
	extends RefCounted
	var x: float = 0.0
	var vx: float = 0.0


class Roca:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var r: float = 6.0


class Barrido:
	extends RefCounted
	var x: float = 0.0
	var vx: float = 0.0
	var life: float = 0.0


## Marca de aviso en el suelo; tope < 0 = marca de roca que dura -tope s.
class Marca:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var t: float = 0.0
	var tope: float = 0.0


## Piedra de los escombros.
class Piedra:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var vy: float = 0.0


class Espiritu:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var hp: int = 2
	var t: float = 0.0


class Dardo:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var dmg: float = 10.0
	var life: float = 0.9


## Ave aliada que vuela a Iwia (o a Etsa para curarla).
class Ave:
	extends RefCounted
	var sp: String = ""
	var x: float = 0.0
	var y: float = 0.0
	var t: float = 0.0
	var heal: bool = false


## Ave que cruza la pantalla con el Soplo del Sol.
class Vuelo:
	extends RefCounted
	var k: String = ""
	var x: float = 0.0
	var y: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var t: float = 0.0


class Particula:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var life: float = 0.0
	var tope: float = 1.0
	var c: Color = Color.WHITE
	var s: float = 1.0
	var gr: float = 0.0


class Flotante:
	extends RefCounted
	var x: float = 0.0
	var y: float = 0.0
	var t: float = 0.8
	var s: String = ""
	var c: Color = Color.WHITE
