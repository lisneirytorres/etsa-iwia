## Qué se especifica

- **Parte:** IWI · Pelea con Iwia (vista lateral)
- **Alcance:** escenario, movimiento, salto, plataformas, dash, apuntado, ataques y recarga de Etsa, daño a Iwia, Soplo del Sol, fases y furia, ataques de Iwia, ayuda de aves y de Yápankam, derrota de Iwia, dibujo y HUD de la pelea.
- **Fuera de alcance:** cinemática "Encuentro con Iwia" y "Final y créditos" (ver 10); sprite de Iwia (REQ-TEC-025); pantalla de derrota (REQ-UI-022); dones de las aves fuera de la pelea (ver 07).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `startSide()` L1941–L1952, `sideAim()` L1954, `hitIw()` L1963–L1981, `pickAtk()` L1983, `updSide()` L1988–L2063, `fireIw()` L2064–L2072, `sHurt()` L2074–L2081, `attack()` L1573, `callDove()` L1609, `drawIwiaBoss()` L2183, `drawSide()` L3640–L3679, `sideStrip()` L3682, `hud()` L3701–L3751.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Resumen de la pelea (copiado de `startSide()` L1941–L1952, `hitIw()` L1963–L1982, `pickAtk()` L1983–L1987, `fireIw()` L2064–L2072)
| Dato | Valor |
|---|---|
| Nombre de etapa | Pelea con Iwia (vista lateral, `scene = "side"`) |
| Suelo / Etsa al inicio | y = 160 (GR) / x = 50 en el suelo |
| Iwia | x del pie 246 (IWX), alterna con 270; vida 8000; cabeza en (pie, 32), radio 24 px; cuerpo elipse centrada en (pie + 2, 112) de 44 × 50 px |
| Plataformas | (14, 128) de 58 px; (84, 102) de 58 px; (150, 130) de 44 px |
| Fase 1 | vida > 50 %: ataques golpe al suelo y lanzar rocas; ayuda solo del halcón y la eufonia |
| Fase 2 | vida ≤ 50 %: suma barrido, escombros, aliento y espíritus; preparaciones × 0,78; ayuda de todas las aves |
| Furia | en fase 2 con vida < 25 %: cadena golpe → rocas → barrido → espíritus, una sola vez |

### Ataques de Iwia
| Ataque | Fase | Preparación (× 1 en fase 1, × 0,78 en fase 2) | Aviso en pantalla | Efecto | Daño |
|---|---|---|---|---|---|
| Golpe al suelo (slam) | 1 y 2 | 0,85 s | franja roja en el suelo de x 0 a pie − 50 | onda por el suelo a 175 px/s (fase 1) o 200 px/s más otra a 95 px/s (fase 2) | 16 |
| Lanzar rocas (throw) | 1 y 2 | 0,7 s | marca en el suelo donde caerá | 1 roca (fase 1) o 2 (fase 2) en parábola hacia Etsa | 16 |
| Barrido (sweep) | 2 | 0,9 s | zona amarilla de 210 × 36 px y "¡A LA RAMA ALTA O DASH!" | bloque oscuro a 440 px/s por el suelo | 20 |
| Escombros (debris) | 2 | 0,8 s | 4 + fase marcas en el suelo y 1 en una plataforma | piedras que caen en cada marca | 14 |
| Aliento (inhale) | 2 | 0,6 s | "¡ALIENTO! Aléjate" y aviso "¡Te jala! Corre a la izquierda o usa el Tantar" | jala a Etsa 2,2 s | 18 cerca de la boca |
| Espíritus (orbs) | 2 | 0,9 s | "¡ESPÍRITUS! Dispárales o usa el Tantar" y brillo morado | 3 espíritus (4 en furia) que persiguen | 12 |

Origen: que Iwia existe, mató a los padres de Etsa y fue vencido viene de la tradición shuar (créditos, L3893). Los ataques, las fases, el Soplo del Sol y la ayuda de Yápankam y de las aves en la pelea son invento del juego (L3893: "Inventado: … Soplo del Sol, amuleto, la ayuda de Yápankam y los dones de las aves.").

## Requisitos

### REQ-IWI-001 · Inicio de la pelea
- **EARS:** Cuando empieza la Pelea con Iwia, el juego deberá pasar a la vista lateral con Etsa en (50, 160) en el suelo mirando a la derecha, dardos llenos, resistencia 100, plumas de escudo 3 si tiene el guacamayo y racha 0; crear a Iwia en x 246 con 8000 de vida, en fase 1, rugiendo 1,6 s e invulnerable 1,6 s; fijar temblor 8 y sonar un golpe, un tono de 70 Hz y un rugido; programar la primera ayuda de aves a los 4 s; y mostrar 3,5 s "¡Salta las ondas (W/Espacio) y dispara a la cabeza!" (táctil: "¡Salta las ondas con Salto y dispara con Atacar!", resaltando Salto).
- **Fuente:** `startSide()` L1941–L1952, `goStage()` L913 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llego a la Pelea con Iwia con teclado
  Cuando empieza
  Entonces veo a Etsa a la izquierda, a Iwia rugiendo a la derecha y leo "¡Salta las ondas (W/Espacio) y dispara a la cabeza!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales; en la vista lateral los avisos no se acortan a 3,2 s.

### REQ-IWI-002 · Escenario lateral
- **EARS:** Mientras dura la pelea, el juego deberá dibujar el fondo de selva de la escena lateral, un destello blanco rgba(255,255,255,0.25) cuando sen(0,9·t) > 0,995, el suelo #2a1c10 desde y 160 con borde #245028 y matas (semilla 44), y las 3 plataformas #5a3a20 de 4 px de alto con borde #7a542c y pasto.
- **Fuente:** `drawSide()` L3640–L3646, `PLAT` L829 · **Prioridad:** Media · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la pelea
  Cuando comparo lado a lado con la Page
  Entonces el suelo, las 3 plataformas y los relámpagos ocasionales coinciden
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** —

### REQ-IWI-003 · Correr en la vista lateral
- **EARS:** Mientras dura la pelea y Etsa no está en dash, el juego deberá moverla en x a 92 px/s × multiplicador de velocidad (× 1,4 con aumento de velocidad, × 0,5 con el Tantar levantado) con A/D o ←/→ (joystick |x| > 0,3), aplicar gravedad de 700 px/s², posarla en el suelo en y 160 y limitar su x entre 10 y pie de Iwia − 50.
- **Fuente:** `updSide()` L1994–L2009 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mantengo D sin mejoras
  Cuando pasa 1 s
  Entonces Etsa avanzó 92 px o se detuvo a 50 px del pie de Iwia
  ```
- **Verificación:** Automática.
- **Fidelidad:** con el mouse, Etsa mira hacia el puntero.

### REQ-IWI-004 · Salto
- **EARS:** Mientras dura la pelea, cuando el jugador pulsa W, ↑ o Espacio (o toca Salto), el juego deberá guardar el salto 0,12 s y, si Etsa está en el suelo o lo dejó hace ≤ 0,1 s y no está en dash, darle velocidad vertical −255 px/s y sonar 420 Hz.
- **Fuente:** `updSide()` L1995, L2002–L2004 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el suelo
  Cuando pulso Espacio
  Entonces Etsa sube unos 46 px y vuelve a caer
  ```
- **Verificación:** Automática.
- **Fidelidad:** altura máxima ≈ 255² / (2 · 700) ≈ 46 px.

### REQ-IWI-005 · Plataformas
- **EARS:** Mientras Etsa cae en la pelea y no se mantiene S o ↓ (joystick y > 0,75), cuando sus pies cruzan desde arriba la altura de una plataforma dentro de su ancho (± 4 px), el juego deberá posarla sobre ella.
- **Fuente:** `updSide()` L2009 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy sobre la plataforma de (84, 102)
  Cuando mantengo S
  Entonces la atravieso y caigo al suelo
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-006 · Dash lateral
- **EARS:** Mientras dura la pelea y Etsa tiene el ermitaño, cuando el jugador pulsa Shift (o toca Dash) con el dash listo, el juego deberá lanzarla 0,16 s a 260 px/s en la dirección pulsada (o a donde mira) sin gravedad, darle ≥ 0,18 s de invulnerabilidad, dejar un rastro #c8f0ff y poner la espera en 0,75 × multiplicador de dash × 0,7 s.
- **Fuente:** `updSide()` L1992–L1994, L2000 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el ermitaño
  Cuando pulso Shift
  Entonces Etsa se desliza unos 42 px y no recibe daño durante el dash
  ```
- **Verificación:** Automática.
- **Fidelidad:** Espacio no hace dash en la vista lateral (es salto). Sin el ermitaño no hay dash.

### REQ-IWI-007 · Apuntar en la vista lateral
- **EARS:** Mientras dura la pelea, el juego deberá apuntar los ataques de Etsa desde 16 px sobre sus pies: hacia el puntero si se usó el mouse; en táctil, al primer espíritu a menos de 90 px o, si no hay, a la cabeza de Iwia; y con teclado, en (±0,97, −0,24) según hacia dónde mira.
- **Fuente:** `sideAim()` L1954–L1961 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego con teclado mirando a la derecha
  Cuando disparo
  Entonces el dardo sale hacia la derecha y un poco hacia arriba
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-008 · Atacar en la vista lateral
- **EARS:** Mientras dura la pelea, cuando el jugador mantiene J o clic izquierdo con el ataque listo y sin el Tantar, el juego deberá disparar un dardo como en REQ-CMB-004 o, con el Nanki, golpear a Iwia con la base del Nanki, 22 (REQ-CMB-009; sin sangrado), si Etsa está a < 60 px de (pie − 40, 100) o su x pasa de pie − 80, y romper las rocas a < 26 px.
- **Fuente:** `attack()` L1573–L1587 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el Nanki y estoy pegada a Iwia
  Cuando ataco
  Entonces Iwia recibe daño y las rocas cercanas se rompen
  ```
- **Verificación:** Automática.
- **Fidelidad:** la cerbatana usa los valores de 05 (240 px/s, daño 10, 0,9 s de vida); tras disparar, la recarga automática espera 0,3 s más.

### REQ-IWI-009 · Recarga en la vista lateral
- **EARS:** Mientras dura la pelea, el juego deberá recargar 1 dardo cada 0,5 × multiplicador de ataque s hasta el máximo y, cuando el jugador pulsa C con menos dardos que el máximo, llenarlos al instante y sonar 880 Hz.
- **Fuente:** `updSide()` L1990, L1991 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que acabo de disparar mi último dardo en la pelea, sin mejoras
  Cuando espero sin disparar
  Entonces recupero el primer dardo a los 0,8 s y luego 1 cada 0,5 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** en la pelea no aplica la recarga manual de los niveles (REQ-CMB-004).

### REQ-IWI-010 · Dónde se golpea a Iwia
- **EARS:** Mientras dura la pelea, cuando un dardo de Etsa toca la cabeza de Iwia (< 24 px de (pie, 32)), el juego deberá hacerle 1,5 veces el daño y, con probabilidad 0,3, mostrar "¡Cabeza!" en #ffd21a; si toca el cuerpo (elipse de 44 × 50 px centrada en (pie + 2, 112)), el daño normal; y los dardos que tocan una roca se pierden.
- **Fuente:** `updSide()` L2012–L2018 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que disparo a la cabeza de Iwia
  Cuando el dardo llega
  Entonces el número de daño es 1,5 veces el de un dardo al cuerpo
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-011 · Daño a Iwia
- **EARS:** Cuando algo daña a Iwia, el juego deberá ignorarlo con un tono de 180 Hz si está invulnerable o muerto; si no, decidir crítico con la probabilidad de crítico, subir la racha si el golpe es de Etsa, restarle redondeo(daño × daño de Etsa × multiplicador de crítico si hay crítico × 1,3 si está aturdido), hacerlo destellar 0,07 s, mostrar el número (con "!" y en #ffd21a si es crítico, si no en #f4ead8) y cargar el Soplo del Sol con daño × 0,13 hasta 100.
- **Fuente:** `hitIw()` L1963–L1970 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia está aturdido
  Cuando le doy un dardo de 10 sin mejoras ni crítico
  Entonces pierde 13 de vida y el Soplo sube 1,69
  ```
- **Verificación:** Automática.
- **Fidelidad:** golpes de aves y del Soplo no suben la racha.

### REQ-IWI-012 · Soplo del Sol listo
- **EARS:** Cuando la carga del Soplo del Sol llega a 100, el juego deberá marcarlo listo, mostrar 3,5 s "¡El SOPLO DEL SOL está listo! Presiona X" (táctil: "¡El SOPLO DEL SOL está listo! Toca Soplo del Sol", resaltando el botón) y sonar 880 Hz.
- **Fuente:** `hitIw()` L1971 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que la carga está en 99
  Cuando golpeo a Iwia
  Entonces leo "¡El SOPLO DEL SOL está listo! Presiona X"
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal.

### REQ-IWI-013 · Usar el Soplo del Sol
- **EARS:** Mientras dura la pelea, cuando el jugador pulsa X (o toca Soplo del Sol), el juego deberá, si está listo, vaciar la carga, aturdir a Iwia 3 s (quieto 3 s), borrar ondas y barridos, fijar temblor 10, sonar 523, 784 y 1046 Hz, hacer cruzar la pantalla a min(30, aves revividas + 6) aves y golpear a Iwia por 9 cada 0,1 s durante 2 s con un tono dorado en pantalla; y si no está listo, mostrar "El Soplo del Sol se carga al golpear a Iwia" 1,6 s.
- **Fuente:** `updSide()` L1992–L1993 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el Soplo está listo
  Cuando pulso X
  Entonces Iwia queda aturdido y recibe 20 golpes en 2 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** los golpes del Soplo valen × 1,3 por el aturdimiento.

### REQ-IWI-014 · Paso a la fase 2
- **EARS:** Mientras Iwia está en fase 1, cuando su vida baja de la mitad, el juego deberá fijarla en la mitad, hacer parpadear la barra 1,2 s, moverlo a x 270, pasarlo a fase 2 rugiendo 1,6 s e invulnerable 1,6 s, borrar ondas y barridos, fijar temblor 12, sonar 60 Hz y un rugido, lanzar a todas las aves rescatadas contra él, y abrir el diálogo automático IE "¡Esas aves eran MÍAS! ¡Las devoraré otra vez!", E "Nunca fueron tuyas. ¡Aves, conmigo!"; al terminar, mostrar "¡Todas tus aves te ayudan! · V: llama a Yápankam" (táctil: "¡Todas tus aves te ayudan! · toca Paloma: llama a Yápankam") 3,5 s si tiene amuleto y llamadas, o "¡Sigue en pie! Cuidado con el barrido, su aliento y los espíritus" 3,2 s.
- **Fuente:** `hitIw()` L1973–L1978 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia tiene 4001 de vida
  Cuando le hago 10 de daño
  Entonces queda en 4000, ruge, se mueve a x 270 y sale el diálogo "¡Esas aves eran MÍAS! ¡Las devoraré otra vez!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales; el daño que sobra no pasa a la fase 2.

### REQ-IWI-015 · Furia
- **EARS:** Mientras Iwia está en fase 2 sin furia, cuando su vida baja del 25 %, el juego deberá ponerlo en furia rugiendo 1,4 s e invulnerable 1,4 s, encolar golpe al suelo, rocas, barrido y espíritus, fijar temblor 12, sonar 55 Hz y mostrar "¡Iwia se enfurece! Ataques en cadena: mira las señales" 3 s.
- **Fuente:** `hitIw()` L1980 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia tiene 2001 de vida en fase 2
  Cuando le hago 10 de daño
  Entonces leo "¡Iwia se enfurece! Ataques en cadena: mira las señales" y sus 4 ataques siguientes van en ese orden
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-016 · Elección de ataque de Iwia
- **EARS:** Cuando Iwia termina su espera, el juego deberá tomar el siguiente ataque de la cola si hay; si no, elegir al azar de [golpe, rocas, golpe, rocas] en fase 1 o [golpe, rocas, barrido, escombros, aliento, espíritus, barrido, espíritus] en fase 2, cambiándolo por el siguiente de la lista si repite el anterior; el primer ataque de la pelea es siempre el golpe al suelo.
- **Fuente:** `pickAtk()` L1983–L1987 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado 1000 elecciones simuladas en fase 2
  Cuando las reviso
  Entonces nunca hay dos ataques iguales seguidos fuera de la cola
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-017 · Preparación y avisos
- **EARS:** Mientras Iwia prepara un ataque, el juego deberá esperar su tiempo de la tabla × (1 en fase 1, 0,78 en fase 2), animar el brazo, la boca y la inclinación, encender sus ojos, y mostrar el aviso de la tabla: franja rgba(255,60,30, 0,2 → 0,5) para el golpe; zona rgba(255,220,60) de 210 × 36 px y "¡A LA RAMA ALTA O DASH!" en #ffe58a para el barrido; "¡ALIENTO! Aléjate" y el aviso de 2 s para el aliento; "¡ESPÍRITUS! Dispárales o usa el Tantar" en #d8c0ff y un brillo morado para los espíritus; marcas rojas parpadeantes para escombros y rocas.
- **Fuente:** `updSide()` L2031–L2036, `drawSide()` L3647–L3652 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia prepara el barrido
  Cuando miro la pantalla
  Entonces veo la zona amarilla y "¡A LA RAMA ALTA O DASH!"
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** textos literales.

### REQ-IWI-018 · Golpe al suelo
- **EARS:** Cuando Iwia lanza el golpe al suelo, el juego deberá fijar temblor 10 y crear desde x pie − 50 una onda de 14 × 12 px (#c45a20, borde #ffd27a) a −(150 + 25 × fase) px/s y, en fase 2, otra a −95 px/s; y cuando una onda está a < 9 px de Etsa en x con sus pies por debajo de y 148, dañarla con 16.
- **Fuente:** `fireIw()` L2066, `updSide()` L2043–L2044 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el suelo en fase 1
  Cuando la onda me alcanza sin saltar
  Entonces pierdo 16 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** se esquiva saltando o subiendo a una plataforma.

### REQ-IWI-019 · Lanzar rocas
- **EARS:** Cuando Iwia lanza rocas, el juego deberá lanzar tantas rocas como su fase desde (pie + 16, 30) en parábola (gravedad 500 px/s²) para caer en la x de Etsa ± 14 px (entre 12 y pie − 30) en 0,9 + 0,18·i s, con una marca en el suelo; y cuando una roca toca a Etsa, bloquearla sin daño si el Tantar está levantado hacia la roca o, si no, dañarla con 16.
- **Fuente:** `fireIw()` L2067, `updSide()` L2045–L2046 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que levanto el Tantar mirando a Iwia
  Cuando me llega una roca de frente
  Entonces no pierdo vida y la roca se rompe
  ```
- **Verificación:** Automática.
- **Fidelidad:** las rocas se rompen al tocar el suelo.

### REQ-IWI-020 · Barrido
- **EARS:** Cuando Iwia lanza el barrido, el juego deberá crear desde pie − 20 un bloque oscuro #0e0a12 de 46 × 30 px con garras #c8bca8 a −440 px/s durante 0,6 s y, mientras Etsa está entre su x − 6 y x + 40 con los pies por debajo de y 124, dañarla con 20.
- **Fuente:** `fireIw()` L2068, `updSide()` L2047–L2048 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el suelo durante el barrido
  Cuando no subo a una rama ni hago dash
  Entonces pierdo 20 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** duración del ataque 0,55 × factor de fase s.

### REQ-IWI-021 · Escombros
- **EARS:** Cuando Iwia lanza los escombros, el juego deberá soltar en cada marca una piedra desde y −10 a 160 px/s con gravedad 300 px/s²; si toca a Etsa, bloquearla si el Tantar está levantado y la piedra viene de arriba o, si no, dañarla con 14; las piedras se rompen en plataformas y suelo.
- **Fuente:** `updSide()` L2034, L2050–L2052, `fireIw()` L2071 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy bajo una marca de escombros
  Cuando cae la piedra sin Tantar
  Entonces pierdo 14 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-022 · Aliento
- **EARS:** Mientras Iwia usa el aliento (2,2 s), el juego deberá arrastrar a Etsa hacia él a 62 px/s (× 0,4 con el Tantar levantado), lanzar hojas hacia él y, si Etsa está a menos de 80 px de su pie sin invulnerabilidad, dañarla con 18 y empujarla 40 px atrás.
- **Fuente:** `updSide()` L2006, L2041, `fireIw()` L2069 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia usa el aliento y yo no me muevo
  Cuando llego a 80 px de su pie
  Entonces pierdo 18 de vida y salgo despedida 40 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-023 · Espíritus
- **EARS:** Cuando Iwia lanza los espíritus, el juego deberá crear 3 (4 en furia) desde (pie − 10, 36 + 16·i) que aceleran hacia Etsa a 70 px/s² hasta 58 px/s (46 si tiene el hoacín) y duran 7 s; 2 dardos deshacen uno (+3 de Soplo); y si uno toca a Etsa, deshacerse sin daño si el Tantar está levantado o dañarla con 12.
- **Fuente:** `fireIw()` L2070, `updSide()` L2051–L2053, L2017 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que salen 3 espíritus
  Cuando le doy 2 dardos a uno
  Entonces se deshace y el Soplo sube 3
  ```
- **Verificación:** Automática.
- **Fidelidad:** dibujo: círculo rgba(40,16,60,0.92) de radio 6 con ojo rojo-naranja que late y 2 patitas #2a1040.

### REQ-IWI-024 · Espera y cambio de posición
- **EARS:** Cuando Iwia termina un ataque, el juego deberá esperar 0,45 s si quedan ataques en cola, 1,15 s en fase 1, 0,65 s en furia o 0,8 s en fase 2; y cada 4 ataques (fase 1) o 3 (fase 2) fuera de la cola, alternar su posición entre x 246 y 270 sumando 0,7 s a la espera y mostrando "Iwia retrocede" o "¡Iwia avanza!" en #ff8a6a, caminando a 46 px/s con pisadas y sin dejar a Etsa a menos de 80 px de su pie.
- **Fuente:** `updSide()` L2024, L2038 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia hizo 4 ataques en fase 1 desde x 246
  Cuando termina el cuarto
  Entonces leo "Iwia retrocede" y camina hasta x 270
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-025 · Contacto con Iwia
- **EARS:** Mientras Iwia está vivo y quieto, cuando Etsa está a menos de 76 px de su pie con los pies por debajo de y 60, el juego deberá dañarla con 14 y empujarla 24 px a la izquierda con velocidad −100 px/s.
- **Fuente:** `updSide()` L2055 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy pegada a Iwia
  Cuando no me alejo
  Entonces pierdo 14 de vida y salgo empujada
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-026 · Daño a Etsa en la vista lateral
- **EARS:** Mientras dura la pelea, cuando algo daña a Etsa, el juego deberá ignorarlo si está invulnerable, en dash, si Iwia murió o si una pluma de escudo del guacamayo lo absorbe; si no, restarle el daño (× 0,75 si tiene el mirlo), reiniciar la racha, darle 0,9 s de invulnerabilidad, fijar temblor 6, destello rojo 0,3 s, mostrar "-{daño}" en #ff5a4a y, si la vida llega a 0, mostrar la derrota (REQ-UI-022).
- **Fuente:** `sHurt()` L2074–L2081 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el mirlo
  Cuando me alcanza una onda de 16
  Entonces pierdo 12 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-027 · Aves aliadas en la pelea
- **EARS:** Mientras Iwia vive, cada vez que vence la espera de aves (4 s la primera, luego 5 s en fase 1 y 3,2 s en fase 2), el juego deberá enviar a la eufonia a curar 14 si Etsa la tiene y su vida es < 55 % de la máxima o, si no, un ave al azar que ataca (en fase 1 solo el halcón; en fase 2 todas menos la eufonia), que a los 0,8 s golpea a Iwia por (1,6 si es el halcón) × daño de aves × (6 + min(20, 0,6 × aves revividas)) y suma 6 al Soplo; la primera vez mostrar "¡Tus aves pelean contigo!" (fase 1) o "¡Todas tus aves vienen a ayudarte!" (fase 2) 2,5 s.
- **Fuente:** `updSide()` L2057–L2061 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo el halcón en fase 1
  Cuando pasan 4 s desde el inicio
  Entonces el halcón vuela a la cabeza de Iwia, le hace daño y leo "¡Tus aves pelean contigo!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales. Ese golpe pasa por REQ-IWI-011 (puede ser crítico y vale × 1,3 con Iwia aturdido) sin multiplicarse otra vez por el daño de Etsa.

### REQ-IWI-028 · Yápankam en la pelea
- **EARS:** Mientras dura la pelea, cuando el jugador llama a Yápankam con amuleto y llamadas, el juego deberá restar 1 llamada, curar 50, aturdir a Iwia 3 s, borrar ondas, rocas, barridos, espíritus, escombros y marcas, lanzar contra Iwia a todas las aves rescatadas y a la paloma, y mostrar a Yápankam 4 s.
- **Fuente:** `callDove()` L1609–L1620 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo amuleto y 1 llamada
  Cuando pulso V en la pelea
  Entonces curo 50, Iwia queda aturdido y la pantalla queda limpia de peligros
  ```
- **Verificación:** Automática.
- **Fidelidad:** sin amuleto o sin llamadas, ver REQ-AVE-011.

### REQ-IWI-029 · Iwia aturdido
- **EARS:** Mientras Iwia está aturdido, el juego deberá detener sus ataques, dejarlo con el brazo bajo, inclinado y la boca casi cerrada, y dibujar 4 estrellas #ffd21a girando sobre su cabeza.
- **Fuente:** `updSide()` L2029, `drawSide()` L3656 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que usé el Soplo del Sol
  Cuando miro a Iwia
  Entonces tiene estrellas girando sobre la cabeza durante 3 s
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** —

### REQ-IWI-030 · Derrota de Iwia
- **EARS:** Cuando la vida de Iwia llega a 0, el juego deberá dejarlo muerto, fijar temblor 14, lanzar 60 partículas #1a0f24, sonar 70 Hz y un ruido de 200 Hz, hundirlo 12 px/s inclinándolo y desvaneciéndolo en 3 s y, a los 3 s, pasar a la etapa "Final y créditos".
- **Fuente:** `hitIw()` L1972, `updSide()` L2040, `drawSide()` L3654–L3655 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia tiene 5 de vida
  Cuando le doy el golpe final
  Entonces se hunde y desaparece, y 3 s después empieza el Final
  ```
- **Verificación:** Automática.
- **Fidelidad:** ya no recibe daño ni ataca.

### REQ-IWI-031 · Dibujo de Iwia en la pelea
- **EARS:** Mientras dura la pelea, el juego deberá dibujar a Iwia con el sprite v16 a escala 3 (caminando al moverse, quieto si no), con aplastamiento según el brazo y el golpe, vibración al aspirar, sombra, en fase 2 un aura rgba(150,60,220) y un tinte #a040ff, un tinte blanco al recibir daño, ojos encendidos al preparar, rugir o en furia, boca abierta (naranja en fase 1, morada en fase 2) y una roca en la mano al lanzar.
- **Fuente:** `drawIwiaBoss()` L2183–L2201 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia está en fase 2
  Cuando lo comparo con la Page
  Entonces tiene el mismo brillo morado y el mismo tinte
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** sprite según REQ-TEC-025.

### REQ-IWI-032 · Barra de Iwia
- **EARS:** Mientras dura la pelea, el juego deberá dibujar un marco en (44, 2) de 232 × 15 px con una barra de 224 × 4 px en (48, 10) y "IWIA" en #ff8a6a en x 160, y 1; en fase 1 la barra roja #a01818 muestra (vida − mitad) / mitad; en fase 2 la barra morada #c02ad8 con brillo #f0a0ff muestra vida / mitad, con borde #5a1030 que parpadea en blanco y se llena durante los 1,2 s de transición.
- **Fuente:** `hud()` L3740 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia acaba de pasar a fase 2
  Cuando miro la barra
  Entonces el borde parpadea en blanco y la barra morada se llena en 1,2 s
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** —

### REQ-IWI-033 · HUD de la pelea
- **EARS:** Mientras dura la pelea, el juego deberá dibujar bajo el suelo un marco en (2, 161) de 158 px de ancho con el arma (y "Q" con teclado), la vida en una barra de 36 × 4 px y "{vida}/{máx}", los dardos o "Nanki", y las ranuras ⇧ (dash), K (Tantar), V (paloma) y plumas del guacamayo; el marco del Soplo del Sol en (162, 161) de 106 px con una barra de 98 × 4 px #ffb21a (parpadea #fff6c8 lista) y "Soplo del Sol" o, lista, "SOPLO DEL SOL: ¡X!" (táctil: "¡SOPLO DEL SOL listo!"); la racha en (2, 18); y "Menú" y el reloj arriba.
- **Fuente:** `sideStrip()` L3682–L3694, `hud()` L3703–L3705, L3741 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el Soplo del Sol está listo con teclado
  Cuando miro el HUD
  Entonces leo "SOPLO DEL SOL: ¡X!" con la barra parpadeando
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** el HUD queda bajo el suelo para no tapar a Etsa ni los ataques (comentario L3681).

### REQ-IWI-034 · Avisos en la vista lateral
- **EARS:** Mientras dura la pelea sin capa abierta, el juego deberá mostrar el aviso activo centrado desde y 22 en #fff0b0 tamaño 9 con líneas de 11 px, desvaneciéndose en su último segundo, sin el tope de 3,2 s de la vista desde arriba.
- **Fuente:** `hud()` L3747, `say()` L841 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza la pelea
  Cuando pasan 3 s
  Entonces el aviso de inicio sigue visible (dura 3,5 s)
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-IWI-035 · Dibujo de Etsa y del Tantar en la pelea
- **EARS:** Mientras dura la pelea, el juego deberá dibujar a Etsa con el cuadro 2 en el aire, 1–4 al correr y 0 quieta, parpadeando durante la invulnerabilidad (salvo en dash), el Nanki girado hacia donde apunta, el Tantar #5a3418 delante al levantarlo, las plumas de escudo girando a su alrededor, los dardos con punta roja (verde con veneno), las aves aliadas, la paloma y un destello rojo al recibir daño.
- **Fuente:** `drawSide()` L3662–L3677 · **Prioridad:** Media · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que levanto el Tantar en la pelea
  Cuando me miro
  Entonces veo el escudo ovalado delante de Etsa
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** —

## Propiedades e invariantes

- **P-IWI-01 (seguridad):** Iwia no recibe daño mientras está invulnerable (inicio, cambio de fase, furia) ni después de morir.
- **P-IWI-02 (acotación):** Etsa nunca sale de x 10 a pie de Iwia − 50 ni baja del suelo (y 160).
- **P-IWI-03 (acotación):** la carga del Soplo del Sol está siempre entre 0 y 100.
- **P-IWI-04 (causalidad):** la fase 2 empieza exactamente al 50 % de vida y la furia una sola vez, por debajo del 25 %.
- **P-IWI-05 (causalidad):** el Final solo empieza 3 s después de que la vida de Iwia llega a 0.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Suelo / inicio de Etsa | y 160 / x 50 | px | L499, L1943 | Vigente |
| Posiciones de Iwia | 246 y 270; camina a 46 px/s | px | L499, L2024 | Vigente |
| Vida de Iwia | 8000 (fase 2 al 50 %, furia al 25 %) | puntos | L1945, L1973, L1980 | Vigente |
| Rugido inicial / fase 2 / furia | 1,6 / 1,6 / 1,4 (invulnerable lo mismo) | s | L1945, L1975, L1980 | Vigente |
| Plataformas | (14, 128, 58), (84, 102, 58), (150, 130, 44) | px | L829 | Vigente |
| Correr / salto / gravedad | 92 px/s / −255 px/s / 700 px/s² | — | L1997–L2005 | Vigente |
| Coyote / buffer de salto | 0,1 / 0,12 | s | L1995, L2003 | Vigente |
| Dash lateral | 0,16 s; 260 px/s; espera 0,75 × mult. × 0,7 | — | L1994 | Vigente |
| Recarga lateral | 1 dardo cada 0,5 × mult. de ataque | s | L1990 | Vigente |
| Cabeza / cuerpo | r 24 en (pie, 32) × 1,5 / elipse 44 × 50 en (pie + 2, 112) | px | L821–L826, L2014 | Vigente |
| Carga del Soplo | daño × 0,13; espíritu +3; ave +6; máx. 100 | — | L1968, L2017, L2060 | Vigente |
| Soplo del Sol | aturde 3 s; 9 de daño cada 0,1 s por 2 s | — | L1992–L1993 | Vigente |
| Preparación | golpe 0,85; rocas 0,7; barrido 0,9; escombros 0,8; aliento 0,6; espíritus 0,9 (× 0,78 en fase 2) | s | L2032 | Vigente |
| Daños de Iwia | onda 16; roca 16; barrido 20; escombro 14; aliento 18; espíritu 12; contacto 14 | puntos | L2044–L2055 | Vigente |
| Espera tras ataque | cola 0,45; fase 1 1,15; furia 0,65; fase 2 0,8; +0,7 al moverse | s | L2038 | Vigente |
| Aves aliadas | primera a 4 s; cada 5 s (fase 1) / 3,2 s (fase 2); cura 14; golpe (× 1,6 halcón) × daño de aves × (6 + min(20, 0,6·revividas)) | — | L1948, L2058–L2060 | Vigente |
| Yápankam en la pelea | cura 50; aturde 3 s; se ve 4 s | — | L1613–L1615 | Vigente |
| Invulnerabilidad de Etsa tras daño | 0,9 | s | L2077 | Vigente |
| Derrota de Iwia | se hunde 12 px/s; 3 s hasta el Final | — | L2040, L3655 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Lectura | Avisos de cada ataque | Se entiende qué hacer (saltar, subir, dash, Tantar) | Daño sin aviso claro |
| Clímax | Fase 2 con todas las aves | Se siente épico y emotivo | Se siente igual a la fase 1 |
| Recompensa | Soplo del Sol | Usarlo se siente poderoso | Pasa desapercibido |
| Duración | Pelea completa | Dura lo justo para un jefe final | Se alarga sin variedad |

## Checklist de fidelidad al prototipo

- [ ] Mismos valores de vida, fases y furia.
- [ ] Mismos ataques, tiempos, daños y avisos literales.
- [ ] Mismo Soplo del Sol y carga.
- [ ] Mismas ayudas de aves y de Yápankam.
- [ ] Misma barra de Iwia y HUD bajo el suelo.
- [ ] Mismo diálogo de fase 2.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-IWI-001 | `startSide()` L1941–L1952, `goStage()` L913 | Gherkin REQ-IWI-001 | P-IWI-01 | Automática |
| REQ-IWI-002 | `drawSide()` L3640–L3646, `PLAT` L829 | Gherkin REQ-IWI-002 | — | Manual |
| REQ-IWI-003 | `updSide()` L1994–L2009 | Gherkin REQ-IWI-003 | P-IWI-02 | Automática |
| REQ-IWI-004 | `updSide()` L1995, L2002–L2004 | Gherkin REQ-IWI-004 | — | Automática |
| REQ-IWI-005 | `updSide()` L2009 | Gherkin REQ-IWI-005 | — | Automática |
| REQ-IWI-006 | `updSide()` L1992–L1994, L2000 | Gherkin REQ-IWI-006 | — | Automática |
| REQ-IWI-007 | `sideAim()` L1954–L1961 | Gherkin REQ-IWI-007 | — | Automática |
| REQ-IWI-008 | `attack()` L1573–L1587 | Gherkin REQ-IWI-008 | — | Automática |
| REQ-IWI-009 | `updSide()` L1990, L1991 | Gherkin REQ-IWI-009 | — | Automática |
| REQ-IWI-010 | `updSide()` L2012–L2018 | Gherkin REQ-IWI-010 | — | Automática |
| REQ-IWI-011 | `hitIw()` L1963–L1970 | Gherkin REQ-IWI-011 | P-IWI-03 | Automática |
| REQ-IWI-012 | `hitIw()` L1971 | Gherkin REQ-IWI-012 | — | Automática |
| REQ-IWI-013 | `updSide()` L1992–L1993 | Gherkin REQ-IWI-013 | P-IWI-03 | Automática |
| REQ-IWI-014 | `hitIw()` L1973–L1978 | Gherkin REQ-IWI-014 | P-IWI-04 | Automática |
| REQ-IWI-015 | `hitIw()` L1980 | Gherkin REQ-IWI-015 | P-IWI-04 | Automática |
| REQ-IWI-016 | `pickAtk()` L1983–L1987 | Gherkin REQ-IWI-016 | — | Automática |
| REQ-IWI-017 | `updSide()` L2031–L2036, `drawSide()` L3647–L3652 | Gherkin REQ-IWI-017 | — | Ambas |
| REQ-IWI-018 | `fireIw()` L2066, `updSide()` L2043–L2044 | Gherkin REQ-IWI-018 | — | Automática |
| REQ-IWI-019 | `fireIw()` L2067, `updSide()` L2045–L2046 | Gherkin REQ-IWI-019 | — | Automática |
| REQ-IWI-020 | `fireIw()` L2068, `updSide()` L2047–L2048 | Gherkin REQ-IWI-020 | — | Automática |
| REQ-IWI-021 | `updSide()` L2034, L2050–L2052, `fireIw()` L2071 | Gherkin REQ-IWI-021 | — | Automática |
| REQ-IWI-022 | `updSide()` L2006, L2041, `fireIw()` L2069 | Gherkin REQ-IWI-022 | — | Automática |
| REQ-IWI-023 | `fireIw()` L2070, `updSide()` L2051–L2053, L2017 | Gherkin REQ-IWI-023 | — | Automática |
| REQ-IWI-024 | `updSide()` L2024, L2038 | Gherkin REQ-IWI-024 | — | Automática |
| REQ-IWI-025 | `updSide()` L2055 | Gherkin REQ-IWI-025 | — | Automática |
| REQ-IWI-026 | `sHurt()` L2074–L2081 | Gherkin REQ-IWI-026 | P-IWI-02 | Automática |
| REQ-IWI-027 | `updSide()` L2057–L2061 | Gherkin REQ-IWI-027 | — | Automática |
| REQ-IWI-028 | `callDove()` L1609–L1620 | Gherkin REQ-IWI-028 | — | Automática |
| REQ-IWI-029 | `updSide()` L2029, `drawSide()` L3656 | Gherkin REQ-IWI-029 | — | Ambas |
| REQ-IWI-030 | `hitIw()` L1972, `updSide()` L2040, `drawSide()` L3654–L3655 | Gherkin REQ-IWI-030 | P-IWI-05 | Automática |
| REQ-IWI-031 | `drawIwiaBoss()` L2183–L2201 | Gherkin REQ-IWI-031 | — | Manual |
| REQ-IWI-032 | `hud()` L3740 | Gherkin REQ-IWI-032 | — | Ambas |
| REQ-IWI-033 | `sideStrip()` L3682–L3694, `hud()` L3703–L3705, L3741 | Gherkin REQ-IWI-033 | — | Ambas |
| REQ-IWI-034 | `hud()` L3747, `say()` L841 | Gherkin REQ-IWI-034 | — | Automática |
| REQ-IWI-035 | `drawSide()` L3662–L3677 | Gherkin REQ-IWI-035 | — | Manual |

## Certificación del desarrollador

Definición de terminado de la parte IWI: los 35 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 5 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 35 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
