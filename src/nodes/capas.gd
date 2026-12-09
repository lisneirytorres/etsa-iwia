class_name Capas
extends RefCounted
## Capas de colisión de la versión con nodos (bits de collision_layer / collision_mask).

## Paredes del TileMapLayer "Terreno".
const PAREDES: int = 1
## Cuerpo de Etsa.
const ETSA: int = 2
## Cuerpos de los enemigos que caminan.
const ENEMIGOS: int = 4
## Zona donde un dardo o el Nanki hieren a un enemigo (Area2D "Herida").
const HERIDA_ENEMIGO: int = 8
## Zona donde una espina hiere a Etsa (Area2D "Herida" de Etsa, a la altura del pecho).
const HERIDA_ETSA: int = 16
## Casillas de caída del Terreno (río 8 y vacío 9): solo los enemigos que caminan chocan.
const CAIDA: int = 32
