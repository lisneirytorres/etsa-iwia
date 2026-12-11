## Qué se especifica

- **Parte:** DSH · Amazonía Baja · Nivel 2
- **Alcance:** mapa, enemigos, emboscada de abajo, pistas de dash, entrada y salida del Nivel 2.
- **Fuera de alcance:** reglas comunes (ver 12a); dash (REQ-JUG-019); dones del ermitaño y el vencejo (ver 07); cofre y garza (ver 06); códice "cueva" (ver 09); goteo de selva (REQ-TEC-038).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `NL.b2` L145–L184, `LCF.b2` L101, `STAGES` L79, `drawNewG()` L1445–L1452, `loadLevel()` L1511–L1514.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Mapa de texto (copiado literalmente de `NL.b2.map`, L147; 56 × 32 casillas de 16 px; fila 0 arriba, columna 0 a la izquierda)
```text
 0 ########################################################
 1 ########################################################
 2 ##########################~~~~################~~~~~~~~##
 3 ##..bbbbbbbbbbbbbbbbb.....~~~~oooooorrrrrooooo~~~~~~~~##
 4 ##........................~~~~oooooorooorooooo~~~~~~~~##
 5 ##........p.....,..b......~~~~ooooooo#Cooooooo~~~~~~~~##
 6 ##.........................~~ooooooooooooooooo~~~~~~~~##
 7 ##.-----------------------.~~ooooooooooooooooo~~~~~~~~##
 8 ##.S------------------1---.~~oooooooooooooo2oo~~~~~~~~##
 9 ##.....,......b..,.,.......~~ooooooooooooooooo~~~~~~~~##
10 ##..........b..............~~oooooooooo#oooooo~~~~~~~~##
11 ##....G...................~~~~~~~~~~ooo~~~~~~~~~~~~~~~##
12 ##........................~~~~~~~~~~~~~~~~~~~~~~~~~~~~##
13 ##..bbbbbbbbbbbbbbbbb.....~~~~~~~~~~~~~~~~~~~~~~~~~~~~##
14 ##########################~~~~~~~~~~...~~~~~~~~~~~~~~~##
15 ##########################~~~~w.....................w###
16 ##########################~~~~.......................###
17 ##########################~~~~.#.....................###
18 ##########################~~~~.......................###
19 ##########################~~~~.#...#.................###
20 ##########################~~~~.......................###
21 ##########################~~~~.......................###
22 ##########################~~~~.......................###
23 ##########################~~~~...#.....#..........#..###
24 ##########################~~~~.......................###
25 ##########################~~~~.......................###
26 ##########################~~~~w.....................w###
27 ##########################~~~~##########---#############
28 ##########################~~~~#######.........##########
29 ##########################~~~~#######bb..E..bb##########
30 ########################################################
31 ########################################################
```
La columna de números de la izquierda (índice de fila) no es parte del mapa.

### Datos del nivel (copiados de `NL.b2` L180–L183 y `LCF.b2` L101)
| Dato | Valor |
|---|---|
| Nombre de etapa | Amazonía Baja · Nivel 2 |
| Tamaño | 56 × 32 casillas |
| Inicio (S) / salida (E) | (3, 8) / (41, 29) |
| Plumas obligatorias | 1 en (22, 8): ermitaño; 2 en (43, 8): vencejo |
| Marcas | cofre C en (38, 5) (ver REQ-OBJ-009); garza G en (6, 11) (ver REQ-OBJ-019 a REQ-OBJ-021) |
| Grupo "Claro de inicio" | x 7–19, y 4–12 · peso 5 → 5 · tipos: sombra, murci, sombra |
| Grupo "Isla del cofre" | x 31–44, y 5–10 · peso 2 → 2 · tipos: espinero, sombra |
| Emboscada "Emboscada de abajo" | x 31–51, y 16–25 · compuertas (36, 14)–(38, 14) y (40, 27)–(42, 27) · oleada de peso 7 → 7 · tipos: sombra, murci, espinero, sombra |
| Pistas DASH | (25,6; 7,5) flecha horizontal; (37; 10,7) flecha vertical |
| Aviso de entrada (intro) | "Nivel 2 — revive al ermitaño: te da el dash para cruzar el agua" |
| Consejo teclado / táctil | "Sin puente: cruza el agua por el estrecho con dash (Espacio o Shift)." / "Sin puente: cruza el agua por el estrecho tocando Dash." |
| Oscuridad | 0 |

Origen: invento del juego (boceto de Luis del 9 de diciembre). El ermitaño y el vencejo son aves reales; sus dones son invento del juego (ver 07).

## Requisitos

### REQ-DSH-001 · Mapa del Nivel 2
- **EARS:** Cuando empieza el Nivel 2, el juego deberá construir el mapa de 56 × 32 casillas del mapa de texto de esta parte, con Etsa en (3, 8), la pluma 1 en (22, 8), la pluma 2 en (43, 8), el cofre en (38, 5), la garza en (6, 11) y la salida en (41, 29).
- **Fuente:** `NL.b2.map` L147–L178, `genNew()` L1292, `initNew()` L1340 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 2
  Cuando leo el mapa del juego
  Entonces coincide carácter por carácter con el mapa de texto (p. ej. el agua de x 27–28 en las filas 6–10 separa el claro de la isla)
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa copiado literalmente arriba.

### REQ-DSH-002 · Enemigos que ya esperan en el Nivel 2
- **EARS:** Cuando empieza el Nivel 2, el juego deberá crear 5 enemigos (sombra, murciélago, sombra, sombra, murciélago) en x 7–19, y 4–12 y 2 (espinero, sombra) en x 31–44, y 5–10, según REQ-NIV-003.
- **Fuente:** `NL.b2.g` L180 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 2
  Cuando cuento los enemigos vivos
  Entonces hay 7: 5 en el claro de inicio y 2 en la isla del cofre
  ```
- **Verificación:** Automática.
- **Fidelidad:** con cantidad_enemigos.nivel2 = 14.

### REQ-DSH-003 · Emboscada de abajo
- **EARS:** Mientras la emboscada de abajo no se activó, cuando Etsa entra a x 31–51, y 16–25, el juego deberá cerrar con espinas las casillas (36–38, 14) y (40–42, 27) y sacar 7 enemigos (sombra, murciélago, espinero, sombra, sombra, murciélago, espinero) según REQ-NIV-005 y REQ-NIV-006.
- **Fuente:** `NL.b2.a` L181 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que bajé al claro de abajo
  Cuando entro a la zona de la emboscada
  Entonces leo "¡Emboscada! Las espinas cerraron la sala: vence a los 7" y la salida inferior queda tapada hasta vencerlos
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-DSH-004 · Pistas de dash
- **EARS:** Mientras Etsa tiene el ermitaño y se juega el Nivel 2, el juego deberá dibujar con opacidad 0,55 + 0,45·sen(5·t) en rgba(255,246,200) una flecha horizontal hacia la derecha en (25,6; 7,5) casillas y una flecha vertical hacia abajo en (37; 10,7) casillas, cada una con "DASH" en #fff6c8 14 px arriba.
- **Fuente:** `NL.b2.hint` L183, `drawNewG()` L1445–L1452 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví al ermitaño
  Cuando miro la orilla del agua del claro de inicio
  Entonces veo una flecha que late con "DASH" encima apuntando a la isla
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** antes del ermitaño no se dibujan.

### REQ-DSH-005 · Entrada al Nivel 2
- **EARS:** Cuando empieza el Nivel 2, el juego deberá mostrar "Nivel 2 — revive al ermitaño: te da el dash para cruzar el agua · C: recargar" (táctil: "… · Recargar") 3,2 s, abrir el códice `cueva` ("El claro de rocas (invento del juego)", ver 09) si aún no se vio y, 3,3 s después, si la salida sigue cerrada (en cola si hay un aviso a la vista, REQ-NIV-014), "Sin puente: cruza el agua por el estrecho con dash (Espacio o Shift)." (táctil: "Sin puente: cruza el agua por el estrecho tocando Dash.").
- **Fuente:** `loadLevel()` L1511–L1514, `NL.b2` L182; Decisión de Luis 2026-12-11, OBS-23 y PEND-13 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 2 con teclado por primera vez
  Cuando cierro el códice
  Entonces leo "Sin puente: cruza el agua por el estrecho con dash (Espacio o Shift)."
  Dado que entro al Nivel 2 por primera vez
  Cuando se abre el códice
  Entonces su título es "El claro de rocas (invento del juego)"
  ```
- **Verificación:** Automática.
- **Fidelidad:** sin cartel grande. La Page ya lo refleja (verificado): el códice `cueva` es "El claro de rocas (invento del juego)" (`CODEX` L375) y el consejo sale con `sayQ()` a los 3,3 s si la salida sigue cerrada (L1513). Decisión de Luis 2026-12-11 (OBS-23, PEND-13 cerrado): el texto es el aprobado por Luis: título "El claro de rocas (invento del juego)", texto "Invento del equipo: este rincón de rocas no sale en la leyenda de Etsa. En la selva amazónica, los claros rodeados de piedras sirven de refugio natural.", línea "En el juego: en el nivel 2, el cofre de la isla está rodeado de rocas." y pie "Creado para el juego." (tabla de códices de 09).

### REQ-DSH-006 · Salida del Nivel 2
- **EARS:** Mientras se juega el Nivel 2, cuando el ermitaño y el vencejo están revividos y la emboscada de abajo está superada, el juego deberá abrir la salida en (41, 29).
- **Fuente:** `updNew()` L1443 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví las 2 plumas
  Cuando supero la emboscada de abajo
  Entonces leo "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

## Propiedades e invariantes

- **P-DSH-01 (acotación):** el Nivel 2 tiene exactamente 14 enemigos: 7 que ya esperan y 7 de la emboscada de abajo.
- **P-DSH-02 (causalidad):** sin el ermitaño no hay forma de cruzar el agua hacia la isla, porque el agua solo se cruza con dash.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Tamaño del mapa | 56 × 32 | casillas | L147–L178 | Vigente |
| Inicio / salida | (3, 8) / (41, 29) | casilla | mapa | Vigente |
| Plumas | (22, 8) ermitaño; (43, 8) vencejo | — | mapa, STAGES L79 | Vigente |
| cantidad_enemigos.nivel2 | 14 | enemigos | L16 | Vigente |
| Grupos | claro 5; isla 2 | enemigos | L180 | Vigente |
| Emboscada de abajo | 7 enemigos; compuertas (36–38, 14), (40–42, 27) | — | L181 | Vigente |
| Pistas DASH | (25,6; 7,5) horizontal; (37; 10,7) vertical; opacidad 0,55 ± 0,45 a 5 rad/s | casillas | L183, L1448 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Aprendizaje | El dash | El jugador entiende que con el ermitaño cruza el agua | No descubre cómo cruzar |
| Legibilidad | Flechas DASH | Indican dónde está el estrecho | Confunden o tapan |
| Ritmo | Emboscada de abajo | Es el clímax del nivel | Se siente repetida |

## Checklist de fidelidad al prototipo

- [ ] Mapa del Nivel 2 idéntico.
- [ ] Mismos grupos y emboscada.
- [ ] Mismas flechas DASH y solo con el ermitaño.
- [ ] Mismos textos de entrada.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-DSH-001 | `NL.b2.map` L147–L178, `genNew()` L1292, `initNew()` L1340 | Gherkin REQ-DSH-001 | P-DSH-01 | Automática |
| REQ-DSH-002 | `NL.b2.g` L180 | Gherkin REQ-DSH-002 | P-DSH-01 | Automática |
| REQ-DSH-003 | `NL.b2.a` L181 | Gherkin REQ-DSH-003 | — | Automática |
| REQ-DSH-004 | `NL.b2.hint` L183, `drawNewG()` L1445–L1452 | Gherkin REQ-DSH-004 | — | Manual |
| REQ-DSH-005 | `loadLevel()` L1511–L1514, `NL.b2` L182; Decisión de Luis 2026-12-11, OBS-23 y PEND-13 | Gherkin REQ-DSH-005 | — | Automática |
| REQ-DSH-006 | `updNew()` L1443 | Gherkin REQ-DSH-006 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte DSH: los 6 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 2 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 6 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
