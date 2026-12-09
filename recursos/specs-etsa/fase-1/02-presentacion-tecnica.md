## Qué se especifica

- **Parte:** TEC · Presentación técnica (resolución, escalado, fuente, audio, cámara, sprites)
- **Alcance:** resolución, escalado y orientación, paso de tiempo, hit-stop, temblor, fuente de píxeles, audio y música sintetizados, foco, cámara, orden de dibujo y construcción de sprites, en las etapas 1 a 4.1.
- **Fuera de alcance:** la escena lateral de la pelea con Iwia, sus sprites grandes (`iwiaDraw`) y su música.
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `createGame()` L262–L330, L476–L509, L3559–L3613, L3774–L3848.
- **Versión:** 1.1 · **Fecha:** 2026-12-06 · **Estado:** Borrador con las decisiones de Luis del 2026-12-06.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-06. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

## Requisitos

### REQ-TEC-001 · Resolución nativa
- **EARS:** El juego deberá dibujar cada cuadro en un lienzo interno de 320 × 180 píxeles (16:9).
- **Fuente:** `W = 320, H = 180` L264, cabecera L9 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `TS = 16` L264, `EF` L42–L52, `drawEtsa()` L396–L398 (`drawImage(im, -11, -31)`) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa está en el mapa de la 4.1
  Cuando mido su sprite y una casilla del mapa
  Entonces el sprite ocupa 23 × 32 px con su píxel inferior en la fila y del personaje y desplazado 11 px a la izquierda de x
  Y cada casilla ocupa 16 × 16 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** Etsa se ve del mismo tamaño relativo frente a árboles y troncos que en la Page.

### REQ-TEC-003 · Escalado con vecino más cercano
- **EARS:** El juego deberá escalar el lienzo interno a la ventana sin suavizado (vecino más cercano) y rellenar con negro el área sobrante.
- **Fuente:** `render()` L3610–L3611, `imageRendering: "pixelated"` L3872, `resize()` L3802–L3818 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `resize()` L3813 (`K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit)`), `isTight()` L3793–L3797 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `isTight()` L3793–L3797, `resize()` L3805–L3817 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `touchNeed()` L3632–L3634, `rightSafe()` L3792, `safeInsets()` L3619–L3630, `resize()` L3810–L3816 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `vertical()` L3617, `frame()` L3841, `drawTouch()` L3742–L3747 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un celular en vertical con el juego en el nivel 4.1
  Cuando pasan 5 segundos
  Entonces el tiempo de partida no avanza y veo "Gira tu celular" y "El juego se juega en horizontal"
  Cuando giro el celular a horizontal
  Entonces el juego continúa desde el mismo estado
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma pantalla de aviso que la Page.

### REQ-TEC-008 · Paso de tiempo acotado
- **EARS:** El juego deberá limitar el paso de tiempo de cada cuadro a un máximo de 0,05 s.
- **Fuente:** `frame()` L3839 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `stop` en `hitE()` L1050–L1052, `hurtP()` L1079, parada L1290, `frame()` L3841 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `shake` L3571, `drawTop()` L2962 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `GLY` L283, `fsc()` L288, `tw()` L290, `timg()` L292–L299, `tx()` L301–L307 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `glyph()` L286 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `wrapT()` L309–L313 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el consejo de la 4.1 en el cartel superior (ancho 290 px)
  Cuando se dibuja
  Entonces ocupa como máximo 2 líneas y ninguna palabra queda cortada
  ```
- **Verificación:** Automática.
- **Fidelidad:** mismos cortes de línea que la Page.

### REQ-TEC-014 · Audio sintetizado
- **EARS:** El juego deberá producir todos los sonidos con osciladores (seno, cuadrada, sierra, triángulo) y ruido blanco filtrado en paso banda, con ataque exponencial y caída exponencial, a través de un volumen maestro de 0,7.
- **Fuente:** `ensureAudio()` L478–L483, `tone()` L484–L487, `noise()` L488–L491 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `onKD()` L3822, `onPD()` L3824 (`ensureAudio()`) · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `update()` L3575, `hud()` L3155 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la 4.1 con sonido
  Cuando pulso M
  Entonces no se oye nada y aparece "Silencio (M)" bajo el reloj
  Cuando pulso M otra vez
  Entonces vuelve el sonido y desaparece el aviso
  ```
- **Verificación:** Ambas.
- **Fidelidad:** texto gris #a89878 alineado a la derecha en x = 280, y = 16.

### REQ-TEC-017 · Música por escena
- **EARS:** El juego deberá tocar una música de pasos cada 0,3 s (ciclo de 16 pasos) con los patrones de la tabla según la escena: título, cinemática/campamento y vista desde arriba.
- **Fuente:** `music()` L3559–L3566, `PEN` L509 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la vista desde arriba de la 4.1 con 0 aves revividas
  Cuando escucho 4,8 s
  Entonces suena una nota triangular de 220 Hz cada 4 pasos y una nota seno en los pasos 6 y 14
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma melodía pentatónica que en la Page.

### REQ-TEC-018 · Pausa al perder el foco
- **EARS:** Mientras se juega (vista desde arriba sin capa abierta), cuando la ventana pierde el foco, el juego deberá soltar todas las teclas y botones y abrir la pausa.
- **Fuente:** `onBlur()` L3829 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy jugando la 4.1
  Cuando cambio a otra ventana y vuelvo
  Entonces el juego está en "PAUSA" y Etsa no se mueve sola
  ```
- **Verificación:** Manual.
- **Fidelidad:** misma conducta que la Page.

### REQ-TEC-019 · Sin menú contextual ni desplazamiento
- **EARS:** El juego deberá bloquear el menú contextual del clic derecho, el desplazamiento de la página y la acción por defecto de flechas, Espacio, Tab y Retroceso.
- **Fuente:** `noCtx` L3830, `lockPage()` L3798, `onKD()` L3822, `noTouch` L3827 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la 4.1
  Cuando hago clic derecho o pulso Tab
  Entonces no aparece menú del sistema y el foco no sale del juego
  ```
- **Verificación:** Manual.
- **Fidelidad:** en Godot equivale a capturar esas entradas dentro del juego.

### REQ-TEC-020 · Partículas y textos flotantes acotados
- **EARS:** El juego deberá mantener como máximo 400 partículas y 60 textos flotantes; cada texto flotante dura 0,8 s, sube 18 px/s, se desplaza al azar ±3 px en x al nacer y se desvanece en sus últimos 0,4 s.
- **Fuente:** `burst()` L591, `flo()` L592, `update()` L3574, `drawTop()` L3017 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a muchos enemigos a la vez
  Cuando cuento partículas y números de daño
  Entonces nunca hay más de 400 partículas ni más de 60 números
  ```
- **Verificación:** Automática.
- **Fidelidad:** números de daño con la misma vida y subida que la Page.

### REQ-TEC-021 · Generador pseudoaleatorio con semilla para mapas
- **EARS:** El juego deberá generar cada mapa con el generador con semilla de la Page (`sr()`, variante mulberry32) iniciado con la misma semilla que la Page para ese nivel (tutorial 3, 4.1 11), de modo que cada casilla del mapa (terreno, árboles, palmeras, matas y flores) sea igual a la del prototipo.
- **Fuente:** `sr()` L272, `genMap()` L706, `genLevel()` L740, `paintMap()` L932; decisión de Luis 2026-12-06 (PEND-02) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el volcado de referencia del mapa de la 4.1 tomado de la Page (semilla 11)
  Cuando genero el mapa de la 4.1 en el juego y leo sus casillas
  Entonces las 900 casillas (60 × 15) son iguales a las del volcado, una por una
  Y lo mismo pasa con el mapa del tutorial (semilla 3, 26 × 11 casillas)
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa igual casilla por casilla; el volcado de referencia sale de la Page con su lectura de mapa (`window.__etsa.map()`). Este requisito cubre solo la generación de mapas, no el azar del combate.

### REQ-TEC-022 · Orden de dibujo por profundidad
- **EARS:** Mientras está la vista desde arriba, el juego deberá dibujar enemigos, Etsa y personajes/objetos interactivos ordenados por su coordenada y de menor a mayor.
- **Fuente:** `drawTop()` L2981–L2987 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `drawTop()` L2995–L3004 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `updTop()` L1332, `loadLevel()` L1037 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa camina hacia la derecha en la 4.1
  Cuando se detiene
  Entonces la cámara la alcanza suavemente y queda centrada salvo cerca de los bordes del mapa
  ```
- **Verificación:** Automática.
- **Fidelidad:** misma suavidad de cámara que la Page.

### REQ-TEC-025 · Sprites desde PNG
- **EARS:** El juego deberá cargar los sprites de Etsa (9 cuadros), Yápankam (3 cuadros, con y sin collar) e Iwia v16 (quieto y caminando, 46 × 53 px) desde sus escenas en `assets/personajes/<personaje>/` (`etsa.tscn`, `paloma.tscn`, `iwia.tscn`), y dibujarlos según su nodo `Sprite` (`AnimatedSprite2D`): cuadros, `position`, `scale`, `offset` y `modulate`. Los cuadros salen de los `SpriteFrames` de esas mismas carpetas (`etsa.tres`, `paloma.tres`, `iwia.tres`), que agrupan los PNG exportados una vez de las cadenas de píxeles y paletas `EF`/`EPAL`, `DOVE`/`DPAL` e `IW16_DAT`/`IW16_PAL` de la Page. La silueta blanca de Etsa se sigue generando por código (`whiteOf()`). La velocidad de los `SpriteFrames` no se usa: el ritmo de cada animación sigue en el código.
- **Fuente:** `EF` L43, `DOVE` L53, `DPAL` L54, `EPAL` L55, `IW16_DAT` L1595–L1597, `spr()` L316 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dadas las escenas de assets/personajes/
  Cuando el juego carga las animaciones de Etsa, Yápankam e Iwia v16
  Entonces Etsa tiene 1, 4 y 4 cuadros, Yápankam 3 y 3, e Iwia v16 al menos 1 por animación
  Y todos sus cuadros miden lo mismo (Etsa 23 × 32 px, Iwia v16 46 × 53 px)
  Y ningún cuadro está vacío y todos tienen fondo transparente
  Y si cambio el offset o el modulate del nodo Sprite de Etsa, el juego la dibuja movida o teñida, con el collar
  ```
- **Verificación:** Automática (`test_sprites.gd`).
- **Fidelidad:** los PNG parten de los sprites de la Page, pero se pueden redibujar; ya no se exige que sean idénticos.
- **Cambio (2026-12-08):** antes los sprites se construían al arrancar desde las cadenas de píxeles (`spr()` L316, `src/data/sprite_data.gd`) y la prueba los comparaba píxel por píxel con la Page. Se pasaron a PNG para poder editarlos con un editor de imágenes, y el criterio pasó a número de cuadros, tamaño y transparencia. Después los PNG se agruparon en `SpriteFrames` para editar las animaciones en Godot, con una escena de vista previa (`assets/vista_previa_sprites.tscn`) que el juego no usa. Por último, cada personaje pasó a tener su escena con un nodo `Sprite` que el juego lee; con sus valores por defecto el dibujo es idéntico al anterior (comparado llamada por llamada).

### REQ-TEC-026 · Destello blanco y parpadeo de Etsa
- **EARS:** Mientras Etsa fue herida hace menos de 0,1 s (destello > 0,15 de 0,25), el juego deberá dibujarla en blanco sólido; y mientras es invulnerable sin estar en dash, ocultarla en cuadros alternos de 0,05 s.
- **Fuente:** `drawPlayerTop()` L2650–L2653, `EWH` L322 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una sombra toca a Etsa
  Cuando pasa el primer 0,1 s
  Entonces Etsa se ve blanca y luego parpadea durante 0,7 s
  ```
- **Verificación:** Manual.
- **Fidelidad:** mismo efecto que la Page.

### REQ-TEC-027 · Sin ganchos de prueba en el build de release
- **EARS:** El juego no deberá incluir en el build de release ninguno de los ganchos de prueba de REQ-TEC-028 a REQ-TEC-034 (ni su código en el paquete exportado).
- **Fuente:** `window.__etsa` L3849–L3850; decisión de Luis 2026-12-06 (PEND-01) · **Prioridad:** Alta · **Estado:** Pendiente de reflejar en el prototipo
- **Criterio de aceptación:**
  ```gherkin
  Dado el build de release exportado
  Cuando una prueba de humo intenta leer el estado, leer el mapa o saltar a una etapa
  Entonces ninguna de esas capacidades existe
  Y el paquete exportado no contiene el código de los ganchos
  ```
- **Verificación:** Automática.
- **Fidelidad:** en la Page `window.__etsa` está siempre activo; en el juego final solo existe en depuración.

### REQ-TEC-028 · Gancho: leer el estado de la partida
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba pide el estado, el juego deberá devolver la escena actual, la capa abierta, el índice de etapa, la vida, el tiempo de partida, el número de entidades, el paso del tutorial, el paso pendiente del tutorial, si la salida está abierta, qué plumas están revividas, el nivel y las aves revividas.
- **Fuente:** `state()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración con la 4.1 empezada
  Cuando una prueba pide el estado
  Entonces recibo la escena, la capa, el índice de etapa 3, la vida, el tiempo, el número de entidades, el estado de las plumas, el nivel y las aves, y la partida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `state()` de `window.__etsa` sin el dato de vida de Iwia (fuera de alcance).

### REQ-TEC-029 · Gancho: leer el mapa
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba pide el mapa, el juego deberá devolver todas las casillas, el ancho y el alto, la posición de la salida, los personajes y objetos (posición y tipo), los troncos del río, el cofre, el ojo de piedra, el último punto seguro y el estado de la emboscada.
- **Fuente:** `map()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración con la 4.1 empezada
  Cuando una prueba pide el mapa
  Entonces recibo 60 × 15 casillas, la salida, los personajes y objetos, los troncos, el cofre, el ojo de piedra, el último punto seguro y la emboscada, y la partida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `map()` de `window.__etsa`; las islas y las jaulas no existen del 1 al 4.1.

### REQ-TEC-030 · Gancho: leer jugador, partida y entidades
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá devolver los datos de Etsa (posición y arma), los de la partida (recursos y progreso), los enemigos vivos, los personajes y las plumas.
- **Fuente:** `P`, `R()`, `ents()`, `npcs()`, `feas()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en la 4.1
  Cuando una prueba pide los datos de Etsa y de la partida
  Entonces recibo su posición, su arma, su vida, sus chontaduros y sus dardos, y la partida no cambia
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `P`, `R()`, `ents()`, `npcs()` y `feas()` de `window.__etsa`.

### REQ-TEC-031 · Gancho: saltar a una etapa y mover a Etsa
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba pide ir a una etapa en alcance, el juego deberá empezar esa etapa con el progreso simulado de REQ-FLU-004; y cuando pide mover a Etsa a una posición, ponerla ahí.
- **Fuente:** `go()` L3849, `preset()` L608–L621, `warp()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en el título
  Cuando una prueba pide ir a la etapa 3 (4.1 Baja: Río crecido)
  Entonces empieza la 4.1 con Nv 2, 104/104, 3 chontaduros y 3 llamadas
  Y al pedir mover a Etsa a (100, 120) px, Etsa queda en (100, 120)
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `go(i)` y `warp(x, y)` de `window.__etsa`.

### REQ-TEC-032 · Gancho: forzar eventos de la partida
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá completar la etapa actual, llamar a Yápankam, cerrar las capas abiertas con sus avisos y carteles, y leer el estado del campamento (aves nuevas, ofertas y selección).
- **Fuente:** `done()`, `dove()`, `clearOv()`, `camp()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en la 4.1
  Cuando una prueba pide completar la etapa
  Entonces aparece el campamento y la prueba puede leer sus aves nuevas, sus ofertas y la selección
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `done()`, `dove()`, `clearOv()` y `camp()` de `window.__etsa`.

### REQ-TEC-033 · Gancho: tutorial y cinemáticas
- **EARS:** Mientras el juego corre en un build de depuración, cuando una prueba lo pide, el juego deberá fijar o iniciar un paso del tutorial, saltar el tutorial, devolver el estado de la cinemática (cuál es, toma, línea, texto, amuleto en vuelo, amuleto entregado, destello y collar) y saltar a una toma y línea.
- **Fuente:** `tut()`, `tutGo()`, `tutSkip()`, `cineSt()`, `cineTo()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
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
- **Fuente:** `touch()`, `touchLay()`, `setTouch()`, `hl()` L3849 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un build de depuración en la 4.1
  Cuando una prueba activa el modo táctil y pide la disposición
  Entonces recibo los botones táctiles con su posición y el área de juego, y el botón resaltado
  ```
- **Verificación:** Automática.
- **Fidelidad:** equivale a `touch()`, `touchLay()`, `setTouch()` y `hl()` de `window.__etsa`.

## Propiedades e invariantes

- **P-TEC-01 (acotación):** el búfer interno siempre mide 320 × 180, en todas las escenas.
- **P-TEC-02 (acotación):** dt por cuadro ∈ [0; 0,05] s.
- **P-TEC-03 (acotación):** partículas ≤ 400 y textos flotantes ≤ 60 en todo momento.
- **P-TEC-04 (seguridad):** con la misma semilla, la generación del mapa es determinista.
- **P-TEC-05 (seguridad):** el mapa del tutorial y el de la 4.1 son idénticos casilla por casilla a los de la Page.
- **P-TEC-06 (seguridad):** el build de release no contiene ningún gancho de prueba (REQ-TEC-028 a REQ-TEC-034).
- **P-TEC-07 (seguridad):** leer con un gancho no cambia la partida; los ganchos de acción (saltar, mover, completar, llamar, cerrar capas, fijar paso, modo táctil) solo existen en depuración.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Resolución interna | 320 × 180 | px | L264 | Vigente |
| Tile | 16 × 16 | px | `TS` L264 | Vigente |
| Sprite de Etsa | 23 × 32 (9 cuadros: 0 quieto, 1–4 caminar de lado, 5–8 caminar de frente) | px | L42 | Vigente |
| Sprite Iwia v16 | 46 × 53; quieto 2 cuadros a 1,8 cps, caminar 4 cuadros a 7 cps; dibujado a 2× | px | L1591–L1613 | Vigente |
| Escala texto | 1 si tamaño < 13; 2 si 13–25; 4 si ≥ 26 | factor | `fsc()` L288 | Vigente |
| Sombra del texto | #120a06, desplazada +1, +1 | color/px | `timg()` L297 | Vigente |
| Paso de tiempo máximo | 0,05 | s | L3839 | Vigente |
| Hit-stop crítico / Nanki / daño / parada | 0,05 / 0,035 / 0,04 / 0,05 | s | L1050, L1052, L1079, L1290 | Vigente |
| Caída del temblor | 25 | px/s | L3571 | Vigente |
| Máx. partículas | 400 | — | L591 | Vigente |
| Máx. textos flotantes | 60 | — | L592 | Vigente |
| Vida / subida texto flotante | 0,8 / 18 | s / px/s | L592, L3574 | Vigente |
| Volumen maestro | 0,7 (0 en silencio) | ganancia | L480, L3575 | Vigente |
| Escala pentatónica PEN | 220; 261,6; 293,7; 329,6; 392; 440; 523,3; 587,3 | Hz | L509 | Vigente |
| Paso de música | 0,3 (vista desde arriba, cinemática, campamento, título) | s | L3561 | Vigente |
| Música vista desde arriba | paso%4=0: tono triángulo PEN[0] (÷2 en región alta) 0,5 s vol 0,012; pasos 6 y 14: seno PEN[(revividas+paso)%8] 0,25 s vol 0,01; si revividas > 0, prob. 0,02 + 0,002·revividas de canto de un ave | — | L3562 | Vigente |
| Música cinemática y campamento | paso%8=0: seno PEN[paso%3]/2, 1,6 s, vol 0,012 | — | L3564 | Vigente |
| Música título | paso par: triángulo PEN[(paso·3)%8], 0,4 s, vol 0,01 | — | L3565 | Vigente |
| Margen táctil izquierdo | max(88, min(120, ancho·0,14)) | px CSS | L3633 | Vigente |
| Margen táctil derecho | max(100, min(128, ancho·0,14)) + max(48, ancho·0,06) | px CSS | L3633, L3792 | Vigente |
| Cámara | objetivo (x−160, y−100), factor min(1, dt·8) | px | L1332 | Vigente |
| Copa translúcida | 35 % copa; Etsa 55 %; óvalo 8 × 15 | %/px | L2998–L3004 | Vigente |
| Destello de daño | 0,25 (blanco mientras > 0,15) | s | L1079, L2653 | Vigente |
| Parpadeo invulnerable | alterna cada 0,05 | s | L2650 | Vigente |
| Semilla del generador de mapas | tutorial 3; 4.1 11 | — | `LCF.tut` L86, `LCF.b1` L87 | Vigente |
| Ganchos de prueba | solo en build de depuración; ausentes en release | — | L3849–L3850; decisión de Luis 2026-12-06 | Pendiente de reflejar en el prototipo |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Nitidez del pixel art en pantalla completa | Ningún píxel borroso a 1280 × 720 ni en celular | Se ve borroso o deformado |
| Ritmo | Fluidez a 60 cps en un equipo modesto | Sin tirones visibles en la 4.1 | Tirones al haber muchos enemigos |
| Dificultad | El temblor y el hit-stop no molestan | 5 de 5 probadores no se marean | Algún probador se queja de mareo |
| Legibilidad | Textos de 8 px se leen a 1280 × 720 y en celular | Se leen todos sin acercarse | Algún texto no se entiende |

## Checklist de fidelidad al prototipo

- [ ] Lienzo 320 × 180 escalado sin suavizado.
- [ ] Escala entera en escritorio, fraccional en celular.
- [ ] Fuente de píxeles idéntica, con sombra.
- [ ] Sonidos sintetizados con los mismos parámetros.
- [ ] Aviso "Gira tu celular" idéntico.
- [ ] Copas translúcidas y contorno de Etsa idénticos.
- [ ] Destello blanco y parpadeo idénticos.
- [ ] Mapas del tutorial y de la 4.1 iguales casilla por casilla a los de la Page.
- [ ] Ganchos de prueba presentes en depuración y ausentes en release.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-TEC-001 | `W = 320, H = 180` L264, cabecera L9 | Gherkin REQ-TEC-001 | P-TEC-01 | Automática |
| REQ-TEC-002 | `TS = 16` L264, `EF` L42–L52, `drawEtsa()` L396–L398 (`drawImage(im, -11, -31)`) | Gherkin REQ-TEC-002 | — | Automática |
| REQ-TEC-003 | `render()` L3610–L3611, `imageRendering: "pixelated"` L3872, `resize()` L3802–L3818 | Gherkin REQ-TEC-003 | — | Ambas |
| REQ-TEC-004 | `resize()` L3813 (`K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit)`), `isTight()` L3793–L3797 | Gherkin REQ-TEC-004 | — | Automática |
| REQ-TEC-005 | `isTight()` L3793–L3797, `resize()` L3805–L3817 | Gherkin REQ-TEC-005 | — | Manual |
| REQ-TEC-006 | `touchNeed()` L3632–L3634, `rightSafe()` L3792, `safeInsets()` L3619–L3630, `resize()` L3810–L3816 | Gherkin REQ-TEC-006 | — | Ambas |
| REQ-TEC-007 | `vertical()` L3617, `frame()` L3841, `drawTouch()` L3742–L3747 | Gherkin REQ-TEC-007 | — | Manual |
| REQ-TEC-008 | `frame()` L3839 | Gherkin REQ-TEC-008 | P-TEC-02 | Automática |
| REQ-TEC-009 | `stop` en `hitE()` L1050–L1052, `hurtP()` L1079, parada L1290, `frame()` L3841 | Gherkin REQ-TEC-009 | — | Automática |
| REQ-TEC-010 | `shake` L3571, `drawTop()` L2962 | Gherkin REQ-TEC-010 | — | Automática |
| REQ-TEC-011 | `GLY` L283, `fsc()` L288, `tw()` L290, `timg()` L292–L299, `tx()` L301–L307 | Gherkin REQ-TEC-011 | — | Ambas |
| REQ-TEC-012 | `glyph()` L286 | Gherkin REQ-TEC-012 | — | Automática |
| REQ-TEC-013 | `wrapT()` L309–L313 | Gherkin REQ-TEC-013 | — | Automática |
| REQ-TEC-014 | `ensureAudio()` L478–L483, `tone()` L484–L487, `noise()` L488–L491 | Gherkin REQ-TEC-014 | — | Ambas |
| REQ-TEC-015 | `onKD()` L3822, `onPD()` L3824 (`ensureAudio()`) | Gherkin REQ-TEC-015 | — | Manual |
| REQ-TEC-016 | `update()` L3575, `hud()` L3155 | Gherkin REQ-TEC-016 | — | Ambas |
| REQ-TEC-017 | `music()` L3559–L3566, `PEN` L509 | Gherkin REQ-TEC-017 | — | Manual |
| REQ-TEC-018 | `onBlur()` L3829 | Gherkin REQ-TEC-018 | — | Manual |
| REQ-TEC-019 | `noCtx` L3830, `lockPage()` L3798, `onKD()` L3822, `noTouch` L3827 | Gherkin REQ-TEC-019 | — | Manual |
| REQ-TEC-020 | `burst()` L591, `flo()` L592, `update()` L3574, `drawTop()` L3017 | Gherkin REQ-TEC-020 | P-TEC-03 | Automática |
| REQ-TEC-021 | `sr()` L272, `genMap()` L706, `genLevel()` L740, `paintMap()` L932; decisión de Luis 2026-12-06 (PEND-02) | Gherkin REQ-TEC-021 | P-TEC-04, P-TEC-05 | Automática |
| REQ-TEC-022 | `drawTop()` L2981–L2987 | Gherkin REQ-TEC-022 | — | Automática |
| REQ-TEC-023 | `drawTop()` L2995–L3004 | Gherkin REQ-TEC-023 | — | Manual |
| REQ-TEC-024 | `updTop()` L1332, `loadLevel()` L1037 | Gherkin REQ-TEC-024 | — | Automática |
| REQ-TEC-025 | `EF` L43, `DOVE` L53, `DPAL` L54, `EPAL` L55, `IW16_DAT` L1595–L1597, `spr()` L316 (exportados a `assets/personajes/`) | Gherkin REQ-TEC-025 | — | Automática |
| REQ-TEC-026 | `drawPlayerTop()` L2650–L2653, `EWH` L322 | Gherkin REQ-TEC-026 | — | Manual |
| REQ-TEC-027 | `window.__etsa` L3849–L3850; decisión de Luis 2026-12-06 (PEND-01) | Gherkin REQ-TEC-027 | P-TEC-06 | Automática |
| REQ-TEC-028 | `state()` L3849 | Gherkin REQ-TEC-028 | P-TEC-07 | Automática |
| REQ-TEC-029 | `map()` L3849 | Gherkin REQ-TEC-029 | P-TEC-05, P-TEC-07 | Automática |
| REQ-TEC-030 | `P`, `R()`, `ents()`, `npcs()`, `feas()` L3849 | Gherkin REQ-TEC-030 | P-TEC-07 | Automática |
| REQ-TEC-031 | `go()` L3849, `preset()` L608–L621, `warp()` L3849 | Gherkin REQ-TEC-031 | P-TEC-07 | Automática |
| REQ-TEC-032 | `done()`, `dove()`, `clearOv()`, `camp()` L3849 | Gherkin REQ-TEC-032 | P-TEC-07 | Automática |
| REQ-TEC-033 | `tut()`, `tutGo()`, `tutSkip()`, `cineSt()`, `cineTo()` L3849 | Gherkin REQ-TEC-033 | P-TEC-07 | Automática |
| REQ-TEC-034 | `touch()`, `touchLay()`, `setTouch()`, `hl()` L3849 | Gherkin REQ-TEC-034 | P-TEC-07 | Automática |

## Certificación del desarrollador

Definición de terminado de la parte TEC: los 34 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 7 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. Los requisitos táctiles se certifican en esta entrega en un celular táctil real, y el resto en escritorio y web (decisión de Luis 2026-12-06, PEND-04).

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 34 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
