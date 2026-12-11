## Qué se especifica

- **Parte:** JUG · Jugador (Etsa)
- **Alcance:** estado inicial, movimiento, colisión, orientación, animación, daño, invulnerabilidad, derrota, reintento, resistencia, curación y reloj de partida, en todas las etapas.
- **Fuera de alcance:** salto y física lateral de la pelea con Iwia (ver 12g); daño de las espinas del suelo (ver REQ-NIV-013 en 12a).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `newRun()` L775, `updTop()` L1711–L1781, `hurtP()` L1555, `drawPlayerTop()` L3238–L3252.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

## Requisitos

### REQ-JUG-001 · Valores iniciales de una partida nueva
- **EARS:** Cuando el jugador elige "Jugar", el juego deberá iniciar la partida con nivel 1, 0 EXP, vida 100/100, 0 chontaduros, 8 dardos máximos, 8 % de golpe crítico, multiplicador de daño 1, sin aves, sin amuleto y 0 llamadas a Yápankam.
- **Fuente:** `newRun()` L775, `update()` L4221 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el título
  Cuando elijo "Jugar" y llego al tutorial
  Entonces el HUD muestra 100/100, 8 dardos y "Nv 1"
  ```
- **Verificación:** Automática.
- **Fidelidad:** HUD inicial idéntico.

### REQ-JUG-002 · Velocidad base
- **EARS:** Mientras Etsa camina sin modificadores, el juego deberá moverla a 72 px/s.
- **Fuente:** `updTop()` L1771 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está en terreno libre sin aves
  Cuando camino 2 s en línea recta
  Entonces recorre 144 px ± 2 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** misma velocidad que la Page.

### REQ-JUG-003 · Velocidad con el Tantar
- **EARS:** Mientras el Tantar está levantado, el juego deberá multiplicar la velocidad de Etsa por 0,5.
- **Fuente:** `updTop()` L1771 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mantengo F
  Cuando camino 2 s
  Entonces Etsa recorre 72 px ± 2 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-JUG-004 · Sin moverse al soplar
- **EARS:** Mientras Etsa sopla una pluma, el juego deberá mantener su velocidad en 0 aunque el jugador pulse dirección.
- **Fuente:** `updTop()` L1772 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mantengo E sobre una pluma
  Cuando además pulso D
  Entonces Etsa no se mueve
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-JUG-005 · Colisión con el mapa
- **EARS:** El juego deberá impedir que el cuadrado de 4 px de radio alrededor de los pies de Etsa entre en casillas sólidas (árbol, roca, palmera, espinas de Iwia, ojo de piedra, cascada, tierra y, salvo durante el dash, tronco bajo) o fuera del mapa, resolviendo cada eje por separado para que Etsa se deslice por las paredes.
- **Fuente:** `solidT` L985, `boxHit()` L989, `moveC()` L990, `updTop()` L1776 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa camina en diagonal contra un muro horizontal
  Cuando mantengo la diagonal
  Entonces Etsa se desliza a lo largo del muro sin atravesarlo
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismas casillas sólidas: tipos 3, 4, 6, 14, 15, 17, 19 y 21 (el 21 no frena durante el dash, ver REQ-JUG-021).

### REQ-JUG-006 · Orientación
- **EARS:** Mientras no se usa el mouse, cuando el jugador se mueve, el juego deberá orientar a Etsa en la dirección del movimiento y mantener la última orientación al detenerse.
- **Fuente:** `updTop()` L1717–L1718 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que camino hacia la izquierda y suelto la tecla
  Cuando miro a Etsa
  Entonces sigue mirando a la izquierda
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-JUG-007 · Animación de Etsa
- **EARS:** Mientras está la vista desde arriba, el juego deberá usar el cuadro de perfil (volteado si mira a la izquierda) cuando |dir x| ≥ 0,8·|dir y| y el de frente en otro caso; caminando, los cuadros 1–4 (perfil) o 5–8 (frente) a 8 cuadros por segundo; quieta, el cuadro 0 (perfil) o 5 (frente) con un vaivén de 1 px a 2 Hz.
- **Fuente:** `etsaFrame()` L3233–L3237, `drawPlayerTop()` L3242–L3244 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa camina hacia abajo
  Cuando grabo 1 s
  Entonces se ven los cuadros 5, 6, 7, 8 repetidos 2 veces
  ```
- **Verificación:** Ambas.
- **Fidelidad:** misma animación que la Page.

### REQ-JUG-008 · Dibujo del arma en mano
- **EARS:** Mientras Etsa lleva la cerbatana y usa un cuadro de frente, el juego deberá dibujar la cerbatana como una línea #563822 de 14 px desde 18 px sobre los pies en la dirección de puntería; mientras lleva el Nanki, dibujar la lanza (asta #7a4a24 de 18 px, punta #d8d0c0, plumas #e8262b y #2a74e8) girada hacia la puntería y adelantada 8 px durante el golpe.
- **Fuente:** `drawPlayerTop()` L3245–L3247 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cambio al Nanki
  Cuando miro a Etsa
  Entonces la lanza con plumas roja y azul apunta hacia donde ataco
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page.

### REQ-JUG-009 · Collar del amuleto
- **EARS:** Mientras Etsa tiene el amuleto, el juego deberá dibujar sobre ella el collar con el colgante dorado según su orientación (perfil, frente o espalda).
- **Fuente:** `drawWornCollar()` L616–L622, `drawEtsaCollar()` L594–L615, `etsaAmuLocal()` L558–L564 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1 con el amuleto
  Cuando Etsa mira de frente
  Entonces se ve el cordón en V y el colgante dorado en el pecho
  ```
- **Verificación:** Manual.
- **Fidelidad:** collar publicado en la última versión de la Page.

### REQ-JUG-010 · Recibir daño
- **EARS:** Cuando Etsa recibe daño d sin protección, el juego deberá restar d a la vida, darle 0,7 s de invulnerabilidad, fijar temblor 4, un destello rojo de pantalla de 0,25 s, mostrar "-d" en #ff5a4a, sonar un tono de sierra de 150 Hz de 0,18 s y cortar el soplido (la racha vuelve a 0: ver REQ-CMB-024).
- **Fuente:** `hurtP()` L1555–L1564, `drawTop()` L3611 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 100 de vida en el Nivel 1
  Cuando una sombra me toca
  Entonces la vida baja a 90 y veo "-10" rojo sobre Etsa
  Y durante 0,7 s otro toque no me quita vida
  ```
- **Verificación:** Automática (vida, invulnerabilidad) + Manual (efectos).
- **Fidelidad:** —

### REQ-JUG-011 · Invulnerabilidad
- **EARS:** Mientras Etsa es invulnerable o está en dash, el juego deberá ignorar todo daño.
- **Fuente:** `hurtP()` L1556 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que acabo de recibir daño
  Cuando otro enemigo me toca 0,3 s después
  Entonces mi vida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-JUG-012 · Sin daño en el tutorial
- **EARS:** Mientras la etapa es el tutorial, cuando algo daña a Etsa, el juego deberá no restar vida, darle 0,7 s de invulnerabilidad, mostrar "¡Cuidado!" en #ffd21a y sonar un tono cuadrado de 220 Hz de 0,08 s.
- **Fuente:** `hurtP()` L1557 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 4 del tutorial
  Cuando una espina me alcanza
  Entonces veo "¡Cuidado!" y mi vida no baja
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal.

### REQ-JUG-013 · Derrota
- **EARS:** Cuando la vida de Etsa llega a 0 o menos, el juego deberá fijarla en 0, abrir la pantalla "ETSA CAYÓ" y sonar un tono de sierra de 110 Hz de 1 s que baja 60 Hz.
- **Fuente:** `hurtP()` L1562, `drawOverlays()` L4154–L4155 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 5 de vida
  Cuando una sombra me quita 10
  Entonces el HUD muestra 0/100 y aparece "ETSA CAYÓ"
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver 09 para la pantalla.

### REQ-JUG-014 · Reintento desde el inicio de la etapa
- **EARS:** Cuando el jugador reintenta tras caer o elige "Reiniciar" en la pausa, el juego deberá restaurar el estado de la partida guardado al empezar la etapa actual y volver a empezar esa etapa.
- **Fuente:** `goStage()` L907, `restartStage()` L916, `updOverlay()` L4169, L4184 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entré al Nivel 1 con 0 chontaduros y recogí 2
  Cuando caigo y pulso Enter
  Entonces el Nivel 1 empieza de nuevo y tengo 0 chontaduros
  ```
- **Verificación:** Automática.
- **Fidelidad:** "reintentar desde el inicio de esta etapa".

### REQ-JUG-015 · Resistencia del Tantar
- **EARS:** Mientras el Tantar está levantado, el juego deberá restar 10/s de resistencia (dividido por el valor de escudo); con el Tantar bajado, sumar 28/s hasta 100; y bajar el Tantar si la resistencia es ≤ 4.
- **Fuente:** `updTop()` L1721–L1723 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo resistencia 100
  Cuando mantengo F 5 s
  Entonces la resistencia es 50
  Cuando suelto F 2 s
  Entonces la resistencia es 100
  ```
- **Verificación:** Automática.
- **Fidelidad:** ranura "F" del HUD se oscurece en proporción.

### REQ-JUG-016 · Curación
- **EARS:** Cuando Etsa se cura n puntos, el juego deberá sumar min(n, vida máxima − vida), mostrar "+n" en #7cff7a si sumó algo y lanzar 10 partículas verdes.
- **Fuente:** `heal()` L1594 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 95/100
  Cuando me curo 30
  Entonces quedo en 100/100 y veo "+5"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-JUG-017 · Sombra bajo Etsa
- **EARS:** El juego deberá dibujar bajo los pies de Etsa una elipse negra al 35 % de 6 × 2 px.
- **Fuente:** `drawPlayerTop()` L3240 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está en el mapa
  Cuando miro sus pies
  Entonces hay una sombra ovalada
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-JUG-018 · Tiempo de partida
- **EARS:** Mientras está la vista desde arriba sin capa abierta, una cinemática o el campamento, el juego deberá sumar el tiempo real al reloj de la partida; en el título, menús, pausa, códice, subida de nivel, diálogo o derrota no sumarlo.
- **Fuente:** `updTop()` L1712, `updCine()` L4041, `updCamp()` L4101, `update()` L4242 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el reloj marca 1:00 en el Nivel 1
  Cuando abro la pausa 30 s y la cierro
  Entonces el reloj sigue en 1:00
  ```
- **Verificación:** Automática.
- **Fidelidad:** reloj arriba a la derecha con formato m:ss.

### REQ-JUG-019 · Dash
- **EARS:** Mientras Etsa tiene al ermitaño y no está soplando, cuando el jugador pulsa Espacio o Shift en la vista desde arriba y la espera del dash es 0, el juego deberá lanzar a Etsa 0,16 s a 250 px/s en la dirección de movimiento (o hacia donde mira si está quieta), darle al menos 0,2 s de invulnerabilidad, fijar la espera en 0,85 × multiplicador de dash × 0,7 s, dejar una estela verde #2fd39a y sonar un seno de 900 Hz y un ruido de 2000 Hz.
- **Fuente:** `updTop()` L1726, L1773 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo al ermitaño y Etsa está quieta mirando a la derecha
  Cuando pulso Espacio
  Entonces Etsa avanza 40 px a la derecha en 0,16 s con una estela verde
  Y si pulso Espacio otra vez antes de 0,595 s no pasa nada
  ```
- **Verificación:** Automática.
- **Fidelidad:** el ermitaño da el dash en cuanto revive en el Nivel 2 (ver REQ-AVE-021).

### REQ-JUG-020 · Velocidad sobre espinas del suelo
- **EARS:** Mientras Etsa pisa una casilla de espinas del suelo (tipo 20), el juego deberá multiplicar su velocidad por 0,75.
- **Fuente:** `updTop()` L1771 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa camina sin aves sobre las espinas del Nivel 5
  Cuando camino 1 s en línea recta
  Entonces recorre 54 px ± 2 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** el daño de las espinas está en REQ-NIV-013.

### REQ-JUG-021 · Pasar troncos bajos con dash
- **EARS:** Mientras Etsa está en dash, el juego deberá tratar los troncos bajos (casilla 21) como no sólidos y, si el dash termina con Etsa dentro de un tronco, alargarlo 0,03 s hasta que salga.
- **Fuente:** `updTop()` L1776–L1777, `solidT` L986 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy frente a un tronco bajo del Nivel 3
  Cuando hago dash hacia él
  Entonces Etsa lo atraviesa y no queda atrapada dentro
  ```
- **Verificación:** Automática.
- **Fidelidad:** "L tronco bajo (se salta con dash)" (L114).

## Propiedades e invariantes

- **P-JUG-01 (acotación):** 0 ≤ vida ≤ vida máxima en todo momento.
- **P-JUG-02 (seguridad):** los pies de Etsa nunca están dentro de una casilla sólida.
- **P-JUG-03 (seguridad):** entre dos pérdidas de vida por daño pasan al menos 0,7 s (salvo la caída al río, que fuerza el daño).
- **P-JUG-04 (seguridad):** en el tutorial la vida nunca baja por daño.
- **P-JUG-05 (causalidad):** tras reintentar, el estado de la partida es igual al guardado al entrar a la etapa.
- **P-JUG-06 (acotación):** 0 ≤ resistencia ≤ 100.
- **P-JUG-07 (acotación):** el reloj de partida nunca disminuye.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Vida inicial / máxima | 100 / 100 | puntos | L775 | Vigente |
| Nivel inicial / EXP | 1 / 0 | — | L775 | Vigente |
| Dardos máximos iniciales | 8 | dardos | L775 | Vigente |
| Crítico base | 0,08 | prob. | L775 | Vigente |
| Velocidad base | 72 | px/s | L1771 | Vigente |
| Multiplicador con Tantar | 0,5 | × | L1771 | Vigente |
| Radio de colisión | 4 | px | L1776 | Vigente |
| Casillas sólidas | 3 árbol, 4 roca, 6 palmera, 14 espinas de Iwia, 15 ojo de piedra, 17 cascada, 19 tierra, 21 tronco bajo (no sólido durante el dash) | tipo | L985–L986 | Vigente |
| Dash: duración / velocidad / espera | 0,16 / 250 / 0,85 × multiplicador de dash × 0,7 | s / px/s / s | L1726, L1773 | Vigente |
| Invulnerabilidad del dash | ≥ 0,2 | s | L1726 | Vigente |
| Velocidad sobre espinas del suelo | × 0,75 | factor | L1771 | Vigente |
| Invulnerabilidad tras daño | 0,7 | s | L1560 | Vigente |
| Temblor por daño | 4 | px | L1560 | Vigente |
| Destello rojo de pantalla | 0,25 s; opacidad = 0,5·restante | s | L1560, L3611 | Vigente |
| Resistencia máx. / gasto / recarga | 100 / 10 por s ÷ escudo / 28 por s | puntos | L1723 | Vigente |
| Umbral para levantar el Tantar | > 4 | puntos | L1721 | Vigente |
| Animación caminar | 8 | cuadros/s | L3235 | Vigente |
| Vaivén quieta | 1 px a 2 Hz | — | L3243 | Vigente |
| Umbral de perfil | |x| ≥ 0,8·|y| | — | L3234 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Caminar y girar | Etsa se siente ágil y precisa | Se siente resbalosa o rígida |
| Ritmo | Recuperar resistencia | Tras bloquear se puede volver a bloquear pronto | El Tantar queda inútil mucho rato |
| Dificultad | Daño recibido en el Nivel 1 | Un principiante pierde menos de la mitad de la vida por intento | Pierde toda la vida antes de la primera pluma |
| Legibilidad | Saber cuándo se recibe daño | El jugador nota cada golpe por el destello y el número | No nota que le pegan |

## Checklist de fidelidad al prototipo

- [ ] Velocidad, colisión y deslizamiento idénticos.
- [ ] Cuadros y ritmo de animación idénticos.
- [ ] Arma en mano y collar idénticos.
- [ ] Destello, parpadeo y "-d" idénticos.
- [ ] "¡Cuidado!" en el tutorial.
- [ ] "ETSA CAYÓ" y reintento desde el inicio de la etapa.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-JUG-001 | `newRun()` L775, `update()` L4221 | Gherkin REQ-JUG-001 | P-JUG-01 | Automática |
| REQ-JUG-002 | `updTop()` L1771 | Gherkin REQ-JUG-002 | — | Automática |
| REQ-JUG-003 | `updTop()` L1771 | Gherkin REQ-JUG-003 | — | Automática |
| REQ-JUG-004 | `updTop()` L1772 | Gherkin REQ-JUG-004 | — | Automática |
| REQ-JUG-005 | `solidT` L985, `boxHit()` L989, `moveC()` L990, `updTop()` L1776 | Gherkin REQ-JUG-005 | P-JUG-02 | Automática |
| REQ-JUG-006 | `updTop()` L1717–L1718 | Gherkin REQ-JUG-006 | — | Automática |
| REQ-JUG-007 | `etsaFrame()` L3233–L3237, `drawPlayerTop()` L3242–L3244 | Gherkin REQ-JUG-007 | — | Ambas |
| REQ-JUG-008 | `drawPlayerTop()` L3245–L3247 | Gherkin REQ-JUG-008 | — | Manual |
| REQ-JUG-009 | `drawWornCollar()` L616–L622, `drawEtsaCollar()` L594–L615, `etsaAmuLocal()` L558–L564 | Gherkin REQ-JUG-009 | — | Manual |
| REQ-JUG-010 | `hurtP()` L1555–L1564, `drawTop()` L3611 | Gherkin REQ-JUG-010 | P-JUG-03 | Ambas |
| REQ-JUG-011 | `hurtP()` L1556 | Gherkin REQ-JUG-011 | P-JUG-03 | Automática |
| REQ-JUG-012 | `hurtP()` L1557 | Gherkin REQ-JUG-012 | P-JUG-04 | Automática |
| REQ-JUG-013 | `hurtP()` L1562, `drawOverlays()` L4154–L4155 | Gherkin REQ-JUG-013 | — | Automática |
| REQ-JUG-014 | `goStage()` L907, `restartStage()` L916, `updOverlay()` L4169, L4184 | Gherkin REQ-JUG-014 | P-JUG-05 | Automática |
| REQ-JUG-015 | `updTop()` L1721–L1723 | Gherkin REQ-JUG-015 | P-JUG-06 | Automática |
| REQ-JUG-016 | `heal()` L1594 | Gherkin REQ-JUG-016 | P-JUG-01 | Automática |
| REQ-JUG-017 | `drawPlayerTop()` L3240 | Gherkin REQ-JUG-017 | — | Manual |
| REQ-JUG-018 | `updTop()` L1712, `updCine()` L4041, `updCamp()` L4101, `update()` L4242 | Gherkin REQ-JUG-018 | P-JUG-07 | Automática |
| REQ-JUG-019 | `updTop()` L1726, L1773 | Gherkin REQ-JUG-019 | P-JUG-02 | Automática |
| REQ-JUG-020 | `updTop()` L1771 | Gherkin REQ-JUG-020 | — | Automática |
| REQ-JUG-021 | `updTop()` L1776–L1777, `solidT` L986 | Gherkin REQ-JUG-021 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte JUG: los 21 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 7 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 21 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
