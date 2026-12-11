## Qué se especifica

- **Parte:** TUT · Tutorial: tras la paloma
- **Alcance:** mapa, 7 pasos, textos, tiempos, objetos de práctica, paloma guía, sin daño, saltar y fin del tutorial.
- **Fuera de alcance:** cinemáticas (ver 10), controles en sí (ver 03), resaltado de botones táctiles (ver 03).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `TUT`/`TUTT`/`TUTB` L432–L435, `LCF.tut` L90, `genMap()` L991–L1021, `TUT_MIN`/`TUT_MAX` L1666, `tutClear()`/`tutGo()`/`tutDone()`/`tutAh()`/`tutSkip()`/`updTut()` L1667–L1709, `loadLevel()` L1504, `hud()` L3736.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Pasos del tutorial (textos literales de `TUT` L432 y `TUTT` L434; tiempos `TUT_MIN`/`TUT_MAX` L1666; botón resaltado `TUTB` L435)
| Paso | Texto teclado | Texto táctil | Se completa cuando | Mín. (s) | Máx. (s) | Botón táctil resaltado |
|---|---|---|---|---|---|---|
| 1 | Muévete con WASD o las flechas. Camina un poco para continuar. | Muévete con el joystick (abajo a la izquierda). Camina un poco para continuar. | Etsa recorrió > 50 px | 6 | 13 | joystick |
| 2 | Apunta con el ratón y dispara a la sombra: clic izquierdo o J. | Toca Atacar para disparar a la sombra: apunta sola. | no quedan enemigos vivos | 6 | 14 | Atacar |
| 3 | Pulsa Q (o la rueda del ratón) para el Nanki y golpea a la sombra con J. | Toca Arma para cambiar al Nanki y golpea a la sombra con Atacar. | se cambió al Nanki y no quedan enemigos vivos | 6,5 | 15 | Arma |
| 4 | Mantén clic derecho o K (Tantar) y bloquea una espina. | Mantén Tantar y bloquea una espina. | se bloqueó ≥ 1 espina | 6,5 | 14 | Tantar |
| 5 | Párate sobre la pluma y mantén R para soplarla y revivir al ave. | Párate sobre la pluma y mantén Revivir para soplarla y revivir al ave. | la pluma está revivida | 6 | 14 | Revivir |
| 6 | Recoge el chontaduro y presiona Z para comerlo | Recoge el chontaduro y toca Comer | el jugador come un chontaduro con Z (táctil: botón Comer); recogerlo no basta (decisión de Luis 2026-12-06, OBS-07; ya reflejado en la Page). Si se acaba el máximo sin comer, el paso se completa igual y al entrar al Nivel 1 Etsa empieza con la vida llena (decisión de Luis 2026-12-11, PEND-10) | 6 | 13 | joystick |
| 7 | Acércate a la paloma y pulsa E para hablar. (F: abrir · G: cosechar) | Acércate a la paloma y toca Hablar. | se habla con la paloma (o se llega al máximo) | 7 | 16 | Hablar |

Origen: el tutorial completo es invento del juego (L3893: "Tantar, Nanki, dardos, chonta y tzantza: texto del equipo"). La paloma que guía es Yápankam (leyenda) antes de presentarse.

## Requisitos

### REQ-TUT-001 · Mapa del tutorial
- **EARS:** Cuando empieza el tutorial, el juego deberá crear un mapa de 26 × 11 casillas con semilla 3: borde sólido de 2 casillas, interior de pasto con flores, sin grupos de árboles ni palmeras, un sendero recto en la fila 6 de la casilla 3 a la 22 con 1 casilla despejada a cada lado, y Etsa en la casilla (3, 6).
- **Fuente:** `genMap()` L991–L1021, `LCF.tut` L90 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empiezo el tutorial
  Cuando miro el mapa
  Entonces es un claro con un sendero recto hacia la derecha y Etsa a la izquierda
  ```
- **Verificación:** Automática (casillas) + Manual.
- **Fidelidad:** mapa idéntico casilla por casilla a la Page (REQ-TEC-021).

### REQ-TUT-002 · Inicio del tutorial
- **EARS:** Cuando empieza el tutorial, el juego deberá poner el paso 1 con la cerbatana, colocar a la paloma pequeña 60 px a la derecha y 20 px arriba de Etsa y mostrar "Sigue a la paloma blanca" 2 s.
- **Fuente:** `loadLevel()` L1504 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que termina la cinemática 1
  Cuando empieza el tutorial
  Entonces leo "Sigue a la paloma blanca" y veo la paloma cerca de Etsa
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-003 · Panel del paso
- **EARS:** Mientras el tutorial tiene un paso activo, el juego deberá mostrar arriba un marco azul #2a74e8 (x 38, ancho 242) con el texto del paso en #fff6c8 cortado a 226 px (248 en táctil) o "¡Bien! Siguiente paso..." si está en espera, la línea "Paso {n}/7  ·  Tab: saltar tutorial" (táctil: "Paso {n}/7  ·  Botón: Saltar tutorial") en #9ad0ff y una barra #5ae8d0 de 1 px que se acorta según 1 − tiempo del paso / máximo del paso.
- **Fuente:** `hud()` L3736 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 2 con teclado
  Cuando miro arriba
  Entonces leo "Apunta con el ratón y dispara a la sombra: clic izquierdo o J." y "Paso 2/7  ·  Tab: saltar tutorial"
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** dos espacios a cada lado del punto medio, como en la Page.

### REQ-TUT-004 · Avance de pasos
- **EARS:** Mientras el tutorial está en un paso, el juego deberá completarlo cuando el tiempo del paso es ≥ su mínimo y se cumple su condición, o cuando el tiempo supera su máximo aunque no se cumpla.
- **Fuente:** `updTut()` L1695–L1705, `TUT_MIN`/`TUT_MAX` L1666 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 1 y caminé 60 px a los 2 s
  Cuando llega a 6 s
  Entonces el paso se completa
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-005 · Paso completado
- **EARS:** Cuando se completa un paso, el juego deberá mostrar sobre Etsa "¡Bien hecho!" #7cff7a si el tiempo del paso ≤ su máximo o "¡Sigamos!" #9ad0ff si no, sonar 660 y 990 Hz, lanzar 8 partículas #fff6c8 y esperar 1,8 s antes de preparar el paso siguiente.
- **Fuente:** `tutDone()` L1689, `updTut()` L1694 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que completo el paso 1 a los 7 s
  Cuando se completa
  Entonces leo "¡Bien hecho!" y 1,8 s después aparece la sombra del paso 2
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-006 · Paso 2: sombra de práctica
- **EARS:** Cuando empieza el paso 2, el juego deberá crear una sombra quieta de 4 de vida 70 px adelante de Etsa (o 70 px atrás si adelante pasa de la casilla 23).
- **Fuente:** `tutGo()` L1670–L1671, `tutAh()` L1690 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el paso 2
  Cuando disparo 1 dardo a la sombra
  Entonces muere
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-007 · Paso 3: cambiar al Nanki
- **EARS:** Cuando empieza el paso 3, el juego deberá crear una sombra quieta de 4 de vida 50 px adelante; y mientras dura el paso, si la sombra muere sin haber cambiado al Nanki y ya pasó el mínimo, crear otra igual y mostrar "Primero cambia al Nanki" 1,5 s.
- **Fuente:** `tutGo()` L1672, `updTut()` L1700–L1701 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 3 con la cerbatana
  Cuando mato la sombra con un dardo después de 6,5 s
  Entonces aparece otra sombra y leo "Primero cambia al Nanki"
  ```
- **Verificación:** Automática.
- **Fidelidad:** si ya tenía el Nanki al empezar el paso, cuenta como cambiado.

### REQ-TUT-008 · Paso 4: espinero de práctica
- **EARS:** Cuando empieza el paso 4, el juego deberá crear un espinero de 999 de vida 70 px adelante con enfriamiento inicial 0,5 s, y ganar el códice del Tantar.
- **Fuente:** `tutGo()` L1673 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el paso 4
  Cuando espero 1 s
  Entonces el espinero me dispara una espina
  ```
- **Verificación:** Automática.
- **Fidelidad:** el espinero dispara cada 1,4 s en el tutorial (REQ-ENE-006).

### REQ-TUT-009 · Paso 5: pluma del perico
- **EARS:** Cuando empieza el paso 5, el juego deberá colocar una pluma de perico 36 px adelante de Etsa; y si el paso llega a su máximo sin revivirla, revivirla sola.
- **Fuente:** `tutGo()` L1674, `updTut()` L1703 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el paso 5
  Cuando mantengo R sobre la pluma 1,2 s
  Entonces leo "¡Un perico vuelve a volar!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-010 · Paso 6: chontaduro
- **EARS:** Cuando empieza el paso 6, el juego deberá bajar la vida a min(vida, 70 % de la máxima redondeado), poner un chontaduro en el suelo 70 px adelante y una palmera de chonta decorativa (no cosechable) en la primera casilla de pasto libre junto a él (derecha, misma, izquierda, arriba o 2 abajo).
- **Fuente:** `tutGo()` L1675–L1686 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 100/100 al empezar el paso 6
  Cuando miro el HUD
  Entonces tengo 70/100 y hay un chontaduro adelante junto a una palmera
  ```
- **Verificación:** Automática.
- **Fidelidad:** cómo se completa el paso 6 está en REQ-TUT-016 y REQ-TUT-017.

### REQ-TUT-011 · Paso 7: hablar con la paloma
- **EARS:** Cuando empieza el paso 7, el juego deberá poner a la paloma grande en x = 352 px (casilla 22) a la altura de Etsa; y cuando el jugador habla con ella con E a menos de 26 px, o el paso llega a su máximo, completar el tutorial.
- **Fuente:** `tutGo()` L1687, `talkNpc()` L1663, `updTut()` L1705 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 7
  Cuando llego a la paloma y pulso E
  Entonces empieza la cinemática La verdad
  ```
- **Verificación:** Automática.
- **Fidelidad:** no hay diálogo con la paloma en el tutorial.

### REQ-TUT-012 · Paloma guía
- **EARS:** Mientras el paso es del 1 al 6, el juego deberá dibujar la paloma pequeña siguiendo un punto 50 px a la derecha y 22 px arriba de Etsa con suavizado 3 por segundo, oscilando 2 px; en el paso 7 dejar de dibujar la paloma pequeña y mover el punto guía (objetivo de la flecha) hacia la paloma grande.
- **Fuente:** `updTut()` L1706–L1708, `drawTop()` L3581 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que camino a la derecha en el paso 1
  Cuando miro a la paloma
  Entonces me sigue volando por delante
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-TUT-013 · Saltar el tutorial
- **EARS:** Mientras la etapa es el tutorial, cuando el jugador pulsa Tab (o el botón táctil Saltar), el juego deberá llenar la vida, quitar chontaduros del suelo y enemigos, marcar revividas las plumas, ganar los códices del Nanki y del Tantar, mostrar "Tutorial saltado" 1,5 s y completar el tutorial.
- **Fuente:** `updTop()` L1830, `tutSkip()` L1691 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 2
  Cuando pulso Tab
  Entonces empieza La verdad y en el Nivel 1 veo los códices del Nanki y del Tantar
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-014 · Fin del tutorial
- **EARS:** Cuando se completa el tutorial, el juego deberá marcar el códice del chontaduro como visto sin mostrarlo y pasar a la cinemática La verdad.
- **Fuente:** `completeStage()` L919, L928 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que recogí el chontaduro en el paso 6
  Cuando empieza el Nivel 1
  Entonces no aparece el códice "Chonta y chontaduro"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-015 · Sin chontaduros de enemigos en el tutorial
- **EARS:** Mientras la etapa es el tutorial, cuando muere un enemigo, el juego deberá no soltar chontaduro.
- **Fuente:** `killE()` L1546 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mato las sombras de práctica
  Cuando miro el suelo
  Entonces no hay chontaduros
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-TUT-016 · Paso 6: comer el chontaduro
- **EARS:** Mientras el paso 6 está activo, cuando el jugador come un chontaduro con Z (táctil: botón Comer), el juego deberá completar el paso 6 y quitar del suelo los chontaduros que no se recogieron, sin que recoger el chontaduro del suelo complete el paso.
- **Fuente:** decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1704, `eat()` L1595 (`tutAte`), `tutGo()` L1676, `TUT` L432, `TUTT` L434; decisión de Luis 2026-12-11 (PEND-10, OBS-31) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 6 con 70/100 y un chontaduro en el suelo
  Cuando solo lo recojo y no como
  Entonces el paso 6 sigue activo y mi vida sigue en 70/100
  Y el panel del paso dice "Recoge el chontaduro y presiona Z para comerlo" (táctil: "Recoge el chontaduro y toca Comer")
  Cuando, pasados los 6 s mínimos del paso, como un chontaduro con Z
  Entonces recupero 30 de vida y quedo en 100/100, aparece "¡Bien hecho!" y 1,8 s después empieza el paso 7
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado): `eat()` marca `tutAte` solo si se come en el paso 6 (L1595) y el paso se completa con `(ready && tutAte) || late` (L1704); recoger el chontaduro ya no completa el paso y `picks.length = 0` quita los que quedan en el suelo. Con 70/100 al empezar, comer cura 30 (REQ-OBJ-006) y deja la vida llena, así que no hace falta llenarla aparte. Decisión de Luis 2026-12-11 (PEND-10, cerrado): el texto del paso 6 es "Recoge el chontaduro y presiona Z para comerlo" (táctil: "Recoge el chontaduro y toca Comer"). Observación OBS-31: la decisión anterior decía "presiona R"; Luis la corrigió el 2026-12-11 a "presiona Z", porque comer es Z. El paso se completa al comer con Z (táctil: botón Comer); `TUT` L432 y `TUTT` L434 llevan esos textos literales.

### REQ-TUT-017 · Paso 6: tiempo máximo sin comer
- **EARS:** Mientras el paso 6 está activo y el jugador no comió, cuando el tiempo del paso supera su máximo (13 s), el juego deberá completar el paso 6, de modo que al entrar al Nivel 1 Etsa empiece siempre con la vida llena (100).
- **Fuente:** decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1704, `startStage()` L911; decisión de Luis 2026-12-11 (PEND-10) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 6 con 70/100 y no como
  Cuando pasan 13 s
  Entonces el paso 6 se completa
  Cuando termino el paso 7 y La verdad y entro al Nivel 1
  Entonces mi vida es 100/100
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado): si el tiempo se acaba sin comer, `updTut()` completa el paso y guarda la marca `tutFull` (L1704); `startStage()` la lee al entrar al Nivel 1 (`b1`), pone `R.hp = R.maxHp` y la borra (L911). Decisión de Luis 2026-12-11 (PEND-10, cerrado): al entrar al Nivel 1 Etsa siempre empieza con la vida llena (100). Luis no fijó la vida durante el paso 7 ni en La verdad; no se inventa.

## Propiedades e invariantes

- **P-TUT-01 (acotación):** cada paso dura entre su mínimo y su máximo más un cuadro, más 1,8 s de espera; el tutorial completo dura como máximo 99 s + 6 × 1,8 s.
- **P-TUT-02 (seguridad):** en el tutorial la vida de Etsa nunca baja por golpes (regla REQ-JUG-012).
- **P-TUT-03 (causalidad):** el paso n+1 solo empieza después de completar el paso n.
- **P-TUT-04 (causalidad):** el paso 6 solo se completa al comer un chontaduro con Z o al llegar a su tiempo máximo; recoger el chontaduro no lo completa.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Mapa | 26 × 11 casillas, semilla 3 | — | L90 | Vigente |
| Inicio Etsa | casilla (3, 6) | — | L1002 | Vigente |
| Mínimos por paso | 6; 6; 6,5; 6,5; 6; 6; 7 | s | L1666 | Vigente |
| Máximos por paso | 13; 14; 15; 14; 14; 13; 16 | s | L1666 | Vigente |
| Espera entre pasos | 1,8 | s | L1689 | Vigente |
| Distancia para paso 1 | > 50 | px | L1698 | Vigente |
| Sombra de práctica | vida 4, velocidad 0, a 70 px (paso 2) y 50 px (paso 3) | — | L1671–L1672 | Vigente |
| Espinero de práctica | vida 999, enfriamiento inicial 0,5 s, a 70 px | — | L1673 | Vigente |
| Pluma del perico | a 36 px | px | L1674 | Vigente |
| Vida al empezar paso 6 | min(vida, round(70 % máx.)) | — | L1676 | Vigente |
| Curación al comer en el paso 6 | 30 (REQ-OBJ-006); deja la vida llena si empezó en 70/100 | puntos | L1595 | Vigente |
| Vida al entrar al Nivel 1 si se acabó el tiempo del paso 6 sin comer | 100 (llena) | puntos | decisión de Luis 2026-12-11 (PEND-10); L432, L434, L911 | Vigente |
| Texto del paso 6 (teclado) | "Recoge el chontaduro y presiona Z para comerlo" | texto | decisión de Luis 2026-12-11 (PEND-10); L432, L434, L911 | Vigente |
| Texto del paso 6 (táctil) | "Recoge el chontaduro y toca Comer" | texto | decisión de Luis 2026-12-11 (PEND-10); L432, L434, L911 | Vigente |
| Chontaduro paso 6 | a 70 px | px | L1677 | Vigente |
| Paloma grande paso 7 | x = 352 px | px | L1687 | Vigente |
| Paloma guía | objetivo (+50, −22) px; suavizado 3/s | — | L1707–L1708 | Vigente |
| Aviso inicial | "Sigue a la paloma blanca" 2 s | — | L1504 | Vigente |
| Panel | x 38, ancho 242, acento #2a74e8; ancho de texto 226 (táctil 248) | px | L3736 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Ritmo | Duración total del tutorial | Cerca de 1,5 min si juego normal | Mucho más largo o se siente apurado |
| Legibilidad | Texto de cada paso | Lo leo completo antes de que avance | Avanza antes de poder leer |
| Feel | "¡Bien hecho!" entre pasos | Se siente como logro | Pasa desapercibido |
| Dificultad | Todo el tutorial | Nadie se queda trabado | Algún paso confunde |

## Checklist de fidelidad al prototipo

- [ ] Mismos 7 pasos, textos y botones resaltados.
- [ ] Mismos mínimos, máximos y espera.
- [ ] Mismas posiciones de sombras, espinero, pluma, chontaduro y paloma.
- [ ] Mismo panel y barra de tiempo.
- [ ] Mismo comportamiento de Tab.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-TUT-001 | `genMap()` L991–L1021, `LCF.tut` L90 | Gherkin REQ-TUT-001 | — | Ambas |
| REQ-TUT-002 | `loadLevel()` L1504 | Gherkin REQ-TUT-002 | — | Automática |
| REQ-TUT-003 | `hud()` L3736 | Gherkin REQ-TUT-003 | — | Ambas |
| REQ-TUT-004 | `updTut()` L1695–L1705, `TUT_MIN`/`TUT_MAX` L1666 | Gherkin REQ-TUT-004 | P-TUT-01 | Automática |
| REQ-TUT-005 | `tutDone()` L1689, `updTut()` L1694 | Gherkin REQ-TUT-005 | — | Automática |
| REQ-TUT-006 | `tutGo()` L1670–L1671, `tutAh()` L1690 | Gherkin REQ-TUT-006 | — | Automática |
| REQ-TUT-007 | `tutGo()` L1672, `updTut()` L1700–L1701 | Gherkin REQ-TUT-007 | — | Automática |
| REQ-TUT-008 | `tutGo()` L1673 | Gherkin REQ-TUT-008 | — | Automática |
| REQ-TUT-009 | `tutGo()` L1674, `updTut()` L1703 | Gherkin REQ-TUT-009 | — | Automática |
| REQ-TUT-010 | `tutGo()` L1675–L1686 | Gherkin REQ-TUT-010 | — | Automática |
| REQ-TUT-011 | `tutGo()` L1687, `talkNpc()` L1663, `updTut()` L1705 | Gherkin REQ-TUT-011 | — | Automática |
| REQ-TUT-012 | `updTut()` L1706–L1708, `drawTop()` L3581 | Gherkin REQ-TUT-012 | — | Manual |
| REQ-TUT-013 | `updTop()` L1830, `tutSkip()` L1691 | Gherkin REQ-TUT-013 | — | Automática |
| REQ-TUT-014 | `completeStage()` L919, L928 | Gherkin REQ-TUT-014 | — | Automática |
| REQ-TUT-015 | `killE()` L1546 | Gherkin REQ-TUT-015 | — | Automática |
| REQ-TUT-016 | decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1704, `eat()` L1595 (`tutAte`), `tutGo()` L1676, `TUT` L432, `TUTT` L434; decisión de Luis 2026-12-11 (PEND-10, OBS-31) | Gherkin REQ-TUT-016 | P-TUT-04 | Automática |
| REQ-TUT-017 | decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1704, `startStage()` L911; decisión de Luis 2026-12-11 (PEND-10) | Gherkin REQ-TUT-017 | P-TUT-04 | Automática |

## Certificación del desarrollador

Definición de terminado de la parte TUT: los 17 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 4 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 17 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
