## Qué se especifica

- **Parte:** CTL · Controles (teclado, mouse y táctil)
- **Alcance:** entradas de teclado, mouse y táctil en la vista desde arriba, en diálogos y en cinemáticas, de todas las etapas.
- **Fuera de alcance:** el dash en sí (ver 04 y 12b) y los controles propios de la escena lateral (Salto, Soplo del Sol: ver 12g).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `updTop()` L1711–L1781, `updDlg()` L3849–L3868, `onKD()`…`onBlur()` L4468–L4480, `touchUI()`/`drawTouch()` L4262–L4418.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Avisos de tecla equivocada (`updTop()` L1741–L1760, literales)
| Tecla pulsada | Qué hay cerca | Teclado | Táctil | Botón resaltado |
|---|---|---|---|---|
| E | cofre, jaula o palanca (o la jaula del mini jefe a < 40 px) | "E es para hablar. Para abrir, pulsa F" | "Para abrir, toca Abrir" | Abrir |
| E | palmera de chonta | "E es para hablar. Para cosechar, pulsa G" | "Para cosechar, toca Cosechar" | Cosechar |
| E | pluma | "E es para hablar. Para revivir el ave, mantén R" | "Para revivir el ave, mantén Revivir" | Revivir |
| F | personaje para hablar | "F es para abrir. Para hablar, pulsa E" | "Para hablar, toca Hablar" | Hablar |
| F | palmera de chonta | "F es para abrir. Para cosechar, pulsa G" | "Para cosechar, toca Cosechar" | Cosechar |
| G (sin palmera) | cofre, jaula o palanca | "G es para cosechar. Para abrir, pulsa F" | "Para abrir, toca Abrir" | Abrir |
| G (sin palmera) | personaje para hablar | "G es para cosechar. Para hablar, pulsa E" | "Para hablar, toca Hablar" | Hablar |

El orden de la tabla es el orden de prioridad de cada tecla. La jaula del mini jefe con F tiene su propio mensaje (ver 12d).

## Requisitos

### REQ-CTL-001 · Moverse con WASD o flechas
- **EARS:** Mientras está la vista desde arriba sin capa abierta, cuando el jugador mantiene W/A/S/D o las flechas, el juego deberá mover a Etsa en esa dirección con el vector normalizado (la diagonal no es más rápida).
- **Fuente:** `updTop()` L1713–L1716 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está quieta en terreno libre del Nivel 1
  Cuando mantengo D y W a la vez durante 1 s
  Entonces Etsa recorre 72 px en diagonal (no 102 px)
  ```
- **Verificación:** Automática.
- **Fidelidad:** misma velocidad en diagonal que en recta.

### REQ-CTL-002 · Apuntar con el mouse
- **EARS:** Mientras el mouse se movió hace menos de 2 s (indicador de uso de mouse > 0), el juego deberá orientar a Etsa y sus ataques hacia el cursor y dibujar en el cursor una cruz de 4 trazos #fff6c8.
- **Fuente:** `onPM()` L4473 (`mUsed = 2`), `updTop()` L1716–L1717, `hud()` L3750 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1 con teclado y mouse
  Cuando muevo el mouse a la derecha de Etsa y disparo
  Entonces el dardo sale hacia el cursor
  Y veo una cruz pequeña clara en el cursor
  ```
- **Verificación:** Ambas.
- **Fidelidad:** misma cruz de puntería que en la Page. El indicador se renueva a 2 s con cada movimiento del mouse y baja con el tiempo (REQ-CTL-003).

### REQ-CTL-003 · Vuelta de la puntería a la dirección de Etsa
- **EARS:** Mientras el jugador no mueve el mouse durante 2 s, esté Etsa quieta o en movimiento, el juego deberá apuntar con la puntería automática de REQ-CTL-004, igual que jugando solo con teclado (al enemigo vivo más cercano a menos de 150 px y, si no hay, en la dirección a la que mira Etsa).
- **Fuente:** `update()` L4249, `onPM()` L4473, `aimDir()` L1566; decisión de Luis 2026-12-06 (OBS-05); decisión de Luis 2026-12-11 (PEND-09) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que moví el mouse una vez, ya no lo toco y no hay enemigos cerca
  Cuando pasan 2 s sin mover el mouse con Etsa quieta mirando a la derecha y sin enemigos cerca
  Entonces el siguiente disparo sale hacia la derecha
  Dado que pasaron 2 s sin mover el mouse y hay una sombra viva a 100 px a la izquierda
  Cuando disparo
  Entonces el dardo sale hacia la sombra
  Y al volver a mover el mouse, los disparos vuelven a ir hacia el cursor
  ```
- **Verificación:** Automática.
- **Fidelidad:** Decisión de Luis 2026-12-11 (PEND-09, cerrado): 2 s de reposo sin mover el cursor; después apunta con la puntería automática activa, igual que jugando solo con teclado. La Page ya lo refleja (verificado): `onPM()` fija el indicador en 2 (L4473, L4489) y la Page lo baja con el tiempo, en reposo o en movimiento (`if (mUsed > 0) mUsed -= dt;` L4249; la rebaja de 0,5/s al moverse se quitó de `updTop()` L1716); con el indicador en 0 `aimDir()` usa la puntería automática (L1566–L1572). El indicador no baja mientras hay una capa abierta (pausa, diálogo, códice, subida de nivel), porque esa rebaja está después de las capas.

### REQ-CTL-004 · Puntería automática
- **EARS:** Mientras no se usa el mouse, cuando Etsa ataca, el juego deberá apuntar al enemigo vivo más cercano a menos de 150 px; si no hay, al ojo de piedra sin activar a menos de 140 px; y si no hay, en la dirección a la que mira Etsa.
- **Fuente:** `aimDir()` L1565–L1572 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego en táctil y hay una sombra a 100 px a la izquierda
  Cuando toco Atacar
  Entonces el dardo sale hacia la sombra
  ```
- **Verificación:** Automática.
- **Fidelidad:** en táctil "apunta solo", como dice el tutorial táctil; tras 2 s sin mover el mouse la puntería automática también se activa (REQ-CTL-003; decisión de Luis 2026-12-11, PEND-09).

### REQ-CTL-005 · Atacar
- **EARS:** Mientras está la vista desde arriba, cuando el jugador mantiene clic izquierdo o J, el juego deberá atacar con el arma activa cada vez que la espera del arma llegue a 0, salvo si Etsa está soplando o con el Tantar levantado.
- **Fuente:** `updTop()` L1781, `attack()` L1573 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo la cerbatana con 8 dardos
  Cuando mantengo J durante 1 s
  Entonces Etsa dispara 4 dardos (uno cada 0,26 s)
  ```
- **Verificación:** Automática.
- **Fidelidad:** cadencia de disparo idéntica.

### REQ-CTL-006 · Cambiar de arma
- **EARS:** Cuando el jugador pulsa Q o gira la rueda del mouse en una escena jugable, el juego deberá alternar entre cerbatana y Nanki y sonar un tono cuadrado de 0,06 s (400 Hz al pasar al Nanki, 800 Hz al volver a la cerbatana).
- **Fuente:** `updTop()` L1727, `onWh()` L4475 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo la cerbatana
  Cuando pulso Q
  Entonces el icono del HUD cambia al Nanki y suena un tono grave corto
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismo icono y tono.

### REQ-CTL-007 · Levantar el Tantar
- **EARS:** Mientras el jugador mantiene clic derecho o K, el juego deberá levantar el Tantar si la resistencia es > 4 y Etsa no está en dash.
- **Fuente:** `updTop()` L1721 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo resistencia 100
  Cuando mantengo K
  Entonces aparece el escudo delante de Etsa y camina a la mitad de velocidad
  ```
- **Verificación:** Automática.
- **Fidelidad:** escudo marrón con franjas roja y negra delante de Etsa.

### REQ-CTL-008 · Hablar con E
- **EARS:** Mientras está la vista desde arriba, cuando el jugador pulsa E a menos de 26 px de un personaje que no se abre (garza, espíritu ancestral, paloma), el juego deberá hablar con él.
- **Fuente:** `updTop()` L1736–L1744 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está a 20 px de la garza del Nivel 2
  Cuando pulso E
  Entonces se abre el diálogo de la garza
  ```
- **Verificación:** Automática.
- **Fidelidad:** "E: solo hablar" (comentario L1736).

### REQ-CTL-026 · Abrir con F
- **EARS:** Mientras está la vista desde arriba, cuando el jugador pulsa F a menos de 26 px de un cofre, una jaula o una palanca, el juego deberá abrirlo.
- **Fuente:** `updTop()` L1749–L1751 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está a 20 px del cofre de la isla del Nivel 2
  Cuando pulso F
  Entonces leo "¡Cofre secreto! +3 chontaduros y 25 EXP"
  ```
- **Verificación:** Automática.
- **Fidelidad:** la jaula del mini jefe usa la misma tecla (ver 12d).

### REQ-CTL-027 · Cosechar con G
- **EARS:** Mientras está la vista desde arriba, cuando el jugador pulsa G a menos de 22 px de la base de una palmera de chonta sin cosechar, el juego deberá cosecharla (ver REQ-OBJ-002).
- **Fuente:** `updTop()` L1756–L1758 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está junto a la palmera de chonta del inicio del Nivel 1
  Cuando pulso G
  Entonces aparece "+2 chontaduro"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-CTL-028 · Revivir con R
- **EARS:** Mientras está la vista desde arriba y Etsa no está en dash, mientras el jugador mantiene R a menos de 14 px de una pluma sin revivir, el juego deberá soplarla (ver REQ-AVE-001).
- **Fuente:** `updTop()` L1762–L1767 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está a menos de 14 px de una pluma
  Cuando mantengo R 1,2 s
  Entonces el ave revive
  ```
- **Verificación:** Automática.
- **Fidelidad:** "R (mantener): soplar la pluma y revivir al ave" (comentario L1762).

### REQ-CTL-029 · Tecla equivocada cerca de algo
- **EARS:** Mientras está la vista desde arriba, cuando el jugador pulsa E, F o G cerca de algo que se usa con otra tecla, el juego deberá mostrar, como máximo una vez cada 1,6 s y durante 2,2 s, el aviso de la tabla "Avisos de tecla equivocada" y, en táctil, resaltar el botón correcto.
- **Fuente:** `updTop()` L1741–L1760 (`keyTip`) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está junto al cofre del Nivel 2 con teclado
  Cuando pulso E
  Entonces leo "E es para hablar. Para abrir, pulsa F"
  Y el cofre sigue cerrado
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales de la tabla.

### REQ-CTL-009 · Comer con Z
- **EARS:** Cuando el jugador pulsa Z en una escena jugable, el juego deberá intentar comer un chontaduro.
- **Fuente:** `updTop()` L1728, `eat()` L1595 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 1 chontaduro y vida 50/100
  Cuando pulso Z
  Entonces la vida sube a 80/100
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver 06.

### REQ-CTL-010 · Recargar con C en niveles, mini jefe y pelea final
- **EARS:** Mientras la etapa es un nivel, el mini jefe o la pelea con Iwia, cuando el jugador pulsa C, el juego deberá recargar la cerbatana; en el tutorial C no hacer nada.
- **Fuente:** `manRel()` L871, `updTop()` L1729, `updSide()` L1993, `update()` L4240 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el tutorial
  Cuando pulso C
  Entonces no pasa nada
  Dado que estoy en el Nivel 3 con 3 de 8 dardos
  Cuando pulso C
  Entonces tengo 8 de 8
  ```
- **Verificación:** Automática.
- **Fidelidad:** "C: recargar dardos" en Controles; en la pelea con Iwia los dardos además se recargan solos (ver 12g).

### REQ-CTL-011 · Llamar a Yápankam con V
- **EARS:** Cuando el jugador pulsa V en la vista desde arriba, el juego deberá intentar llamar a Yápankam.
- **Fuente:** `updTop()` L1732, `callDove()` L1609 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1 con el amuleto y 3 llamadas
  Cuando pulso V
  Entonces Yápankam aparece y me quedan 2 llamadas
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver 07.

### REQ-CTL-012 · Dash bloqueado antes del ermitaño
- **EARS:** Mientras Etsa no tiene al ermitaño y la etapa no es el tutorial, cuando el jugador pulsa Espacio o Shift, el juego deberá mostrar "Aún no tienes dash: te lo dará el ermitaño (nivel 2)" durante 2,2 s, como máximo una vez cada 2,5 s.
- **Fuente:** `updTop()` L1725 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando pulso Espacio dos veces en 1 s
  Entonces el aviso aparece una sola vez
  Y Etsa no hace dash
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal de la Page.

### REQ-CTL-013 · Pausa
- **EARS:** Mientras está la vista desde arriba sin capa abierta, cuando el jugador pulsa P o Esc o hace clic en el botón "Menú" del HUD, el juego deberá abrir la pausa con la primera opción seleccionada.
- **Fuente:** `update()` L4243–L4244, `hud()` L3703 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy jugando
  Cuando hago clic en "Menú"
  Entonces se abre "PAUSA" con "Seguir" resaltado
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver 09 para el contenido de la pausa.

### REQ-CTL-014 · Teclas de diálogo y cinemática
- **EARS:** Mientras hay un diálogo o una cinemática, el juego deberá: completar la línea o avanzar con Enter, Espacio, E o clic; volver a la línea anterior con Retroceso; saltar con Tab; y leer 3 veces más rápido mientras se mantiene Shift.
- **Fuente:** `updDlg()` L3849–L3868, `updCine()` L4040–L4077, `confirmP()` L794 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una línea de diálogo se está escribiendo
  Cuando pulso Enter
  Entonces la línea se completa
  Cuando pulso Enter otra vez
  Entonces pasa a la siguiente línea
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver 10 para el detalle de Tab y Retroceso.

### REQ-CTL-015 · Guarda tras cerrar un diálogo
- **EARS:** Cuando se cierra un diálogo o termina una cinemática, el juego deberá ignorar durante 0,25 s las pulsaciones de Espacio, Shift, Enter, E, F, G, W, flecha arriba y los clics, y no permitir atacar en ese lapso.
- **Fuente:** `close()` L3867, `endCine()` L978, `update()` L4250 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cierro el último diálogo con Enter
  Cuando sigo pulsando Enter y clic durante 0,2 s
  Entonces Etsa no ataca ni interactúa
  ```
- **Verificación:** Automática.
- **Fidelidad:** evita disparos accidentales como en la Page.

### REQ-CTL-016 · Pulsaciones sin autorrepetición
- **EARS:** El juego deberá contar como "pulsación" solo el primer evento de una tecla, ignorando la autorrepetición del teclado.
- **Fuente:** `onKD()` L4469 (`if (!e.repeat) hit[e.code] = true`) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mantengo Q pulsada 2 s
  Cuando reviso el arma
  Entonces cambió una sola vez
  ```
- **Verificación:** Automática.
- **Fidelidad:** sin cambios repetidos.

### REQ-CTL-017 · Activar el modo táctil
- **EARS:** El juego deberá activar los controles táctiles si el puntero principal es grueso, si hay puntos táctiles sin puntero fino, o con el primer toque en pantalla; y no mostrarlos en escritorio con mouse.
- **Fuente:** `touchOn` L789, `tPress()` L4349 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un computador con mouse
  Cuando abro el juego
  Entonces no hay botones táctiles
  Dado un celular
  Cuando toco la pantalla
  Entonces aparecen el joystick y los botones
  ```
- **Verificación:** Manual.
- **Fidelidad:** controles táctiles solo en celular o tableta.

### REQ-CTL-018 · Joystick flotante
- **EARS:** Mientras se juega en táctil, cuando el jugador toca la zona izquierda (x < max(45 % del ancho, borde derecho del joystick + 8 px)), el juego deberá crear ahí la base del joystick; la perilla se desplaza como máximo el radio del joystick, la base se arrastra si el dedo se aleja más y el movimiento solo cuenta si la inclinación supera 0,22 del radio.
- **Fuente:** `tPress()` L4354, `tMove()` L4357–L4362, `updTop()` L1715 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego en táctil
  Cuando toco la mitad izquierda y arrastro el dedo 10 % del radio
  Entonces Etsa no se mueve
  Cuando lo arrastro 100 % del radio
  Entonces Etsa camina a velocidad completa en esa dirección
  ```
- **Verificación:** Manual.
- **Fidelidad:** joystick con aro y perilla roja #b5201c borde #ffd21a; en reposo dice "Mover".

### REQ-CTL-019 · Botones táctiles de la vista desde arriba
- **EARS:** Mientras se juega en táctil la vista desde arriba, el juego deberá mostrar estos botones: "Pausa" (arriba a la izquierda), "Atacar" (12 % más grande), "Dash" solo con el ermitaño, "Tantar", "Revivir", "Hablar", "Abrir", "Cosechar", "Arma", "Paloma" solo con el amuleto, "Comer", "Recargar" en niveles y mini jefe y "Saltar / tutorial" solo en el tutorial, en una o dos columnas a la derecha desde abajo hacia arriba en ese orden.
- **Fuente:** `touchUI()` L4305–L4344 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego el Nivel 1 en táctil con el amuleto
  Cuando miro los botones
  Entonces veo Pausa, Atacar, Tantar, Revivir, Hablar, Abrir, Cosechar, Arma, Paloma, Comer y Recargar
  Y no veo Dash ni Saltar tutorial
  ```
- **Verificación:** Manual + Automática (lista de ids).
- **Fidelidad:** misma lista, orden y etiquetas que la Page (L4309–L4318); "Abrir", "Cosechar", "Comer" y "Recargar" tienen prioridad 0.

### REQ-CTL-020 · Tamaño mínimo de botón táctil
- **EARS:** El juego deberá dibujar cada botón táctil con radio ≥ 22 px CSS (diámetro mínimo 44 px) y aceptar el toque hasta 1,2 veces su radio.
- **Fuente:** `TMIN = 44` L4278, `touchUI()` L4331, `tPress()` L4353 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un celular pequeño de 640 × 320 px CSS
  Cuando mido los botones
  Entonces ninguno tiene diámetro menor a 44 px CSS
  ```
- **Verificación:** Automática.
- **Fidelidad:** área táctil cómoda como en la Page.

### REQ-CTL-021 · Aspecto de los botones táctiles
- **EARS:** El juego deberá dibujar cada botón como un círculo #100a08 al 50 % (o #b5201c al 85 % mientras se presiona), con borde #8a5a2a de 2 px (o #ffd21a de 3 px si está resaltado), una corona de rombos alternos #b5201c/#ffd21a y la etiqueta en #f4ead8 ajustada al círculo.
- **Fuente:** `drawTouch()` L4382–L4388, L4413–L4417 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que presiono "Atacar"
  Cuando miro el botón
  Entonces se pone rojo mientras lo mantengo
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page.

### REQ-CTL-022 · Botón Saltar en diálogos y cinemáticas
- **EARS:** Mientras hay una cinemática o un diálogo abierto en táctil, el juego deberá mostrar un botón "Saltar" que equivale a Tab.
- **Fuente:** `touchUI()` L4298–L4301 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo la cinemática Pesadilla en un celular
  Cuando toco "Saltar"
  Entonces la cinemática termina y empieza el tutorial
  ```
- **Verificación:** Manual.
- **Fidelidad:** botón arriba a la derecha del área de juego.

### REQ-CTL-023 · Toque normal como clic
- **EARS:** Mientras no se toca un botón ni el joystick, el juego deberá tratar el toque como un clic en la posición tocada (menús, diálogos, campamento).
- **Fuente:** `tPress()` L4355 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el título en un celular
  Cuando toco "Jugar"
  Entonces empieza la cinemática Pesadilla
  ```
- **Verificación:** Manual.
- **Fidelidad:** mismo comportamiento.

### REQ-CTL-024 · Resaltado del botón del que se habla
- **EARS:** Mientras se juega en táctil, el juego deberá resaltar con un aro pulsante amarillo y una flecha el botón del paso actual del tutorial; fuera del tutorial, el botón indicado por el último aviso durante su duración, el botón de la pista que se muestra sobre Etsa ("Hablar", "Abrir", "Revivir" o "Cosechar") cuando hay algo con qué interactuar cerca, y "Recargar" mientras el aviso de recarga está fijo.
- **Fuente:** `drawTouch()` L4403–L4412, `hl()` L848, `sayB()` L849, `drawTop()` L3622, `updTop()` L1731 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el paso 3 del tutorial en táctil
  Cuando miro los botones
  Entonces "Arma" tiene un aro amarillo pulsante y una flecha que lo señala
  ```
- **Verificación:** Manual.
- **Fidelidad:** aro rgba(255,230,90) de 3 px y flecha #ffd21a con borde #100a08.

### REQ-CTL-025 · Textos según el modo de control
- **EARS:** Mientras el modo táctil está activo, el juego deberá mostrar la variante táctil de cada texto que tiene dos variantes (por ejemplo "Toca ▸" en vez de "Enter ▸"); en otro caso, la variante de teclado.
- **Fuente:** `T()` L846 y todos sus usos · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un texto con variante de teclado "E: hablar" y táctil "Toca Hablar"
  Cuando juego en celular
  Entonces leo "Toca Hablar"
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver tabla de textos en 09.

## Propiedades e invariantes

- **P-CTL-01 (acotación):** la magnitud del vector de movimiento de entrada es siempre ≤ 1.
- **P-CTL-02 (seguridad):** en el tutorial la tecla C y el botón Recargar no existen ni tienen efecto.
- **P-CTL-03 (seguridad):** durante los 0,25 s posteriores a cerrar un diálogo no se produce ningún ataque.
- **P-CTL-04 (causalidad):** el botón "Paloma" solo aparece después de recibir el amuleto.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Moverse | W A S D o flechas | tecla | L1714 | Vigente |
| Apuntar | mouse | — | L1717 | Vigente |
| Atacar | clic izquierdo o J (mantener) | tecla | L1781 | Vigente |
| Cambiar arma | Q o rueda | tecla | L1727 | Vigente |
| Tantar | clic derecho o K (mantener) | tecla | L1721 | Vigente |
| Hablar | E | tecla | L1742 | Vigente |
| Abrir (cofre, jaula, palanca) | F | tecla | L1749 | Vigente |
| Cosechar chontaduro | G | tecla | L1756 | Vigente |
| Revivir ave (pluma) | R (mantener) | tecla | L1763 | Vigente |
| Distancia para hablar / abrir | 26 (jaula del mini jefe: 40) | px | L1738, L1740 | Vigente |
| Espera entre avisos de tecla equivocada | 1,6 (aviso 2,2 s) | s | L1741 | Vigente |
| Comer chontaduro | Z | tecla | L1728 | Vigente |
| Recargar (niveles, mini jefe y pelea final) | C | tecla | L1729, L1993 | Vigente |
| Llamar a Yápankam | V | tecla | L1732 | Vigente |
| Dash (desde el ermitaño del Nivel 2) | Espacio, Shift izq., Shift der. (pelea final: solo Shift) | tecla | L1725–L1726, L1997 | Vigente |
| Pausa | P o Esc; clic en "Menú" | tecla | L4243 | Vigente |
| Silencio | M | tecla | L4217 | Vigente |
| Diálogo: avanzar | Enter, Espacio, E, clic | tecla | `confirmP()` L794 | Vigente |
| Diálogo: anterior / saltar / rápido | Retroceso / Tab / Shift (×3) | tecla | L3849–L3854 | Vigente |
| Tiempo de reposo del mouse | 2 (baja a 1/s, quieta o en movimiento) | s | decisión de Luis 2026-12-11 (PEND-09); L4249, L4473, L4489 | Vigente |
| Alcance puntería automática | 150 (enemigo), 140 (ojo de piedra) | px | L1567–L1570 | Vigente |
| Guarda tras diálogo | 0,25 | s | L3867, L4250 | Vigente |
| Zona muerta del joystick | 0,22 | fracción del radio | L1715 | Vigente |
| Radio del joystick | max(22, min(52, ancho izq.·0,46, alto·0,46)) | px CSS | L4342 | Vigente |
| Perilla | max(8, radio·0,42) | px CSS | L4399 | Vigente |
| Radio mínimo de botón | 22 (TMIN/2) | px CSS | L4278 | Vigente |
| Radio máximo de botón | 36 (Atacar ×1,12) | px CSS | L4331, L4337 | Vigente |
| Área de toque | 1,2 × radio | — | L4353 | Vigente |
| Mapeo táctil | Atacar=J, Dash=Espacio, Tantar=K, Revivir=R, Hablar=E, Abrir=F, Cosechar=G, Arma=Q, Paloma=V, Comer=Z, Recargar=C, Pausa=P, Saltar tutorial=Tab; pelea final: Salto=Espacio, Dash=Shift, Soplo del Sol=X | — | L4307–L4323 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Respuesta del movimiento y del disparo | Etsa responde sin retraso perceptible | Se siente pesada o con retraso |
| Ritmo | Cambiar de arma en combate | Se cambia y ataca en < 0,5 s | Torpe o se cambia dos veces |
| Dificultad | Puntería automática en táctil | Acierta al enemigo más cercano en 9 de 10 disparos | Dispara a la nada a menudo |
| Legibilidad | Etiquetas de botones táctiles | Se leen en un celular de 6" | Etiquetas cortadas o ilegibles |

## Checklist de fidelidad al prototipo

- [ ] Mapa de teclas idéntico a la tabla.
- [ ] Cruz de puntería idéntica.
- [ ] Mensaje de dash bloqueado literal.
- [ ] Joystick y botones con los mismos colores y orden.
- [ ] Botón Recargar en niveles, mini jefe y pelea final; Saltar tutorial solo en el tutorial.
- [ ] Avisos de tecla equivocada literales.
- [ ] Resaltado de botón idéntico.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-CTL-001 | `updTop()` L1713–L1716 | Gherkin REQ-CTL-001 | P-CTL-01 | Automática |
| REQ-CTL-002 | `onPM()` L4473 (`mUsed = 2`), `updTop()` L1716–L1717, `hud()` L3750 | Gherkin REQ-CTL-002 | — | Ambas |
| REQ-CTL-003 | `update()` L4249, `onPM()` L4473, `aimDir()` L1566; decisión de Luis 2026-12-06 (OBS-05); decisión de Luis 2026-12-11 (PEND-09) | Gherkin REQ-CTL-003 | — | Automática |
| REQ-CTL-004 | `aimDir()` L1565–L1572 | Gherkin REQ-CTL-004 | — | Automática |
| REQ-CTL-005 | `updTop()` L1781, `attack()` L1573 | Gherkin REQ-CTL-005 | — | Automática |
| REQ-CTL-006 | `updTop()` L1727, `onWh()` L4475 | Gherkin REQ-CTL-006 | — | Automática |
| REQ-CTL-007 | `updTop()` L1721 | Gherkin REQ-CTL-007 | — | Automática |
| REQ-CTL-008 | `updTop()` L1736–L1744 | Gherkin REQ-CTL-008 | — | Automática |
| REQ-CTL-026 | `updTop()` L1749–L1751 | Gherkin REQ-CTL-026 | — | Automática |
| REQ-CTL-027 | `updTop()` L1756–L1758 | Gherkin REQ-CTL-027 | — | Automática |
| REQ-CTL-028 | `updTop()` L1762–L1767 | Gherkin REQ-CTL-028 | — | Automática |
| REQ-CTL-029 | `updTop()` L1741–L1760 (`keyTip`) | Gherkin REQ-CTL-029 | — | Automática |
| REQ-CTL-009 | `updTop()` L1728, `eat()` L1595 | Gherkin REQ-CTL-009 | — | Automática |
| REQ-CTL-010 | `manRel()` L871, `updTop()` L1729, `updSide()` L1993, `update()` L4240 | Gherkin REQ-CTL-010 | P-CTL-02 | Automática |
| REQ-CTL-011 | `updTop()` L1732, `callDove()` L1609 | Gherkin REQ-CTL-011 | — | Automática |
| REQ-CTL-012 | `updTop()` L1725 | Gherkin REQ-CTL-012 | — | Automática |
| REQ-CTL-013 | `update()` L4243–L4244, `hud()` L3703 | Gherkin REQ-CTL-013 | — | Automática |
| REQ-CTL-014 | `updDlg()` L3849–L3868, `updCine()` L4040–L4077, `confirmP()` L794 | Gherkin REQ-CTL-014 | — | Automática |
| REQ-CTL-015 | `close()` L3867, `endCine()` L978, `update()` L4250 | Gherkin REQ-CTL-015 | P-CTL-03 | Automática |
| REQ-CTL-016 | `onKD()` L4469 (`if (!e.repeat) hit[e.code] = true`) | Gherkin REQ-CTL-016 | — | Automática |
| REQ-CTL-017 | `touchOn` L789, `tPress()` L4349 | Gherkin REQ-CTL-017 | — | Manual |
| REQ-CTL-018 | `tPress()` L4354, `tMove()` L4357–L4362, `updTop()` L1715 | Gherkin REQ-CTL-018 | — | Manual |
| REQ-CTL-019 | `touchUI()` L4305–L4344 | Gherkin REQ-CTL-019 | P-CTL-04 | Ambas |
| REQ-CTL-020 | `TMIN = 44` L4278, `touchUI()` L4331, `tPress()` L4353 | Gherkin REQ-CTL-020 | — | Automática |
| REQ-CTL-021 | `drawTouch()` L4382–L4388, L4413–L4417 | Gherkin REQ-CTL-021 | — | Manual |
| REQ-CTL-022 | `touchUI()` L4298–L4301 | Gherkin REQ-CTL-022 | — | Manual |
| REQ-CTL-023 | `tPress()` L4355 | Gherkin REQ-CTL-023 | — | Manual |
| REQ-CTL-024 | `drawTouch()` L4403–L4412, `hl()` L848, `sayB()` L849, `drawTop()` L3622, `updTop()` L1731 | Gherkin REQ-CTL-024 | — | Manual |
| REQ-CTL-025 | `T()` L846 y todos sus usos | Gherkin REQ-CTL-025 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte CTL: los 29 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 4 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. Los requisitos táctiles se certifican en esta entrega en un celular táctil real, y el resto en escritorio y web (decisión de Luis 2026-12-06, PEND-04).

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 29 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
