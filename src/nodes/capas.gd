class_name Capas
extends RefCounted
## Capas de colisión de la versión con nodos (bits de collision_layer / collision_mask).
## Cada capa es un bit (1, 2, 4, 8, 16, 32 = potencias de 2). collision_layer dice en qué
## capas ESTÁ un cuerpo y collision_mask con cuáles CHOCA. Se combinan con |:
## por ejemplo PAREDES | CAIDA = 1 + 32 = 33 (choca con paredes y con caídas).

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
## Troncos bajos (21): chocan Etsa (salvo durante el dash) y los enemigos que caminan.
const TRONCOS: int = 64
