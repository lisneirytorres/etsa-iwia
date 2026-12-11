## Qué se especifica

- **Parte:** CMB · Combate y armas (cerbatana, Nanki, Tantar)
- **Alcance:** cerbatana y dardos, recarga automática (tutorial) y recarga manual (niveles y mini jefe), racha de críticos, Nanki, fórmula de daño, críticos, empuje, bloqueo y parada con el Tantar, proyectiles enemigos y daño en el tiempo, en todas las etapas.
- **Fuera de alcance:** ataques y daño contra Iwia (ver 12g), la marca de enemigo (`e.mark`), que el prototipo nunca activa (OBS-22).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `attack()` L1573–L1593, `hitE()` L1522–L1537, `hurtP()` L1555–L1564, `startRel()` L1596, `updTop()` L1719–L1807.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

## Requisitos

### REQ-CMB-001 · Disparo de dardo
- **EARS:** Mientras Etsa lleva la cerbatana y tiene dardos, cuando ataca, el juego deberá gastar 1 dardo, fijar una espera de 0,26 s y lanzar un dardo a 240 px/s desde 8 px delante de Etsa y 12 px sobre sus pies, con daño base 10, vida 0,9 s y perforación igual a la mejora "Dardo perforante".
- **Fuente:** `attack()` L1577–L1581 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 8 dardos y una sombra a 100 px
  Cuando disparo una vez
  Entonces me quedan 7 dardos y la sombra pierde 10 de vida (sin crítico)
  ```
- **Verificación:** Automática.
- **Fidelidad:** sonido: tono triangular 1400 Hz 0,05 s −700 Hz + ruido 3000 Hz 0,05 s.

### REQ-CMB-002 · Sin dardos
- **EARS:** Mientras Etsa lleva la cerbatana con 0 dardos, cuando ataca, el juego deberá no disparar, fijar una espera de 0,3 s y mostrar "sin dardos" en #c9b48c, como máximo una vez cada 1,6 s.
- **Fuente:** `attack()` L1578 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 0 dardos
  Cuando mantengo J 2 s
  Entonces veo "sin dardos" 2 veces como máximo y no sale ningún dardo
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal en minúsculas.

### REQ-CMB-003 · Recarga automática en el tutorial
- **EARS:** Mientras la etapa es el tutorial, el juego deberá sumar 1 dardo cada 0,55 s × factor de ataque (0,65 con el carpintero) hasta el máximo.
- **Fuente:** `manRel()` L871, `updTop()` L1720 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el tutorial con 0 de 8 dardos
  Cuando espero 4,4 s
  Entonces tengo 8 dardos
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-004 · Recarga manual en niveles y mini jefe
- **EARS:** Mientras la etapa es un nivel (1 a 6) o el mini jefe, el juego deberá no recargar dardos solo; y cuando el jugador pulsa C (o toca Recargar) con menos dardos que el máximo, llenar la cerbatana al instante, pintar los dardos del HUD de #ffd21a durante 0,28 s, dibujar un óvalo dorado de 10 × 16 px alrededor de Etsa, lanzar 8 partículas doradas y sonar dos tonos cuadrados (880 Hz y 1175 Hz).
- **Fuente:** `manRel()` L871, `startRel()` L1596, `updTop()` L1720, `hud()` L3710, `drawPlayerTop()` L3251 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 4 con 2 de 8 dardos
  Cuando espero 5 s
  Entonces sigo con 2
  Cuando pulso C
  Entonces tengo 8 de 8 y los dardos del HUD destellan dorados
  ```
- **Verificación:** Automática + Manual (destello).
- **Fidelidad:** decisión de diseño: recarga cuando el jugador quiera, aunque le queden dardos.

### REQ-CMB-005 · Aviso de recarga al entrar al Nivel 1
- **EARS:** Cuando empieza el Nivel 1, el juego deberá mostrar sobre el HUD "C: recargar" (táctil: "Recargar") en #ffd21a durante 4 s mientras queden dardos.
- **Fuente:** `loadLevel()` L1512, `hud()` L3714 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que acabo de entrar al Nivel 1
  Cuando miro sobre la barra de vida
  Entonces leo "C: recargar" durante 4 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** posición x = 28, y = 134 (10 px sobre el HUD).

### REQ-CMB-006 · Aviso fijo la primera vez sin dardos
- **EARS:** Mientras la etapa es un nivel o el mini jefe y el jugador aún no recargó en esa etapa, cuando los dardos llegan a 0, el juego deberá dejar fijo "C: recargar" (táctil: "Recargar") sobre el HUD, también arriba a la izquierda (x = 50, y = 4) si hay una capa abierta, y resaltar el botón Recargar en táctil, hasta que el jugador recargue.
- **Fuente:** `updTop()` L1730–L1731, `update()` L4239–L4241, `render()` L4256, `hud()` L3714 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que aún no recargué en el Nivel 2
  Cuando gasto el último dardo y se abre un códice
  Entonces "C: recargar" sigue visible aun con el códice abierto
  Cuando pulso C
  Entonces el aviso fijo desaparece
  ```
- **Verificación:** Automática.
- **Fidelidad:** decisión de diseño: que un jugador nuevo no se quede sin saber recargar.

### REQ-CMB-007 · Aviso parpadeante sin dardos
- **EARS:** Mientras la etapa es un nivel o el mini jefe, el jugador ya recargó en esa etapa y tiene 0 dardos, el juego deberá hacer parpadear "C: recargar" sobre el HUD a 3 cambios por segundo.
- **Fuente:** `hud()` L3714 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que ya recargué una vez en el Nivel 1
  Cuando vuelvo a quedarme sin dardos
  Entonces "C: recargar" aparece y desaparece cada 1/3 s
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-CMB-008 · Choque del dardo
- **EARS:** Cuando un dardo del jugador toca una casilla sólida (medida 8 px por debajo de su posición), el juego deberá destruirlo con 3 partículas; y cuando toca a un enemigo (a menos de radio + 3 px de su cuerpo, 14 px sobre los pies si es murciélago y 6 px en otro caso), dañarlo una sola vez y destruirse salvo que le quede perforación.
- **Fuente:** `updTop()` L1786–L1805 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo "Dardo perforante" 1 y dos sombras alineadas
  Cuando disparo
  Entonces el dardo daña a las dos y luego desaparece
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-009 · Golpe de Nanki
- **EARS:** Mientras Etsa lleva el Nanki, cuando ataca, el juego deberá fijar una espera de 0,42 s, mostrar un arco de golpe de 0,14 s y dañar con base fija 22 (sin ninguna mejora que la cambie) y empuje 120 a cada enemigo a menos de 26 px + su radio y dentro de ±1,05 rad de la dirección de ataque.
- **Fuente:** `attack()` L1583–L1589 (`const dmg = 22;` L1586), `drawPlayerTop()` L3249; decisión de Luis 2026-12-06 (OBS-04) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llevo el Nanki y una sombra a 20 px delante
  Cuando ataco
  Entonces la sombra pierde 22 de vida (sin crítico) y sale empujada
  Y en la lista de mejoras del juego no existe ninguna que cambie la base de 22 del Nanki
  ```
- **Verificación:** Automática.
- **Fidelidad:** arco claro de radio 22 px y ±1 rad; sonido ruido 1400 Hz 0,12 s + triángulo 300 Hz. 22 es la base (confirmado por Luis el 2026-12-06): el multiplicador general de daño (REQ-CMB-011) sigue aplicando. La Page ya lo refleja (verificado): `const dmg = 22;` (L1586) sin ninguna mejora, y `hitE()` aplica después el multiplicador general `R.dmg` (L1526).

### REQ-CMB-010 · El Nanki rompe proyectiles
- **EARS:** Cuando Etsa golpea con el Nanki, el juego deberá destruir cada proyectil enemigo a menos de 24 px del punto de ataque.
- **Fuente:** `attack()` L1590 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una espina viene hacia Etsa a 20 px
  Cuando golpeo con el Nanki
  Entonces la espina desaparece con un destello violeta
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-011 · Fórmula de daño
- **EARS:** Cuando un ataque del jugador conecta con base b, el juego deberá restar max(1, redondeo(b × multiplicador de daño × (2 + 0,1 × racha) si es crítico)) a la vida del enemigo, con probabilidad de crítico min(0,6; crítico de la partida + 0,03 × racha).
- **Fuente:** `critCh()` L858, `critMul()` L859, `hitE()` L1522–L1527 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado multiplicador 1,12 y un dardo sin crítico
  Cuando golpeo a una sombra
  Entonces pierde 11 de vida (redondeo de 11,2)
  Dado que llevo el Nanki, el multiplicador es 1,12 y no hay crítico
  Cuando golpeo a una sombra
  Entonces pierde 25 de vida (redondeo de 24,64 = 22 × 1,12)
  ```
- **Verificación:** Automática.
- **Fidelidad:** número blanco #f4ead8; crítico "N!" en #ffd21a. Confirmado por Luis el 2026-12-06: 22 es la base del Nanki (REQ-CMB-009) y esta fórmula sigue aplicando.

### REQ-CMB-012 · Efectos del golpe crítico
- **EARS:** Cuando un golpe es crítico, el juego deberá mostrar el daño seguido de "!" en #ffd21a, fijar hit-stop 0,05 s, temblor 2 y sonar un tono cuadrado de 1200 Hz de 0,08 s.
- **Fuente:** `hitE()` L1530–L1531 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que fuerzo un crítico en una prueba
  Cuando el dardo golpea
  Entonces veo "20!" amarillo y la pantalla tiembla levemente
  ```
- **Verificación:** Ambas.
- **Fidelidad:** —

### REQ-CMB-013 · Reacción del enemigo golpeado
- **EARS:** Cuando un enemigo recibe un golpe, el juego deberá dibujarlo en blanco 0,08 s, lanzar 4 partículas (#5a8a3a si es espinero, #3a2050 en otro caso), sonar un tono cuadrado de 260–340 Hz y aplicarle el empuje multiplicado por 0 (espinero), 1 (sombra, murciélago, monstruito) y reducirlo a razón de 0,002^dt.
- **Fuente:** `hitE()` L1527–L1535, `updEnt()` L1936, `drawEnt()` L3219 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a un espinero con el Nanki
  Cuando conecta
  Entonces el espinero no se mueve de su sitio
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-014 · Barra de vida del enemigo
- **EARS:** Mientras un enemigo (que no sea el Jaguar) tiene menos vida que la máxima, el juego deberá dibujar sobre él una barra de 14 × 2 px (fondo #200808, relleno #e84a4a proporcional).
- **Fuente:** `drawEnt()` L3227–L3228 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a una sombra sin matarla
  Cuando la miro
  Entonces tiene una barra roja sobre la cabeza
  ```
- **Verificación:** Manual.
- **Fidelidad:** 18 px sobre los pies (24 para murciélago).

### REQ-CMB-015 · Bloqueo cuerpo a cuerpo
- **EARS:** Mientras el Tantar está levantado, cuando un enemigo daña a Etsa desde ±1,2 rad de su frente, el juego deberá restar 12 ÷ escudo de resistencia, reducir el daño al 15 % y, si queda en menos de 3, anular el daño con 0,25 s de invulnerabilidad.
- **Fuente:** `hurtP()` L1559 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el Tantar levantado mirando a una sombra
  Cuando me toca (daño 10)
  Entonces no pierdo vida y la resistencia baja 12
  ```
- **Verificación:** Automática.
- **Fidelidad:** sonido cuadrado 320 Hz; 5 partículas color madera.

### REQ-CMB-016 · Bloqueo de proyectiles
- **EARS:** Mientras el Tantar está levantado, cuando un proyectil enemigo llega a menos de 7 px del pecho de Etsa (10 px sobre los pies) desde ±1,3 rad de su frente, el juego deberá contarlo como bloqueo, restar 8 ÷ escudo de resistencia y destruirlo.
- **Fuente:** `updTop()` L1792–L1796 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mantengo el Tantar mirando al espinero desde hace 1 s
  Cuando su espina me llega
  Entonces la espina desaparece y no pierdo vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-017 · Parada
- **EARS:** Mientras el Tantar lleva levantado menos de 0,3 s, cuando bloquea un proyectil, el juego deberá devolverlo como proyectil del jugador con velocidad invertida ×1,6, daño 20 y 1 s de vida, mostrar "¡Parada!" en #ffd21a y fijar hit-stop 0,05 s.
- **Fuente:** `updTop()` L1796 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que levanto el Tantar 0,1 s antes de que llegue la espina
  Cuando la espina me llega
  Entonces vuelve hacia el espinero y veo "¡Parada!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal.

### REQ-CMB-018 · Proyectil enemigo sin bloqueo
- **EARS:** Cuando un proyectil enemigo llega a menos de 7 px del pecho de Etsa y no es bloqueado, el juego deberá destruirlo y dañar a Etsa con el daño del proyectil.
- **Fuente:** `updTop()` L1797 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que no tengo el Tantar levantado
  Cuando me llega una espina de daño 10 fuera del tutorial
  Entonces pierdo 10 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-019 · Daño en el tiempo
- **EARS:** Mientras un enemigo está envenenado (3 s), sangrando (3 s) o quemándose (2 s), el juego deberá dañarlo cada 0,5 s: veneno 1,5 + 1,5 × nivel de veneno en #8cff5a, sangrado 4 en #ff5050 y quemadura 4 en #ffa030, y mostrar sobre su barra un cuadrito de 2 × 2 px de cada color activo.
- **Fuente:** `hitE()` L1532–L1533, `updEnt()` L1879, `dotHit()` L1538, `drawEnt()` L3229 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo "Veneno" 1
  Cuando un dardo golpea a una sombra
  Entonces durante 3 s la sombra pierde 3 de vida cada 0,5 s y veo números verdes
  ```
- **Verificación:** Automática.
- **Fidelidad:** solo se activa con mejoras elegidas (ver 13).

### REQ-CMB-020 · Aspecto de los proyectiles
- **EARS:** El juego deberá dibujar el dardo del jugador como una varilla #e8dcc0 de 7 × 1 px con punta de 2 × 2 px (#c04a3a, o #8cff5a con veneno) orientada a su dirección, y la espina enemiga como una estrella magenta #ff2ec4 con borde negro #14000c que alterna cada 1/12 s entre cruz de 9 × 3 y cuadrado de 7 × 7 con puntas, centro #ffe6f6, halo rgba(255,40,190) de radio 7 que late y estela de 2 puntos rosados detrás.
- **Fuente:** `foeShot()` L3210–L3217, `drawTop()` L3585 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que disparo un dardo
  Cuando lo miro en vuelo
  Entonces es una varilla clara con punta roja
  Y las espinas enemigas se ven como estrellas magenta con borde negro, distintas de las hojas
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page.

### REQ-CMB-022 · Racha: sumar
- **EARS:** Cuando un dardo o un golpe de Nanki del jugador acierta a un enemigo o a Iwia y la racha es menor que 10, el juego deberá sumar 1 a la racha.
- **Fuente:** `rachaUp()` L860–L861, `hitE()` L1525, `hitIw()` L1964 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo racha 0
  Cuando acierto 3 dardos seguidos sin recibir daño
  Entonces la racha es 3 y el crítico mostrado sube 9 puntos
  ```
- **Verificación:** Automática.
- **Fidelidad:** "RACHA (crítico acumulativo, invento del juego)" (L855); los golpes de las aves, el veneno, la paloma y el Soplo del Sol no suman.

### REQ-CMB-023 · Racha: avisos
- **EARS:** Cuando la racha llega a 5 o a 10, el juego deberá mostrar sobre Etsa "¡Racha x5!" o "¡Racha máxima! x3" en #ffb21a; y la primera vez de la partida que llega a 3, el aviso "¡Racha! Golpes seguidos sin recibir daño suben tu crítico" durante 3,2 s.
- **Fuente:** `rachaUp()` L862–L863 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado una partida nueva
  Cuando llego a racha 3
  Entonces leo "¡Racha! Golpes seguidos sin recibir daño suben tu crítico"
  Y al llegar a 5 veo "¡Racha x5!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-CMB-024 · Racha: perder
- **EARS:** Cuando Etsa recibe daño, el juego deberá volver la racha a 0 y, si era 3 o más, mostrar "Racha perdida" en #c9b48c sobre Etsa.
- **Fuente:** `rachaReset()` L865, `hurtP()` L1560, `sHurt()` L2079 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo racha 4
  Cuando una sombra me toca
  Entonces la racha es 0 y leo "Racha perdida"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-025 · Racha: reinicio por etapa
- **EARS:** Cuando empieza un nivel, el mini jefe o la pelea con Iwia, el juego deberá poner la racha en 0.
- **Fuente:** `loadLevel()` L1475, `startSide()` L1942 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que terminé el Nivel 1 con racha 7
  Cuando empieza el Nivel 2
  Entonces la racha es 0
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CMB-021 · Aspecto del Tantar levantado
- **EARS:** Mientras el Tantar está levantado, el juego deberá dibujar delante de Etsa un óvalo #5a3418 de 3 × 9 px girado hacia su frente con franjas alternas #b5201c y #111.
- **Fuente:** `drawPlayerTop()` L3250 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mantengo F
  Cuando miro a Etsa
  Entonces veo el escudo con franjas rojas y negras
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

## Propiedades e invariantes

- **P-CMB-01 (acotación):** 0 ≤ dardos ≤ máximo de dardos.
- **P-CMB-02 (seguridad):** en niveles y mini jefe los dardos solo aumentan por recarga manual (o por la mejora "Carcaj grande").
- **P-CMB-06 (acotación):** 0 ≤ racha ≤ 10; probabilidad de crítico ≤ 0,6 (sin contar la marca); multiplicador crítico entre 2 y 3.
- **P-CMB-03 (acotación):** todo golpe directo del jugador resta al menos 1 de vida.
- **P-CMB-04 (causalidad):** un bloqueo siempre resta resistencia.
- **P-CMB-05 (acotación):** la base de daño del Nanki es siempre 22; ninguna mejora la modifica; el multiplicador general de daño (REQ-CMB-011) sigue aplicando.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Espera cerbatana | 0,26 | s | L1579 | Vigente |
| Velocidad dardo | 240 | px/s | L1580 | Vigente |
| Daño base dardo | 10 | puntos | L1580 | Vigente |
| Vida dardo | 0,9 | s | L1580 | Vigente |
| Espera sin dardos | 0,3 | s | L1578 | Vigente |
| Intervalo aviso "sin dardos" | 1,6 | s | L1578 | Vigente |
| Recarga automática (tutorial) | 1 dardo / 0,55 × factor de ataque | s | L1720 | Vigente |
| Destello de recarga | 0,28 | s | L1596 | Vigente |
| Aviso de recarga al entrar (solo Nivel 1) | 4 | s | L1512 | Vigente |
| Parpadeo sin dardos | 3 cambios por s | Hz | L3714 | Vigente |
| Espera Nanki | 0,42 | s | L1584 | Vigente |
| Arco Nanki | 0,14 s; alcance 26 + radio; ±1,05 rad | s/px/rad | L1584, L1589 | Vigente |
| Daño base Nanki | 22 (base; el multiplicador de REQ-CMB-011 sigue aplicando) | puntos | L1586; decisión de Luis 2026-12-06 (OBS-04, confirmada) | Vigente |
| Empuje Nanki | 120 | px/s | L1589 | Vigente |
| Radio para romper proyectiles | 24 | px | L1590 | Vigente |
| Multiplicador crítico | 2 + 0,1 × racha (2 a 3) | × | L859 | Vigente |
| Probabilidad de crítico | min(0,6; crítico + 0,03 × racha) (+0,1 con marca) | — | L858, L1524 | Vigente |
| Racha máxima | 10 | golpes | L861 | Vigente |
| Avisos de racha | 5: "¡Racha x5!"; 10: "¡Racha máxima! x3"; 3 (una vez): consejo 3,2 s; perder con ≥ 3: "Racha perdida" | — | L862–L865 | Vigente |
| Destello del enemigo | 0,08 | s | L1527 | Vigente |
| Empuje por tipo | espinero 0; Emboscado de corteza 0,15; guardián 0,4; sombra, murciélago 1 | × | L1528 | Vigente |
| Freno del empuje | ×0,002^dt | — | L1936 | Vigente |
| Bloqueo cuerpo a cuerpo | ±1,2 rad; −12 ÷ escudo; daño ×0,15; < 3 = 0 con 0,25 s invulnerable | — | L1559 | Vigente |
| Bloqueo proyectil | ±1,3 rad; −8 ÷ escudo; radio 7 px | — | L1792–L1795 | Vigente |
| Ventana de parada | < 0,3 | s | L1796 | Vigente |
| Proyectil devuelto | velocidad ×1,6 invertida; daño 20; vida 1 s | — | L1796 | Vigente |
| Daño en el tiempo | cada 0,5 s; veneno 3 s (1,5 + 1,5·nivel); sangrado 3 s (4); quemadura 2 s (4) | — | L1532, L1879 | Vigente |
| Valor de escudo inicial | 1 | — | L775 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Disparar y golpear con el Nanki | Cada golpe se siente con número, destello y sonido | Golpes "de papel", sin respuesta |
| Ritmo | Recargar en el Nivel 1 | El jugador recarga sin romper el ritmo | Se queda sin dardos sin entender por qué |
| Dificultad | Parada en el tutorial | 5 de 5 probadores logran al menos un bloqueo | Alguno no logra bloquear nunca |
| Legibilidad | Saber cuántos dardos quedan | El jugador lo dice mirando el HUD | No sabe cuántos le quedan |

## Checklist de fidelidad al prototipo

- [ ] Cadencias, velocidades y daños idénticos.
- [ ] "sin dardos", "¡Parada!" y "C: recargar" literales.
- [ ] Destello dorado de recarga idéntico.
- [ ] Arco del Nanki idéntico.
- [ ] Daño base del Nanki 22 fijo, sin nankiF; el multiplicador general (REQ-CMB-011) sigue aplicando.
- [ ] Números de daño y colores de crítico/veneno idénticos.
- [ ] Aspecto de dardo, espina y Tantar idéntico.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-CMB-001 | `attack()` L1577–L1581 | Gherkin REQ-CMB-001 | P-CMB-01 | Automática |
| REQ-CMB-002 | `attack()` L1578 | Gherkin REQ-CMB-002 | P-CMB-01 | Automática |
| REQ-CMB-003 | `manRel()` L871, `updTop()` L1720 | Gherkin REQ-CMB-003 | — | Automática |
| REQ-CMB-004 | `manRel()` L871, `startRel()` L1596, `updTop()` L1720, `hud()` L3710, `drawPlayerTop()` L3251 | Gherkin REQ-CMB-004 | P-CMB-02 | Ambas |
| REQ-CMB-005 | `loadLevel()` L1512, `hud()` L3714 | Gherkin REQ-CMB-005 | — | Automática |
| REQ-CMB-006 | `updTop()` L1730–L1731, `update()` L4239–L4241, `render()` L4256, `hud()` L3714 | Gherkin REQ-CMB-006 | — | Automática |
| REQ-CMB-007 | `hud()` L3714 | Gherkin REQ-CMB-007 | — | Manual |
| REQ-CMB-008 | `updTop()` L1786–L1805 | Gherkin REQ-CMB-008 | — | Automática |
| REQ-CMB-009 | `attack()` L1583–L1589 (`const dmg = 22;` L1586), `drawPlayerTop()` L3249; decisión de Luis 2026-12-06 (OBS-04) | Gherkin REQ-CMB-009 | P-CMB-03, P-CMB-05 | Automática |
| REQ-CMB-010 | `attack()` L1590 | Gherkin REQ-CMB-010 | — | Automática |
| REQ-CMB-011 | `critCh()` L858, `critMul()` L859, `hitE()` L1522–L1527 | Gherkin REQ-CMB-011 | P-CMB-03, P-CMB-05 | Automática |
| REQ-CMB-012 | `hitE()` L1530–L1531 | Gherkin REQ-CMB-012 | — | Ambas |
| REQ-CMB-013 | `hitE()` L1527–L1535, `updEnt()` L1936, `drawEnt()` L3219 | Gherkin REQ-CMB-013 | — | Automática |
| REQ-CMB-014 | `drawEnt()` L3227–L3228 | Gherkin REQ-CMB-014 | — | Manual |
| REQ-CMB-015 | `hurtP()` L1559 | Gherkin REQ-CMB-015 | P-CMB-04 | Automática |
| REQ-CMB-016 | `updTop()` L1792–L1796 | Gherkin REQ-CMB-016 | P-CMB-04 | Automática |
| REQ-CMB-017 | `updTop()` L1796 | Gherkin REQ-CMB-017 | — | Automática |
| REQ-CMB-018 | `updTop()` L1797 | Gherkin REQ-CMB-018 | — | Automática |
| REQ-CMB-019 | `hitE()` L1532–L1533, `updEnt()` L1879, `dotHit()` L1538, `drawEnt()` L3229 | Gherkin REQ-CMB-019 | — | Automática |
| REQ-CMB-020 | `foeShot()` L3210–L3217, `drawTop()` L3585 | Gherkin REQ-CMB-020 | — | Manual |
| REQ-CMB-022 | `rachaUp()` L860–L861, `hitE()` L1525, `hitIw()` L1964 | Gherkin REQ-CMB-022 | P-CMB-06 | Automática |
| REQ-CMB-023 | `rachaUp()` L862–L863 | Gherkin REQ-CMB-023 | — | Automática |
| REQ-CMB-024 | `rachaReset()` L865, `hurtP()` L1560, `sHurt()` L2079 | Gherkin REQ-CMB-024 | P-CMB-06 | Automática |
| REQ-CMB-025 | `loadLevel()` L1475, `startSide()` L1942 | Gherkin REQ-CMB-025 | — | Automática |
| REQ-CMB-021 | `drawPlayerTop()` L3250 | Gherkin REQ-CMB-021 | — | Manual |

## Certificación del desarrollador

Definición de terminado de la parte CMB: los 25 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 6 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 25 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
