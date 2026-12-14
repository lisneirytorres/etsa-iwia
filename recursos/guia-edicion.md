# Guía de edición de niveles y sprites

Los niveles y todo lo que se ve en ellos se pueden cambiar a mano en Godot, sin tocar el código. Después de un
`git pull`, recarguen el proyecto en Godot (**Proyecto → Recargar proyecto actual**).

[← Volver al README](../README.md)

---

## Qué se puede cambiar en cualquier escena de sprites

- **Los PNG**: se redibujan con cualquier editor de imágenes (Aseprite, Piskel, GIMP…), sin cambiar su tamaño
  si no hace falta.
- **El `.tres` (SpriteFrames)**: cuántos cuadros tiene cada animación y a qué velocidad van.
- **El nodo `Sprite` de la escena**: `offset` (dónde va el dibujo respecto al pie), `scale` y `modulate` (para
  teñir). El juego respeta estos cambios.

La **descripción del nodo raíz** de cada escena (panel Inspector) dice dónde va el pie y qué partes sigue
poniendo el juego por código.

## Mapa de recursos editables

| Qué | Dónde | Qué se edita |
|---|---|---|
| Niveles | `assets/niveles/nivel_1.tscn` … `nivel_6.tscn` y `nivel_4_mini_jefe.tscn` | El suelo se pinta con la pestaña **TileMap** del nodo `Terreno` (pasto, río, árboles, rocas, troncos…). Las marcas de inicio, salida, plumas, cofre, garza, altar, jaula y jefe se arrastran. El botón **Volver al mapa original** del nodo raíz deshace los cambios. |
| Dibujos del suelo | `assets/niveles/terreno/` y `assets/niveles/copas/` | Una paleta por región (Amazonía Baja y Alta, 22 tipos × 6 variantes, con su TileSet) y las copas de los árboles. |
| Enemigos | `assets/personajes/enemigos/` | Sombra, murciélago, espinero, guardián y Emboscado de corteza. Cada estado es una animación (por ejemplo `quieto`, `carga` y `expuesto` del guardián; `corre`, `prepara`, `boca` y `lengua` del mini jefe). |
| Aves | `assets/personajes/aves/` | Cada especie tiene `alas_abajo` y `alas_arriba`; la paloma, además, las mismas con collar; la garza, `quieta`. Cada ave tiene su pluma en `<ave>_pluma.tscn`. La silueta negra del códice sale sola del sprite. Una especie nueva de `data/aves.json` sin carpeta se ve como el perico. |
| Objetos | `assets/objetos/` | Cofre (`cerrado`, `abierto`), palanca (`apagada`, `activada`), altar, jaula del perico (`cerrada`, `rota`), jaula del mini jefe (`cerrada`, `abierta`), palmera (`baja`/`alta`, con o sin `_fruto`), chontaduro, bloque del derrumbe, Nanki (`arriba`, `lateral`) y escudo. |
| Tronco y canoa del río | `assets/objetos/rio/` | Piezas que el juego apila según el largo. Tronco: `tronco_punta`, `tronco_cuerpo` (se repite) y `tronco_fin`. Canoa: `canoa_proa`, `canoa_cuerpo` (se repite), `canoa_banco` y `canoa_popa`. |
| Personajes | `assets/personajes/` | Etsa, Yápankam e Iwia. Etsa debe tener 1, 4 y 4 cuadros, y la paloma 3 por animación; Iwia admite cualquier número. |
| Escenario de las cinemáticas | `assets/escenario/` | Cielo, astros, árboles, arbustos, casa, fuego (24 cuadros), suelo, interior, guarida y haz de luz. Cada variante es una animación (`dia_1` y `noche_1` en el árbol, `normal` y `ruina` en la casa). |
| Datos | `data/*.json` | Textos, aves, enemigos por nivel, emboscadas, mejoras, tienda y otros valores del juego. |

`assets/vista_previa_sprites.tscn` muestra a los personajes animados (F6); el juego no la usa.

## Qué sigue en el código (a propósito)

Los efectos (brillos, `!`, textos sobre los objetos, la salida, partículas, proyectiles, aura de élite,
camuflaje, lengua del mini jefe, destello blanco del golpe, temblor y vaivén de los enemigos), el HUD (barras,
iconos, minimapa), los menús y el códice. La posición de cada personaje, el ritmo de sus animaciones y el orden
de dibujo también los decide el código: la velocidad del `SpriteFrames` y mover el nodo raíz no cambian el juego
(salvo en el escenario de las cinemáticas, donde la velocidad sí se respeta).

## Precauciones

- Los colores de las aves en `data/aves.json` ya no las repintan: para cambiar un ave hay que editar su PNG.
- `tools/hornear_enemigos.gd`, `tools/hornear_aves_objetos.gd`, `tools/hornear_escenario.gd` y
  `tools/hornear_niveles.gd` vuelven a generar los recursos originales y **pisan los que se hayan redibujado o
  pintado a mano**. Úsenlos solo para volver al original.

---

## Escena de prueba de la 4.1 antigua (`src/nodes/nivel_prueba.tscn`)

Versión de la etapa **4.1 Baja: Río crecido** de la fase 1, armada con nodos. Se abre y se prueba con F6; el
juego actual no la usa, pero sirvió de base para los niveles con nodos de la fase final.

| Parte | Cómo está hecha |
|---|---|
| Etsa | `CharacterBody2D` con cerbatana, Nanki, Tantar, vida, soplar y comer. |
| Enemigos | `CharacterBody2D`: sombra, murciélago, espinero y lazo. |
| Río | Troncos y canoas como nodos. |
| Objetos | Plumas, salida, ojo de piedra, cofre, palanca, palmeras, chontaduros, emboscada y copas. Sus escenas están en `assets/nivel/`. |

**Edición del mapa:**

- **Terreno.** `TileMapLayer` «Terreno», pestaña TileMap; da las colisiones. El recuadro amarillo es el borde.
- **Obstáculos.** Árboles, rocas, palmeras y espinas son hijos de «Obstaculos»; se arrastran y se pegan a la casilla.
- **Objetos y enemigos.** Etsa, plumas, salida, ojo, cofre, palanca, emboscada (con su radio) y los enemigos del comienzo («Enemigos») se mueven en la escena.
- **Río.** El cauce se pinta con la casilla «río». Los troncos y canoas son hijos de «Rio»; velocidad, alto y si es canoa se cambian en el Inspector.
- **Generar mapa.** En el Inspector de Terreno, «Generar mapa nuevo» (al azar o con semilla) y «Volver al mapa original». Los dos borran lo hecho a mano; se deshace con Escena > Revertir escena.

Las teclas de esta escena son las de la fase 1 (E para soplar, R para comer), distintas de las del juego final.
