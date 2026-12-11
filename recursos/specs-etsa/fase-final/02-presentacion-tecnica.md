## Qué se especifica

- **Parte:** TEC · Presentación técnica (resolución, escalado, fuente, audio, cámara, sprites)
- **Alcance:** separación entre los datos y la lógica del juego (REQ-TEC-041 a REQ-TEC-049: el contenido se puede modificar, agregar y ajustar editando datos), resolución, escalado y orientación, paso de tiempo, hit-stop, temblor, fuente de píxeles, audio y música sintetizados, foco, cámara, orden de dibujo y construcción de sprites, en todas las etapas.
- **Fuera de alcance:** el contenido de la pelea con Iwia (ver 12g) y de cada nivel (ver 12 a 12f); los valores, textos y mapas concretos están en cada parte.
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `createGame()` L497–L565, L711–L767, L4188–L4260, L4421–L4495; para REQ-TEC-041 a REQ-TEC-048: decisión de Luis 2026-12-11 (la Page no los tiene); para REQ-TEC-049: Decisión de Luis 2026-12-11, OBS-30.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Contenido modificable (decisión de Luis 2026-12-11)
Luis pidió que se puedan modificar, agregar y ajustar los personajes, los diálogos, las escenas, los obstáculos y, en general, todo el contenido. En estas specs eso se exige así:
- **Script de lógica:** código GDScript del motor del juego (movimiento, combate, IA, flujo de etapas, dibujo). No contiene contenido.
- **Dato:** archivo o recurso estructurado de Godot (.tres, .tscn, .json o tabla de datos) que describe contenido: personajes y sus parámetros, textos, mapas y escenas, obstáculos, objetos y armas.
- Los datos originales de la entrega reproducen la Page más las decisiones de Luis (REQ-TEC-047); modificarlos se refleja en el juego sin tocar la lógica (REQ-TEC-048).
- Las modificaciones de contenido son para que el equipo edite archivos de datos del proyecto en Godot sin tocar la lógica; no incluyen mods externos en el build exportado ni un editor dentro del juego (OBS-29, confirmada por Luis el 2026-12-11).
- Si un archivo de datos falta o un valor es inválido, el juego se comporta según el build (REQ-TEC-049; decisión de Luis 2026-12-11, OBS-30).
- Estos requisitos son de arquitectura: no describen un comportamiento del prototipo, así que su estado es "Vigente" y mandan siempre. Un comportamiento que el juego no tiene todavía (p. ej. un ataque nuevo) sigue necesitando código; qué es un "parámetro menor" y un "archivo crítico", y qué valor por defecto se usa, lo decidió Luis el 2026-12-11 (PEND-15, cerrado; ver REQ-TEC-049).

## Requisitos

### REQ-TEC-001 · Resolución nativa
- **EARS:** El juego deberá dibujar cada cuadro en un lienzo interno de 320 × 180 píxeles (16:9).
- **Fuente:** `W = 320, H = 180` L499, cabecera L9 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el juego está corriendo en cualquier escena
  Cuando capturo el búfer interno antes del escalado
  Entonces mide 320 × 180 píxeles
  ```
- **Verificación:** Automática.
- **Fidelidad:** todo el arte de la Page se dibuja sobre `scr = mk(W, H)`.

### REQ-TEC-002 · Tamaño de tile y de personajes
- **EARS:** El juego deberá usar tiles de 16 × 16 px en los mapas y el sprite de Etsa de 23 × 32 px con los pies en el punto (x, y) del personaje.
- **Fuente:** `TS = 16` L499, `EF` L46–L56, `drawEtsa()` L631–L633 (`drawImage(im, -11, -31)`) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está en el mapa del Nivel 1
  Cuando mido su sprite y una casilla del mapa
  Entonces el sprite ocupa 23 × 32 px con su píxel inferior en la fila y del personaje y desplazado 11 px a la izquierda de x
  Y cada casilla ocupa 16 × 16 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** Etsa se ve del mismo tamaño relativo frente a árboles y troncos que en la Page.

### REQ-TEC-003 · Escalado con vecino más cercano
- **EARS:** El juego deberá escalar el lienzo interno a la ventana sin suavizado (vecino más cercano) y rellenar con negro el área sobrante.
- **Fuente:** `render()` L4257–L4258, `imageRendering: "pixelated"` L4519, `resize()` L4449–L4465 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que la ventana mide 1280 × 720
  Cuando muestro cualquier escena
  Entonces cada píxel interno se ve como un bloque de 4 × 4 píxeles sin bordes borrosos
  Y las bandas fuera del área del juego son negras (#000)
  ```
- **Verificación:** Ambas.
- **Fidelidad:** bordes de píxel nítidos como en la Page.

### REQ-TEC-004 · Escala entera en escritorio
- **EARS:** Mientras el dispositivo no es táctil ni de pantalla ajustada, cuando el factor de ajuste es ≥ 1, el juego deberá usar el mayor factor de escala entero que quepa y centrar la imagen.
- **Fuente:** `resize()` L4460 (`K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit)`), `isTight()` L4440–L4444 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un navegador o ventana de escritorio con puntero fino de 1000 × 700 px internos
  Cuando el juego calcula la escala
  Entonces usa escala 3 (floor(min(1000/320, 700/180)))
  Y la imagen queda centrada con bandas negras
  ```
- **Verificación:** Automática.
- **Fidelidad:** en escritorio el pixel art no se deforma.

### REQ-TEC-005 · Escala fraccional en pantallas ajustadas o táctiles
- **EARS:** Mientras el dispositivo es táctil o la altura visible es < 400 px con ancho ≥ alto, el juego deberá usar el factor de escala fraccional que encaje en el área disponible.
- **Fuente:** `isTight()` L4440–L4444, `resize()` L4452–L4464 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un celular en horizontal
  Cuando el juego calcula la escala
  Entonces la imagen ocupa el máximo posible del área útil sin recortarse
  ```
- **Verificación:** Manual.
- **Fidelidad:** en celular el juego llena el área visible, como pidió Luis en la conversación.

### REQ-TEC-006 · Márgenes laterales para controles táctiles
- **EARS:** Mientras se usan controles táctiles en horizontal, el juego deberá reservar a la izquierda max(88, min(120, ancho·0,14)) px CSS, a la derecha max(100, min(128, ancho·0,14)) px CSS más max(48, ancho·0,06) px CSS de margen seguro, y respetar los "safe-area insets".
- **Fuente:** `touchNeed()` L4279–L4281, `rightSafe()` L4439, `safeInsets()` L4266–L4277, `resize()` L4457–L4463 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un celular de 800 × 360 px CSS en horizontal sin insets
  Cuando el juego se ajusta
  Entonces deja 112 px a la izquierda y 112 + 48 px a la derecha para los controles
  Y el área de juego se centra en el espacio restante
  ```
- **Verificación:** Automática (cálculo) + Manual (vista).
- **Fidelidad:** los botones táctiles no tapan el área de juego.

### REQ-TEC-007 · Pantalla vertical en táctil
- **EARS:** Mientras el dispositivo es táctil y el alto es mayor que el ancho, el juego deberá detener la actualización y mostrar sobre fondo #0e0a08 un celular animado que gira y los textos "Gira tu celular" y "El juego se juega en horizontal".
- **Fuente:** `vertical()` L4264, `frame()` L4488, `drawTouch()` L4389–L4394 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un celular en vertical con el juego en el Nivel 1
  Cuando pasan 5 segundos
  Entonces el tiempo de partida no avanza y veo "Gira tu celular" y "El juego se juega en horizontal"
  Cuando giro el celular a horizontal
  Entonces el juego continúa desde el mismo estado
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma pantalla de aviso que la Page.

### REQ-TEC-008 · Paso de tiempo acotado
- **EARS:** El juego deberá limitar el paso de tiempo de cada cuadro a un máximo de 0,05 s.
- **Fuente:** `frame()` L4486 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el juego estuvo congelado 2 s (por ejemplo, la ventana sin foco)
  Cuando se procesa el siguiente cuadro
  Entonces la simulación avanza como máximo 0,05 s en ese cuadro
  ```
- **Verificación:** Automática.
- **Fidelidad:** tras un tirón no hay saltos de posición.

### REQ-TEC-009 · Congelamiento por impacto (hit-stop)
- **EARS:** Cuando ocurre un impacto con congelamiento, el juego deberá detener la lógica de juego durante el mayor valor pendiente: 0,05 s por golpe crítico, 0,035 s por golpe de Nanki, 0,04 s al recibir daño y 0,05 s por parada.
- **Fuente:** `stop` en `hitE()` L1531–L1533, `hurtP()` L1560, parada L1796, `frame()` L4488 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a una sombra con el Nanki
  Cuando el golpe conecta
  Entonces la lógica de juego se detiene 0,035 s y luego sigue
  ```
- **Verificación:** Automática.
- **Fidelidad:** el golpe "pesa" igual que en la Page.

### REQ-TEC-010 · Temblor de cámara
- **EARS:** Cuando un evento fija un temblor de intensidad s, el juego deberá desplazar la vista al azar entre −s y +s píxeles en cada eje y reducir s a razón de 25 por segundo hasta 0.
- **Fuente:** `shake` L4213, `drawTop()` L3555 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que un tronco me arrastra y caigo al río (temblor por daño = 4)
  Cuando pasan 0,16 s
  Entonces el temblor llegó a 0 y la vista deja de moverse
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismo temblor que en la Page en daño, golpes críticos y emboscada.

### REQ-TEC-011 · Fuente de píxeles propia
- **EARS:** El juego deberá dibujar todo texto con la fuente de glifos de la Page (`GLY`, 5 × 7 más descendentes y tildes), a escala 1 si el tamaño pedido es < 13, 2 si es de 13 a 25 y 4 si es ≥ 26, con una sombra #120a06 desplazada 1 px a la derecha y abajo.
- **Fuente:** `GLY` L518, `fsc()` L523, `tw()` L525, `timg()` L527–L534, `tx()` L536–L542 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el texto "ETSA" del título (tamaño 30)
  Cuando lo dibujo
  Entonces cada píxel del glifo se ve como un bloque de 4 × 4 px internos con su sombra oscura
  ```
- **Verificación:** Automática (comparación de imagen) + Manual.
- **Fidelidad:** las letras son idénticas a las de la Page.

### REQ-TEC-012 · Caracteres sin glifo propio
- **EARS:** Cuando un carácter no tiene glifo propio, el juego deberá usar el glifo de su letra base sin tilde (descomposición NFD) y, si tampoco existe, el glifo "?".
- **Fuente:** `glyph()` L521 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un texto con un carácter sin glifo y con letra base existente
  Cuando lo dibujo
  Entonces se ve la letra base
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismas sustituciones que en la Page.

### REQ-TEC-013 · Ajuste de líneas por palabras
- **EARS:** Cuando un texto supera el ancho máximo de su caja, el juego deberá partirlo por espacios, sin cortar palabras, en líneas que no superen ese ancho.
- **Fuente:** `wrapT()` L544–L548 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el consejo del Nivel 1 en el cartel superior (ancho 290 px)
  Cuando se dibuja
  Entonces ocupa como máximo 2 líneas y ninguna palabra queda cortada
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismos cortes de línea que la Page.

### REQ-TEC-014 · Audio sintetizado
- **EARS:** El juego deberá producir todos los sonidos con osciladores (seno, cuadrada, sierra, triángulo) y ruido blanco filtrado en paso banda, con ataque exponencial y caída exponencial, a través de un volumen maestro de 0,7.
- **Fuente:** `ensureAudio()` L713–L718, `tone()` L719–L722, `noise()` L723–L726 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que inicio el juego y pulso una tecla
  Cuando suena el disparo de un dardo
  Entonces es un tono triangular de 1400 Hz de 0,05 s que baja 700 Hz más un ruido de 0,05 s centrado en 3000 Hz
  ```
- **Verificación:** Ambas.
- **Fidelidad:** timbre y altura reconocibles iguales a la Page (ver tabla de sonidos).

### REQ-TEC-015 · Audio tras la primera interacción
- **EARS:** El juego deberá activar el audio con la primera pulsación de tecla o toque/clic del jugador.
- **Fuente:** `onKD()` L4469, `onPD()` L4471 (`ensureAudio()`) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el juego acaba de cargar
  Cuando pulso cualquier tecla
  Entonces la música del título empieza a sonar
  ```
- **Verificación:** Manual.
- **Fidelidad:** como en la Page, no suena nada hasta interactuar.

### REQ-TEC-016 · Silencio con M
- **EARS:** Cuando el jugador pulsa M en cualquier escena, el juego deberá alternar el volumen maestro entre 0 y 0,7 y, mientras está en silencio en una escena jugable, mostrar "Silencio (M)" (teclado) o "Silencio" (táctil) arriba a la derecha.
- **Fuente:** `update()` L4217, `hud()` L3751 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1 con sonido
  Cuando pulso M
  Entonces no se oye nada y aparece "Silencio (M)" bajo el reloj
  Cuando pulso M otra vez
  Entonces vuelve el sonido y desaparece el aviso
  ```
- **Verificación:** Ambas.
- **Fidelidad:** texto gris #a89878 alineado a la derecha en x = 280, y = 16.

### REQ-TEC-017 · Música por escena
- **EARS:** El juego deberá tocar una música de pasos (ciclo de 16 pasos) cada 0,3 s, o en la pelea con Iwia cada 0,21 s (fase 1), 0,17 s (fase 2) y 0,15 s (furia), con los patrones de la tabla según la escena: título y créditos, cinemática y campamento, motivo de la paloma, vista desde arriba y pelea con Iwia.
- **Fuente:** `music()` L4189–L4208, `PEN` L767, `MOT` L748, `BOSSB` L749 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la vista desde arriba del Nivel 1 con 0 aves revividas
  Cuando escucho 4,8 s
  Entonces suena una nota triangular de 220 Hz cada 4 pasos y una nota seno en los pasos 6 y 14
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma melodía pentatónica que en la Page.

### REQ-TEC-018 · Pausa al perder el foco
- **EARS:** Mientras se juega (vista desde arriba sin capa abierta), cuando la ventana pierde el foco, el juego deberá soltar todas las teclas y botones y abrir la pausa.
- **Fuente:** `onBlur()` L4476 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy jugando el Nivel 1
  Cuando cambio a otra ventana y vuelvo
  Entonces el juego está en "PAUSA" y Etsa no se mueve sola
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma conducta que la Page.

### REQ-TEC-019 · Sin menú contextual ni desplazamiento
- **EARS:** El juego deberá bloquear el menú contextual del clic derecho, el desplazamiento de la página y la acción por defecto de flechas, Espacio, Tab y Retroceso.
- **Fuente:** `noCtx` L4477, `lockPage()` L4445, `onKD()` L4469, `noTouch` L4474 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando hago clic derecho o pulso Tab
  Entonces no aparece menú del sistema y el foco no sale del juego
  ```
- **Verificación:** Manual.
- **Fidelidad:** en Godot equivale a capturar esas entradas dentro del juego.

### REQ-TEC-020 · Partículas y textos flotantes acotados
- **EARS:** El juego deberá mantener como máximo 400 partículas y 60 textos flotantes; cada texto flotante dura 0,8 s, sube 18 px/s, se desplaza al azar ±3 px en x al nacer y se desvanece en sus últimos 0,4 s.
- **Fuente:** `burst()` L874, `flo()` L875, `update()` L4216, `drawTop()` L3610 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a muchos enemigos a la vez
  Cuando cuento partículas y números de daño
  Entonces nunca hay más de 400 partículas ni más de 60 números
  ```
- **Verificación:** Automática.
- **Fidelidad:** números de daño con la misma vida y subida que la Page.

### REQ-TEC-021 · Generador pseudoaleatorio con semilla para mapas
- **EARS:** El juego deberá generar cada mapa con el generador con semilla de la Page (`sr()`, variante mulberry32) iniciado con la misma semilla que la Page para ese nivel (tutorial 3, Nivel 1 11, Nivel 2 23, Nivel 3 37, Nivel 4 41, Nivel 5 53, Nivel 6 67), de modo que cada casilla del mapa (terreno, árboles, rocas, palmeras, matas y flores) sea igual a la del prototipo; en los Niveles 1 a 6 el mapa sale del mapa de texto del nivel (ver 12 a 12f) y la semilla solo decide qué árboles de la Amazonía Alta pasan a ser roca (30 %).
- **Fuente:** `sr()` L507, `genMap()` L991, `genNew()` L1292–L1303, `paintMap()` L1216; decisión de Luis 2026-12-06 (PEND-02) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el volcado de referencia del mapa del Nivel 1 tomado de la Page (semilla 11)
  Cuando genero el mapa del Nivel 1 en el juego y leo sus casillas
  Entonces las 1120 casillas (70 × 16) son iguales a las del volcado, una por una
  Y lo mismo pasa con el mapa del tutorial (semilla 3, 26 × 11 casillas) y con los mapas de los Niveles 2 a 6
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa igual casilla por casilla; el volcado de referencia sale de la Page con su lectura de mapa (`window.__etsa.map()`). Este requisito cubre solo la generación de mapas, no el azar del combate.

### REQ-TEC-022 · Orden de dibujo por profundidad
- **EARS:** Mientras está la vista desde arriba, el juego deberá dibujar enemigos, Etsa y personajes/objetos interactivos ordenados por su coordenada y de menor a mayor.
- **Fuente:** `drawTop()` L3574–L3580 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una sombra está justo debajo de Etsa en pantalla
  Cuando se dibuja el cuadro
  Entonces la sombra se dibuja encima de Etsa
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismo solapamiento que en la Page.

### REQ-TEC-023 · Copas de árboles encima de los personajes
- **EARS:** Mientras Etsa está bajo una copa de árbol (|dx| < 22 px y entre 28 px arriba y 34 px abajo del punto de la copa), el juego deberá dibujar esa copa al 35 % de opacidad y redibujar a Etsa al 55 % con un óvalo claro (8 × 15 px, rgba(255,246,200,0,55)).
- **Fuente:** `drawTop()` L3588–L3597 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa camina bajo un árbol de la orilla
  Cuando está debajo de la copa
  Entonces la copa se vuelve translúcida y Etsa se ve con un contorno claro
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma transparencia que en la Page.

### REQ-TEC-024 · Cámara que sigue a Etsa
- **EARS:** Mientras está la vista desde arriba, el juego deberá mover la cámara hacia (x de Etsa − 160, y de Etsa − 10 − 90) con interpolación de factor min(1, dt·8) por cuadro, sin salir de los bordes del mapa.
- **Fuente:** `updTop()` L1838, `loadLevel()` L1517 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa camina hacia la derecha en el Nivel 1
  Cuando se detiene
  Entonces la cámara la alcanza suavemente y queda centrada salvo cerca de los bordes del mapa
  ```
- **Verificación:** Automática.
- **Fidelidad:** misma suavidad de cámara que la Page.

### REQ-TEC-025 · Sprites desde cadenas de píxeles
- **EARS:** El juego deberá construir los sprites de Etsa (9 cuadros), Yápankam (cuadros de `DOVE`, con y sin collar) e Iwia v16 (2 cuadros quieto, 4 caminando, 46 × 53 px) a partir de las cadenas de píxeles y paletas `EPAL`, `DPAL`, `IW16_PAL` de la Page.
- **Fuente:** `EF` L47, `DOVE` L57, `DPAL` L58, `EPAL` L59, `IW16_DAT` L2151–L2153, `spr()` L551 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el cuadro 0 de Etsa
  Cuando lo comparo con el de la Page
  Entonces coincide píxel por píxel en posición y color
  ```
- **Verificación:** Automática (comparación de imagen).
- **Fidelidad:** sprites idénticos.

### REQ-TEC-026 · Destello blanco y parpadeo de Etsa
- **EARS:** Mientras Etsa fue herida hace menos de 0,1 s (destello > 0,15 de 0,25), el juego deberá dibujarla en blanco sólido; y mientras es invulnerable sin estar en dash, ocultarla en cuadros alternos de 0,05 s.
- **Fuente:** `drawPlayerTop()` L3241–L3244, `EWH` L557 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una sombra toca a Etsa
  Cuando pasa el primer 0,1 s
  Entonces Etsa se ve blanca y luego parpadea durante 0,7 s
  ```
- **Verificación:** Manual.
- **Fidelidad:** mismo efecto que la Page.

### REQ-TEC-027 · Sin ganchos de prueba en el build de release
- **EARS:** El juego no deberá incluir en el build de release ninguno de los ganchos de prueba de REQ-TEC-028 a REQ-TEC-034 y REQ-TEC-040 (ni su código en el paquete exportado).
- **Fuente:** `DEBUG` L772, `window.__etsa` L4497; decisión de Luis 2026-12-06 (PEND-01) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el build de release exportado
  Cuando una prueba de humo intenta leer el estado, leer el mapa o saltar a una etapa
  Entonces ninguna de esas capacidades existe
  Y el paquete exportado no contiene el código de los ganchos
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja: `window.__etsa` solo se expone si `DEBUG` (`?debug=1`, L772 y L4497) y el registro de enemigos solo se escribe con `DEBUG` (L1343); en release no hay ganchos a la vista. La Page es un solo archivo, así que su código sigue dentro de él; en Godot el paquete de release se exporta sin los ganchos.

### REQ-TEC-028 · Gancho: leer el estado de la partida
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba pide el estado, el juego deberá devolver la escena actual, la capa abierta, el índice de etapa, la vida, el tiempo de partida, el número de entidades, el paso del tutorial, el paso pendiente del tutorial, si la salida está abierta, qué plumas están revividas, el nivel y las aves revividas.
- **Fuente:** `state()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración con el Nivel 1 empezado
  Cuando una prueba pide el estado
  Entonces recibo la escena, la capa, el índice de etapa 3, la vida, el tiempo, el número de entidades, el estado de las plumas, el nivel y las aves, y la partida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `state()` de `window.__etsa` sin el dato de vida de Iwia (fuera de alcance).

### REQ-TEC-029 · Gancho: leer el mapa
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba pide el mapa, el juego deberá devolver todas las casillas, el ancho y el alto, la posición de la salida, los personajes y objetos (posición y tipo) y el último punto seguro.
- **Fuente:** `map()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración con el Nivel 1 empezado
  Cuando una prueba pide el mapa
  Entonces recibo 70 × 16 casillas, la salida, los personajes y objetos y el último punto seguro, y la partida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `map()` de `window.__etsa`; sus campos de troncos, islas, jaulas, ojo de piedra y arena vienen vacíos o sin uso porque esas mecánicas ya no existen en los niveles nuevos (ver OBS-24).

### REQ-TEC-030 · Gancho: leer jugador, partida y entidades
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá devolver los datos de Etsa (posición y arma), los de la partida (recursos y progreso), los enemigos vivos, los personajes y las plumas.
- **Fuente:** `P`, `R()`, `ents()`, `npcs()`, `feas()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el Nivel 1
  Cuando una prueba pide los datos de Etsa y de la partida
  Entonces recibo su posición, su arma, su vida, sus chontaduros y sus dardos, y la partida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `P`, `R()`, `ents()`, `npcs()` y `feas()` de `window.__etsa`.

### REQ-TEC-031 · Gancho: saltar a una etapa y mover a Etsa
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba pide ir a una etapa en alcance, el juego deberá empezar esa etapa con el progreso simulado de REQ-FLU-004; y cuando pide mover a Etsa a una posición, ponerla ahí.
- **Fuente:** `go()` L4496, `preset()` L891–L904, `warp()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el título
  Cuando una prueba pide ir a la etapa 3 (Amazonía Baja · Nivel 1)
  Entonces empieza el Nivel 1 con Nv 2, 104/104, 3 chontaduros y 3 llamadas
  Y al pedir mover a Etsa a (100, 120) px, Etsa queda en (100, 120)
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `go(i)` y `warp(x, y)` de `window.__etsa`.

### REQ-TEC-032 · Gancho: forzar eventos de la partida
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá completar la etapa actual, llamar a Yápankam, cerrar las capas abiertas con sus avisos y carteles, y leer el estado del campamento (aves nuevas, ofertas y selección).
- **Fuente:** `done()`, `dove()`, `clearOv()`, `camp()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el Nivel 1
  Cuando una prueba pide completar la etapa
  Entonces aparece el campamento y la prueba puede leer sus aves nuevas, sus ofertas y la selección
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `done()`, `dove()`, `clearOv()` y `camp()` de `window.__etsa`.

### REQ-TEC-033 · Gancho: tutorial y cinemáticas
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá fijar o iniciar un paso del tutorial, saltar el tutorial, devolver el estado de la cinemática (cuál es, toma, línea, texto, amuleto en vuelo, amuleto entregado, destello y collar) y saltar a una toma y línea.
- **Fuente:** `tut()`, `tutGo()`, `tutSkip()`, `cineSt()`, `cineTo()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en La verdad
  Cuando una prueba pide saltar a la toma 4, línea 2
  Entonces la cinemática muestra "Lleva este amuleto. Cuando de verdad me necesites, llámame y vendré." y la prueba puede leer el estado del amuleto
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `tut()`, `tutGo()`, `tutSkip()`, `cineSt()` y `cineTo()` de `window.__etsa`.

### REQ-TEC-034 · Gancho: controles táctiles
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá activar o desactivar el modo táctil, devolver la lista de botones táctiles y su disposición (joystick, zonas, márgenes y área de juego), y devolver el botón resaltado.
- **Fuente:** `touch()`, `touchLay()`, `setTouch()`, `hl()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el Nivel 1
  Cuando una prueba activa el modo táctil y pide la disposición
  Entonces recibo los botones táctiles con su posición y el área de juego, y el botón resaltado
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `touch()`, `touchLay()`, `setTouch()` y `hl()` de `window.__etsa`.

### REQ-TEC-040 · Gancho: niveles y pelea con Iwia
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá devolver el plan de enemigos del nivel (cantidad, reparto por grupo y oleada, estado de cada emboscada o subregión, jaula del mini jefe y si las emboscadas están superadas) y la posición, el destino y el destello de la segunda barra de Iwia.
- **Fuente:** `nl()`, `iwp()` L4496 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el Nivel 1
  Cuando una prueba pide el plan de enemigos
  Entonces recibe 12 enemigos repartidos en 3, 5 y 4, y el estado de la emboscada
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `nl()` e `iwp()` de `window.__etsa`.

### REQ-TEC-035 · Rugido y gruñido de Iwia
- **EARS:** El juego deberá sonar el rugido grande de Iwia al empezar la pelea y al pasar a la fase 2, el rugido normal al enfurecerse y al preparar el aliento, y el gruñido al preparar el golpe al suelo o el barrido, con los parámetros de la tabla.
- **Fuente:** `roar()` L729–L734, `growl()` L735, `startSide()` L1949, `hitIw()` L1973, L1977, `updSide()` L2029 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza la pelea con Iwia con sonido
  Cuando escucho el primer segundo
  Entonces suena un rugido grave largo (1,6 s) mezclado con ruido
  ```
- **Verificación:** Manual.
- **Fidelidad:** sonido original hecho en código, inspirado en las referencias del equipo sin usar sus archivos (créditos).

### REQ-TEC-036 · Aleteo al revivir un ave
- **EARS:** Cuando un ave revive, el juego deberá sonar el aleteo de la tabla además de su canto.
- **Fuente:** `revive()` L1629, `flap()` L736 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que soplo una pluma hasta el final
  Cuando el ave revive
  Entonces oigo un aleteo de 6 golpes además del canto
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-TEC-037 · Pasos sobre hojas
- **EARS:** Mientras Etsa camina sin dash en la vista desde arriba o en el suelo de la pelea con Iwia, el juego deberá sonar un paso sobre hojas cada 0,3 s.
- **Fuente:** `footstep()` L738–L742, `updTop()` L1772, `updSide()` L2001 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que camino 3 s en el Nivel 1
  Cuando cuento los pasos que suenan
  Entonces oigo 10 pasos, y ninguno durante un dash
  ```
- **Verificación:** Ambas.
- **Fidelidad:** —

### REQ-TEC-038 · Goteo de selva en el Nivel 2
- **EARS:** Mientras se juega el Nivel 2 sin capa abierta y con sonido, el juego deberá sonar el goteo de la tabla.
- **Fuente:** `ambience()` L743–L745 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 2
  Cuando me quedo quieto 5 s
  Entonces oigo gotas agudas sueltas que caen de tono
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-TEC-039 · Crepitar de fuego en cinemáticas
- **EARS:** Mientras corre una toma de cinemática con fuego (la aldea ardiendo de Pesadilla y de La verdad) y hay sonido, el juego deberá sonar el crepitar de la tabla.
- **Fuente:** `ambience()` L746 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo la primera toma de Pesadilla
  Cuando escucho
  Entonces oigo chasquidos de fuego que paran al cambiar a la toma siguiente
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-TEC-041 · Contenido separado de la lógica
- **EARS:** El juego deberá guardar todo su contenido (personajes, diálogos y textos, escenas, niveles y mapas, obstáculos, objetos y armas) en archivos de datos o recursos estructurados del proyecto Godot (.tres, .tscn, .json o tablas de datos), separados de los scripts de lógica del motor del juego y sin ese contenido escrito dentro de ellos.
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el proyecto del juego con sus scripts de lógica y su carpeta de datos
  Cuando reviso los scripts de lógica
  Entonces ninguno contiene textos que se muestren al jugador, valores de ajuste de las tablas de estas specs ni mapas de nivel
  Y cada uno de esos textos, valores y mapas está en un archivo de datos o recurso estructurado
  ```
- **Verificación:** Automática (escaneo de los scripts de lógica contra las tablas de valores y textos de estas specs) + Manual (revisión del reparto de carpetas).
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. El formato exacto de cada archivo lo elige la fábrica; lo exigido es que sea un archivo de datos o recurso editable y no un script.

### REQ-TEC-042 · Personajes y sus parámetros en datos
- **EARS:** El juego deberá leer de datos editables a Etsa, los enemigos, los jefes (Emboscado de corteza e Iwia), las aves, los personajes no jugables, sus sprites y retratos y sus parámetros (vida, daño, velocidad, alcance y tiempos).
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los datos originales
  Cuando cambio en el archivo de datos de Etsa su vida máxima de 100 a 150 y abro el juego
  Entonces la barra de vida de Etsa se llena con 150 y ningún script de lógica cambió
  ```
- **Verificación:** Automática.
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. Los sprites y retratos se leen de recursos (imágenes o definiciones de dibujo) y no de scripts.

### REQ-TEC-043 · Diálogos y textos en datos
- **EARS:** El juego deberá leer de datos editables todos sus diálogos y textos (códices, avisos, interfaz, menús, ayuda, cinemáticas y créditos), con sus variantes táctiles.
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los datos originales
  Cuando cambio en el archivo de textos "Gracias por jugar" por otro texto y abro los créditos
  Entonces los créditos muestran el texto nuevo y ningún script de lógica cambió
  ```
- **Verificación:** Automática.
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. El texto nuevo lo escribe quien edita el dato: el juego no lo valida. Los textos originales se copian literalmente de la Page (REQ-TEC-047).

### REQ-TEC-044 · Escenas, niveles y mapas en datos
- **EARS:** El juego deberá leer de datos editables la lista y el orden de las etapas, los mapas de texto de los niveles, los grupos, oleadas y emboscadas de enemigos, las subregiones, los puntos de aparición, las salidas y las tomas de las cinemáticas.
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los datos originales
  Cuando cambio en el mapa del Nivel 2 una casilla de roca por suelo libre y entro al Nivel 2
  Entonces Etsa puede pisar esa casilla y ningún script de lógica cambió
  ```
- **Verificación:** Automática.
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. Incluye el reparto de enemigos de REQ-NIV-002 y REQ-NIV-003.

### REQ-TEC-045 · Obstáculos, objetos y armas en datos
- **EARS:** El juego deberá leer de datos editables los obstáculos (espinas, derrumbes, compuertas, agua, árboles y rocas), los objetos (chontaduros, plumas, cofre, jaula) y las armas, con sus parámetros (daño, alcance, tiempos y cantidades).
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los datos originales
  Cuando cambio en los datos el daño de las espinas del suelo de 6 a 10 y piso unas espinas
  Entonces pierdo 10 de vida y ningún script de lógica cambió
  ```
- **Verificación:** Automática.
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. El daño de 6 sale de REQ-NIV-013.

### REQ-TEC-046 · Agregar contenido sin tocar la lógica
- **EARS:** Cuando se agrega a los datos un elemento nuevo de un tipo que el juego ya soporta (otro enemigo con un comportamiento existente, otro diálogo, otro códice, otro obstáculo de un tipo existente u otro mapa de nivel), el juego deberá cargarlo y usarlo sin cambiar ningún script de lógica.
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los datos originales
  Cuando agrego en los datos del Nivel 1 un grupo más de sombras en una zona libre y abro el Nivel 1
  Entonces el nivel muestra ese grupo y la cuenta de enemigos del nivel lo incluye, sin cambios en los scripts de lógica
  ```
- **Verificación:** Automática.
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. Un comportamiento que el juego no tiene todavía (por ejemplo un enemigo con un ataque nuevo) sí necesita código: ver OBS-29.

### REQ-TEC-047 · Datos iniciales fieles al prototipo
- **EARS:** Cuando el juego arranca con los archivos de datos originales de la entrega, el juego deberá reproducir los valores, textos, mapas y comportamientos de la Page, con las decisiones de Luis del 2026-12-06 y del 2026-12-11 ya aplicadas.
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los archivos de datos originales de la entrega, sin modificar
  Cuando ejecuto los criterios de aceptación de las partes 01 a 13 y la prueba jugable manual
  Entonces todos pasan
  ```
- **Verificación:** Automática + Manual (comparación lado a lado con la Page).
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. Esta es la configuración con la que se certifica la entrega (DOD-12).

### REQ-TEC-048 · Cambiar los datos se refleja sin tocar la lógica
- **EARS:** Cuando el equipo cambia un parámetro, un texto, una escena o un obstáculo en los archivos de datos, el juego deberá mostrar ese cambio en la siguiente ejecución sin que cambie ni haga falta recompilar ningún script de lógica.
- **Fuente:** Decisión de Luis 2026-12-11 (contenido modificable por datos) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con los datos originales y la suma de verificación de cada script de lógica
  Cuando cambio un parámetro, un texto, una escena y un obstáculo en los archivos de datos y abro el juego
  Entonces veo los cuatro cambios en el juego
  Y la suma de verificación de cada script de lógica es la misma que antes
  ```
- **Verificación:** Automática (una prueba por categoría: REQ-TEC-042 a REQ-TEC-045) + Manual (los cuatro cambios a la vista).
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar; manda este requisito y se marca Vigente. Es la prueba que el desarrollador ejecuta y anota en la certificación (DOD-12). Después de la prueba se restauran los datos originales.

### REQ-TEC-049 · Archivo de datos faltante o valor inválido
- **EARS:** Cuando falta un archivo de datos requerido o un campo trae un valor inválido o vacío, el juego deberá: en el build de depuración, detener la carga o reportar un error que nombre explícitamente el archivo y el campo que falló; y en el build de release, no colgarse ni fallar en silencio, sino usar el valor por defecto de las tablas de valores de estas specs (el del prototipo) si falta o es inválido un parámetro menor (número o campo opcional: parámetro de ajuste, color, duración o texto secundario), y mostrar el aviso legible "No se pudieron cargar los datos del juego. Reinstala o verifica los archivos." si falta un archivo crítico (mapas o escenas de niveles, archivo principal de diálogos y de interfaz, o definiciones de personajes y jefes).
- **Fuente:** Decisión de Luis 2026-12-11, OBS-30; decisión de Luis 2026-12-11 (PEND-15) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el que falta un archivo de datos requerido
  Cuando abro el juego
  Entonces la carga se detiene o aparece un error que nombra explícitamente ese archivo
  Dado un build de depuración en el que un campo de un archivo de datos trae un valor inválido o vacío
  Cuando abro el juego
  Entonces la carga se detiene o aparece un error que nombra explícitamente ese archivo y ese campo
  Dado un build de release en el que falta o es inválido un parámetro menor (por ejemplo una duración o un color)
  Cuando abro el juego y juego esa parte
  Entonces el juego no se cuelga ni falla en silencio y usa el valor por defecto de las tablas de valores de estas specs
  Dado un build de release en el que falta el archivo de mapas de un nivel
  Cuando abro el juego
  Entonces el juego no se cuelga ni falla en silencio y muestra "No se pudieron cargar los datos del juego. Reinstala o verifica los archivos."
  ```
- **Verificación:** Automática (con archivos de datos preparados para la prueba, que luego se restauran) + Manual (el error y el aviso a la vista).
- **Fidelidad:** Requisito de arquitectura del juego en Godot: la Page tiene todo escrito en un solo archivo de código, así que no hay equivalente que copiar. Decisión de Luis 2026-12-11 (PEND-15, cerrado): archivos críticos = mapas/escenas de niveles, archivo principal de diálogos/UI y definiciones de personajes/jefes; parámetros menores = números o campos opcionales faltantes o inválidos (parámetros de ajuste, colores, duraciones, textos secundarios), que toman el valor por defecto de las tablas de estas specs; en depuración el error nombra el archivo y el campo.

## Propiedades e invariantes

- **P-TEC-01 (acotación):** el búfer interno siempre mide 320 × 180, en todas las escenas.
- **P-TEC-02 (acotación):** dt por cuadro ∈ [0; 0,05] s.
- **P-TEC-03 (acotación):** partículas ≤ 400 y textos flotantes ≤ 60 en todo momento.
- **P-TEC-04 (seguridad):** con la misma semilla, la generación del mapa es determinista.
- **P-TEC-05 (seguridad):** el mapa del tutorial y los de los niveles 1 a 6 son idénticos casilla por casilla a los de la Page.
- **P-TEC-06 (seguridad):** el build de release no contiene ningún gancho de prueba (REQ-TEC-028 a REQ-TEC-034 y REQ-TEC-040).
- **P-TEC-07 (seguridad):** leer con un gancho no cambia la partida; los ganchos de acción (saltar, mover, completar, llamar, cerrar capas, fijar paso, modo táctil) solo existen en depuración.
- **P-TEC-08 (seguridad):** ningún script de lógica contiene textos mostrados al jugador, valores de ajuste ni mapas del juego: todo eso vive en archivos de datos o recursos.
- **P-TEC-09 (causalidad):** todo cambio válido en un archivo de datos se ve en el juego en la siguiente ejecución, y no cambia ningún script de lógica.
- **P-TEC-10 (seguridad):** con los archivos de datos originales de la entrega, el juego cumple los criterios de las partes 01 a 13 (equivale a la Page más las decisiones de Luis).
- **P-TEC-11 (seguridad):** un archivo de datos faltante o un valor inválido nunca deja el juego colgado ni falla en silencio: en depuración se detiene o se reporta con archivo y campo, y en release se usa un valor seguro por defecto o se muestra un aviso legible.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Resolución interna | 320 × 180 | px | L499 | Vigente |
| Tile | 16 × 16 | px | `TS` L499 | Vigente |
| Sprite de Etsa | 23 × 32 (9 cuadros: 0 quieto, 1–4 caminar de lado, 5–8 caminar de frente) | px | L46 | Vigente |
| Sprite Iwia v16 | 46 × 53; quieto 2 cuadros a 1,8 cps, caminar 4 cuadros a 7 cps; dibujado a 2× | px | L2147–L2170 | Vigente |
| Escala texto | 1 si tamaño < 13; 2 si 13–25; 4 si ≥ 26 | factor | `fsc()` L523 | Vigente |
| Sombra del texto | #120a06, desplazada +1, +1 | color/px | `timg()` L532 | Vigente |
| Paso de tiempo máximo | 0,05 | s | L4486 | Vigente |
| Hit-stop crítico / Nanki / daño / parada | 0,05 / 0,035 / 0,04 / 0,05 | s | L1531, L1533, L1560, L1796 | Vigente |
| Caída del temblor | 25 | px/s | L4213 | Vigente |
| Máx. partículas | 400 | — | L874 | Vigente |
| Máx. textos flotantes | 60 | — | L875 | Vigente |
| Vida / subida texto flotante | 0,8 / 18 | s / px/s | L875, L4216 | Vigente |
| Volumen maestro | 0,7 (0 en silencio) | ganancia | L715, L4217 | Vigente |
| Escala pentatónica PEN | 220; 261,6; 293,7; 329,6; 392; 440; 523,3; 587,3 | Hz | L767 | Vigente |
| Paso de música | 0,3 (vista desde arriba, cinemática, campamento, título, créditos); pelea con Iwia 0,21 fase 1 / 0,17 fase 2 / 0,15 furia | s | L4191 | Vigente |
| Música pelea con Iwia (jefe) | paso%4=0: seno 120 Hz 0,12 s vol 0,05 (cae 80); paso%8=4: ruido 0,08 s 1800 Hz vol 0,03; paso par: sierra BOSSB[(paso>>1)%8] 0,18 s vol 0,018; fase 2: paso impar ruido 0,03 s 6000 Hz vol 0,012, paso%4=2 cuadrada BOSSB·4 0,1 s vol 0,008; furia: paso%4=3 seno 120 Hz 0,1 s vol 0,04 | — | L4193–L4200 | Vigente |
| BOSSB | 55; 55; 65,41; 55; 77,78; 55; 65,41; 61,74 | Hz | L749 | Vigente |
| Motivo de la paloma (La verdad, tomas con la paloma) | paso par: seno MOT[i] 0,9 s vol 0,014 + triángulo MOT[i]/2 1,2 s vol 0,005 (0 = silencio); paso%8=0: seno 110 Hz 2,4 s vol 0,01 | — | L4201–L4205 | Vigente |
| MOT | 440; 523,25; 659,25; 587,33; 523,25; 440; 392; 440; 0; 523,25; 587,33; 659,25; 783,99; 659,25; 587,33; 523,25 | Hz | L748 | Vigente |
| Rugido de Iwia (grande / normal) | duración 1,6 / 0,95 s; vol 0,07 / 0,05; sierras 96→−56 y 72→−36 Hz (normal 120→−60 y 90→−36), cuadrada 48 (60) Hz; ruido 380 y 900 Hz; 16 / 9 golpes de ruido | — | `roar()` L729–L734 | Vigente |
| Gruñido de Iwia | 10 ruidos de 0,06 s a 150–240 Hz cada 0,07 s, vol 0,04 + sierra 68 Hz 0,75 s vol 0,035 | — | `growl()` L735 | Vigente |
| Aleteo al revivir | 6 pares de ruido (0,07 s a 600 + i·40 Hz y 0,04 s a 2200 Hz) cada 0,11 s | — | `flap()` L736 | Vigente |
| Pasos sobre hojas | cada 0,3 s al moverse sin dash: ruido 0,06 s 1800–3200 Hz vol 0,011 + ruido 0,05 s 700–1100 Hz vol 0,006 | — | `footstep()` L738–L742 | Vigente |
| Goteo del Nivel 2 | cada 0,18–0,58 s: seno 1500–2600 Hz 0,07 s vol 0,006–0,014 que cae 500–1100 Hz; 30 % de veces ruido 0,9 s 300–600 Hz vol 0,004 | — | `ambience()` L743–L745 | Vigente |
| Crepitar del fuego (tomas con fuego) | cada 0,04–0,16 s: ruido 0,03 s 2000–4500 Hz vol 0,01–0,03; 25 % de veces ruido 0,4 s 250 Hz vol 0,012 | — | `ambience()` L746 | Vigente |
| Música vista desde arriba | paso%4=0: tono triángulo PEN[0] (÷2 en región alta) 0,5 s vol 0,012; pasos 6 y 14: seno PEN[(revividas+paso)%8] 0,25 s vol 0,01; si revividas > 0, prob. 0,02 + 0,002·revividas de canto de un ave | — | L4192 | Vigente |
| Música cinemática y campamento | paso%8=0: seno PEN[paso%3]/2, 1,6 s, vol 0,012 | — | L4206 | Vigente |
| Música título | paso par: triángulo PEN[(paso·3)%8], 0,4 s, vol 0,01 | — | L4207 | Vigente |
| Margen táctil izquierdo | max(88, min(120, ancho·0,14)) | px CSS | L4280 | Vigente |
| Margen táctil derecho | max(100, min(128, ancho·0,14)) + max(48, ancho·0,06) | px CSS | L4280, L4439 | Vigente |
| Cámara | objetivo (x−160, y−100), factor min(1, dt·8) | px | L1838 | Vigente |
| Copa translúcida | 35 % copa; Etsa 55 %; óvalo 8 × 15 | %/px | L3591–L3597 | Vigente |
| Destello de daño | 0,25 (blanco mientras > 0,15) | s | L1560, L3244 | Vigente |
| Parpadeo invulnerable | alterna cada 0,05 | s | L3241 | Vigente |
| Semilla del generador de mapas | tutorial 3; Nivel 1 11; Nivel 2 23; Nivel 3 37; Nivel 4 41; Nivel 5 53; Nivel 6 67 | — | `LCF` L90, L101–L106 | Vigente |
| Árboles que pasan a roca en la Amazonía Alta | 30 | % | `genNew()` L1298 | Vigente |
| Ganchos de prueba | solo en build de depuración; ausentes en release | — | L772, L4497; decisión de Luis 2026-12-06 | Vigente |
| Contenido en archivos de datos | personajes, diálogos y textos, escenas/niveles/mapas, obstáculos, objetos y armas; ninguno en scripts de lógica | — | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Vigente |
| Formatos de datos permitidos | .tres, .tscn, .json o tablas de datos de Godot (el que elija la fábrica) | — | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Nitidez del pixel art en pantalla completa | Ningún píxel borroso a 1280 × 720 ni en celular | Se ve borroso o deformado |
| Ritmo | Fluidez a 60 cps en un equipo modesto | Sin tirones visibles en el Nivel 1 | Tirones al haber muchos enemigos |
| Dificultad | El temblor y el hit-stop no molestan | 5 de 5 probadores no se marean | Algún probador se queja de mareo |
| Legibilidad | Textos de 8 px se leen a 1280 × 720 y en celular | Se leen todos sin acercarse | Algún texto no se entiende |
| Modificabilidad | Cambiar un texto, una vida, una casilla del mapa y el daño de las espinas en los datos y abrir el juego | Los 4 cambios se ven sin tocar scripts de lógica | Algún cambio exige editar un script o recompilar |

## Checklist de fidelidad al prototipo

- [ ] Lienzo 320 × 180 escalado sin suavizado.
- [ ] Escala entera en escritorio, fraccional en celular.
- [ ] Fuente de píxeles idéntica, con sombra.
- [ ] Sonidos sintetizados con los mismos parámetros.
- [ ] Aviso "Gira tu celular" idéntico.
- [ ] Copas translúcidas y contorno de Etsa idénticos.
- [ ] Destello blanco y parpadeo idénticos.
- [ ] Mapas del tutorial y del Nivel 1 iguales casilla por casilla a los de la Page.
- [ ] Ganchos de prueba presentes en depuración y ausentes en release.
- [ ] Personajes, diálogos y textos, escenas y mapas, obstáculos, objetos y armas en archivos de datos; con los datos originales el juego es idéntico a la Page.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-TEC-001 | `W = 320, H = 180` L499, cabecera L9 | Gherkin REQ-TEC-001 | P-TEC-01 | Automática |
| REQ-TEC-002 | `TS = 16` L499, `EF` L46–L56, `drawEtsa()` L631–L633 (`drawImage(im, -11, -31)`) | Gherkin REQ-TEC-002 | — | Automática |
| REQ-TEC-003 | `render()` L4257–L4258, `imageRendering: "pixelated"` L4519, `resize()` L4449–L4465 | Gherkin REQ-TEC-003 | — | Ambas |
| REQ-TEC-004 | `resize()` L4460 (`K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit)`), `isTight()` L4440–L4444 | Gherkin REQ-TEC-004 | — | Automática |
| REQ-TEC-005 | `isTight()` L4440–L4444, `resize()` L4452–L4464 | Gherkin REQ-TEC-005 | — | Manual |
| REQ-TEC-006 | `touchNeed()` L4279–L4281, `rightSafe()` L4439, `safeInsets()` L4266–L4277, `resize()` L4457–L4463 | Gherkin REQ-TEC-006 | — | Ambas |
| REQ-TEC-007 | `vertical()` L4264, `frame()` L4488, `drawTouch()` L4389–L4394 | Gherkin REQ-TEC-007 | — | Manual |
| REQ-TEC-008 | `frame()` L4486 | Gherkin REQ-TEC-008 | P-TEC-02 | Automática |
| REQ-TEC-009 | `stop` en `hitE()` L1531–L1533, `hurtP()` L1560, parada L1796, `frame()` L4488 | Gherkin REQ-TEC-009 | — | Automática |
| REQ-TEC-010 | `shake` L4213, `drawTop()` L3555 | Gherkin REQ-TEC-010 | — | Automática |
| REQ-TEC-011 | `GLY` L518, `fsc()` L523, `tw()` L525, `timg()` L527–L534, `tx()` L536–L542 | Gherkin REQ-TEC-011 | — | Ambas |
| REQ-TEC-012 | `glyph()` L521 | Gherkin REQ-TEC-012 | — | Automática |
| REQ-TEC-013 | `wrapT()` L544–L548 | Gherkin REQ-TEC-013 | — | Automática |
| REQ-TEC-014 | `ensureAudio()` L713–L718, `tone()` L719–L722, `noise()` L723–L726 | Gherkin REQ-TEC-014 | — | Ambas |
| REQ-TEC-015 | `onKD()` L4469, `onPD()` L4471 (`ensureAudio()`) | Gherkin REQ-TEC-015 | — | Manual |
| REQ-TEC-016 | `update()` L4217, `hud()` L3751 | Gherkin REQ-TEC-016 | — | Ambas |
| REQ-TEC-017 | `music()` L4189–L4208, `PEN` L767, `MOT` L748, `BOSSB` L749 | Gherkin REQ-TEC-017 | — | Manual |
| REQ-TEC-018 | `onBlur()` L4476 | Gherkin REQ-TEC-018 | — | Manual |
| REQ-TEC-019 | `noCtx` L4477, `lockPage()` L4445, `onKD()` L4469, `noTouch` L4474 | Gherkin REQ-TEC-019 | — | Manual |
| REQ-TEC-020 | `burst()` L874, `flo()` L875, `update()` L4216, `drawTop()` L3610 | Gherkin REQ-TEC-020 | P-TEC-03 | Automática |
| REQ-TEC-021 | `sr()` L507, `genMap()` L991, `genNew()` L1292–L1303, `paintMap()` L1216; decisión de Luis 2026-12-06 (PEND-02) | Gherkin REQ-TEC-021 | P-TEC-04, P-TEC-05 | Automática |
| REQ-TEC-022 | `drawTop()` L3574–L3580 | Gherkin REQ-TEC-022 | — | Automática |
| REQ-TEC-023 | `drawTop()` L3588–L3597 | Gherkin REQ-TEC-023 | — | Manual |
| REQ-TEC-024 | `updTop()` L1838, `loadLevel()` L1517 | Gherkin REQ-TEC-024 | — | Automática |
| REQ-TEC-025 | `EF` L47, `DOVE` L57, `DPAL` L58, `EPAL` L59, `IW16_DAT` L2151–L2153, `spr()` L551 | Gherkin REQ-TEC-025 | — | Automática |
| REQ-TEC-026 | `drawPlayerTop()` L3241–L3244, `EWH` L557 | Gherkin REQ-TEC-026 | — | Manual |
| REQ-TEC-027 | `DEBUG` L772, `window.__etsa` L4497; decisión de Luis 2026-12-06 (PEND-01) | Gherkin REQ-TEC-027 | P-TEC-06 | Automática |
| REQ-TEC-028 | `state()` L4496 | Gherkin REQ-TEC-028 | P-TEC-07 | Automática |
| REQ-TEC-029 | `map()` L4496 | Gherkin REQ-TEC-029 | P-TEC-05, P-TEC-07 | Automática |
| REQ-TEC-030 | `P`, `R()`, `ents()`, `npcs()`, `feas()` L4496 | Gherkin REQ-TEC-030 | P-TEC-07 | Automática |
| REQ-TEC-031 | `go()` L4496, `preset()` L891–L904, `warp()` L4496 | Gherkin REQ-TEC-031 | P-TEC-07 | Automática |
| REQ-TEC-032 | `done()`, `dove()`, `clearOv()`, `camp()` L4496 | Gherkin REQ-TEC-032 | P-TEC-07 | Automática |
| REQ-TEC-033 | `tut()`, `tutGo()`, `tutSkip()`, `cineSt()`, `cineTo()` L4496 | Gherkin REQ-TEC-033 | P-TEC-07 | Automática |
| REQ-TEC-034 | `touch()`, `touchLay()`, `setTouch()`, `hl()` L4496 | Gherkin REQ-TEC-034 | P-TEC-07 | Automática |
| REQ-TEC-040 | `nl()`, `iwp()` L4496 | Gherkin REQ-TEC-040 | P-TEC-07 | Automática |
| REQ-TEC-035 | `roar()` L729–L734, `growl()` L735, `startSide()` L1949, `hitIw()` L1973, L1977, `updSide()` L2029 | Gherkin REQ-TEC-035 | — | Manual |
| REQ-TEC-036 | `revive()` L1629, `flap()` L736 | Gherkin REQ-TEC-036 | — | Manual |
| REQ-TEC-037 | `footstep()` L738–L742, `updTop()` L1772, `updSide()` L2001 | Gherkin REQ-TEC-037 | — | Ambas |
| REQ-TEC-038 | `ambience()` L743–L745 | Gherkin REQ-TEC-038 | — | Manual |
| REQ-TEC-039 | `ambience()` L746 | Gherkin REQ-TEC-039 | — | Manual |
| REQ-TEC-041 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-041 | P-TEC-08 | Ambas |
| REQ-TEC-042 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-042 | P-TEC-08, P-TEC-09 | Automática |
| REQ-TEC-043 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-043 | P-TEC-08, P-TEC-09 | Automática |
| REQ-TEC-044 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-044 | P-TEC-08, P-TEC-09 | Automática |
| REQ-TEC-045 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-045 | P-TEC-08, P-TEC-09 | Automática |
| REQ-TEC-046 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-046 | P-TEC-08, P-TEC-09 | Automática |
| REQ-TEC-047 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-047 | P-TEC-10 | Ambas |
| REQ-TEC-048 | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-048 | P-TEC-08, P-TEC-09 | Ambas |
| REQ-TEC-049 | Decisión de Luis 2026-12-11, OBS-30; decisión de Luis 2026-12-11 (PEND-15) | Gherkin REQ-TEC-049 | P-TEC-11 | Ambas |

## Certificación del desarrollador

Definición de terminado de la parte TEC: los 49 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 11 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. Los requisitos táctiles se certifican en esta entrega en un celular táctil real, y el resto en escritorio y web (decisión de Luis 2026-12-06, PEND-04).

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 49 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
