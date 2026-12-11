## Qué se especifica

- **Parte:** DER · Amazonía Alta · Nivel 5
- **Alcance:** mapa, enemigos, derrumbes, entrada, salida y ambiente del Nivel 5 (el ambiente también aplica al Nivel 6).
- **Fuera de alcance:** reglas comunes (ver 12a); dones del tucán y el hoacín (ver 07); altar (ver 06); enemigos de la Alta y élites (ver 08).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `NL.a1` L243–L268, `LCF.a1` L105, `STAGES` L83, `loadLevel()` L1509–L1513, `drawAmb()` L3548.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Mapa de texto (copiado literalmente de `NL.a1.map`, L245; 66 × 18 casillas de 16 px; fila 0 arriba, columna 0 a la izquierda)
```text
 0 ##################################################################
 1 ##################################################################
 2 ##################################################################
 3 ##.......^^..#...............#...........#...............#...#..##
 4 ##.......^^..#...............#.....1..^^.#............r..#..2...##
 5 ##.......^^..#...............##.^^....^^.#...............#^^....##
 6 ##.......^^..#...............#..^^.......#.r....r........#^^....##
 7 ##.......^^..#..........r....#..^^.......#...............#..#...##
 8 ##.S-----^^-----------------------------------------------------##
 9 ##.------^^----------------------------------------------------E##
10 ##.......^^..#...............#...#..^^^..#...............#......##
11 ##.......^^..#............r..#.....#^^^..#......r........#..^^..##
12 ##...........#........r...r..#.^^........#...............#..^^..##
13 ##....#.#....#...............#.^^........#...............#.A....##
14 ##.......^^..#...............#....#......#...............#......##
15 ##################################################################
16 ##################################################################
17 ##################################################################
```
La columna de números de la izquierda (índice de fila) no es parte del mapa.

En la Amazonía Alta cada "#" de este mapa se dibuja como árbol o como roca (probabilidad 0,3 de roca, con la semilla 53 del nivel; REQ-NIV-001).

### Datos del nivel (copiados de `NL.a1` L264–L267 y `LCF.a1` L105)
| Dato | Valor |
|---|---|
| Nombre de etapa | Amazonía Alta · Nivel 5 |
| Tamaño | 66 × 18 casillas |
| Inicio (S) / salida (E) | (3, 8) / (63, 9) |
| Plumas obligatorias | 1 en (35, 4): tucán; 2 en (60, 4): hoacín |
| Marcas | altar A en (59, 13) (ver REQ-OBJ-022 y REQ-OBJ-023) |
| Grupo "Camino central entre espinas" | x 30–40, y 3–14 · peso 4 → 4 · tipos: espinero, sombra, guardian, sombra |
| Derrumbe "Derrumbe 1" | x 15–27, y 4–13 · compuertas (13, 8)–(13, 9) y (29, 8)–(29, 9) · oleada de peso 6 → 6 · tipos: sombra, espinero, murci, sombra |
| Derrumbe "Derrumbe 2" | x 43–55, y 4–13 · compuertas (41, 8)–(41, 9) y (57, 8)–(57, 9) · oleada de peso 6 → 6 · tipos: sombra, espinero, guardian, murci |
| Aviso de entrada (intro) | "Nivel 5 — derrumbes y espinas" |
| Consejo teclado / táctil | "Las espinas del suelo hieren: rodéalas o crúzalas con dash. Al vencer la oleada, se deshace la tierra del derrumbe." / "… crúzalas con Dash. …" |
| Oscuridad | 0,15 |

Origen: invento del juego (boceto de Luis del 9 de diciembre). El tucán y el hoacín son aves reales; sus dones son invento del juego (ver 07).

## Requisitos

### REQ-DER-001 · Mapa del Nivel 5
- **EARS:** Cuando empieza el Nivel 5, el juego deberá construir el mapa de 66 × 18 casillas del mapa de texto de esta parte, con Etsa en (3, 8), la pluma 1 en (35, 4), la pluma 2 en (60, 4), el altar en (59, 13) y la salida en (63, 9).
- **Fuente:** `NL.a1.map` L245–L262, `genNew()` L1292 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 5
  Cuando leo el mapa del juego
  Entonces coincide con el mapa de texto (p. ej. la franja de espinas del suelo de x 9–10 cruza el sendero en las filas 8–9) y cada "#" es árbol o roca
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa copiado literalmente arriba.

### REQ-DER-002 · Enemigos que ya esperan en el Nivel 5
- **EARS:** Cuando empieza el Nivel 5, el juego deberá crear 4 enemigos (espinero, sombra, guardián, sombra) en x 30–40, y 3–14, según REQ-NIV-003.
- **Fuente:** `NL.a1.g` L264 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 5
  Cuando cuento los enemigos vivos
  Entonces hay 4 en el camino central
  ```
- **Verificación:** Automática.
- **Fidelidad:** con cantidad_enemigos.nivel5 = 16; vida, velocidad y élites según REQ-ENE-021 y REQ-ENE-022.

### REQ-DER-003 · Derrumbe 1
- **EARS:** Mientras el Derrumbe 1 no se activó, cuando Etsa entra a x 15–27, y 4–13, el juego deberá cerrar con tierra las casillas (13, 8–9) y (29, 8–9), sacar 6 enemigos (sombra, espinero, murciélago, sombra, sombra, espinero) y hacer caer tierra según REQ-NIV-005, REQ-NIV-006 y REQ-NIV-010.
- **Fuente:** `NL.a1.a[0]` L265 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que avanzo por el sendero del Nivel 5
  Cuando entro a x 15
  Entonces leo "¡Derrumbe! La tierra cierra el paso: vence a la oleada" y empiezan a caer bloques de tierra con aviso
  Y al vencer a los 6 leo "¡Oleada vencida! La tierra del derrumbe se deshace"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-DER-004 · Derrumbe 2
- **EARS:** Mientras el Derrumbe 2 no se activó, cuando Etsa entra a x 43–55, y 4–13, el juego deberá cerrar con tierra las casillas (41, 8–9) y (57, 8–9), sacar 6 enemigos (sombra, espinero, guardián, murciélago, sombra, espinero) y hacer caer tierra según REQ-NIV-005, REQ-NIV-006 y REQ-NIV-010.
- **Fuente:** `NL.a1.a[1]` L266 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que superé el camino central
  Cuando entro a x 43
  Entonces la tierra cierra (41, 8–9) y (57, 8–9) y salen 6 enemigos
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-DER-005 · Entrada al Nivel 5
- **EARS:** Cuando empieza el Nivel 5, el juego deberá mostrar el cartel grande "AMAZONÍA ALTA" 2,6 s, "Nivel 5 — derrumbes y espinas · C: recargar" (táctil: "… · Recargar") 3,2 s y, 3,3 s después, "Las espinas del suelo hieren: rodéalas o crúzalas con dash. Al vencer la oleada, se deshace la tierra del derrumbe." (táctil: "… crúzalas con Dash. …").
- **Fuente:** `loadLevel()` L1509–L1513, `NL.a1` L267 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 5 con teclado
  Cuando pasan 3,3 s
  Entonces vi "AMAZONÍA ALTA" y ahora leo "Las espinas del suelo hieren: rodéalas o crúzalas con dash. Al vencer la oleada, se deshace la tierra del derrumbe."
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-DER-006 · Salida del Nivel 5
- **EARS:** Mientras se juega el Nivel 5, cuando el tucán y el hoacín están revividos y los 2 derrumbes están superados, el juego deberá abrir la salida en (63, 9).
- **Fuente:** `updNew()` L1443 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví las 2 plumas
  Cuando supero el último derrumbe
  Entonces leo "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
  ```
- **Verificación:** Automática.
- **Fidelidad:** si falta un derrumbe con las plumas listas, el cartel superior dice "Falta una emboscada" (REQ-UI-009).

### REQ-DER-007 · Ambiente de la Amazonía Alta
- **EARS:** Mientras se juega el Nivel 5 o el Nivel 6, el juego deberá dibujar 14 motas de polvo de 1 × 1 px rgba(200,170,120,0.45) que se desplazan despacio (6 px/s en x, vaivén de 10 px en y).
- **Fuente:** `drawAmb()` L3548 · **Prioridad:** Media · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego el Nivel 5
  Cuando miro la pantalla quieto
  Entonces veo motas de polvo claras flotando
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** en el Nivel 1, 2, 3 y el mini jefe caen hojas en su lugar (REQ-NIV-019).

## Propiedades e invariantes

- **P-DER-01 (acotación):** el Nivel 5 tiene exactamente 16 enemigos: 4 que ya esperan y 6 por cada derrumbe.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Tamaño del mapa | 66 × 18 | casillas | L245–L262 | Vigente |
| Inicio / salida | (3, 8) / (63, 9) | casilla | mapa | Vigente |
| Plumas | (35, 4) tucán; (60, 4) hoacín | — | mapa, STAGES L83 | Vigente |
| cantidad_enemigos.nivel5 | 16 | enemigos | L16 | Vigente |
| Grupo / derrumbes | 4 / 6 / 6 | enemigos | L264–L266 | Vigente |
| Semilla / rocas | 53 / 30 % de los "#" | — | L105, L1298 | Vigente |
| Oscuridad | 0,15 | alfa | L105 | Vigente |
| Polvo | 14 motas; 6 px/s | — | L3548 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Variedad | Derrumbes | Se sienten distintos de las emboscadas de espinas | Se sienten iguales |
| Legibilidad | Espinas del suelo | Se ven y se esquivan | Se pisan sin querer |
| Dificultad | Élites y guardianes | Retan sin frustrar | Muros de vida imposibles |

## Checklist de fidelidad al prototipo

- [ ] Mapa del Nivel 5 idéntico (rocas con la misma semilla).
- [ ] Mismos 2 derrumbes y grupo.
- [ ] Mismos textos y cartel grande.
- [ ] Mismo polvo de ambiente.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-DER-001 | `NL.a1.map` L245–L262, `genNew()` L1292 | Gherkin REQ-DER-001 | P-DER-01 | Automática |
| REQ-DER-002 | `NL.a1.g` L264 | Gherkin REQ-DER-002 | P-DER-01 | Automática |
| REQ-DER-003 | `NL.a1.a[0]` L265 | Gherkin REQ-DER-003 | — | Automática |
| REQ-DER-004 | `NL.a1.a[1]` L266 | Gherkin REQ-DER-004 | — | Automática |
| REQ-DER-005 | `loadLevel()` L1509–L1513, `NL.a1` L267 | Gherkin REQ-DER-005 | — | Automática |
| REQ-DER-006 | `updNew()` L1443 | Gherkin REQ-DER-006 | — | Automática |
| REQ-DER-007 | `drawAmb()` L3548 | Gherkin REQ-DER-007 | — | Manual |

## Certificación del desarrollador

Definición de terminado de la parte DER: los 7 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 1 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 7 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
