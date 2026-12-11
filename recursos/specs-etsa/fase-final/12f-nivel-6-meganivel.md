## Qué se especifica

- **Parte:** MEG · Amazonía Alta · Nivel 6 (meganivel)
- **Alcance:** mapa, subregiones, aperturas en la tierra, cartel superior, disparo de espineros entre subregiones, entrada y salida del Nivel 6.
- **Fuera de alcance:** reglas comunes (ver 12a); ambiente de polvo (REQ-DER-007); enemigos de la Alta y élites (ver 08); códice "cascada" (ver 09).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `NL.a2` L269–L322, `LCF.a2` L106, `STAGES` L84, `zoneOf()` L1291, `initNew()` L1332, `openAmb()` L1359–L1370, `nlShoot()` L1398, `nlLabel()` L1405, `loadLevel()` L1511–L1514.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Mapa de texto (copiado literalmente de `NL.a2.map`, L271; 44 × 44 casillas de 16 px; fila 0 arriba, columna 0 a la izquierda)
```text
 0 ############################################
 1 ############################################
 2 ##XX.............WWWWWWWWWW.............XX##
 3 ##XXX............~~~~.E~~~~............XXX##
 4 ##.XXX........................#.......XXX.##
 5 ##..XXX..............................XXX..##
 6 ##...XXX............................XXX...##
 7 ##....XXX..........................XXX....##
 8 ##.....XXX..............^^........XXX.....##
 9 ##......XXX.............^^.......XXX......##
10 ##.......XXX.......#............XXX.......##
11 ##........XXX..................XXX........##
12 ##.........XXX................XXX.........##
13 ##..........XXX..............XXX..........##
14 ##...........XXX........#...XXX...........##
15 ##...r^^......XXX..........XXX.r.......r..##
16 ##....^^.......XXX........XXX.............##
17 ##..............XXX......XXX..............##
18 ##...............XXX....XXX...............##
19 ##................XXX..XXX................##
20 ##........r........XXXXXX.................##
21 ##.S................XXXX............r.....##
22 ##..................XXXX..................##
23 ##.................XXXXXX.................##
24 ##................XXX..XXX.........^^.....##
25 ##...........r...XXX....XXX........^^.....##
26 ##........r.....XXX......XXX...r..........##
27 ##.............XXX........XXX.............##
28 ##............XXX..........XXX............##
29 ##...........XXX............XXX...........##
30 ##..........XXX......#.......XXX..........##
31 ##.........XXX................XXX.........##
32 ##........XXX#.................XXX........##
33 ##.......XXX........#...........XXX.......##
34 ##......XXX...^^.................XXX......##
35 ##.....XXX....^^..................XXX.....##
36 ##....XXX..................^^......XXX....##
37 ##...XXX...................^^.......XXX...##
38 ##..XXX..............................XXX..##
39 ##.XXX.....................#..........XXX.##
40 ##XXX..................................XXX##
41 ##XX....................................XX##
42 ############################################
43 ############################################
```
La columna de números de la izquierda (índice de fila) no es parte del mapa.

En la Amazonía Alta cada "#" se dibuja como árbol o roca (probabilidad 0,3, semilla 67). Los muros "X" de tierra en diagonal parten el mapa en 4 subregiones.

### Datos del nivel (copiados de `NL.a2` L317–L321, `LCF.a2` L106 y `zoneOf()` L1291)
| Dato | Valor |
|---|---|
| Nombre de etapa | Amazonía Alta · Nivel 6 (meganivel) |
| Tamaño | 44 × 44 casillas |
| Inicio (S) / salida (E) | (3, 21) / (22, 3) |
| Plumas | ninguna |
| Zona de una casilla | con dx = x − 21,5 y dy = y − 21,5: si |dx| > |dy|, oeste (0) si dx < 0 o este (2) si no; si no, sur (1) si dy > 0 o norte (3) si no |
| Subregión oeste | x 3–19, y 4–39 · zona 0 · 3 enemigos (sombra, espinero, sombra) · al despejarla abre la tierra en un círculo de radio 2,6 alrededor de (12,5; 30,5) |
| Subregión sur | x 4–39, y 24–41 · zona 1 · 3 (sombra, espinero, guardian) · abre alrededor de (30,5; 30,5) |
| Subregión este | x 24–41, y 4–39 · zona 2 · 3 (espinero, guardian, sombra) · abre alrededor de (30,5; 12,5) |
| Subregión norte | x 4–39, y 2–19 · zona 3 · 3 (guardian, espinero, sombra) · no abre nada |
| Aviso de entrada (intro) | "Nivel 6 — meganivel: despeja las 4 subregiones" |
| Consejo (teclado y táctil) | "Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan." |
| Oscuridad | 0,18 |

Origen: invento del juego (boceto de Luis del 9 de diciembre). La cascada es invento del juego (códice "cascada").

## Requisitos

### REQ-MEG-001 · Mapa del Nivel 6
- **EARS:** Cuando empieza el Nivel 6, el juego deberá construir el mapa de 44 × 44 casillas del mapa de texto de esta parte, con Etsa en (3, 21) y la salida en (22, 3), sin plumas.
- **Fuente:** `NL.a2.map` L271–L314, `genNew()` L1292 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 6
  Cuando leo el mapa del juego
  Entonces coincide con el mapa de texto (p. ej. la cascada "W" de x 17–26 en la fila 2 y el agua alrededor de la salida en la fila 3)
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa copiado literalmente arriba.

### REQ-MEG-002 · Subregiones ya pobladas
- **EARS:** Cuando empieza el Nivel 6, el juego deberá crear 3 enemigos en cada subregión, en casillas libres de su rectángulo que pertenecen a su zona y a 90 px o más de Etsa, con los tipos de la tabla en orden circular, y recordar la zona de cada uno.
- **Fuente:** `initNew()` L1332, `nlFree()` L1310 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 6
  Cuando cuento los enemigos por zona
  Entonces hay 3 en el oeste, 3 en el sur, 3 en el este y 3 en el norte
  ```
- **Verificación:** Automática.
- **Fidelidad:** con cantidad_enemigos.nivel6 = 12.

### REQ-MEG-003 · Despejar una subregión
- **EARS:** Mientras una subregión del Nivel 6 está activa, cuando mueren sus 3 enemigos, el juego deberá convertir en sendero la tierra (19) de su círculo de apertura (dentro del mapa jugable), con 5 partículas #8a6a40 por casilla y un aviso circular de 40 px, y dar la recompensa y el aviso de REQ-NIV-008.
- **Fuente:** `openAmb()` L1361–L1370, `NL.a2.a` L317–L320 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que despejé la subregión oeste
  Cuando muere su último enemigo
  Entonces se abre un hueco en el muro de tierra cerca de (12, 30) y leo "¡Subregión despejada! La tierra se abrió hacia la siguiente"
  ```
- **Verificación:** Automática.
- **Fidelidad:** orden pensado: oeste → sur → este → norte. Si sus 3 enemigos mueren antes de que Etsa entre a su zona, la subregión se da por despejada en cuanto entra.

### REQ-MEG-004 · Última subregión
- **EARS:** Mientras quedan subregiones sin despejar, cuando se despeja la última, el juego deberá mostrar "¡Despejaste las 4 subregiones! Ve a la salida", abrir la salida según REQ-NIV-012 y mostrar a continuación, cuando termine ese aviso, "¡El sendero de luz se abrió! Sigue la flecha hasta la salida".
- **Fuente:** `openAmb()` L1368–L1369, `updNew()` L1443; Decisión de Luis 2026-12-11, OBS-28 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que despejé 3 subregiones
  Cuando muere el último enemigo de la cuarta
  Entonces la salida en (22, 3) se abre, leo "¡Despejaste las 4 subregiones! Ve a la salida" y, al terminar ese aviso, leo "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado): `openAmb()` muestra "¡Despejaste las 4 subregiones! Ve a la salida" con `say()` 2,8 s (L1370) y `updNew()` abre la salida con `sayQ()` (L1443), así que el aviso del sendero de luz queda en cola y sale cuando termina el de la subregión. Decisión de Luis 2026-12-11 (OBS-28) (ver REQ-NIV-008 y REQ-NIV-012).

### REQ-MEG-005 · Cartel superior del meganivel
- **EARS:** Mientras se juega el Nivel 6 sin subregión activa y con la salida cerrada, el juego deberá mostrar en el cartel superior "Subregiones {despejadas}/4" en #f4ead8; con una subregión activa, "Subregión {n}/4 · quedan {vivos}" en #ff8a6a.
- **Fuente:** `nlLabel()` L1405–L1411 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que despejé 1 subregión y no estoy en ninguna activa
  Cuando miro arriba
  Entonces leo "Subregiones 1/4"
  ```
- **Verificación:** Automática.
- **Fidelidad:** {n} es el número de la subregión en el orden oeste 1, sur 2, este 3, norte 4. Ver también REQ-UI-009.

### REQ-MEG-006 · Disparo de espineros entre subregiones
- **EARS:** Mientras se juega el Nivel 6, cuando un espinero de una subregión va a disparar, el juego deberá permitirlo normalmente si Etsa está en su misma zona; impedirlo si Etsa está en la zona opuesta; y, si Etsa está en una zona vecina, permitirlo solo cuando hay tierra (19) en alguna de las 9 casillas alrededor de Etsa, con espinas que atraviesan la tierra.
- **Fuente:** `nlShoot()` L1398–L1404, `updEnt()` L1891–L1892, `updTop()` L1789 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la subregión sur pegado al muro de tierra del oeste
  Cuando un espinero del oeste me tiene a menos de 150 px
  Entonces me dispara y su espina cruza la tierra
  Y si me alejo del muro deja de dispararme
  ```
- **Verificación:** Automática.
- **Fidelidad:** zonas opuestas: oeste–este y sur–norte. Las espinas normales se rompen contra la tierra.

### REQ-MEG-007 · Entrada al Nivel 6
- **EARS:** Cuando empieza el Nivel 6, el juego deberá mostrar "Nivel 6 — meganivel: despeja las 4 subregiones · C: recargar" (táctil: "… · Recargar") 3,2 s, abrir el códice "cascada" si no se vio y, 3,3 s después, "Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan.".
- **Fuente:** `loadLevel()` L1511–L1514, `NL.a2` L321 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 6 por primera vez
  Cuando cierro el códice
  Entonces leo "Cada subregión despejada abre la tierra hacia la siguiente. Si te pegas al muro, los espineros vecinos te disparan."
  ```
- **Verificación:** Automática.
- **Fidelidad:** sin cartel grande.

## Propiedades e invariantes

- **P-MEG-01 (acotación):** el Nivel 6 tiene exactamente 12 enemigos, 3 por subregión, creados al inicio; no aparecen más.
- **P-MEG-02 (causalidad):** la salida del Nivel 6 solo se abre con las 4 subregiones despejadas.
- **P-MEG-03 (seguridad):** un espinero nunca dispara a Etsa cuando ella está en la zona opuesta a la suya.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Tamaño del mapa | 44 × 44 | casillas | L271–L314 | Vigente |
| Inicio / salida | (3, 21) / (22, 3) | casilla | mapa | Vigente |
| cantidad_enemigos.nivel6 | 12 (3 por subregión) | enemigos | L16, L317–L320 | Vigente |
| Aperturas | (12,5; 30,5), (30,5; 30,5), (30,5; 12,5); radio 2,6 | casillas | L317–L319 | Vigente |
| Centro para zonas | (21,5; 21,5) | casillas | L1291 | Vigente |
| Semilla / rocas | 67 / 30 % de los "#" | — | L106, L1298 | Vigente |
| Oscuridad | 0,18 | alfa | L106 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Orientación | 4 subregiones | Se entiende el orden por los huecos que se abren | El jugador se pierde |
| Tensión | Espineros vecinos | Pegarse al muro se siente arriesgado | Disparos que parecen injustos |
| Clímax | Antes de Iwia | Se siente como el último reto antes del jefe | Se siente largo y vacío |

## Checklist de fidelidad al prototipo

- [ ] Mapa del Nivel 6 idéntico (rocas con la misma semilla).
- [ ] Mismas 4 subregiones y aperturas.
- [ ] Misma regla de disparo entre zonas.
- [ ] Mismos textos.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-MEG-001 | `NL.a2.map` L271–L314, `genNew()` L1292 | Gherkin REQ-MEG-001 | P-MEG-01 | Automática |
| REQ-MEG-002 | `initNew()` L1332, `nlFree()` L1310 | Gherkin REQ-MEG-002 | P-MEG-01 | Automática |
| REQ-MEG-003 | `openAmb()` L1361–L1370, `NL.a2.a` L317–L320 | Gherkin REQ-MEG-003 | P-MEG-02 | Automática |
| REQ-MEG-004 | `openAmb()` L1368–L1369, `updNew()` L1443; Decisión de Luis 2026-12-11, OBS-28 | Gherkin REQ-MEG-004 | P-MEG-02 | Automática |
| REQ-MEG-005 | `nlLabel()` L1405–L1411 | Gherkin REQ-MEG-005 | — | Automática |
| REQ-MEG-006 | `nlShoot()` L1398–L1404, `updEnt()` L1891–L1892, `updTop()` L1789 | Gherkin REQ-MEG-006 | P-MEG-03 | Automática |
| REQ-MEG-007 | `loadLevel()` L1511–L1514, `NL.a2` L321 | Gherkin REQ-MEG-007 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte MEG: los 7 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 3 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 7 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
