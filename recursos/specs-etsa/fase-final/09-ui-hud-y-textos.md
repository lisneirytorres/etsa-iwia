## Qué se especifica

- **Parte:** UI · Interfaz, HUD y textos
- **Alcance:** marcos, HUD de la vista desde arriba, indicador de racha, cartel superior del nivel, minimapa, avisos, cartel grande, flecha guía, textos flotantes, hablantes y retratos, códices, ayuda de teclas, pausa, derrota y caja de diálogo del juego (con opciones y diálogos automáticos).
- **Fuera de alcance:** HUD de la pelea con Iwia y Soplo del Sol (ver 12g); barra del Emboscado de corteza (ver 12d); créditos y caja de diálogo de las cinemáticas (ver 10); pantalla "Mis aves" (ver 07); elección de mejora (ver 13); textos del tutorial (ver 11).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `hud()` L3701–L3752, `portrait()` L3782–L3798, `drawOverlays()` L4119–L4157, `updOverlay()` L4158–L4185, `update()` L4211–L4252, `CODEX` L373–L384, `CODEXT` L436–L441, `WHO` L399–L402, `HELP`/`HELPT` L443–L494.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Hablantes (copiado de `WHO`, L399–L402)
| Clave | Nombre mostrado | Color | Etiqueta | Retrato (`portrait()` L3782–L3798) |
|---|---|---|---|---|
| N | Narrador | #c9b48c | — | sin retrato |
| E | Etsa | #ffd21a | — | cuadro de frente de Etsa a 2× (con collar si lleva el amuleto) |
| I | Iwia | #ff6a4a | — | Iwia de 16 px en Pesadilla, Tutorial, La verdad, Nivel 1, Encuentro con Iwia y Pelea con Iwia; el dibujo anterior de Iwia en las demás etapas |
| IE | Iwia | #ff4a2a | Enemigo | igual que I, con brillo que late |
| Y | Yápankam | #e8eef4 | — | paloma animada, cuadros [0, 1, 0, 2] a 2,5 por s |
| Q | ??? | #e8eef4 | — | igual que Y |
| G | Garza | #b8d8e8 | — | garza a escala 3 |
| A | Espíritu ancestral | #5ae8d0 | — | figura #1a3a38 con ojos #5ae8d0 y halo turquesa que late |
| J | Emboscado de corteza | #e0b048 | Enemigo | cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojo amarillo brillante (#ffd21a), coherente con su sprite en el mapa; de perfil, con un solo ojo visible que late (`portraitCorteza()` L3756–L3781; decisión de Luis 2026-12-11, OBS-21 y PEND-14) |

### Códices de todas las etapas (copiados literalmente de `CODEX` L373–L384 y `CODEXT` L436–L441)
| Clave | Título | Texto (d) | Texto de juego teclado (g) | Texto de juego táctil | Cuándo aparece | Pie del códice (decisión PEND-07) |
|---|---|---|---|---|---|---|
| corteza | Emboscado de corteza (invento del juego) | Invento del equipo: este mini jefe no sale en la leyenda de Etsa. Es un camaleón hecho de corteza y lianas, creado para el juego. | En el juego: se camufla, lanza astillas y embiste. Escóndete tras los árboles: si choca con uno, lo rompe y queda aturdido. | (igual que teclado) | inicio del mini jefe (L1506) | "Creado para el juego." |
| cueva | El claro de rocas (invento del juego) | Invento del equipo: este rincón de rocas no sale en la leyenda de Etsa. En la selva amazónica, los claros rodeados de piedras sirven de refugio natural. | En el juego: en el nivel 2, el cofre de la isla está rodeado de rocas. | (igual que teclado) | inicio del Nivel 2 (L1514) | "Creado para el juego." |
| cascada | La gran cascada (invento del juego) | Invento del equipo: esta cascada no sale en la leyenda de Etsa. Dato real (verifícalo con fuentes shuar): las cascadas son lugares sagrados ligados a Arútam; aquí solo son un obstáculo y no se muestra ningún ritual. | En el juego: en el nivel 6 (meganivel), la salida hacia Iwia está junto a una cascada. | (igual que teclado) | inicio del Nivel 6 (L1514) | "Creado para el juego." |
| tantar | Tantar (escudo) | Escudo shuar. Se usaba para protegerse durante la guerra y también con fines ceremoniales en los ritos. | En el juego: mantén clic derecho o K para bloquear. Si lo levantas justo a tiempo, devuelves las espinas. | En el juego: mantén Tantar para bloquear. Si lo levantas justo a tiempo, devuelves las espinas. | paso 4 del tutorial (L1673) | "Basado en relatos de la tradición shuar." |
| nanki | Nanki (lanza) | Arma de guerra y de caza elaborada con chonta. En algunos casos se adorna con plumas de loro. | En el juego: arma cuerpo a cuerpo (Q para cambiar). Empuja a los enemigos y puede causar sangrado. | En el juego: arma cuerpo a cuerpo (toca Arma para cambiar). Empuja a los enemigos y puede causar sangrado. | primer cambio al Nanki (L1727) | "Basado en relatos de la tradición shuar." |
| flechas | Flechas y dardos envenenados | Armas de madera usadas para la caza. Se envenenaban con anticipación y se secaban al fuego. | En el juego: tus dardos envenenan y hacen daño cada medio segundo (el número verde). | (igual que teclado) | al elegir la mejora Veneno (L882) | "Basado en relatos de la tradición shuar." |
| chonta | Chonta y chontaduro | La chonta es una palmera. Su fruto rojizo, el chontaduro, es muy nutritivo y un alimento principal de los pueblos de la Amazonía. | En el juego: pulsa Z para comer y curarte, o guárdalo para el campamento. | En el juego: toca Comer para comer y curarte, o guárdalo para el campamento. | primer chontaduro recogido o cosechado fuera del tutorial (L1758, L1826); al completar el tutorial se marca como visto sin mostrarse (L919) | "Basado en relatos de la tradición shuar." |
| tzantza | Tzantza | La tzantza (cabeza reducida) es una tradición ancestral shuar de gran simbolismo, ligada a los enfrentamientos entre grupos. Se recuerda con respeto como parte de la historia de este pueblo. | En el juego no aparece como objeto, trofeo ni recompensa. Solo se menciona aquí. | (igual que teclado) | al cerrar el diálogo del altar del Nivel 5 (L1655) | "Basado en relatos de la tradición shuar." |
| paloma | Yápankam, la paloma | En la leyenda, la paloma Yápankam le cuenta a Etsa la verdad sobre Iwia. En la cultura shuar, Yápankam es la Paloma Ventriblanca (Columba cayennensis). | Con el amuleto, pulsa V para llamar a Yápankam. Puede ayudarte tres veces en toda la aventura. | Con el amuleto, toca Paloma para llamar a Yápankam. Puede ayudarte tres veces en toda la aventura. | inicio de un nivel con amuleto (L1514) | "Basado en relatos de la tradición shuar." |
| aves | Las aves y sus dones | Las 9 aves del juego son especies reales de la Amazonía ecuatoriana. Que Etsa revive aves soplando sus plumas viene de la leyenda. | En el juego (invento): al terminar cada nivel, las aves que reviviste te dan un don permanente y te ayudan. | (igual que teclado) | inicio de un nivel con alguna especie rescatada (L1514) | "Creado para el juego." |

Pie por códice (decisión de Luis 2026-12-11, PEND-07, cerrado; columna nueva de la tabla): los códices inventados para el juego llevan "Creado para el juego." en todas las etapas, incluido el Nivel 1: `corteza`, `cueva` y `cascada`, que se declaran "(invento del juego)" en el título, y `aves`, que dice "En el juego (invento): …" y trata los dones de las aves, listados como invento en REQ-ALC-004. Los códices de leyenda shuar real o de especies reales llevan "Basado en relatos de la tradición shuar." en todas las etapas: `tantar`, `nanki`, `flechas`, `chonta`, `tzantza` y `paloma` (Yápankam cuenta la verdad en la leyenda). La Page ya lo refleja (verificado en `edits51`): el pie sale de `drawOverlays()` L4126 según la clave del códice y el pie "Fuente: material del equipo. Verifícalo con fuentes shuar." ya no existe. Dato de la Page: `corteza`, `cueva` y `cascada` se declaran "(invento del juego)" en el título y `aves` dice "En el juego (invento): …"; los demás mezclan texto de la tradición o de especies reales con una línea "En el juego: …" escrita por el equipo. Decisión de Luis 2026-12-11 (OBS-20): el texto táctil de `chonta` dice "toca Comer" (el botón se llama "Comer"; `CODEXT` L439, ya reflejado en la Page). Decisión de Luis 2026-12-11 (OBS-23, PEND-13 cerrado): la fila `cueva` es el texto aprobado por Luis, "El claro de rocas (invento del juego)", que habla de rocas (`CODEX` L375, ya reflejado en la Page; reemplazó al texto anterior "La cueva (invento del juego)").

### Ayuda de teclas de la pausa (copiada literalmente de `HELP` L443–L470)
| Sección | Tecla | Acción |
|---|---|---|
| Movimiento y combate | WASD, flechas | moverte |
| Movimiento y combate | Mouse | apuntar |
| Movimiento y combate | Clic izq. o J | atacar |
| Movimiento y combate | Q o rueda | cerbatana / Nanki |
| Movimiento y combate | Espacio/Shift | dash (nivel 2+) |
| Movimiento y combate | Clic der. o K | Tantar (parada) |
| Objetos y ayuda | E | hablar |
| Objetos y ayuda | F | abrir (cofre, jaula) |
| Objetos y ayuda | G | cosechar chontaduro |
| Objetos y ayuda | R (mant.) | revivir ave (pluma) |
| Objetos y ayuda | Z | comer chontaduro |
| Objetos y ayuda | C | recargar dardos |
| Diálogo y menú | V | Yápankam (3 llamadas) |
| Diálogo y menú | X | Soplo del Sol (final) |
| Diálogo y menú | Enter, Espacio, clic | avanzar |
| Diálogo y menú | Retroceso | línea anterior |
| Diálogo y menú | Tab | saltar todo |
| Diálogo y menú | P / Esc | pausa |
| Diálogo y menú | M | sonido |
| Diálogo y menú | Shift | diálogo rápido |

### Ayuda táctil de la pausa (copiada literalmente de `HELPT` L471–L494)
| Sección | Botón | Acción |
|---|---|---|
| Movimiento y combate | Joystick | moverte |
| Movimiento y combate | Atacar | disparar (apunta solo) |
| Movimiento y combate | Arma | cerbatana / Nanki |
| Movimiento y combate | Tantar | escudo (parada) |
| Movimiento y combate | Dash | esquivar (desde el nivel 2) |
| Movimiento y combate | Paloma | Yápankam (3 llamadas) |
| Movimiento y combate | Salto, Soplo | pelea final |
| Objetos y ayuda | Hablar | hablar |
| Objetos y ayuda | Abrir | cofre, jaula |
| Objetos y ayuda | Cosechar | chontaduro |
| Objetos y ayuda | Revivir | pluma (mantén) |
| Objetos y ayuda | Comer | chontaduro: curarte |
| Objetos y ayuda | Recargar | cerbatana |
| Diálogo y menú | Pausa | menú |
| Diálogo y menú | Toca | avanzar diálogo |
| Diálogo y menú | Saltar | omitir diálogo |

## Requisitos

### REQ-UI-001 · Marco de los cuadros
- **EARS:** El juego deberá dibujar cada cuadro de interfaz con fondo rgba(16,10,8,0.9), borde exterior #0a0605, borde interior #8a5a2a, una línea de puntos de acento (por defecto #b5201c) arriba y también abajo si mide más de 24 px de alto, y cruces #ffd21a en las 4 esquinas.
- **Fuente:** `frameBox()` L697–L705 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando miro el botón "Menú"
  Entonces tiene el borde café, puntos rojos arriba y cruces amarillas en las esquinas
  ```
- **Verificación:** Manual.
- **Fidelidad:** mismo estilo de marco en todos los cuadros.

### REQ-UI-002 · Botón Menú y reloj
- **EARS:** Mientras se juega, el juego deberá mostrar arriba a la izquierda el botón "Menú" (2, 2, 32 × 12) que abre la pausa al hacer clic, y arriba a la derecha (282, 2, 36 × 12) el tiempo de partida en formato m:ss.
- **Fuente:** `hud()` L3703–L3704, `fmt` L511, `update()` L4244 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llevo 75 s de partida
  Cuando miro arriba a la derecha
  Entonces leo "1:15"
  Y al hacer clic en "Menú" se abre la pausa
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-UI-003 · Panel inferior: arma
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar el panel (2, 144, 152 × 34) con el icono del arma actual en un cuadro #24180e de 18 × 18 px, el icono de la otra arma al 60 % debajo, y la letra "Q" #ffd27a (solo con teclado).
- **Fuente:** `hud()` L3707–L3708, `wIcon()` L706–L709 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo la cerbatana
  Cuando miro el panel inferior
  Entonces veo la cerbatana grande y el Nanki pequeño y tenue debajo
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-UI-004 · Barra de vida
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar la barra de vida de 48 × 5 px (fondo #3a1010, relleno #e84a4a proporcional, brillo #ff8a7a de 1 px) y a su derecha el texto "{vida redondeada hacia arriba}/{vida máxima}".
- **Fuente:** `hud()` L3709 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 52,3 de 100 de vida
  Cuando miro el panel
  Entonces la barra está a la mitad y dice "53/100"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-UI-005 · Dardos en el panel
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar un trazo de 2 × 6 px cada 4 px por cada dardo de la capacidad (#e8dcc0 si está cargado, #3a2a1a si no) y a la derecha "Nanki" (#c9b48c) si el arma es el Nanki, o "{dardos}/{capacidad}" si la etapa es un nivel o el mini jefe y el arma es la cerbatana.
- **Fuente:** `hud()` L3710–L3713 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 3 con 4 de 8 dardos y la cerbatana
  Cuando miro el panel
  Entonces veo 4 trazos claros, 4 oscuros y "4/8"
  ```
- **Verificación:** Automática.
- **Fidelidad:** el color amarillo al recargar está en 05.

### REQ-UI-006 · Barra de experiencia
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar la barra de EXP de 64 × 3 px (fondo #0a2028, relleno #5ae8f0 proporcional a EXP / EXP para subir) y a su derecha "Nv {nivel}".
- **Fuente:** `hud()` L3715 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en nivel 2 con 26 de 74 EXP
  Cuando miro el panel
  Entonces la barra está a un tercio y dice "Nv 2"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-UI-007 · Ranuras de habilidades
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar 4 ranuras de 14 × 14 px: "⇧" dash (apagada al 35 % sin ermitaño), "K" Tantar (cubierta oscura según resistencia gastada), "V" paloma y la ranura del escudo de plumas (vacía sin guacamayo); con la tecla en #ffd27a solo con teclado.
- **Fuente:** `slot()` L3682–L3687, `hud()` L3716–L3721 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que gasté la mitad de la resistencia del Tantar
  Cuando miro la ranura K
  Entonces está cubierta a la mitad por un velo oscuro
  ```
- **Verificación:** Manual.
- **Fidelidad:** ranura V detallada en REQ-AVE-016.

### REQ-UI-008 · Minimapa
- **EARS:** Mientras se juega en la vista desde arriba, el juego deberá dibujar el minimapa (266, 146, 52 × 32) con 1 px por casilla, una ventana de 48 × 28 casillas centrada en Etsa, puntos de enemigos #ff3a2a (1 px), plumas pendientes #ffd21a, salida abierta #ffffff, personajes y objetos pendientes #5ae8d0 (el cofre solo si ya se vio) y Etsa parpadeando entre #ffffff y #2fd39a 4 veces por s (2 px).
- **Fuente:** `hud()` L3724–L3732 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 2
  Cuando miro el minimapa
  Entonces veo las plumas amarillas y el punto turquesa del cofre
  ```
- **Verificación:** Manual + Automática (lista de puntos).
- **Fidelidad:** —

### REQ-UI-009 · Cartel superior del nivel
- **EARS:** Mientras la etapa es un nivel, el juego deberá mostrar arriba al centro (114, 2, 92 × 12) el primer texto que aplique: "Subregión {i}/4 · quedan {n}" o "Emboscada · quedan {n}" en #ff8a6a si hay una emboscada activa ({n} = enemigos vivos + por aparecer de esa emboscada); "¡A la salida!" en #ffd27a si la salida está abierta; "Subregiones {despejadas}/{total}" en #f4ead8 en el Nivel 6; "Falta una emboscada" en #ffb08a si ya están todas las plumas pero queda una emboscada; y si no, "Plumas {revividas}/{obligatorias}" en #f4ead8.
- **Fuente:** `nlLabel()` L1405–L1412, `hud()` L3734–L3735 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviví 1 pluma del Nivel 1
  Cuando miro arriba
  Entonces leo "Plumas 1/2"
  Dado que estoy dentro de la emboscada del Nivel 1 con 3 sombras vivas y 0 por aparecer
  Entonces leo "Emboscada · quedan 3"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-UI-010 · Mensajes de aviso
- **EARS:** Cuando el juego muestra un aviso, deberá mostrarlo centrado a y = 18 (48 en el tutorial, y 13 px más abajo si hay cartel grande), en #fff0b0 tamaño 8, cortado en líneas de 290 px con máximo 2 líneas, sobre una franja rgba(10,6,4,0.6) de 296 px, con una duración tope de 3,2 s en la vista desde arriba y desvanecido en el último medio segundo; un aviso nuevo reemplaza al anterior.
- **Fuente:** `say()` L841, `hud()` L3743–L3746 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando entro a la sala cerrada y aparece "¡Emboscada! Las espinas cerraron la sala: vence a los 5"
  Entonces lo leo arriba al centro y desaparece en menos de 3,2 s
  ```
- **Verificación:** Automática (duración) + Manual.
- **Fidelidad:** decisión de Luis 2026-12-06 (OBS-06): el consejo del nivel dura 3,2 s, igual que el tope. El tope también corta avisos que el código pide más largos (5 s, 4,2 s, 4 s, 3,6 s y 3,4 s): decisión de Luis 2026-12-11 (OBS-25): se deja el tope de 3,2 s uniforme en todos los avisos de la vista desde arriba.

### REQ-UI-011 · Cartel grande de región
- **EARS:** Mientras dura el cartel grande, el juego deberá dibujar su texto en #ffd27a tamaño 9 centrado a y = 18 sobre una franja rgba(10,6,4,0.65) de 180 × 11 px con línea inferior #b5201c, desvanecido en el último medio segundo.
- **Fuente:** `hud()` L3745 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 1
  Cuando miro arriba
  Entonces veo "AMAZONÍA BAJA" 2,6 s y debajo el aviso de la etapa
  ```
- **Verificación:** Manual.
- **Fidelidad:** decisión de Luis 2026-12-06 (OBS-01): este es el único cartel "AMAZONÍA BAJA"; ya no hay otro al final de La verdad.

### REQ-UI-012 · Flecha guía
- **EARS:** Mientras no hay capa abierta y el objetivo está a menos de 8 px del borde o fuera de pantalla, el juego deberá dibujar un triángulo #fff6c8 en el borde de la pantalla (10 px a los lados, 22 px arriba, 42 px abajo) apuntando al objetivo: la paloma en el tutorial, la salida si está abierta, o la pluma pendiente más cercana.
- **Fuente:** `drawTop()` L3623–L3626, `edgeP()` L3255 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que la pluma del guacamayo del Nivel 1 está fuera de pantalla a la derecha
  Cuando miro el borde derecho
  Entonces veo un triángulo claro apuntando hacia ella
  ```
- **Verificación:** Automática (objetivo) + Manual.
- **Fidelidad:** —

### REQ-UI-013 · Textos flotantes
- **EARS:** Cuando el juego crea un texto flotante, deberá mostrarlo centrado en su punto (con ±3 px de variación en x) en tamaño 8, subiendo 18 px/s durante 0,8 s y desvaneciéndose en los últimos 0,4 s.
- **Fuente:** `flo()` L875, `update()` L4216, `drawTop()` L3610 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a una sombra
  Cuando aparece el número de daño
  Entonces sube y se desvanece en menos de 1 s
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-UI-014 · Retratos
- **EARS:** Cuando el juego dibuja un retrato, deberá usar el de la tabla de hablantes dentro de un cuadro #0e0a08 de 40 × 40 px.
- **Fuente:** `portrait()` L3782–L3798, `portraitCorteza()` L3756–L3781; Decisión de Luis 2026-12-11, OBS-21 y PEND-14 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Etsa ya tiene el amuleto
  Cuando habla en un diálogo
  Entonces su retrato muestra el collar
  Dado que hablo con la garza
  Entonces su retrato es la garza a escala 3
  Dado que habla el Emboscado de corteza (J)
  Cuando miro su retrato
  Entonces veo la cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojo amarillo brillante (#ffd21a), y no el dibujo felino anterior
  ```
- **Verificación:** Manual.
- **Fidelidad:** la Page ya lo refleja (verificado): `portrait()` llama a `portraitCorteza()` para J (L3797) y dibuja una cabeza de camaleón de perfil en corteza oscura (#6a4424, #3e2614, #8a6038), lianas y musgo verde (#4a8a30, #7ac04a) y un ojo amarillo brillante (#ffd21a) con halo que late, recortada al cuadro de 40 × 40 (L3756–L3781); ya no queda el dibujo felino anterior. Decisión de Luis 2026-12-11 (OBS-21) y diseño aprobado por Luis el 2026-12-11 (PEND-14, cerrado): cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojos amarillos brillantes (#ffd21a); la Page lo dibuja de perfil, así que se ve un ojo. El resto de los retratos son idénticos a la Page.

### REQ-UI-015 · Capa de códice
- **EARS:** Mientras hay un códice abierto, el juego deberá oscurecer la pantalla rgba(0,0,0,0.55), dibujar un marco (20, 14, 280 × 152) con acento #ffd21a, el título "Códice: {título}" #ffd27a tamaño 10, el texto (d) #f4ead8 tamaño 9 cortado a 260 px, el texto de juego #a8e8d0 tamaño 8 (variante táctil si existe), el pie y "Enter para continuar" (táctil: "Toca para continuar"); y cerrarlo con Enter, Espacio, E o clic.
- **Fuente:** `drawOverlays()` L4121–L4126, `updOverlay()` L4160; `CODEX` L373–L384, `CODEXT` L436–L441; Decisión de Luis 2026-12-11, OBS-20, OBS-23 y PEND-13 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cambio al Nanki por primera vez fuera del tutorial
  Cuando se abre el códice
  Entonces leo "Códice: Nanki (lanza)" y "Enter para continuar"
  Dado que recojo mi primer chontaduro en táctil
  Cuando se abre el códice "Chonta y chontaduro"
  Entonces leo "En el juego: toca Comer para comer y curarte, o guárdalo para el campamento."
  Dado que entro al Nivel 2 por primera vez
  Cuando se abre el códice del Nivel 2
  Entonces leo "Códice: El claro de rocas (invento del juego)" y "En el juego: en el nivel 2, el cofre de la isla está rodeado de rocas.", con el pie "Creado para el juego."
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** textos literales de la tabla, incluidos dos cambios decididos por Luis el 2026-12-11 que la Page ya refleja (verificado): el texto táctil del códice `chonta` dice "toca Comer" (OBS-20; `CODEXT` L439) y el códice `cueva` es "El claro de rocas (invento del juego)", con el texto literal aprobado por Luis (OBS-23, PEND-13 cerrado; `CODEX` L375; ver la tabla de códices).

### REQ-UI-016 · Pie del códice sin texto inventado
- **EARS:** Mientras hay un códice abierto de leyenda shuar real (`tantar`, `nanki`, `flechas`, `chonta`, `tzantza` o `paloma`), en cualquier etapa, el juego deberá mostrar al pie "Basado en relatos de la tradición shuar.".
- **Fuente:** `drawOverlays()` L4126; decisión de Luis 2026-12-06 (OBS-02); decisión de Luis 2026-12-11 (PEND-07) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 5
  Cuando se abre el códice "Tzantza"
  Entonces el pie dice "Basado en relatos de la tradición shuar."
  Y no dice "Fuente: material del equipo. Verifícalo con fuentes shuar."
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado): el pie depende del códice y no de la etapa (`drawOverlays()` L4126: "Creado para el juego." si la clave es `corteza`, `cueva`, `cascada` o `aves`; "Basado en relatos de la tradición shuar." en los demás), y el texto "Fuente: material del equipo. Verifícalo con fuentes shuar." ya no existe. Decisión de Luis 2026-12-11 (PEND-07, cerrado). Clasificación por códice en la tabla de códices de esta parte.

### REQ-UI-017 · Cola de códices
- **EARS:** Cuando se gana un códice que no se ha visto, el juego deberá marcarlo visto y encolarlo; si la etapa es el tutorial, guardarlo para mostrarlo al empezar la siguiente etapa jugable, en el orden en que se ganó.
- **Fuente:** `codex()` L876, `startStage()` L909 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que en el tutorial gané Nanki y luego Tantar
  Cuando empieza el Nivel 1
  Entonces veo primero el códice del Nanki, luego el del Tantar y luego el de la paloma
  ```
- **Verificación:** Automática.
- **Fidelidad:** en el tutorial no se interrumpe con códices.

### REQ-UI-018 · Orden de capas en cada cuadro
- **EARS:** Mientras se juega, el juego deberá procesar en cada cuadro, en este orden y atendiendo solo lo primero que aplique: la capa abierta; Esc/P o el botón "Menú" para pausar; el siguiente códice en cola; una subida de nivel pendiente; y la guarda tras cerrar un diálogo.
- **Fuente:** `update()` L4242–L4250 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que revivo un ave que me sube de nivel y hay un códice en cola
  Cuando termina el cuadro
  Entonces se abre primero el códice y después la elección de mejora
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-UI-019 · Pantalla de pausa
- **EARS:** Mientras está la pausa, el juego deberá oscurecer rgba(0,0,0,0.65), dibujar el marco (14, 8, 292 × 164) con "PAUSA" #ffd27a tamaño 11, la ayuda de teclas en columnas (`HELP` o `HELPT` en táctil, con todas sus filas), los botones "Seguir", "Reiniciar", "Pantalla", "Sonido: sí"/"Sonido: no" y "Título", el botón "Mis aves {n}/10" y "Etapa: {nombre} · flechas y Enter" (táctil: sin " · flechas y Enter").
- **Fuente:** `drawOverlays()` L4130–L4135, `drawHelp()` L3915–L3929, `helpRows()` L3895–L3903, `HELP` L443–L470, `HELPT` L471–L494 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando pauso
  Entonces veo la fila "C recargar dardos" y "Etapa: Amazonía Baja · Nivel 1 · flechas y Enter"
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** textos literales de HELP/HELPT (tablas de arriba). La marca "(solo en el nivel 1)" de `helpRows()` ya no aplica a ninguna fila (OBS-22).

### REQ-UI-020 · Navegar la pausa
- **EARS:** Mientras está la pausa, el juego deberá mover la selección con ←/A y →/D en ciclo por las 6 opciones, ir a "Mis aves" con ↓/S, volver a "Seguir" con ↑/W desde "Mis aves", resaltar la elegida en #ffd27a, ejecutar la elegida con Enter o clic, y cerrar la pausa con Esc o P.
- **Fuente:** `updOverlay()` L4165–L4168 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la pausa en "Seguir"
  Cuando pulso ←
  Entonces queda seleccionado "Mis aves"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-UI-021 · Acciones de la pausa
- **EARS:** Cuando el jugador elige una opción de la pausa, el juego deberá: "Seguir" cerrar la pausa; "Reiniciar" reiniciar la etapa desde su punto de guardado; "Pantalla" alternar pantalla completa (si falla, "Pantalla completa no disponible aquí" 2 s; si no existe, "En este celular no hay pantalla completa. El juego ya se ajusta al área visible; úsalo en horizontal." 3 s); "Sonido" alternar el silencio; "Título" volver al título con "Jugar" seleccionado; "Mis aves" abrir esa pantalla.
- **Fuente:** `updOverlay()` L4169–L4179 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la pausa
  Cuando elijo "Reiniciar"
  Entonces vuelvo al inicio de la etapa con los valores con que entré
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-UI-022 · Pantalla de derrota
- **EARS:** Mientras la capa es la de derrota, el juego deberá oscurecer rgba(20,0,0,0.65) y mostrar "ETSA CAYÓ" #ff6a4a tamaño 16, "Enter: reintentar desde el inicio de esta etapa" (táctil: "Toca para reintentar desde el inicio de esta etapa") y, solo con teclado, "Esc: volver al título".
- **Fuente:** `drawOverlays()` L4154–L4155 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que mi vida llega a 0
  Cuando aparece la derrota
  Entonces leo "ETSA CAYÓ" y las dos instrucciones
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** el comportamiento está en REQ-JUG-013/014.

### REQ-UI-023 · Pie del códice con texto inventado
- **EARS:** Mientras hay un códice abierto inventado para el juego (`corteza`, `cueva`, `cascada` o `aves`), en cualquier etapa, incluido el Nivel 1, el juego deberá mostrar al pie "Creado para el juego.".
- **Fuente:** decisión de Luis 2026-12-06 (OBS-02); `drawOverlays()` L4126; decisión de Luis 2026-12-11 (PEND-07) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el mini jefe
  Cuando se abre el códice "Emboscado de corteza (invento del juego)"
  Entonces el pie dice "Creado para el juego."
  Dado que estoy en el Nivel 1 y se abre el códice de las aves
  Cuando miro el pie
  Entonces dice "Creado para el juego." y no dice "Basado en relatos de la tradición shuar."
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado): `drawOverlays()` L4126 dibuja "Creado para el juego." para `corteza`, `cueva`, `cascada` y `aves`, también en el Nivel 1. Decisión de Luis 2026-12-11 (PEND-07, cerrado).

### REQ-UI-024 · Indicador de racha
- **EARS:** Mientras se juega, el juego deberá dibujar un cuadro de 84 × 12 px (en la vista desde arriba en (158, 166); en la pelea con Iwia en (2, 18)) con un icono de cruz y el texto "Racha {n} · crít {probabilidad de crítico en %}%", en #8a7a60 con racha 0, #ffd27a con 1–4, #ffb21a con 5–9 y alternando #ff6a2a/#ffd21a 6 veces por s con 10.
- **Fuente:** `rachaHud()` L866–L870, `hud()` L3703–L3705 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo racha 0 y crítico 5 %
  Cuando acierto 2 dardos
  Entonces leo "Racha 2 · crít 11%" en amarillo claro
  ```
- **Verificación:** Automática (texto) + Manual (colores).
- **Fidelidad:** texto literal.

### REQ-UI-025 · Caja de diálogo del juego
- **EARS:** Mientras hay un diálogo del juego abierto, el juego deberá dibujar la caja en (4, 124) de 52 px de alto con borde #b5201c (#ff4a2a si el hablante tiene etiqueta) y el texto en #f4ead8 tamaño 9 desde (11, 131) con líneas de 10 px escribiéndose a 45 letras por segundo; si habla alguien que no es el Narrador, su retrato en un marco de 48 × 48 px en (268, 96), su nombre en un marco bajo el retrato en (316 − ancho, 145) con su color y, si tiene etiqueta, la etiqueta en #ff8a6a sobre el retrato en y 83; si habla el Narrador, solo "Narrador" en un marco en (4, 112).
- **Fuente:** `dlgBox()` L3830–L3844, `WHO` L399–L402 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que hablo con la garza del Nivel 2
  Cuando aparece su primera línea
  Entonces veo el retrato de la garza a la derecha, "Garza" debajo y el texto escribiéndose en la caja
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** la caja de cinemática es otra (REQ-FLU-017).

### REQ-UI-026 · Leer un diálogo del juego
- **EARS:** Mientras hay un diálogo del juego abierto, el juego deberá escribir 3 veces más rápido con Shift mantenido, completar la línea o pasar a la siguiente con Enter, Espacio, E o clic (toque), volver a la línea anterior con Retroceso (sin cruzar una elección ya hecha) y, con Tab, saltar hasta la siguiente línea con opciones o cerrar el diálogo si no hay más; y al cerrar, bloquear el ataque 0,25 s y ejecutar lo que sigue al diálogo.
- **Fuente:** `updDlg()` L3849–L3868 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que la Garza está hablando
  Cuando pulso Tab
  Entonces salto directo a "¿Me ayudarás?" con sus opciones
  ```
- **Verificación:** Automática.
- **Fidelidad:** con la línea completa y sin opciones parpadea "Enter ▸" (táctil: "Toca ▸") en #ffd27a abajo a la derecha.

### REQ-UI-027 · Opciones de un diálogo
- **EARS:** Mientras la línea actual tiene opciones y está completa, el juego deberá listarlas como "{n}. {opción}" en tamaño 8 cada 9 px bajo el texto, con "▸ " y #ffd27a en la elegida y #c9b48c en las demás; mover la elección con W/↑ y S/↓ (circular); y elegir con su número, con clic (toque) sobre ella o confirmando, insertando la respuesta de esa opción como líneas siguientes.
- **Fuente:** `dlgBox()` L3841, `updDlg()` L3856–L3862 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo las 3 opciones de la Garza
  Cuando pulso 2
  Entonces el diálogo sigue con la respuesta de la opción 2
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-UI-028 · Diálogo automático
- **EARS:** Mientras un diálogo automático está abierto, cuando una línea lleva completa 1,8 s, el juego deberá pasar a la siguiente sola.
- **Fuente:** `updDlg()` L3863 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el diálogo de la fase 2 de la pelea con Iwia
  Cuando no pulso nada
  Entonces cada línea pasa sola 1,8 s después de terminar de escribirse
  ```
- **Verificación:** Automática.
- **Fidelidad:** solo lo usa el diálogo de la fase 2 (REQ-IWI-014).

### REQ-UI-029 · Ayuda del primer diálogo
- **EARS:** Mientras no se ha cerrado ningún diálogo del juego en la partida y la línea actual no está completa, el juego deberá mostrar abajo a la izquierda "Shift »  Retroceso ◂  Tab saltar" (táctil: "Toca para avanzar") en #a89878 sobre rgba(16,10,8,0.95).
- **Fuente:** `dlgBox()` L3842, `updDlg()` L3867 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que abro mi primer diálogo del juego
  Cuando la línea se está escribiendo
  Entonces leo "Shift »  Retroceso ◂  Tab saltar"; en el siguiente diálogo ya no aparece
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal.

## Propiedades e invariantes

- **P-UI-01 (acotación):** un aviso en la vista desde arriba nunca dura más de 3,2 s ni ocupa más de 2 líneas.
- **P-UI-02 (seguridad):** cada códice se muestra como máximo una vez por partida.
- **P-UI-03 (seguridad):** con una capa abierta (diálogo, códice, mejora, pausa, aves o derrota) el mundo no avanza.
- **P-UI-04 (seguridad):** ningún códice con texto inventado muestra el pie "Basado en relatos de la tradición shuar.".

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Botón Menú | (2, 2, 32 × 12) | px | L3703 | Vigente |
| Reloj | (282, 2, 36 × 12), m:ss | px | L3704 | Vigente |
| Panel inferior | (2, 144, 152 × 34) | px | L3707 | Vigente |
| Barra de vida | 48 × 5; #3a1010 / #e84a4a / #ff8a7a | px | L3709 | Vigente |
| Trazo de dardo | 2 × 6 cada 4 px | px | L3711 | Vigente |
| Barra EXP | 64 × 3; #0a2028 / #5ae8f0 | px | L3715 | Vigente |
| Ranura | 14 × 14; borde #8a5a2a; apagada 35 % | px | L3682–L3684 | Vigente |
| Minimapa | (266, 146, 52 × 32); ventana 48 × 28 casillas | px | L3724 | Vigente |
| Contador de plumas | (126, 2, 68 × 12) | px | L3735 | Vigente |
| Aviso: y | 18 (tutorial 48) | px | L3744 | Vigente |
| Aviso: ancho / líneas / tope | 290 px / 2 / 3,2 s (vista desde arriba) | — | L841, L3746 | Vigente |
| Cartel grande | 180 × 11, 2,6 s | px / s | L1510, L3745 | Vigente |
| Pie del códice inventado para el juego | "Creado para el juego." (corteza, cueva, cascada, aves; todas las etapas) | texto | decisión de Luis 2026-12-11 (PEND-07); L4126 | Vigente |
| Pie del códice de leyenda shuar real | "Basado en relatos de la tradición shuar." (tantar, nanki, flechas, chonta, tzantza, paloma; todas las etapas) | texto | decisión de Luis 2026-12-11 (PEND-07); L4126 | Vigente |
| Flecha guía: márgenes | 10 px lados, 22 px arriba, 42 px abajo | px | L3255 | Vigente |
| Texto flotante | 0,8 s, sube 18 px/s, desvanece 0,4 s, máx. 60 | — | L875, L4216 | Vigente |
| Códice | marco (20, 14, 280 × 152); ancho de texto 260 | px | L4122–L4125 | Vigente |
| Pausa | marco (14, 8, 292 × 164); botones 54 × 14 cada 57 px desde x 22, y 128; Mis aves 68 × 14 en (126, 145) | px | L4131–L4134 | Vigente |
| Derrota: Enter habilitado tras | 0,5 | s | L4184 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Legibilidad | Leer vida, dardos y plumas en plena pelea | Se entiende de un vistazo | Hay que detenerse a buscar |
| Legibilidad | Avisos y códices | Se leen completos sin cortarse | Textos cortados o encimados |
| Ritmo | Códices al entrar al Nivel 1 | Se leen y se cierran rápido | Interrumpen demasiado |
| Feel | Abrir y cerrar pausa y códices | Responden al instante a la tecla | Hay retraso o se cierran solos |

## Checklist de fidelidad al prototipo

- [ ] Misma disposición del HUD (posiciones y tamaños).
- [ ] Mismos colores de barras, puntos del minimapa y textos.
- [ ] Mismos textos literales en avisos, códices, pausa y derrota.
- [ ] Pie de códice según la tabla: "Creado para el juego." en los inventados y "Basado en relatos de la tradición shuar." en los de leyenda, en todas las etapas.
- [ ] Mismos retratos de cada hablante.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-UI-001 | `frameBox()` L697–L705 | Gherkin REQ-UI-001 | — | Manual |
| REQ-UI-002 | `hud()` L3703–L3704, `fmt` L511, `update()` L4244 | Gherkin REQ-UI-002 | — | Automática |
| REQ-UI-003 | `hud()` L3707–L3708, `wIcon()` L706–L709 | Gherkin REQ-UI-003 | — | Manual |
| REQ-UI-004 | `hud()` L3709 | Gherkin REQ-UI-004 | — | Automática |
| REQ-UI-005 | `hud()` L3710–L3713 | Gherkin REQ-UI-005 | — | Automática |
| REQ-UI-006 | `hud()` L3715 | Gherkin REQ-UI-006 | — | Automática |
| REQ-UI-007 | `slot()` L3682–L3687, `hud()` L3716–L3721 | Gherkin REQ-UI-007 | — | Manual |
| REQ-UI-008 | `hud()` L3724–L3732 | Gherkin REQ-UI-008 | — | Ambas |
| REQ-UI-009 | `nlLabel()` L1405–L1412, `hud()` L3734–L3735 | Gherkin REQ-UI-009 | — | Automática |
| REQ-UI-010 | `say()` L841, `hud()` L3743–L3746 | Gherkin REQ-UI-010 | P-UI-01 | Ambas |
| REQ-UI-011 | `hud()` L3745 | Gherkin REQ-UI-011 | — | Manual |
| REQ-UI-012 | `drawTop()` L3623–L3626, `edgeP()` L3255 | Gherkin REQ-UI-012 | — | Ambas |
| REQ-UI-013 | `flo()` L875, `update()` L4216, `drawTop()` L3610 | Gherkin REQ-UI-013 | — | Manual |
| REQ-UI-014 | `portrait()` L3782–L3798, `portraitCorteza()` L3756–L3781; Decisión de Luis 2026-12-11, OBS-21 y PEND-14 | Gherkin REQ-UI-014 | — | Manual |
| REQ-UI-015 | `drawOverlays()` L4121–L4126, `updOverlay()` L4160; `CODEX` L373–L384, `CODEXT` L436–L441; Decisión de Luis 2026-12-11, OBS-20, OBS-23 y PEND-13 | Gherkin REQ-UI-015 | — | Ambas |
| REQ-UI-016 | `drawOverlays()` L4126; decisión de Luis 2026-12-06 (OBS-02); decisión de Luis 2026-12-11 (PEND-07) | Gherkin REQ-UI-016 | P-UI-04 | Automática |
| REQ-UI-017 | `codex()` L876, `startStage()` L909 | Gherkin REQ-UI-017 | P-UI-02 | Automática |
| REQ-UI-018 | `update()` L4242–L4250 | Gherkin REQ-UI-018 | — | Automática |
| REQ-UI-019 | `drawOverlays()` L4130–L4135, `drawHelp()` L3915–L3929, `helpRows()` L3895–L3903, `HELP` L443–L470, `HELPT` L471–L494 | Gherkin REQ-UI-019 | — | Ambas |
| REQ-UI-020 | `updOverlay()` L4165–L4168 | Gherkin REQ-UI-020 | — | Automática |
| REQ-UI-021 | `updOverlay()` L4169–L4179 | Gherkin REQ-UI-021 | — | Automática |
| REQ-UI-022 | `drawOverlays()` L4154–L4155 | Gherkin REQ-UI-022 | — | Ambas |
| REQ-UI-023 | decisión de Luis 2026-12-06 (OBS-02); `drawOverlays()` L4126; decisión de Luis 2026-12-11 (PEND-07) | Gherkin REQ-UI-023 | P-UI-04 | Automática |
| REQ-UI-024 | `rachaHud()` L866–L870, `hud()` L3703–L3705 | Gherkin REQ-UI-024 | — | Ambas |
| REQ-UI-025 | `dlgBox()` L3830–L3844, `WHO` L399–L402 | Gherkin REQ-UI-025 | — | Manual |
| REQ-UI-026 | `updDlg()` L3849–L3868 | Gherkin REQ-UI-026 | — | Automática |
| REQ-UI-027 | `dlgBox()` L3841, `updDlg()` L3856–L3862 | Gherkin REQ-UI-027 | — | Automática |
| REQ-UI-028 | `updDlg()` L3863 | Gherkin REQ-UI-028 | — | Automática |
| REQ-UI-029 | `dlgBox()` L3842, `updDlg()` L3867 | Gherkin REQ-UI-029 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte UI: los 29 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 4 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 29 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
