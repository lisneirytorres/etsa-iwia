## Qué se especifica

- **Parte:** EMB · Amazonía Baja · Nivel 3
- **Alcance:** mapa, gran emboscada de dos oleadas, entrada y salida del Nivel 3.
- **Fuera de alcance:** reglas comunes (ver 12a); troncos bajos (REQ-JUG-021); don del carpintero (ver 07).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `NL.b3` L185–L215, `LCF.b3` L102, `STAGES` L80, `loadLevel()` L1511–L1513.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Mapa de texto (copiado literalmente de `NL.b3.map`, L187; 46 × 24 casillas de 16 px; fila 0 arriba, columna 0 a la izquierda)
```text
 0 ##############################################
 1 ##############################################
 2 ###w#....#####################################
 3 ###w#.E-.#####bbbbbbbbbbbbbbbbbbbbb###########
 4 ###w#.--.####bbbbbbbbbbbbbbbbbbbbbbb#######w##
 5 ###w#.--.###w.......................w######w##
 6 ###w#.--...-.........................######w##
 7 ###w#......-.........................######w##
 8 ###w#......-.....#...LLL.......#.....#.....w##
 9 ###w########.........................#.....w##
10 ###w########...L..................L..----..w##
11 ###w########...L........1.........L..----..w##
12 ###w########...L..................L..----..w##
13 ###w########.........................#.....w##
14 ###w########.....#.......LLL...#.....#.....w##
15 ###w########.........................#...p.w##
16 ###w########.........................#...,.w##
17 ###w########w.......................w#.....w##
18 ###w#########bbbbbbbbbbbbbbbbbbbbbbb##.,...w##
19 ###w##########bbbbbbbbbbbbbbbbbbbbb###.,S..w##
20 ###w##################################.....w##
21 ##############################################
22 ##############################################
23 ##############################################
```
La columna de números de la izquierda (índice de fila) no es parte del mapa.

### Datos del nivel (copiados de `NL.b3` L212–L214 y `LCF.b3` L102)
| Dato | Valor |
|---|---|
| Nombre de etapa | Amazonía Baja · Nivel 3 |
| Tamaño | 46 × 24 casillas |
| Inicio (S) / salida (E) | (40, 19) / (6, 3) |
| Plumas obligatorias | 1 en (24, 11): carpintero (dentro de la gran emboscada) |
| Grupos que ya esperan | ninguno |
| Emboscada "Gran emboscada" | x 13–35, y 5–17 · compuertas (37, 10)–(37, 12) y (11, 6)–(11, 8) · oleada 1 de peso 5 → 5, oleada 2 de peso 7 → 7 · tipos: sombra, murci, espinero, sombra |
| Aviso de entrada (intro) | "Nivel 3 — la gran emboscada: dos oleadas" |
| Consejo teclado / táctil | "Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con dash." / "Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con Dash." |
| Oscuridad | 0,1 |

Origen: invento del juego (boceto de Luis del 9 de diciembre). El carpintero es un ave real; su don es invento del juego (ver 07).

## Requisitos

### REQ-EMB-001 · Mapa del Nivel 3
- **EARS:** Cuando empieza el Nivel 3, el juego deberá construir el mapa de 46 × 24 casillas del mapa de texto de esta parte, con Etsa en (40, 19), la pluma en (24, 11) y la salida en (6, 3).
- **Fuente:** `NL.b3.map` L187–L210, `genNew()` L1292 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 3
  Cuando leo el mapa del juego
  Entonces coincide carácter por carácter con el mapa de texto (p. ej. los troncos bajos "L" de (21–23, 8), (15, 10–12), (34, 10–12) y (25–27, 14))
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa copiado literalmente arriba.

### REQ-EMB-002 · Gran emboscada
- **EARS:** Mientras la gran emboscada no se activó, cuando Etsa entra a x 13–35, y 5–17, el juego deberá cerrar con espinas las casillas (37, 10–12) y (11, 6–8), sacar una primera oleada de 5 enemigos (sombra, murciélago, espinero, sombra, sombra) y, al vencerla, una segunda de 7 (sombra, murciélago, espinero, sombra, sombra, murciélago, espinero), según REQ-NIV-005 a REQ-NIV-007.
- **Fuente:** `NL.b3.a` L213 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro a la gran emboscada
  Cuando venzo a los 5 primeros
  Entonces 1,2 s después leo "¡Segunda oleada! Vienen 7 más"
  Y al vencer a los 7 leo "¡Emboscada superada! Las espinas se retiran"
  ```
- **Verificación:** Automática.
- **Fidelidad:** el aviso de cierre dice "vence a los 12".

### REQ-EMB-003 · Entrada al Nivel 3
- **EARS:** Cuando empieza el Nivel 3, el juego deberá mostrar "Nivel 3 — la gran emboscada: dos oleadas · C: recargar" (táctil: "… · Recargar") 3,2 s y, 3,3 s después, "Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con dash." (táctil: "… con Dash.").
- **Fuente:** `loadLevel()` L1511–L1513, `NL.b3` L214 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 3 con teclado
  Cuando pasan 3,3 s
  Entonces leo "Revive al carpintero en plena emboscada: atacarás más rápido. Salta los troncos con dash."
  ```
- **Verificación:** Automática.
- **Fidelidad:** sin cartel grande.

### REQ-EMB-004 · Salida del Nivel 3
- **EARS:** Mientras se juega el Nivel 3, cuando el carpintero está revivido y la gran emboscada está superada, el juego deberá abrir la salida en (6, 3).
- **Fuente:** `updNew()` L1443 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví al carpintero durante la emboscada
  Cuando vence la segunda oleada
  Entonces leo "¡El sendero de luz se abrió! Sigue la flecha hasta la salida" y puedo salir por (6, 3)
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

## Propiedades e invariantes

- **P-EMB-01 (acotación):** el Nivel 3 tiene exactamente 12 enemigos, todos en la gran emboscada (5 + 7), y la segunda oleada nunca sale antes de vencer a la primera.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Tamaño del mapa | 46 × 24 | casillas | L187–L210 | Vigente |
| Inicio / salida | (40, 19) / (6, 3) | casilla | mapa | Vigente |
| Pluma | (24, 11) carpintero | — | mapa, STAGES L80 | Vigente |
| cantidad_enemigos.nivel3 | 12 | enemigos | L16 | Vigente |
| Gran emboscada | oleadas 5 y 7; compuertas (37, 10–12), (11, 6–8) | — | L213 | Vigente |
| Oscuridad | 0,1 | alfa | L102 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Tensión | Revivir en plena emboscada | Se siente arriesgado pero posible | Imposible revivir con enemigos encima |
| Movimiento | Troncos bajos | El dash los salta con naturalidad | Estorban sin sentido |

## Checklist de fidelidad al prototipo

- [ ] Mapa del Nivel 3 idéntico.
- [ ] Dos oleadas de 5 y 7.
- [ ] Mismos textos de entrada.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-EMB-001 | `NL.b3.map` L187–L210, `genNew()` L1292 | Gherkin REQ-EMB-001 | P-EMB-01 | Automática |
| REQ-EMB-002 | `NL.b3.a` L213 | Gherkin REQ-EMB-002 | P-EMB-01 | Automática |
| REQ-EMB-003 | `loadLevel()` L1511–L1513, `NL.b3` L214 | Gherkin REQ-EMB-003 | — | Automática |
| REQ-EMB-004 | `updNew()` L1443 | Gherkin REQ-EMB-004 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte EMB: los 4 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 1 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 4 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
