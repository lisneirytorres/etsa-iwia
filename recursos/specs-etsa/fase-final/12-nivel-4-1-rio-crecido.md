## Qué se especifica

- **Parte:** RIO · Amazonía Baja · Nivel 1 (antes 4.1)
- **Alcance:** mapa, enemigos, sala cerrada, entrada y salida del Nivel 1, y el dibujo del agua.
- **Fuera de alcance:** reglas comunes de niveles (ver 12a), plumas y dones del mirlo y el guacamayo (ver 07), enemigos (ver 08), recarga manual (ver 05), campamento (ver 13).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `NL.b1` L122–L144, `LCF.b1` L100, `STAGES` L78, `genNew()` L1292, `initNew()` L1321, `loadLevel()` L1509–L1513, `drawTop()` L3429.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Mapa de texto (copiado literalmente de `NL.b1.map`, L124; 70 × 16 casillas de 16 px; fila 0 arriba, columna 0 a la izquierda)
```text
 0 ######################################################################
 1 ######################################################################
 2 #########################################~~~~#########################
 3 ##.#.#..#.###############################~~~~.............bbbbbbbbb.##
 4 ##,......#.b.~~~....b#w..........w#.....#~~~~...#.....2......,......##
 5 ##......,....~~~...b.#............#......~~~~.,.......-.............##
 6 ##...................#............#....#.~~~~.........-#..........#.##
 7 ##.----------------------------------1---====-----------------------##
 8 ##.S-------------------------------------====----------------------E##
 9 ##...................#............#......~~~~...............,.......##
10 ##.,p................#............#......~~~~....................#..##
11 ##..........~~~......#............#......~~~~...,#p#........#.......##
12 ##.#...#....~~~......#w..........w#......~~~~..............,........##
13 #########################################~~~~#########################
14 ######################################################################
15 ######################################################################
```
La columna de números de la izquierda (índice de fila) no es parte del mapa.

### Datos del nivel (copiados de `NL.b1` L141–L143 y `LCF.b1` L100)
| Dato | Valor |
|---|---|
| Nombre de etapa | Amazonía Baja · Nivel 1 |
| Tamaño | 70 × 16 casillas |
| Inicio (S) / salida (E) | (3, 8) / (67, 8) |
| Plumas obligatorias | 1 en (37, 7): mirlo; 2 en (54, 4): guacamayo |
| Grupo "Parte 1, camino de entrada" | x 11–20, y 4–12 · peso 3 → 3 enemigos · tipos: sombra |
| Grupo "Parte 2, tras el puente" | x 47–65, y 3–12 · peso 4 → 4 enemigos · tipos: sombra, murci, sombra |
| Emboscada "Emboscada (sala cerrada)" | x 23–32, y 5–11 · compuertas (21, 7)–(21, 8) y (34, 7)–(34, 8) · oleada de peso 5 → 5 · tipos: sombra, sombra, murci |
| Aviso de entrada (intro) | "Nivel 1 — revive 2 aves y cruza el río por el puente" |
| Consejo (teclado y táctil) | "Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir." |
| Oscuridad | 0 |

Origen: el nivel, su mapa, sus grupos y su emboscada son invento del juego (boceto de Luis del 9 de diciembre). Mirlo y guacamayo son aves reales de la Amazonía; sus dones son invento del juego (ver 07).

### IDs retirados de esta parte
El antiguo "4.1 Baja: Río crecido" ya no existe en el prototipo publicado: su mapa por salas (`LV.b1`), los troncos y canoas, la palanca del puente, los nombres de zona y el ambiente del río son código muerto (OBS-22). Se retiran: REQ-RIO-001 a REQ-RIO-007, REQ-RIO-010 a REQ-RIO-015, REQ-RIO-017 y P-RIO-01 a P-RIO-05. REQ-RIO-008 y REQ-RIO-009 pasan a REQ-NIV-011; REQ-RIO-018 pasa a REQ-NIV-017. Se mantienen REQ-RIO-016 y REQ-RIO-019. El archivo conserva su nombre para no romper enlaces.

## Requisitos

### REQ-RIO-016 · Entrada al Nivel 1
- **EARS:** Cuando empieza el Nivel 1, el juego deberá mostrar el cartel grande "AMAZONÍA BAJA" 2,6 s, el aviso "Nivel 1 — revive 2 aves y cruza el río por el puente · C: recargar" (táctil: "… · Recargar") 3,2 s y, 3,3 s después, si se sigue en el nivel sin capa abierta, "Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir." 3,2 s.
- **Fuente:** `loadLevel()` L1509–L1513, `NL.b1.intro/tk` L143 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 1 con teclado
  Cuando pasan 3,3 s
  Entonces vi "AMAZONÍA BAJA" y "Nivel 1 — revive 2 aves y cruza el río por el puente · C: recargar"
  Y ahora leo "Ojo: más adelante hay una emboscada. Si las espinas cierran la sala, vence a todos para salir."
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales. El código pide 5 s para el consejo pero el tope de `say()` lo deja en 3,2 s, que coincide con la decisión de Luis (OBS-06; tope confirmado por Luis el 2026-12-11, OBS-25).

### REQ-RIO-019 · Agua en movimiento
- **EARS:** Mientras una casilla de agua está en pantalla en cualquier etapa, el juego deberá dibujar sobre ella 2 trazos rgba(210,235,245,0.35) de 2 × 3 px que bajan a 34 px/s y se repiten cada 16 px.
- **Fuente:** `drawTop()` L3429 · **Prioridad:** Media · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que miro el río del Nivel 1
  Cuando pasa 1 s
  Entonces los trazos claros del agua bajaron 34 px (2 vueltas de 16 px y un poco más)
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** —

### REQ-RIO-020 · Mapa del Nivel 1
- **EARS:** Cuando empieza el Nivel 1, el juego deberá construir el mapa de 70 × 16 casillas del mapa de texto de esta parte, con Etsa en (3, 8), la pluma 1 en (37, 7), la pluma 2 en (54, 4) y la salida en (67, 8).
- **Fuente:** `NL.b1.map` L124–L139, `genNew()` L1292 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 1
  Cuando leo el mapa del juego
  Entonces coincide carácter por carácter con el mapa de texto (p. ej. el puente "=" de las filas 7–8 en x 41–44 sobre el río de x 41–44 y la sala cerrada de x 22–33)
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa copiado literalmente arriba.

### REQ-RIO-021 · Enemigos que ya esperan en el Nivel 1
- **EARS:** Cuando empieza el Nivel 1, el juego deberá crear 3 sombras en x 11–20, y 4–12 y 4 enemigos (sombra, murciélago, sombra, sombra) en x 47–65, y 3–12, según REQ-NIV-003.
- **Fuente:** `NL.b1.g` L141 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 1
  Cuando cuento los enemigos vivos
  Entonces hay 7: 3 en la parte 1 y 4 tras el puente
  ```
- **Verificación:** Automática.
- **Fidelidad:** con cantidad_enemigos.nivel1 = 12.

### REQ-RIO-022 · Sala cerrada del Nivel 1
- **EARS:** Mientras la sala cerrada no se activó, cuando Etsa entra a x 23–32, y 5–11, el juego deberá cerrar con espinas las casillas (21, 7), (21, 8), (34, 7) y (34, 8) y sacar 5 enemigos (sombra, sombra, murciélago, sombra, sombra) según REQ-NIV-005 y REQ-NIV-006.
- **Fuente:** `NL.b1.a` L142 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando entro a la sala cerrada
  Entonces leo "¡Emboscada! Las espinas cerraron la sala: vence a los 5" y salen 5 enemigos
  Y al vencerlos leo "¡Emboscada superada! Las espinas se retiran"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-RIO-023 · Salida del Nivel 1
- **EARS:** Mientras se juega el Nivel 1, cuando el mirlo y el guacamayo están revividos y la sala cerrada está superada, el juego deberá abrir la salida en (67, 8).
- **Fuente:** `updNew()` L1443, REQ-AVE-007 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que superé la sala cerrada
  Cuando revivo la última de las 2 plumas
  Entonces la salida en (67, 8) se abre y el cartel superior dice "¡A la salida!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** si la emboscada es lo último, aplica REQ-NIV-012.

## Propiedades e invariantes

- **P-RIO-06 (acotación):** el Nivel 1 tiene exactamente 12 enemigos en total: 7 que ya esperan y 5 de la sala cerrada.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Tamaño del mapa | 70 × 16 | casillas | L124–L139 | Vigente |
| Inicio / salida | (3, 8) / (67, 8) | casilla | mapa | Vigente |
| Plumas | (37, 7) mirlo; (54, 4) guacamayo | casilla / ave | mapa, STAGES L78 | Vigente |
| cantidad_enemigos.nivel1 | 12 | enemigos | L16 | Vigente |
| Grupos | x 11–20, y 4–12 → 3; x 47–65, y 3–12 → 4 | casillas / enemigos | L141 | Vigente |
| Sala cerrada | x 23–32, y 5–11; compuertas (21, 7–8), (34, 7–8); 5 enemigos | — | L142 | Vigente |
| Cartel / aviso / consejo | 2,6 / 3,2 / 3,2 (a los 3,3 s) | s | L1510–L1513 | Vigente |
| Agua: trazos | 2 por casilla; 2 × 3 px; 34 px/s; ciclo 16 px | — | L3429 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Orientación | Primer nivel después del tutorial | Se entiende que hay que revivir 2 aves y cruzar por el puente | El jugador se pierde |
| Ritmo | Parte 1 → sala cerrada → puente → parte 2 | Sube la tensión poco a poco | Se siente plano o demasiado duro |
| Legibilidad | Sala cerrada | Se entiende que hay que vencer a todos para salir | El jugador cree que está atrapado |

## Checklist de fidelidad al prototipo

- [ ] Mapa del Nivel 1 idéntico al de la Page.
- [ ] Mismos textos de entrada y consejo.
- [ ] Mismo número y tipo de enemigos en cada zona.
- [ ] Misma sala cerrada con compuertas en x 21 y x 34.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-RIO-016 | `loadLevel()` L1509–L1513, `NL.b1.intro/tk` L143 | Gherkin REQ-RIO-016 | — | Automática |
| REQ-RIO-019 | `drawTop()` L3429 | Gherkin REQ-RIO-019 | — | Manual |
| REQ-RIO-020 | `NL.b1.map` L124–L139, `genNew()` L1292 | Gherkin REQ-RIO-020 | P-RIO-06 | Automática |
| REQ-RIO-021 | `NL.b1.g` L141 | Gherkin REQ-RIO-021 | P-RIO-06 | Automática |
| REQ-RIO-022 | `NL.b1.a` L142 | Gherkin REQ-RIO-022 | — | Automática |
| REQ-RIO-023 | `updNew()` L1443, REQ-AVE-007 | Gherkin REQ-RIO-023 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte RIO: los 6 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 1 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 6 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
