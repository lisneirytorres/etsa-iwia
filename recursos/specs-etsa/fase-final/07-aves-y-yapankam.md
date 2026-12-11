## Qué se especifica

- **Parte:** AVE · Aves, plumas y Yápankam
- **Alcance:** datos de las 10 aves, plumas por etapa, soplido, revivir, cantos, entrega y efectos de los dones en la vista desde arriba, amuleto, llamadas a Yápankam en la vista desde arriba, contador de aves y pantalla "Mis aves", en todas las etapas.
- **Fuera de alcance:** aves y Yápankam en la pelea con Iwia (ver 12g); garza (ver 06); jaula del mini jefe (ver 12d); el anillo de aves `P.orb`, que el prototipo nunca activa (OBS-22).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `AB` L63–L73, `BC` L661, `chirp()` L750–L763, `revive()` L1628–L1642, `callDove()` L1609–L1627, `shortcut()` L1598–L1608, `drawOverlays()` L4136–L4153.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Datos de las aves (copiados literalmente de `AB`, L63–L73; colores `BC`, L661)
| Clave | Nombre común | Nombre científico | Don (a) | Texto del don (d) | Colores (cuerpo, ala, acento) | Origen (L61, L3893) |
|---|---|---|---|---|---|---|
| guacamayo | Guacamayo azul y amarillo | Ara ararauna | Escudo de plumas | Escudo de plumas: aguanta 3 golpes | #2a6ad8, #1d4fb0, #ffc21a | Especie real; don inventado |
| mirlo | Mirlo piconegro | Turdus ignobilis | Defensa | Defensa: recibes 25% menos daño | #7a5a3a, #5a4028, #a8865e | Especie real; don inventado |
| vencejo | Vencejo de morete | Tachornis squamata | Velocidad | Te mueves 20% más rápido | #4a423c, #2e2824, #8a8078 | Especie real; don inventado |
| ermitano | Ermitaño piquigrande | Phaethornis malaris | Dash | Dash desbloqueado: Espacio o Shift | #6a7a3a, #4a5a28, #e8d8b8 | Especie real; don inventado |
| carpintero | Carpintero crestirrojo | Campephilus melanoleucos | Velocidad de ataque | Atacas más rápido | #1a1a1a, #2a2a2a, #e02a1a | Especie real; don inventado |
| halcon | Halcón cazamurciélagos | Falco rufigularis | Ave cazadora | Vuela contigo y ataca sola | #2a2a36, #1a1a24, #c0502a | Especie real; don inventado |
| eufonia | Eufonia ventrinaranja | Euphonia xanthogaster | Frutos que curan | Te cura con frutos si te hieren | #1a2448, #141a38, #ffb21a | Especie real; don inventado |
| tucan | Tucán goliblanco | Ramphastos tucanus | Ataque | Ataque: tu daño sube 25% | #141418, #22222a, #f4f4ee | Especie real; don inventado |
| hoacin | Hoacín | Opisthocomus hoazin | Olor que frena | Su olor frena enemigos; vas ágil | #7a5230, #b0602a, #e8c070 | Especie real; don inventado |
| paloma | Yápankam, la paloma (códice L382: Paloma Ventriblanca, Columba cayennensis) | — | — | — | #e8e8ee, #b8bcc8, #e07a8a | De la leyenda (Yápankam cuenta la verdad); el amuleto y su ayuda son inventados (L3893) |
| perico | (ave de práctica del tutorial, sin nombre propio) | — | — | — | #4ac04a, #2a4ad8, #ffd21a | Del juego (no está en `AB`) |

### Plumas y dones por etapa (`STAGES` L74–L88, mapas `NL` L121–L323)
| Etapa | Plumas obligatorias (marca del mapa → casilla → ave) | Aves que da la etapa | Cuándo se recibe el don |
|---|---|---|---|
| Tutorial | perico de práctica (paso 5) | — | — |
| Nivel 1 | "1" → (37, 7) → mirlo; "2" → (54, 4) → guacamayo | mirlo, guacamayo | al terminar el nivel (campamento) |
| Nivel 2 | "1" → (22, 8) → ermitaño; "2" → (43, 8) → vencejo | ermitaño, vencejo | ermitaño: al revivirlo; vencejo: al terminar el nivel |
| Nivel 3 | "1" → (24, 11) → carpintero | carpintero | al revivirlo |
| Nivel 4 (mini jefe) | ninguna | halcón, eufonia | al terminar la etapa (tras abrir la jaula) |
| Nivel 5 | "1" → (35, 4) → tucán; "2" → (60, 4) → hoacín | tucán, hoacín | al terminar el nivel |
| Nivel 6 | ninguna | — | — |

Posición en píxeles = casilla × 16 + 8. La garza del Nivel 2 puede añadir una pluma extra opcional de guacamayo (REQ-OBJ-020).

## Requisitos

### REQ-AVE-001 · Plumas de cada nivel
- **EARS:** Cuando empieza un nivel, el juego deberá colocar una pluma obligatoria en cada marca "1", "2"… del mapa de texto (centro de la casilla), asignándole la especie de la misma posición en la lista de aves de la etapa, según la tabla "Plumas y dones por etapa".
- **Fuente:** `genNew()` L1297, `loadLevel()` L1480–L1481, `STAGES` L74–L88 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 2
  Cuando reviso las plumas
  Entonces hay 2: ermitaño en la casilla (22, 8) y vencejo en la casilla (43, 8)
  Dado que entro al Nivel 6
  Entonces no hay plumas
  ```
- **Verificación:** Automática.
- **Fidelidad:** plumas con los colores de cada ave.

### REQ-AVE-002 · Aspecto de la pluma
- **EARS:** Mientras una pluma no fue revivida, el juego deberá dibujar bajo ella un brillo ovalado de 9 × 7 px rgba(255,240,180, 0,25 ± 0,1) y la pluma con los 3 colores de su especie, inclinada −0,6 ± 0,15 rad, oscilando 1,5 px, que se eleva hasta 4 px y tiembla mientras se sopla.
- **Fuente:** `drawTop()` L3572, `featherIco()` L686–L690 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy cerca de la pluma del guacamayo
  Cuando la miro
  Entonces es azul y amarilla, brilla y se mece
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntica a la Page.

### REQ-AVE-003 · Soplar la pluma
- **EARS:** Mientras Etsa está a menos de 14 px de una pluma no revivida y no está en dash, cuando el jugador mantiene R (o Revivir), el juego deberá aumentar el progreso de soplido en dt / 1,2, lanzar partículas de aliento #e8f4ff hacia la pluma y sonar un ruido que sube de tono cada sexto del progreso.
- **Fuente:** `updTop()` L1735–L1767 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy sobre la pluma del mirlo
  Cuando mantengo R 1,2 s
  Entonces el progreso llega a 1 y el ave revive
  ```
- **Verificación:** Automática.
- **Fidelidad:** tiempo de soplido 1,2 s.

### REQ-AVE-004 · Progreso visible y pérdida al soltar
- **EARS:** Mientras el progreso de una pluma es > 0, el juego deberá dibujar un arco #fff6c8 de radio 5 px, 26 px sobre la pluma, proporcional al progreso; y cuando el jugador deja de soplar, bajar el progreso de cada pluma a razón de 1 por segundo hasta 0.
- **Fuente:** `drawTop()` L3572, `updTop()` L1768 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que soplé la pluma hasta la mitad
  Cuando suelto E 0,3 s
  Entonces el arco baja al 25 %
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-005 · Revivir un ave
- **EARS:** Cuando el progreso de una pluma llega a 1, el juego deberá marcarla revivida, sumar 1 a las aves revividas, dar 20 EXP, lanzar 26 partículas con los colores del ave, un anillo claro de radio 40 px de 0,3 s, hacer volar al ave hacia arriba durante 1,6 s, fijar temblor 3, sonar el aleteo (REQ-TEC-036), su canto y un seno de PEN[revividas % 8] × 2 Hz de 0,6 s.
- **Fuente:** `revive()` L1628–L1635 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que termino de soplar la pluma del guacamayo
  Cuando revive
  Entonces suena un aleteo
  Entonces un guacamayo sale volando, suena su canto y gano 20 EXP
  ```
- **Verificación:** Automática (estado) + Manual (efectos).
- **Fidelidad:** —

### REQ-AVE-006 · Mensaje al revivir
- **EARS:** Cuando revive un ave, el juego deberá mostrar: si es perico, paloma o garza, "¡Un {clave} vuelve a volar!" 2 s; si es el ermitaño o el carpintero de la etapa y Etsa aún no lo tiene, el mensaje de REQ-AVE-021 o REQ-AVE-022; si es otra especie nueva de la etapa que Etsa aún no tiene, "¡{nombre} revivió! Al final del nivel te dará: {don}" 3,4 s; en otro caso, "¡Un {nombre en minúsculas} vuelve a volar!" 2 s.
- **Fuente:** `revive()` L1636–L1640 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que revivo el guacamayo en el Nivel 1
  Cuando aparece el mensaje
  Entonces leo "¡Guacamayo azul y amarillo revivió! Al final del nivel te dará: Escudo de plumas"
  Dado que ya tengo el guacamayo y revivo la pluma extra de la garza
  Entonces leo "¡Un guacamayo azul y amarillo vuelve a volar!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-AVE-007 · Bono de la ronda de recortes
- **EARS:** Mientras la etapa es un nivel del 1 al 6, cuando se revive la última pluma obligatoria, el juego deberá sumar además 1 ave revivida y 20 EXP.
- **Fuente:** `CUTF` L110–L111, `revive()` L1631 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que revivo las 2 plumas del Nivel 1
  Cuando reviso los contadores
  Entonces las aves revividas subieron 3 y gané 60 EXP por plumas
  ```
- **Verificación:** Automática.
- **Fidelidad:** compensa la pluma quitada en cada nivel en la ronda de recortes (comentario de la Page). `CUTF` también nombra "a3", que no es una etapa; el Nivel 6 no tiene plumas, así que el bono nunca se aplica allí.

### REQ-AVE-008 · Se abre la salida
- **EARS:** Mientras la etapa es un nivel, cuando la última pluma obligatoria revive y todas las emboscadas del nivel están superadas, el juego deberá abrir la salida y, 1,2 s después, mostrar "¡El sendero de luz se abrió! Sigue la flecha hasta la salida" 3,2 s, pasándolo a la cola de avisos si en ese momento hay otro aviso a la vista.
- **Fuente:** `revive()` L1641 (`sayQ()` L844) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que superé la emboscada del Nivel 1
  Cuando revivo la segunda pluma y pasan 1,2 s
  Entonces leo el mensaje y el cartel superior dice "¡A la salida!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal. Si las plumas ya estaban y lo último es la emboscada, aplica REQ-NIV-012. La Page usa `sayQ()` también aquí (L1641), así que no pisa un aviso que esté a la vista.

### REQ-AVE-009 · Canto de cada especie
- **EARS:** Cuando el juego hace cantar a un ave, deberá reproducir el patrón de tonos de su especie según la tabla de cantos.
- **Fuente:** `chirp()` L750–L763 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que revivo un mirlo
  Cuando suena su canto
  Entonces son 3 senos rápidos de 1600, 1900 y 1500 Hz
  ```
- **Verificación:** Manual.
- **Fidelidad:** cantos reconocibles iguales a la Page.

### REQ-AVE-010 · Amuleto de Yápankam
- **EARS:** Cuando termina la animación del amuleto en la cinemática La verdad, o se salta esa cinemática sin tenerlo, el juego deberá dar el amuleto a Etsa y fijar en 3 las llamadas a Yápankam.
- **Fuente:** `amuFinish()` L944–L956, `endCine()` L980 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que salto con Tab la cinemática La verdad
  Cuando empieza el Nivel 1
  Entonces tengo el amuleto y 3 llamadas
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-011 · Llamar a Yápankam sin amuleto o sin llamadas
- **EARS:** Cuando el jugador llama a Yápankam, el juego deberá mostrar "Aún no tienes el amuleto de Yápankam" 1,8 s si no tiene el amuleto, o "Ya llamaste a Yápankam tres veces" 2 s si le quedan 0 llamadas, sin otro efecto.
- **Fuente:** `callDove()` L1610–L1611 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el tutorial sin amuleto
  Cuando pulso V
  Entonces leo "Aún no tienes el amuleto de Yápankam"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-AVE-012 · Ayuda de Yápankam en la vista desde arriba
- **EARS:** Mientras la vista es desde arriba, cuando el jugador llama a Yápankam con amuleto y llamadas, el juego deberá restar 1 llamada, curar 40, borrar los proyectiles enemigos, aturdir 4 s y dañar con base 60 (120 al Emboscado de corteza) a los enemigos a menos de 160 px, dibujar un anillo claro de radio 160 px de 0,6 s, fijar temblor 6 y sonar el canto de la paloma y tres tonos triangulares (523, 659 y 784 Hz).
- **Fuente:** `callDove()` L1612–L1622 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 3 llamadas, 50/100 de vida y una sombra a 100 px
  Cuando pulso V
  Entonces tengo 2 llamadas, 90/100 de vida y la sombra queda aturdida y dañada
  ```
- **Verificación:** Automática.
- **Fidelidad:** "Intervención Divina" de la Page.

### REQ-AVE-013 · Mensaje tras la ayuda
- **EARS:** Cuando Yápankam ayuda, el juego deberá mostrar 3 s "Yápankam te ayudó. Te quedan {n} llamadas." si quedan 2, "Yápankam te ayudó. Te queda 1 llamada." si queda 1 y "Yápankam te ayudó. Ya no te quedan llamadas." si quedan 0.
- **Fuente:** `callDove()` L1626 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 2 llamadas
  Cuando llamo a Yápankam
  Entonces leo "Yápankam te ayudó. Te queda 1 llamada."
  ```
- **Verificación:** Automática.
- **Fidelidad:** decisión de diseño: Luis pidió que se entienda qué "queda".

### REQ-AVE-014 · Revelación de 12 s
- **EARS:** Mientras dura la ayuda de Yápankam en la vista desde arriba (12 s), el juego deberá dibujar a Yápankam grande (escala 2) junto a Etsa entrando y saliendo en 0,8 s, flechas #ffd21a hacia cada pluma pendiente y #5ae8d0 hacia el cofre sin abrir (un triángulo que oscila 2 px, 28–34 px sobre el objetivo si está en pantalla; un triángulo en el borde apuntando hacia él si no), y los puntos del camino abierto pulsando en rgba(255,246,200).
- **Fuente:** `callDove()` L1613, `drawTop()` L3628–L3636 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llamé a Yápankam en el Nivel 2 sin abrir el cofre
  Cuando miro la pantalla los siguientes 12 s
  Entonces veo flechas amarillas a las plumas y una flecha cian al cofre
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page. La flecha naranja al ojo de piedra solo existe en código sin uso (OBS-22).

### REQ-AVE-015 · Camino abierto por Yápankam
- **EARS:** Mientras la etapa es un nivel, cuando Yápankam ayuda, el juego deberá trazar una línea recta en casillas desde Etsa hasta la pluma pendiente más cercana (o la salida si no quedan) y convertir en sendero cada casilla sólida de los bloques de 2 × 2 casillas de esa línea dentro del mapa (sin el borde de 2 casillas), salvo las espinas de Iwia (14), la tierra (19) y los troncos bajos (21), quitando sus copas.
- **Fuente:** `shortcut()` L1598–L1608, `callDove()` L1624; decisión de Luis 2026-12-06 (OBS-13, OBS-18) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entre Etsa y la pluma del tucán hay árboles
  Cuando llamo a Yápankam
  Entonces se abre un sendero recto entre los árboles hacia la pluma
  Dado que la línea cruza una compuerta de espinas, tierra de un derrumbe o un tronco bajo
  Cuando llamo a Yápankam
  Entonces esas casillas siguen igual
  ```
- **Verificación:** Automática.
- **Fidelidad:** reflejado en el prototipo del 2026-12-11: ya no abre espinas (14), tierra (19) ni troncos (21). Palmeras (6) y cascada (17): se abren, como en la Page. En el mini jefe no se abre camino (no es nivel).

### REQ-AVE-016 · Ranura V del HUD
- **EARS:** El juego deberá dibujar la ranura "V" del HUD con el icono de la paloma a opacidad completa si Etsa tiene el amuleto y le quedan llamadas, y al 35 % en otro caso.
- **Fuente:** `hud()` L3719–L3720 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que usé las 3 llamadas
  Cuando miro el HUD
  Entonces el icono de la paloma está apagado
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-017 · Contador de aves
- **EARS:** El juego deberá contar las aves como el número de especies rescatadas más 1 si Etsa tiene el amuleto, sobre 10.
- **Fuente:** `birdCount()` L853 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el amuleto y rescaté guacamayo y mirlo
  Cuando abro la pausa
  Entonces leo "Mis aves 3/10"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-018 · Pantalla "Mis aves"
- **EARS:** Cuando el jugador elige "Mis aves" en la pausa, el juego deberá mostrar "MIS AVES", "Aves {n}/10" y "Pág. {p}/2", con la paloma y las 9 especies en orden, 5 por página; cada ave rescatada con su dibujo, su nombre en #ffd27a y su don en #a8e8b0 (el texto del don si empieza con el nombre del don, o "{don}: {texto}" si no); cada ave no rescatada como silueta con "?", "???" y "Sopla su pluma para rescatarla" (paloma: "Sigue la historia para conocerla"); y la paloma rescatada como "Yápankam, la paloma" y "Llamadas a Yápankam: {n} de 3".
- **Fuente:** `drawOverlays()` L4136–L4153 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1 con el amuleto, 2 llamadas y sin especies
  Cuando abro "Mis aves"
  Entonces la primera fila dice "Yápankam, la paloma" y "Llamadas a Yápankam: 2 de 3"
  Y las otras 4 filas de la página 1 dicen "???"
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** en táctil el ermitaño dice "Dash desbloqueado: botón Dash".

### REQ-AVE-019 · Navegar "Mis aves"
- **EARS:** Mientras está abierta "Mis aves", el juego deberá ir a la página 1 con ←/A o "◂ Ant.", a la página 2 con →/D o "Sig. ▸", y volver a la pausa con "Mis aves" seleccionado con Enter, Esc, P, Retroceso o "Volver"; y mostrar "←/→ página · Enter o Esc: volver" si no es táctil.
- **Fuente:** `updOverlay()` L4180–L4183, `drawOverlays()` L4149–L4153 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la página 1 de "Mis aves"
  Cuando pulso →
  Entonces veo "Pág. 2/2" con carpintero, halcón, eufonia, tucán y hoacín
  ```
- **Verificación:** Automática.
- **Fidelidad:** botón de página apagado (#4a4038) en el extremo.

### REQ-AVE-020 · Códices de la paloma y las aves al entrar a un nivel
- **EARS:** Cuando empieza un nivel, el juego deberá encolar el códice "Yápankam, la paloma" si Etsa tiene el amuleto y el códice "Las aves y sus dones" si ya rescató alguna especie, cada uno solo la primera vez en la partida.
- **Fuente:** `loadLevel()` L1514, `codex()` L876 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llego al Nivel 1 jugando desde el título
  Cuando termina el cartel de entrada
  Entonces se abren los códices pendientes del tutorial y luego "Yápankam, la paloma"
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver 09 para el texto de cada códice.

### REQ-AVE-021 · El ermitaño da el dash al revivir
- **EARS:** Mientras la etapa da el ermitaño y Etsa no lo tiene, cuando revive el ermitaño, el juego deberá darle el ermitaño (dash) en ese momento y mostrar "¡El ermitaño te dio el DASH ya mismo! Espacio o Shift: cruza el agua por el estrecho" (táctil: "¡El ermitaño te dio el DASH ya mismo! Toca Dash: cruza el agua por el estrecho") 4 s, resaltando el botón Dash en táctil.
- **Fuente:** `revive()` L1638 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 2 sin dash
  Cuando revivo el ermitaño
  Entonces leo el mensaje del dash y Espacio ya hace dash
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal. Se marca para que el campamento lo muestre como ave nueva.

### REQ-AVE-022 · El carpintero da velocidad de ataque al revivir
- **EARS:** Mientras la etapa da el carpintero y Etsa no lo tiene, cuando revive el carpintero, el juego deberá darle el carpintero en ese momento y mostrar "¡El carpintero te da velocidad de ataque ya mismo!" 3,2 s.
- **Fuente:** `revive()` L1638 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 3
  Cuando revivo el carpintero en plena emboscada
  Entonces leo el mensaje y la espera de la cerbatana baja de 0,26 s a 0,169 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal.

### REQ-AVE-023 · Entrega de dones al terminar la etapa
- **EARS:** Cuando termina un nivel o el mini jefe, el juego deberá dar a Etsa cada ave de la etapa que aún no tenía (más las que dio al revivir en esa etapa) y mostrarlas como aves nuevas en el campamento.
- **Fuente:** `completeStage()` L920, `grant()` L873 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví el mirlo y el guacamayo en el Nivel 1
  Cuando llego a la salida
  Entonces en el campamento aparecen como aves nuevas y desde el Nivel 2 tengo sus dones
  ```
- **Verificación:** Automática.
- **Fidelidad:** en el mini jefe las aves (halcón y eufonia) se dan sin plumas, al terminar la etapa tras abrir la jaula.

### REQ-AVE-024 · Don del guacamayo: escudo de plumas
- **EARS:** Mientras Etsa tiene el guacamayo, el juego deberá darle 3 cargas de escudo al empezar cada nivel, mini jefe o pelea final; cuando le llega un golpe con cargas, anularlo, restar 1 carga, darle 0,6 s de invulnerabilidad y mostrar "Escudo {n}" o "¡Escudo roto!" en #8ac8ff; y cada 12 s sin perder cargas recuperar 1 carga hasta 3 mostrando "Escudo {n}".
- **Fuente:** `shieldHit()` L1549–L1553, `shieldRegen()` L1554, `loadLevel()` L1478, `startSide()` L1943 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el guacamayo y 3 cargas
  Cuando una sombra me toca
  Entonces no pierdo vida, leo "Escudo 2" y la ranura del escudo muestra 2
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales; partículas #2a6ad8 y #ffc21a; tono triangular 700 Hz.

### REQ-AVE-025 · Don del mirlo: defensa
- **EARS:** Mientras Etsa tiene el mirlo, cuando recibe daño, el juego deberá multiplicarlo por 0,75 y redondear.
- **Fuente:** `hurtP()` L1560, `sHurt()` L2079 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el mirlo y no tengo escudo
  Cuando un murciélago me hace 8 de daño
  Entonces pierdo 6 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-026 · Dones del vencejo y del hoacín: velocidad
- **EARS:** Mientras Etsa tiene el vencejo, el juego deberá multiplicar su velocidad por 1,2, y mientras tiene el hoacín, por 1,08 (acumulables).
- **Fuente:** `spdM()` L872 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el vencejo y el hoacín
  Cuando camino 1 s sin otros modificadores
  Entonces recorro 72 × 1,2 × 1,08 ≈ 93 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-027 · Don del tucán: ataque
- **EARS:** Cuando Etsa recibe el tucán, el juego deberá sumar 0,25 al multiplicador de daño.
- **Fuente:** `grant()` L873 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado multiplicador de daño 1
  Cuando recibo el tucán
  Entonces el multiplicador es 1,25
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-028 · Don del halcón: ave cazadora
- **EARS:** Mientras Etsa tiene el halcón en la vista desde arriba, el juego deberá hacerlo volar junto a ella y, cuando su espera llega a 0, elegir el enemigo vivo más cercano a menos de 100 px de Etsa, volar hacia él y al alcanzarlo (< 6 px) golpearlo con base 8 × multiplicador de aves y esperar 1,1 s; si el objetivo muere o se aleja a más de 130 px de Etsa, soltarlo.
- **Fuente:** `rebuildFols()` L1519, `updTop()` L1818–L1823 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el halcón y una sombra a 80 px
  Cuando espero
  Entonces el halcón vuela hacia la sombra y le quita 8 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** el golpe del halcón no suma racha.

### REQ-AVE-029 · Don de la eufonia: frutos que curan
- **EARS:** Mientras Etsa tiene la eufonia en la vista desde arriba, el juego deberá hacerla volar en círculo sobre Etsa y, cuando la vida es menor que el 80 % y la espera de la eufonia llegó a 0, curar 8, cantar y esperar 8 s.
- **Fuente:** `updTop()` L1814–L1817 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo la eufonia y 50/100 de vida
  Cuando espero 8 s sin recibir daño
  Entonces veo "+8" verde al menos una vez
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-AVE-030 · Don del hoacín: olor que frena
- **EARS:** Mientras Etsa tiene el hoacín, el juego deberá multiplicar por 0,6 el movimiento de los enemigos que están a menos de 70 px de ella.
- **Fuente:** `updEnt()` L1933 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el hoacín
  Cuando una sombra se acerca a menos de 70 px
  Entonces avanza al 60 % de su velocidad
  ```
- **Verificación:** Automática.
- **Fidelidad:** el hoacín también acompaña a Etsa volando en círculo, como la eufonia.

## Propiedades e invariantes

- **P-AVE-01 (acotación):** plumas obligatorias por etapa: Nivel 1: 2, Nivel 2: 2, Nivel 3: 1, Nivel 4: 0, Nivel 5: 2, Nivel 6: 0.
- **P-AVE-02 (acotación):** 0 ≤ progreso de soplido ≤ 1.
- **P-AVE-03 (seguridad):** una pluma revivida no se puede volver a soplar ni da EXP otra vez.
- **P-AVE-04 (causalidad):** la salida de un nivel solo se abre después de revivir todas sus plumas obligatorias y superar todas sus emboscadas.
- **P-AVE-05 (acotación):** 0 ≤ llamadas a Yápankam ≤ 3 en toda la partida; sin amuleto, 0 efecto.
- **P-AVE-06 (causalidad):** cada ayuda de Yápankam resta exactamente 1 llamada.
- **P-AVE-07 (seguridad):** la ayuda de Yápankam nunca convierte en sendero una casilla de espinas de Iwia (14), tierra (19) ni tronco bajo (21).
- **P-AVE-08 (acotación):** cada especie se da a Etsa una sola vez por partida.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Radio para soplar | 14 | px | L1735 | Vigente |
| Tiempo de soplido | 1,2 | s | L1764 | Vigente |
| Pérdida al soltar | 1 por s | progreso | L1768 | Vigente |
| EXP por pluma | 20 | EXP | L1630 | Vigente |
| Bono última pluma por nivel (CUTF) | +1 revivida, +20 EXP | — | L111, L1631 | Vigente |
| Escudo del guacamayo | 3 cargas; invulnerable 0,6 s; recupera 1 cada 12 s | — | L1551, L1554 | Vigente |
| Defensa del mirlo | × 0,75 | daño | L1560 | Vigente |
| Velocidad vencejo / hoacín | × 1,2 / × 1,08 | — | L872 | Vigente |
| Ataque del tucán | +0,25 | multiplicador | L873 | Vigente |
| Velocidad de ataque del carpintero | × 0,65 | espera | L854 | Vigente |
| Halcón | busca a < 100 px; suelta a > 130 px; base 8 × aves; espera 1,1 s | — | L1819–L1823 | Vigente |
| Eufonia | cura 8 si vida < 80 %; cada 8 s | — | L1816 | Vigente |
| Hoacín (enemigos) | × 0,6 a < 70 px | movimiento | L1933 | Vigente |
| Retraso mensaje salida | 1,2 s; dura 3,2 s | s | L1641 | Vigente |
| Vuelo del ave revivida | 1,6 s; vy inicial −60 px/s, acelera −30 px/s²; vx ±30 | — | L1634, L1836 | Vigente |
| Llamadas a Yápankam | 3 por partida | — | L947, L980 | Vigente |
| Curación de Yápankam | 40 | puntos | L1620 | Vigente |
| Radio de aturdir y dañar | 160 px; 4 s; base 60 (120 al Emboscado de corteza) | — | L1621 | Vigente |
| Revelación | 12 | s | L1613 | Vigente |
| Entrada/salida de la paloma grande | 0,8 | s | L3630 | Vigente |
| Canto guacamayo | sierra 900 Hz 0,18 s −400 + sierra 800 Hz 0,16 s −350 a +0,2 s | — | L752 | Vigente |
| Canto mirlo | seno 1600 (+300) 0,1 s; 1900 (−400) 0,12 s a +0,12; 1500 (+200) 0,14 s a +0,26 | — | L753 | Vigente |
| Canto vencejo | 4 cuadradas 3200 + 120·i Hz, 0,04 s, cada 0,05 s | — | L754 | Vigente |
| Canto ermitaño | seno 4000 y 4200 Hz 0,05 s −800, separados 0,12 s | — | L755 | Vigente |
| Canto carpintero | 6 ruidos 1800 Hz 0,03 s cada 0,045 s | — | L756 | Vigente |
| Canto halcón | 4 sierras 2200 Hz 0,07 s −300 cada 0,09 s | — | L757 | Vigente |
| Canto eufonia | seno 2600 (−600) 0,08 s + 2400 (−500) 0,1 s a +0,11 | — | L758 | Vigente |
| Canto tucán | triángulo 700 y 650 Hz 0,12 s −200, separados 0,15 s | — | L759 | Vigente |
| Canto hoacín | ruido 500 Hz 0,35 s + sierra 200 Hz 0,3 s −60 | — | L760 | Vigente |
| Canto paloma | seno 520 Hz 0,2 s −80 + seno 480 Hz 0,3 s −60 a +0,25 | — | L761 | Vigente |
| Canto perico (y otros) | cuadrada 1300 Hz 0,1 s −300 + 1000 Hz 0,14 s −200 a +0,12 | — | L762 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Revivir un ave | El momento se siente especial (canto, plumas, vuelo) | Pasa desapercibido |
| Ritmo | Soplar con monstruitos cerca | Se puede soplar si se limpian antes los monstruitos | Imposible soplar sin recibir daño |
| Dificultad | Uso de Yápankam | El jugador entiende que son 3 llamadas para toda la aventura | Las gasta sin saber que no vuelven |
| Feel | Dones de las aves | Cada don se nota en el nivel siguiente | El jugador no nota ninguna diferencia |
| Legibilidad | "Mis aves" | Se entiende qué ave falta y qué da cada una | Textos cortados o confusos |

## Checklist de fidelidad al prototipo

- [ ] Plumas en las mismas salas y con los mismos colores.
- [ ] Tiempo de soplido 1,2 s y arco de progreso idénticos.
- [ ] Mensajes de revivir y de salida literales.
- [ ] Cantos idénticos por especie.
- [ ] Ayuda de Yápankam con los mismos efectos, textos y flechas.
- [ ] El camino de Yápankam no abre espinas, tierra ni troncos; las palmeras sí, como en la Page.
- [ ] Dones de las 9 aves con los mismos valores.
- [ ] "Mis aves" con los mismos textos, orden y páginas.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-AVE-001 | `genNew()` L1297, `loadLevel()` L1480–L1481, `STAGES` L74–L88 | Gherkin REQ-AVE-001 | P-AVE-01 | Automática |
| REQ-AVE-002 | `drawTop()` L3572, `featherIco()` L686–L690 | Gherkin REQ-AVE-002 | — | Manual |
| REQ-AVE-003 | `updTop()` L1735–L1767 | Gherkin REQ-AVE-003 | P-AVE-02 | Automática |
| REQ-AVE-004 | `drawTop()` L3572, `updTop()` L1768 | Gherkin REQ-AVE-004 | P-AVE-02 | Automática |
| REQ-AVE-005 | `revive()` L1628–L1635 | Gherkin REQ-AVE-005 | P-AVE-03 | Ambas |
| REQ-AVE-006 | `revive()` L1636–L1640 | Gherkin REQ-AVE-006 | — | Automática |
| REQ-AVE-007 | `CUTF` L110–L111, `revive()` L1631 | Gherkin REQ-AVE-007 | — | Automática |
| REQ-AVE-008 | `revive()` L1641 (`sayQ()` L844) | Gherkin REQ-AVE-008 | P-AVE-04 | Automática |
| REQ-AVE-009 | `chirp()` L750–L763 | Gherkin REQ-AVE-009 | — | Manual |
| REQ-AVE-010 | `amuFinish()` L944–L956, `endCine()` L980 | Gherkin REQ-AVE-010 | P-AVE-05 | Automática |
| REQ-AVE-011 | `callDove()` L1610–L1611 | Gherkin REQ-AVE-011 | P-AVE-05 | Automática |
| REQ-AVE-012 | `callDove()` L1612–L1622 | Gherkin REQ-AVE-012 | P-AVE-06 | Automática |
| REQ-AVE-013 | `callDove()` L1626 | Gherkin REQ-AVE-013 | — | Automática |
| REQ-AVE-014 | `callDove()` L1613, `drawTop()` L3628–L3636 | Gherkin REQ-AVE-014 | — | Manual |
| REQ-AVE-015 | `shortcut()` L1598–L1608, `callDove()` L1624; decisión de Luis 2026-12-06 (OBS-13, OBS-18) | Gherkin REQ-AVE-015 | P-AVE-06, P-AVE-07 | Automática |
| REQ-AVE-016 | `hud()` L3719–L3720 | Gherkin REQ-AVE-016 | — | Automática |
| REQ-AVE-017 | `birdCount()` L853 | Gherkin REQ-AVE-017 | P-ALC-02 | Automática |
| REQ-AVE-018 | `drawOverlays()` L4136–L4153 | Gherkin REQ-AVE-018 | — | Ambas |
| REQ-AVE-019 | `updOverlay()` L4180–L4183, `drawOverlays()` L4149–L4153 | Gherkin REQ-AVE-019 | — | Automática |
| REQ-AVE-020 | `loadLevel()` L1514, `codex()` L876 | Gherkin REQ-AVE-020 | — | Automática |
| REQ-AVE-021 | `revive()` L1638 | Gherkin REQ-AVE-021 | P-AVE-08 | Automática |
| REQ-AVE-022 | `revive()` L1638 | Gherkin REQ-AVE-022 | P-AVE-08 | Automática |
| REQ-AVE-023 | `completeStage()` L920, `grant()` L873 | Gherkin REQ-AVE-023 | P-AVE-08 | Automática |
| REQ-AVE-024 | `shieldHit()` L1549–L1553, `shieldRegen()` L1554, `loadLevel()` L1478, `startSide()` L1943 | Gherkin REQ-AVE-024 | — | Automática |
| REQ-AVE-025 | `hurtP()` L1560, `sHurt()` L2079 | Gherkin REQ-AVE-025 | — | Automática |
| REQ-AVE-026 | `spdM()` L872 | Gherkin REQ-AVE-026 | — | Automática |
| REQ-AVE-027 | `grant()` L873 | Gherkin REQ-AVE-027 | — | Automática |
| REQ-AVE-028 | `rebuildFols()` L1519, `updTop()` L1818–L1823 | Gherkin REQ-AVE-028 | — | Automática |
| REQ-AVE-029 | `updTop()` L1814–L1817 | Gherkin REQ-AVE-029 | — | Automática |
| REQ-AVE-030 | `updEnt()` L1933 | Gherkin REQ-AVE-030 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte AVE: los 30 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 8 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 30 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
