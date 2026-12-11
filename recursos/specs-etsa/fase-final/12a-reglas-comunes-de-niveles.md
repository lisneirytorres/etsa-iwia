## Qué se especifica

- **Parte:** NIV · Reglas comunes de los niveles 1 a 6
- **Alcance:** mapas de texto y su leyenda, reparto de cantidad_enemigos, grupos que ya esperan, emboscadas (cierre, oleadas, apertura), subregiones, derrumbes, agua, espinas del suelo, entrada a un nivel, oscuridad, dibujo de las casillas, hojas que caen, consejo del dash y salida.
- **Fuera de alcance:** lo propio de cada nivel (ver 12, 12b, 12c, 12d, 12e y 12f); plumas y dones (ver 07); enemigos (ver 08); objetos (ver 06).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `cantidad_enemigos` L16, `LCF` L99–L107, leyenda L113–L117, `NLT` L1286, `genNew()` L1292–L1303, `nlFree()` L1304, `nlSplit()` L1315, `initNew()` L1321–L1347, `closeAmb()`/`spawnWave()`/`openAmb()` L1348–L1370, `updSlide()` L1375–L1395, `updNew()` L1413–L1444, `loadLevel()` L1509–L1513, `fallP()` L3260, `paintT()` L1221.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Leyenda de los mapas de texto (copiada de L113–L115 y `NLT` L1286)
| Carácter | Casilla | Tipo interno | Sólida | Notas |
|---|---|---|---|---|
| # | árbol | 3 | Sí | en la Amazonía Alta, cada "#" se vuelve roca (4) con probabilidad 0,3 (generador con semilla) |
| T | árbol que el mini jefe puede romper | 3 | Sí | solo en el mini jefe (ver 12d) |
| r | roca | 4 | Sí | — |
| . | pasto | 0 | No | — |
| - | sendero | 1 | No | — |
| ~ | agua | 8 | No | Etsa se cae si la pisa sin dash (REQ-NIV-011) |
| = | puente | 12 | No | — |
| b | matorral | 5 | No | decorativo |
| , | flores | 7 | No | decorativo |
| p | palma de chonta | 6 | Sí | cosechable (REQ-OBJ-005) |
| o | isla | 13 | No | — |
| ^ | espinas del suelo | 20 | No | hieren (REQ-NIV-013) y frenan (REQ-JUG-020) |
| L | tronco bajo | 21 | Sí, salvo en dash | se salta con dash (REQ-JUG-021) |
| X | tierra (muro) | 19 | Sí | se abre al despejar subregiones (Nivel 6) |
| w | pared de espinas | 14 | Sí | — |
| m | barro | 10 | No | ningún mapa actual lo usa |
| W | cascada | 17 | Sí | — |
| S | inicio de Etsa | 0 | No | marca |
| 1, 2 | pluma obligatoria | 0 | No | marca (ver 07) |
| E | salida | 0 | No | marca |
| C, G, A | cofre, garza, altar | 0 | No | marcas (ver 06) |
| J, K | jaula, mini jefe | 0 | No | marcas (ver 12d) |

### Reparto de `cantidad_enemigos` (L16) por nivel (resto mayor sobre los pesos, en el orden grupos → oleadas)
| Nivel | Clave | Total | Grupos que ya esperan (peso → cantidad) | Emboscadas / oleadas (peso → cantidad) |
|---|---|---|---|---|
| Nivel 1 | nivel1 | 12 | Parte 1, camino de entrada 3 → 3; Parte 2, tras el puente 4 → 4 | Emboscada (sala cerrada) 5 → 5 |
| Nivel 2 | nivel2 | 14 | Claro de inicio 5 → 5; Isla del cofre 2 → 2 | Emboscada de abajo 7 → 7 |
| Nivel 3 | nivel3 | 12 | — | Gran emboscada: oleada 1 5 → 5, oleada 2 7 → 7 |
| Nivel 4 (mini jefe) | nivel4 | 1 | — | el Emboscado de corteza + (total − 1) = 0 escoltas sombra |
| Nivel 5 | nivel5 | 16 | Camino central entre espinas 4 → 4 | Derrumbe 1 6 → 6; Derrumbe 2 6 → 6 |
| Nivel 6 | nivel6 | 12 | — | Subregión oeste, sur, este y norte: 3 → 3 cada una (ya esperan dentro) |

Origen: niveles, emboscadas, derrumbes y subregiones son invento del juego (boceto de Luis del 9 de diciembre, comentario L112).

## Requisitos

### REQ-NIV-001 · Mapas de texto
- **EARS:** Cuando empieza un nivel del 1 al 6, el juego deberá construir el mapa casilla por casilla a partir del mapa de texto de ese nivel según la leyenda, usando la semilla del nivel para elegir qué árboles de la Amazonía Alta son rocas.
- **Fuente:** `genNew()` L1292–L1303, `NLT` L1286, `LCF` L99–L107 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el mapa de texto del Nivel 2
  Cuando empieza el nivel
  Entonces cada casilla del juego corresponde a su carácter (p. ej. "~" es agua y "C" es el cofre)
  Y al repetir el nivel el mapa sale idéntico
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapas en cada archivo de nivel (12 a 12f).

### REQ-NIV-002 · Total de enemigos por nivel
- **EARS:** Cuando empieza un nivel, el juego deberá tomar el total de enemigos de `cantidad_enemigos` (nivel1 = 12, nivel2 = 14, nivel3 = 12, nivel4 = 1, nivel5 = 16, nivel6 = 12), redondeado hacia abajo y no menor que 0, y repartirlo entre los grupos y las oleadas del nivel en proporción a sus pesos por el método del resto mayor.
- **Fuente:** `cantidad_enemigos` L16, `initNew()` L1321–L1327, `nlSplit()` L1315–L1319 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cambio nivel1 a 10 en la configuración de depuración
  Cuando empieza el Nivel 1
  Entonces los pesos 3, 4 y 5 reciben 3, 3 y 4 enemigos (resto mayor)
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver la tabla de reparto. Cambiar el total es una decisión de diseño; los valores de la tabla son los publicados.

### REQ-NIV-003 · Grupos que ya esperan
- **EARS:** Cuando empieza un nivel, el juego deberá crear los enemigos de cada grupo dentro de su rectángulo, en casillas libres (a 2 casillas o más del borde, no sólidas, sin agua, vacío, espinas del suelo, troncos ni puente y sin choque) a 90 px o más de Etsa, tomando los tipos de su lista en orden circular.
- **Fuente:** `initNew()` L1328–L1330, `nlFree()` L1304–L1314 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 1
  Cuando reviso los enemigos
  Entonces hay 3 sombras en x 11–20, y 4–12 y 4 enemigos (sombra, murciélago, sombra, sombra) en x 47–65, y 3–12
  ```
- **Verificación:** Automática.
- **Fidelidad:** si no hay casilla libre tras 120 intentos, ese enemigo no se crea.

### REQ-NIV-004 · Registro del reparto
- **EARS:** Mientras el build es de depuración, cuando empieza un nivel, el juego deberá escribir en la consola "Ok, este nivel tiene {N} enemigos, los ubico de acuerdo a esto" ("enemigo" si N = 1) y "[{nombre de etapa}] cantidad_enemigos.{clave} = {N}" seguido de una línea "- {grupo}: {n} (ya esperan en x{x0}-{x1}, y{y0}-{y1})" o "- {emboscada}[, oleada {k}]: {n} ({modo})" por grupo y oleada, en el orden del diseño; en el build de release no escribe ninguna de esas líneas.
- **Fuente:** `initNew()` L1330–L1344; Decisión de Luis 2026-12-11, PEND-12 · **Prioridad:** Baja · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Nivel 1
  Cuando miro la consola
  Entonces leo "Ok, este nivel tiene 12 enemigos, los ubico de acuerdo a esto" y "[Amazonía Baja · Nivel 1] cantidad_enemigos.nivel1 = 12"
  Dado el build de release exportado
  Cuando empieza el Nivel 1
  Entonces la consola no recibe ninguna de esas líneas
  ```
- **Verificación:** Automática.
- **Fidelidad:** modos literales: "ya esperan dentro de la subregión", "salen al entrar y cae tierra", "salen al entrar y las espinas cierran la sala"; en el mini jefe: "Emboscado de corteza (mini jefe): 1, arriba al centro de la arena". La Page ya lo refleja (verificado): las dos líneas de `console.log` están dentro de `if (DEBUG)` (L1343–L1346), y `DEBUG` solo es verdadero con `?debug=1` en la URL (L772). Decisión de Luis 2026-12-11 (PEND-12, cerrado): solo en builds de depuración, como los ganchos de prueba (REQ-TEC-027).

### REQ-NIV-005 · Emboscada: cierre
- **EARS:** Mientras una emboscada (que no es de subregión ni del mini jefe) no se activó, cuando Etsa entra a una casilla de su rectángulo, el juego deberá convertir sus compuertas en pared de espinas (14), o en tierra (19) si es un derrumbe, quitar las palmeras que queden debajo, fijar temblor 6, sonar un ruido de 300 Hz y una sierra de 110 Hz, sacar la primera oleada y mostrar "¡Emboscada! Las espinas cerraron la sala: vence a los {total}" o, si es derrumbe, "¡Derrumbe! La tierra cierra el paso: vence a la oleada", 3 s.
- **Fuente:** `updNew()` L1420–L1424, `closeAmb()` L1348–L1353 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1 antes de la sala cerrada
  Cuando entro a la casilla (23, 7)
  Entonces las casillas (21, 7–8) y (34, 7–8) se vuelven espinas y leo "¡Emboscada! Las espinas cerraron la sala: vence a los 5"
  ```
- **Verificación:** Automática.
- **Fidelidad:** {total} es la suma de todas las oleadas de esa emboscada.

### REQ-NIV-006 · Emboscada: aparición de una oleada
- **EARS:** Cuando sale una oleada de n enemigos, el juego deberá elegir para cada uno (k = 0…n−1) una casilla libre del rectángulo a 56 px o más de Etsa, dibujar ahí un aviso circular de radio 16 px que dura 0,8 + 0,22·k s y, al terminar, crear el enemigo (tipos de la lista en orden circular) con una nube #2a1040.
- **Fuente:** `spawnWave()` L1354–L1358, `updNew()` L1426–L1427 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que se cerró la sala del Nivel 1
  Cuando pasan 0,8 s
  Entonces aparece el primer enemigo donde estaba el primer aviso, y el quinto aparece a 1,68 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-NIV-007 · Emboscada: siguiente oleada
- **EARS:** Mientras una emboscada tiene oleadas pendientes, cuando todos sus enemigos murieron y no quedan avisos, el juego deberá esperar 1,2 s, sacar la siguiente oleada y mostrar "¡Segunda oleada! Vienen {n} más" 2,4 s.
- **Fuente:** `updNew()` L1429–L1430 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que vencí la primera oleada de la Gran emboscada del Nivel 3
  Cuando pasan 1,2 s
  Entonces leo "¡Segunda oleada! Vienen 7 más" y aparecen 7 avisos
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal.

### REQ-NIV-008 · Emboscada superada
- **EARS:** Mientras una emboscada está activa, cuando no le quedan oleadas, avisos ni enemigos vivos, el juego deberá devolver las casillas originales de sus compuertas, deshacer la tierra caída de su derrumbe, abrir la tierra de sus aperturas, dar 20 EXP, dejar un chontaduro 12 px a la derecha de Etsa, sonar 523 y 784 Hz, mostrar 2,8 s: "¡Emboscada superada! Las espinas se retiran" (emboscada), "¡Oleada vencida! La tierra del derrumbe se deshace" (derrumbe), "¡Subregión despejada! La tierra se abrió hacia la siguiente" (subregión) o "¡Despejaste las 4 subregiones! Ve a la salida" (última subregión), y, si en ese mismo instante se abre la salida, dejar en cola el aviso de REQ-NIV-012 para mostrarlo cuando termine este.
- **Fuente:** `openAmb()` L1359–L1370; Decisión de Luis 2026-12-11, OBS-28 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la sala cerrada del Nivel 1
  Cuando muere el último de los 5 enemigos
  Entonces las espinas desaparecen, gano 20 EXP, aparece un chontaduro a mi lado y leo "¡Emboscada superada! Las espinas se retiran"
  Dado que además era lo último que faltaba para abrir la salida
  Cuando termina de mostrarse "¡Emboscada superada! Las espinas se retiran"
  Entonces leo a continuación "¡El sendero de luz se abrió! Sigue la flecha hasta la salida"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales. La arena del mini jefe no da estas recompensas (ver 12d). La Page ya lo refleja (verificado): `openAmb()` muestra su aviso con `say()` 2,8 s (L1370) y el aviso del sendero de luz pasa por `sayQ()` (L844, L1443), que lo deja en cola mientras haya un aviso a la vista y lo muestra al terminar este (`update()` L4213). Decisión de Luis 2026-12-11 (OBS-28): primero el de la emboscada y luego el del sendero de luz, que dura lo que ya dura (3 s).

### REQ-NIV-009 · Subregión ya poblada
- **EARS:** Mientras una subregión no se activó, cuando Etsa entra a una casilla de su rectángulo que pertenece a su zona, el juego deberá activarla y mostrar "{nombre}: ¡despéjala rápido! ({enemigos vivos} enemigos)" 2,4 s.
- **Fuente:** `updNew()` L1422–L1423, `zoneOf()` L1291 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro a la subregión oeste del Nivel 6
  Cuando piso su zona
  Entonces leo "Subregión oeste: ¡despéjala rápido! (3 enemigos)"
  ```
- **Verificación:** Automática.
- **Fidelidad:** sus enemigos ya esperan dentro desde el inicio (ver 12f).

### REQ-NIV-010 · Derrumbe: tierra que cae
- **EARS:** Mientras un derrumbe está activo, el juego deberá elegir cada 1,9 s (la primera a los 1,2 s), mientras haya menos de 24 casillas caídas, un bloque de 2 × 2 casillas libre (con su borde), lejos de otros avisos (≥ 4 casillas) y a 44 px o más de Etsa; mostrar 1,1 s una sombra que crece y un cuadro naranja parpadeante; luego convertirlo en tierra (19), fijar temblor 5, sonar un golpe, y si Etsa está dentro dañarla con 12 y empujarla (a ella y a los enemigos) a la casilla libre más cercana.
- **Fuente:** `updSlide()` L1375–L1395, `pushOut()` L1371–L1374, `drawNewT()` L1472–L1476 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que se activó el Derrumbe 1 del Nivel 5
  Cuando me quedo bajo un aviso naranja 1,1 s
  Entonces cae tierra, pierdo 12 de vida y quedo fuera del bloque
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-NIV-011 · Caer al agua
- **EARS:** Mientras Etsa no está en dash, cuando sus pies están más de 0,12 s sobre agua, el juego deberá lanzar 14 partículas #a8d0e0, sonar un ruido de 800 Hz, quitarle max(5, redondeo(6 % de la vida máxima)) de vida, devolverla a la última posición segura con 1 s de invulnerabilidad y mostrar "¡El río te arrastró!" en #8ac8ff.
- **Fuente:** `updNew()` L1415–L1416, `fallP()` L3260–L3266 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 100 de vida máxima en el Nivel 2 sin dash
  Cuando camino al agua
  Entonces pierdo 6 de vida, vuelvo a la orilla y leo "¡El río te arrastró!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal (flotante). La última posición segura se guarda cuando ni su punto ni los 4 puntos a 5 px están sobre agua y no está en dash.

### REQ-NIV-012 · Salida cuando lo último es la emboscada
- **EARS:** Mientras la etapa es un nivel y la salida está cerrada, cuando todas las plumas obligatorias están revividas y todas las emboscadas superadas, el juego deberá abrir la salida y mostrar "¡El sendero de luz se abrió! Sigue la flecha hasta la salida" 3 s, después del aviso de REQ-NIV-008 si este sale en ese mismo instante.
- **Fuente:** `updNew()` L1443; Decisión de Luis 2026-12-11, OBS-28 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví las 2 plumas del Nivel 1 antes de la sala cerrada
  Cuando supero la emboscada
  Entonces leo "¡El sendero de luz se abrió! Sigue la flecha hasta la salida" y la flecha apunta a la salida
  ```
- **Verificación:** Automática.
- **Fidelidad:** en el Nivel 6 (sin plumas) la salida se abre al despejar las 4 subregiones. La Page ya lo refleja (verificado): `updNew()` abre la salida y llama a `sayQ("¡El sendero de luz se abrió! Sigue la flecha hasta la salida", 3)` (L1443); si hay un aviso a la vista (el de "emboscada superada" o "subregión despejada", L1370), queda en cola y sale cuando termine. Decisión de Luis 2026-12-11 (OBS-28).

### REQ-NIV-013 · Espinas del suelo
- **EARS:** Mientras Etsa pisa espinas del suelo sin dash ni invulnerabilidad, el juego deberá intentar dañarla con 6 y, si el daño entra, mostrar "¡Espinas!" en #ff8a6a.
- **Fuente:** `updNew()` L1417 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que camino sobre espinas del suelo en el Nivel 5
  Cuando no tengo invulnerabilidad
  Entonces pierdo 6 de vida y leo "¡Espinas!"; después de 0,7 s vuelvo a perder 6 si sigo encima
  ```
- **Verificación:** Automática.
- **Fidelidad:** con dash se cruzan sin daño.

### REQ-NIV-014 · Entrada a un nivel
- **EARS:** Cuando empieza un nivel, el juego deberá mostrar el cartel grande "AMAZONÍA BAJA" (Nivel 1) o "AMAZONÍA ALTA" (Nivel 5) 2,6 s, el aviso "{intro} · C: recargar" (táctil: "{intro} · Recargar") 3,2 s y, 3,3 s después, si se sigue en la misma etapa en la vista desde arriba, sin capa abierta y con la salida aún cerrada, el consejo del nivel (texto de teclado o táctil) con el tope de 3,2 s, pasándolo a la cola de avisos si hay un aviso a la vista (sale cuando este termine).
- **Fuente:** `loadLevel()` L1509–L1513, `say()` L841, `sayQ()` L844, cola en `update()` L4213 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empiezo el Nivel 5
  Cuando pasan 3,3 s
  Entonces vi "AMAZONÍA ALTA", luego "Nivel 5 — derrumbes y espinas · C: recargar" y ahora leo el consejo del nivel
  Dado que la salida del nivel ya está abierta a los 3,3 s
  Cuando se cumplen los 3,3 s
  Entonces el consejo del nivel no aparece
  Dado que a los 3,3 s hay otro aviso a la vista
  Cuando ese aviso termina
  Entonces leo el consejo del nivel durante 3,2 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos de cada nivel en su archivo. El código pide 5 s para el consejo; el tope de 3,2 s lo acorta (decisión OBS-06; tope confirmado por Luis el 2026-12-11, OBS-25). La Page ya refleja la cola y la salida abierta (verificado en `edits51`): el consejo se pide con `sayQ(T(LT.tk, LT.tt), 5)` dentro de un `setTimeout` de 3300 ms con la condición `!exitOpen` (L1513). El mini jefe no pasa por esta rama (su entrada es REQ-MJF-004).

### REQ-NIV-015 · Oscuridad por nivel
- **EARS:** Mientras se juega un nivel o el mini jefe con oscuridad > 0, el juego deberá cubrir la pantalla con rgba(4,6,12,{oscuridad}) y abrir huecos de luz con borde suave: radio 80 px alrededor de Etsa, 30 px por pluma pendiente, 36 px en la salida abierta y 18 px por ave acompañante.
- **Fuente:** `drawTop()` L3601–L3607, `LCF` L102–L106 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego el Nivel 6 (oscuridad 0,18)
  Cuando me alejo de las plumas y de la salida
  Entonces todo se ve algo oscuro salvo un círculo de luz alrededor de Etsa
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** oscuridad: Nivel 1 y 2: 0; Nivel 3: 0,1; mini jefe: 0,2; Nivel 5: 0,15; Nivel 6: 0,18.

### REQ-NIV-016 · Dibujo de las casillas
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar cada casilla como en `paintT()`, con la semilla del mapa: pasto de base #1f4a26/#22512a/#26582e (Alta: #1d3d33/#20443a/#244a3e) con 5 briznas; sendero #6a4a2a (Alta #5a4a3a); árbol con sombra y tronco #3e2614 bajo su copa; roca #4a4844; matorral #2f6a34 (Alta #2a5a48); palmera de chonta con tronco #6a5030; flores rojas, amarillas, rosadas o blancas; agua #2a5866 (Alta #24485a); puente #5e3c20; isla #3a6a2e (Alta #2e5a40); pared de espinas #3a2a18 con púas #5a3a1e y #8a2a3a; cascada #2a5470 con franjas #3a7090/#1f4560 y espuma #cfe8f4; tierra #6a4a2c con borde #3a2614 y luz #8a6a40; espinas del suelo #33281c (Alta #2e2a26) con 5 púas oscuras; y tronco bajo #5a3a1e en horizontal o vertical según sus vecinos; y en el minimapa, 1 píxel por casilla con el color de la tabla de valores.
- **Fuente:** `paintT()` L1221–L1254, `GRASS` L1126 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el Nivel 5
  Cuando comparo el suelo, las espinas del suelo y la tierra de un derrumbe con la Page
  Entonces los colores y dibujos coinciden y se distinguen a simple vista
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** vale también para el tutorial y el mini jefe; las copas de los árboles están en REQ-TEC-023. Los suelos de cueva y cascada de `caveFloor()`/`cascFloor()` son código sin uso (OBS-22).

### REQ-NIV-017 · Dibujo de la salida
- **EARS:** Mientras la salida está abierta (en el mini jefe, solo desde que se abre la jaula), el juego deberá dibujar en ella un óvalo rgba(255,220,120, 0,25 ± 0,1) de 14 × 7 px, un aro #ffd21a que late y "Salida" #ffd27a 20 px arriba; y cuando Etsa llega a menos de 14 px de la salida abierta, sonar 523 y 784 Hz y terminar la etapa.
- **Fuente:** `drawTop()` L3564, `updTop()` L1832; Decisión de Luis 2026-12-11, OBS-27 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que la salida del Nivel 1 está abierta
  Cuando llego a ella
  Entonces suenan dos notas y aparece el campamento
  Dado que estoy en el mini jefe y el jefe murió pero la jaula sigue cerrada
  Cuando miro la salida
  Entonces no se dibuja
  Y al abrir la jaula, la salida se dibuja
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** la Page ya lo refleja (verificado): `drawTop()` dibuja la salida solo `if (exitOpen)` (L3564) y la salida del mini jefe se activa al abrir la jaula (`exitOpen = true`, L1435), así que no se dibuja ni funciona antes. Decisión de Luis 2026-12-11 (OBS-27).

### REQ-NIV-018 · Consejo del dash
- **EARS:** Mientras Etsa tiene el ermitaño y el consejo del dash aún no salió en la partida, cuando empieza un nivel (que no es el mini jefe), el juego deberá marcarlo como mostrado y, 8,6 s después, mostrar "El ermitaño te dio el dash: Espacio o Shift para esquivar" (táctil: "El ermitaño te dio el Dash: toca Dash para esquivar", resaltando el botón Dash) con duración pedida 3,6 s.
- **Fuente:** `loadLevel()` L1514 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que conseguí el ermitaño en el Nivel 2
  Cuando empiezo el Nivel 3 y pasan 8,6 s
  Entonces leo "El ermitaño te dio el dash: Espacio o Shift para esquivar"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales. Sale una sola vez por partida. La duración se acota a 3,2 s (decisión de Luis 2026-12-11, OBS-25).

### REQ-NIV-019 · Hojas que caen en la Amazonía Baja
- **EARS:** Mientras se juega el Nivel 1, 2, 3 o el mini jefe, el juego deberá dibujar 12 hojas (#c8a040, #6aa83a o #4a8a30, con vena #2a4a1a) que bajan a 10–19 px/s con vaivén de 18 px y alternan entre posición horizontal (4 × 2 px) y vertical (2 × 4 px) según el signo de sen(2,2·t + i).
- **Fuente:** `drawAmb()` L3547 · **Prioridad:** Media · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego el Nivel 1
  Cuando miro la pantalla quieto
  Entonces veo hojitas de 3 colores cayendo y girando
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** velocidad de la hoja i: 10 + (i mód 4)·3 px/s.

## Propiedades e invariantes

- **P-NIV-01 (seguridad):** un mismo nivel genera siempre el mismo mapa.
- **P-NIV-02 (acotación):** la suma de enemigos de grupos y oleadas de un nivel es exactamente su valor de cantidad_enemigos (salvo casillas libres insuficientes); no hay aparición periódica de enemigos.
- **P-NIV-03 (causalidad):** las compuertas de una emboscada solo se abren después de vencer a todos sus enemigos de todas sus oleadas.
- **P-NIV-04 (seguridad):** Etsa nunca queda dentro del agua ni dentro de un bloque de tierra sólida.
- **P-NIV-05 (causalidad):** la salida de un nivel solo se abre con todas las plumas obligatorias revividas y todas las emboscadas superadas.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| cantidad_enemigos | nivel1 12; nivel2 14; nivel3 12; nivel4 1; nivel5 16; nivel6 12 | enemigos | L16 | Vigente |
| Distancia mínima a Etsa al crear | grupos 90; oleadas 56 | px | L1329, L1356 | Vigente |
| Aviso de aparición | radio 16; 0,8 + 0,22·k | px / s | L1356 | Vigente |
| Espera entre oleadas | 1,2 | s | L1429 | Vigente |
| Recompensa por emboscada | 20 EXP + 1 chontaduro | — | L1365 | Vigente |
| Derrumbe | cada 1,9 s (primera 1,2 s); bloque 2 × 2; máx. 24 casillas; aviso 1,1 s; daño 12; ≥ 44 px de Etsa | — | L1376–L1394 | Vigente |
| Caída al agua | tras 0,12 s; daño max(5, 6 % vida máx.); invulnerable 1 s | — | L1415, L3263–L3264 | Vigente |
| Espinas del suelo | daño 6 | puntos | L1417 | Vigente |
| Cartel grande / aviso de entrada / consejo | 2,6 / 3,2 / a los 3,3 s (tope 3,2) | s | L1510–L1513 | Vigente |
| Oscuridad | 0 / 0 / 0,1 / 0,2 / 0,15 / 0,18 (Niveles 1, 2, 3, mini jefe, 5, 6) | alfa | L102–L107 | Vigente |
| Huecos de luz | Etsa 80; pluma 30; salida 36; ave 18 | px | L3605 | Vigente |
| Rocas en la Alta | 30 % de los "#" | prob. | L1298 | Vigente |
| Colores del minimapa | tierra #8a6a40; espinas del suelo #b06a7a; tronco bajo y puente #9a6a3a; cascada #6aa8c8; pared de espinas #c04a2a; agua #3a8aaa; isla #5a9a4a; sendero #8a6a3a; árbol #0e2a14; roca #6a6a6a; palmera #a04020; resto #2a5a30 (Alta #2a4a40) | color | L1253 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Ritmo | Emboscadas | Se sienten como un reto corto con premio | Se sienten injustas o eternas |
| Legibilidad | Avisos de aparición y de derrumbe | Se ven antes de que pase algo | El daño llega sin aviso |
| Dificultad | Agua y espinas del suelo | Castigan poco y enseñan a usar el dash | Frustran |
| Feel | Entrada a cada nivel | El cartel y el consejo orientan sin tapar el juego | Se tapan o se pierden |

## Checklist de fidelidad al prototipo

- [ ] Mapas idénticos carácter por carácter.
- [ ] Mismo reparto de enemigos por grupo y oleada.
- [ ] Mismos textos de emboscada, oleada, derrumbe, subregión y salida.
- [ ] Misma caída al agua y espinas del suelo.
- [ ] Misma oscuridad por nivel.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-NIV-001 | `genNew()` L1292–L1303, `NLT` L1286, `LCF` L99–L107 | Gherkin REQ-NIV-001 | P-NIV-01 | Automática |
| REQ-NIV-002 | `cantidad_enemigos` L16, `initNew()` L1321–L1327, `nlSplit()` L1315–L1319 | Gherkin REQ-NIV-002 | P-NIV-02 | Automática |
| REQ-NIV-003 | `initNew()` L1328–L1330, `nlFree()` L1304–L1314 | Gherkin REQ-NIV-003 | — | Automática |
| REQ-NIV-004 | `initNew()` L1330–L1344; Decisión de Luis 2026-12-11, PEND-12 | Gherkin REQ-NIV-004 | — | Automática |
| REQ-NIV-005 | `updNew()` L1420–L1424, `closeAmb()` L1348–L1353 | Gherkin REQ-NIV-005 | P-NIV-03 | Automática |
| REQ-NIV-006 | `spawnWave()` L1354–L1358, `updNew()` L1426–L1427 | Gherkin REQ-NIV-006 | — | Automática |
| REQ-NIV-007 | `updNew()` L1429–L1430 | Gherkin REQ-NIV-007 | — | Automática |
| REQ-NIV-008 | `openAmb()` L1359–L1370; Decisión de Luis 2026-12-11, OBS-28 | Gherkin REQ-NIV-008 | P-NIV-03 | Automática |
| REQ-NIV-009 | `updNew()` L1422–L1423, `zoneOf()` L1291 | Gherkin REQ-NIV-009 | — | Automática |
| REQ-NIV-010 | `updSlide()` L1375–L1395, `pushOut()` L1371–L1374, `drawNewT()` L1472–L1476 | Gherkin REQ-NIV-010 | — | Automática |
| REQ-NIV-011 | `updNew()` L1415–L1416, `fallP()` L3260–L3266 | Gherkin REQ-NIV-011 | P-NIV-04 | Automática |
| REQ-NIV-012 | `updNew()` L1443; Decisión de Luis 2026-12-11, OBS-28 | Gherkin REQ-NIV-012 | P-NIV-05 | Automática |
| REQ-NIV-013 | `updNew()` L1417 | Gherkin REQ-NIV-013 | — | Automática |
| REQ-NIV-014 | `loadLevel()` L1509–L1513, `say()` L841, `sayQ()` L844, cola en `update()` L4213 | Gherkin REQ-NIV-014 | — | Automática |
| REQ-NIV-015 | `drawTop()` L3601–L3607, `LCF` L102–L106 | Gherkin REQ-NIV-015 | — | Manual |
| REQ-NIV-016 | `paintT()` L1221–L1254, `GRASS` L1126 | Gherkin REQ-NIV-016 | — | Manual |
| REQ-NIV-017 | `drawTop()` L3564, `updTop()` L1832; Decisión de Luis 2026-12-11, OBS-27 | Gherkin REQ-NIV-017 | — | Ambas |
| REQ-NIV-018 | `loadLevel()` L1514 | Gherkin REQ-NIV-018 | — | Automática |
| REQ-NIV-019 | `drawAmb()` L3547 | Gherkin REQ-NIV-019 | — | Manual |

## Certificación del desarrollador

Definición de terminado de la parte NIV: los 19 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 5 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 19 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
