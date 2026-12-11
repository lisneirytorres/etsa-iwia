## Qué se especifica

- **Parte:** OBJ · Objetos y recursos (chontaduro, palmeras, cofre, garza, altar)
- **Alcance:** chontaduros (caída, recogida, cosecha, comida y contador), pistas de interacción, cofre del Nivel 2, garza del Nivel 2 y altar del Nivel 5. La jaula del mini jefe está en 12d.
- **Fuera de alcance:** ojo de piedra, espinas y paso secreto del cofre, palanca del atajo, jaulas con perico, losas y jaulas trampa: solo existen en código sin uso del prototipo (OBS-22). IDs retirados: REQ-OBJ-010, REQ-OBJ-012 a REQ-OBJ-017.
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `killE()` L1539–L1548, `eat()` L1595, `talkNpc()` L1644–L1664, `updTop()` L1734–L1748, L1826–L1831, `initNew()` L1334–L1341, `drawTop()` L3572–L3622.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

## Requisitos

### REQ-OBJ-001 · Chontaduro que cae de enemigos
- **EARS:** Mientras la etapa no es el tutorial, cuando muere un enemigo, el juego deberá dejar un chontaduro en su lugar con probabilidad 0,6 si es un guardián y 0,2 en otro caso.
- **Fuente:** `killE()` L1546 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el Nivel 1
  Cuando mato 100 sombras en una prueba automática
  Entonces caen entre 12 y 28 chontaduros
  ```
- **Verificación:** Automática (estadística).
- **Fidelidad:** —

### REQ-OBJ-002 · Recoger chontaduro
- **EARS:** Cuando Etsa pasa a menos de 12 px de un chontaduro en el suelo, el juego deberá sumarlo al contador (+1), mostrar el contador 3 s, sonar un seno de 880 Hz de 0,08 s y abrir el códice "Chonta y chontaduro" si es la primera vez.
- **Fuente:** `updTop()` L1826, `codex()` L876 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 0 chontaduros
  Cuando camino sobre un chontaduro
  Entonces el recuadro "x1 (Z)" aparece abajo a la derecha
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-OBJ-003 · Chontaduro que se pierde
- **EARS:** Cuando un chontaduro lleva 20 s en el suelo sin recogerse, el juego deberá eliminarlo.
- **Fuente:** `updTop()` L1827 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cae un chontaduro
  Cuando espero 20 s sin tocarlo
  Entonces desaparece
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-OBJ-004 · Aspecto del chontaduro
- **EARS:** El juego deberá dibujar el chontaduro del suelo como un cuadrado #d8401c de 4 × 4 px con una hoja #3a7a30 de 2 × 1 px encima, oscilando 1 px.
- **Fuente:** `drawTop()` L3573 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado un chontaduro en el suelo
  Cuando lo miro
  Entonces es un cuadradito rojo con una hojita verde
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page.

### REQ-OBJ-005 · Cosechar palmera de chonta
- **EARS:** Mientras Etsa está a menos de 22 px de la base de una palmera de chonta no cosechada (que no sea la del tutorial), cuando pulsa G (o toca Cosechar), el juego deberá sumar 2 chontaduros, marcar la palmera como cosechada (sin frutos), mostrar el contador 4 s, mostrar "+2 chontaduro" en #ff8a4a, sonar un seno de 700 Hz y un ruido de 1400 Hz y abrir el códice "Chonta y chontaduro" si es la primera vez.
- **Fuente:** `updTop()` L1756–L1758, `drawPalm()` L1264–L1269 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy junto a una palmera de chonta del Nivel 1
  Cuando pulso G
  Entonces gano 2 chontaduros y la palmera ya no tiene frutos
  Cuando pulso G otra vez
  Entonces no gano nada
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal "+2 chontaduro".

### REQ-OBJ-006 · Comer chontaduro
- **EARS:** Cuando el jugador pide comer, el juego deberá: si la espera de comer no llegó a 0, no hacer nada; si no hay chontaduros, mostrar "No tienes chontaduros. Cosecha en las palmeras de chonta (G)" (táctil: "No tienes chontaduros. Cosecha en las palmeras de chonta (toca Cosechar)") 2,4 s; si la vida está llena, mostrar "Ya tienes la vida llena" 1,4 s; en otro caso, restar 1 chontaduro, curar 30, fijar espera de 1 s, mostrar el contador 3 s y sonar un seno de 660 Hz.
- **Fuente:** `eat()` L1595 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 2 chontaduros y vida 40/100
  Cuando pulso Z dos veces en 0,5 s
  Entonces solo como uno: quedo con 1 chontaduro y 70/100
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-OBJ-007 · Contador de chontaduros en el HUD
- **EARS:** Mientras el contador está visible (3 o 4 s tras un cambio), el juego deberá mostrar sobre el minimapa un recuadro con un chontaduro y "x{n} (Z)" (táctil: "x{n}") en #ffb08a.
- **Fuente:** `hud()` L3733 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cosecho una palmera
  Cuando miro abajo a la derecha
  Entonces leo "x2 (Z)" durante 4 s
  ```
- **Verificación:** Manual.
- **Fidelidad:** recuadro de 52 × 13 px en x = 266, y = 132.

### REQ-OBJ-008 · Pista de interacción
- **EARS:** Mientras no hay capa abierta, el juego deberá mostrar 44 px sobre Etsa, en #fff6c8, la pista del primer caso que se cumpla en este orden: personaje u objeto a < 26 px ("F: abrir cofre", "E: hablar"); jaula del mini jefe a < 40 px y con el jefe muerto ("F: abrir la jaula"; con el jefe vivo no hay pista); pluma a < 14 px ("Mantén R: revivir ave", o "Soplando..." mientras sopla); palmera cosechable a < 22 px ("G: cosechar chontaduro"); en táctil, las variantes "Toca Abrir: abrir cofre", "Toca Abrir: abrir la jaula", "Toca Hablar", "Mantén Revivir" y "Toca Cosechar: chontaduro", resaltando el botón correspondiente.
- **Fuente:** `drawTop()` L3614–L3622 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy junto a la garza del Nivel 2
  Cuando miro sobre Etsa
  Entonces leo "E: hablar"
  Dado que estoy junto a una pluma
  Entonces leo "Mantén R: revivir ave"
  ```
- **Verificación:** Automática (texto elegido) + Manual.
- **Fidelidad:** textos literales (ver 09). La Page ya no tiene la pista "Jaula cerrada: vence al jefe" (`drawTop()` L3618, verificado en `edits51`): la jaula solo da pista con el jefe muerto (REQ-MJF-016). Las pistas de palanca ("F: mover la palanca"), jaula de perico y ojo de piedra solo existen en código sin uso (OBS-22).

### REQ-OBJ-009 · Cofre visible del Nivel 2
- **EARS:** Mientras la etapa es el Nivel 2, el juego deberá dibujar el cofre (con brillo dorado mientras esté cerrado) y su punto en el minimapa desde que empieza el nivel.
- **Fuente:** `initNew()` L1341, `drawTop()` L3577, `hud()` L3731 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al Nivel 2
  Cuando miro el minimapa
  Entonces ya veo el punto del cofre en la isla
  ```
- **Verificación:** Automática.
- **Fidelidad:** cofre de 14 × 9 px #7a4a1e con tapa #a8702a y cerradura #ffd21a. El código que oculta el cofre hasta 48 px o hasta llamar a Yápankam (L1623, L1831) no tiene efecto en las etapas actuales: solo el Nivel 2 tiene cofre (OBS-22).

### REQ-OBJ-011 · Abrir el cofre
- **EARS:** Mientras Etsa está a menos de 26 px del cofre cerrado, cuando el jugador pulsa F (o toca Abrir), el juego deberá sumar 3 chontaduros y 25 EXP, mostrar el contador 4 s, lanzar 16 partículas doradas, sonar dos tonos triangulares (523 y 784 Hz), mostrar "¡Cofre secreto! +3 chontaduros y 25 EXP" 2,6 s y dejar el cofre abierto (#4a3018) sin brillo.
- **Fuente:** `updTop()` L1749–L1751, `talkNpc()` L1660 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llegué a la isla del cofre del Nivel 2
  Cuando pulso F junto al cofre
  Entonces gano 3 chontaduros y 25 EXP y leo "¡Cofre secreto! +3 chontaduros y 25 EXP"
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal. El cofre ya no está sellado: no hay ojo de piedra en los niveles actuales.

### REQ-OBJ-018 · Signo de exclamación
- **EARS:** Mientras un personaje u objeto (garza, altar, paloma del tutorial) no fue usado, el juego deberá dibujar un "!" #ffd21a 40 px sobre él, oscilando ±2 px.
- **Fuente:** `drawTop()` L3577 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo la garza sin haberle hablado
  Cuando la miro
  Entonces tiene un "!" amarillo encima que sube y baja
  ```
- **Verificación:** Manual.
- **Fidelidad:** el cofre no lleva "!".

### REQ-OBJ-019 · Garza: diálogo
- **EARS:** Mientras Etsa está a menos de 26 px de la garza del Nivel 2 sin haberle hablado, cuando el jugador pulsa E (o toca Hablar), el juego deberá abrir el diálogo de la Garza: "Etsa... Iwia me lastimó el ala. Llevo días sin comer." y la pregunta "¿Me ayudarás?" con las opciones "Darle un chontaduro", "Preguntarle por Iwia" y "Seguir mi camino".
- **Fuente:** `talkNpc()` L1647–L1654 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy junto a la garza
  Cuando pulso E
  Entonces leo "Etsa... Iwia me lastimó el ala. Llevo días sin comer." y luego "¿Me ayudarás?" con 3 opciones
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales; la garza es invento del juego. El diálogo solo se abre una vez por intento.

### REQ-OBJ-020 · Garza: darle un chontaduro
- **EARS:** Cuando el jugador elige "Darle un chontaduro", el juego deberá: si tiene chontaduros, restar 1, sumar 30 EXP, poner una pluma extra (opcional) de guacamayo 22 px a la derecha y 4 px abajo de la garza y responder "¡Gracias! Te diré un secreto: escondí una pluma de guacamayo. Está aquí, a mi lado." y "Ganaste 30 de EXP y una pluma extra."; si no tiene, responder "No tienes chontaduros... Cosecha en las palmeras de chonta con G. Igual, gracias." (táctil: "… tocando Cosechar. …").
- **Fuente:** `talkNpc()` L1649–L1650; Decisión de Luis 2026-12-11, OBS-19 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que tengo 1 chontaduro
  Cuando elijo "Darle un chontaduro"
  Entonces quedo con 0, gano 30 EXP y aparece una pluma junto a la garza
  Dado que tengo 0 chontaduros
  Cuando elijo "Darle un chontaduro"
  Entonces la garza dice "No tienes chontaduros... Cosecha en las palmeras de chonta con G. Igual, gracias." (táctil: "No tienes chontaduros... Cosecha en las palmeras de chonta tocando Cosechar. Igual, gracias.")
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales. Decisión de Luis 2026-12-11 (OBS-19), ya reflejada en la Page (verificado): la respuesta sin chontaduros usa `T("con G", "tocando Cosechar")` (L1650); antes decía "con E" y "tocando Hablar", pero cosechar es G y el botón se llama "Cosechar" (REQ-CTL-027, REQ-CTL-019).

### REQ-OBJ-021 · Garza: otras respuestas
- **EARS:** Cuando el jugador elige "Preguntarle por Iwia", el juego deberá sumar 10 EXP y responder "Iwia vive en lo alto de la Amazonía. Sus sirvientes le temen al canto de las aves." y "Mientras más aves revivas, más te ayudarán contra él."; y cuando elige "Seguir mi camino", Etsa decir "Lo siento, tengo prisa." y la Garza "...Entiendo. Cuídate, Etsa.".
- **Fuente:** `talkNpc()` L1651–L1652 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el diálogo de la garza
  Cuando elijo "Preguntarle por Iwia"
  Entonces gano 10 EXP y leo las dos frases sobre Iwia
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

### REQ-OBJ-022 · Altar: diálogo
- **EARS:** Mientras Etsa está a menos de 26 px del altar del Nivel 5 sin haberlo usado, cuando el jugador pulsa E (o toca Hablar), el juego deberá abrir el diálogo del Espíritu ancestral: "Este es un lugar de los antiguos. Aquí se guarda la memoria de tu pueblo." y la pregunta "¿Qué buscas aquí, joven?" con las opciones "Honrar el lugar en silencio", "Buscar algo de valor" y "Preguntar por la historia del lugar", y al cerrarlo abrir el códice "Tzantza" si es la primera vez.
- **Fuente:** `talkNpc()` L1655–L1659 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy junto al altar del Nivel 5
  Cuando pulso E
  Entonces leo "¿Qué buscas aquí, joven?" con 3 opciones
  Y al terminar se abre el códice "Tzantza"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales. El altar se dibuja como piedra gris con franjas roja y dorada y un brillo turquesa.

### REQ-OBJ-023 · Altar: respuestas
- **EARS:** Cuando el jugador elige una opción del altar, el juego deberá: con "Honrar el lugar en silencio", dar +20 de vida máxima y responder "Tu respeto te honra. Que tu Tantar te proteja." y "Bendición: +20 de vida máxima."; con "Buscar algo de valor", sumar 4 chontaduros, mostrar el contador 4 s, hacer aparecer 4 sombras a 60–120 px y responder "Quien viene a saquear no entiende nada..." y "Encontraste 4 chontaduros, pero las sombras despertaron."; con "Preguntar por la historia del lugar", sumar 25 EXP y responder "Aquí los antiguos recordaban a sus guerreros y sus ritos, como el de la tzantza." y "Escucha con respeto. Es parte de la historia de tu pueblo.".
- **Fuente:** `talkNpc()` L1656–L1658 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el diálogo del altar
  Cuando elijo "Buscar algo de valor"
  Entonces gano 4 chontaduros y aparecen 4 sombras cerca
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales.

## Propiedades e invariantes

- **P-OBJ-01 (acotación):** el contador de chontaduros nunca es negativo.
- **P-OBJ-02 (seguridad):** en el tutorial ningún enemigo deja chontaduro.
- **P-OBJ-03 (seguridad):** cada palmera se cosecha como máximo una vez por intento de etapa.
- **P-OBJ-04 (acotación):** el cofre da su recompensa una sola vez por intento de etapa.
- **P-OBJ-05 (acotación):** la garza y el altar se usan una sola vez por intento de etapa.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Probabilidad de chontaduro por enemigo | guardián 0,6; resto 0,2 (0 en tutorial) | prob. | L1546 | Vigente |
| Radio para recoger | 12 | px | L1826 | Vigente |
| Vida del chontaduro en el suelo | 20 | s | L1827 | Vigente |
| Cosecha por palmera | +2 | chontaduros | L1744 | Vigente |
| Radio para cosechar | 22 desde la base (x, y + 12) | px | L1739, L1758 | Vigente |
| Curación por chontaduro | 30 | puntos | L1595 | Vigente |
| Espera entre comidas | 1 | s | L1595 | Vigente |
| Contador visible | 3 (comer/recoger), 4 (cosecha/cofre) | s | L1595, L1744, L1660 | Vigente |
| Radio de interacción con personajes y objetos | 26 | px | L1743 | Vigente |
| Radio de la jaula del mini jefe | 40 | px | L1740 | Vigente |
| Recompensa del cofre | +3 chontaduros, +25 EXP | — | L1660 | Vigente |
| Garza | chontaduro: −1, +30 EXP, pluma extra en (+22, +4) px; Iwia: +10 EXP | — | L1649–L1651 | Vigente |
| Altar | honrar: +20 vida máx.; valor: +4 chontaduros y 4 sombras a 60–120 px; historia: +25 EXP | — | L1656–L1658 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Cosechar y comer | Se entiende que la palmera da 2 y comer cura 30 | El jugador no sabe para qué sirve el chontaduro |
| Ritmo | Llegar al cofre del Nivel 2 | Es opcional y no frena el avance | El jugador se atasca buscándolo |
| Narrativa | Garza y altar | Las opciones se entienden y la recompensa se nota | El jugador no entiende qué ganó |
| Legibilidad | Pistas sobre Etsa | Se leen y dicen qué tecla usar | Se tapan con otros textos |

## Checklist de fidelidad al prototipo

- [ ] Chontaduro, palmera, cofre, garza y altar con el mismo dibujo.
- [ ] Textos de pista, cofre, garza y altar literales.
- [ ] Cofre del Nivel 2 visible desde el inicio.
- [ ] Teclas: F abrir, G cosechar, E hablar, Z comer.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-OBJ-001 | `killE()` L1546 | Gherkin REQ-OBJ-001 | P-OBJ-02 | Automática |
| REQ-OBJ-002 | `updTop()` L1826, `codex()` L876 | Gherkin REQ-OBJ-002 | P-OBJ-01 | Automática |
| REQ-OBJ-003 | `updTop()` L1827 | Gherkin REQ-OBJ-003 | — | Automática |
| REQ-OBJ-004 | `drawTop()` L3573 | Gherkin REQ-OBJ-004 | — | Manual |
| REQ-OBJ-005 | `updTop()` L1756–L1758, `drawPalm()` L1264–L1269 | Gherkin REQ-OBJ-005 | P-OBJ-03 | Automática |
| REQ-OBJ-006 | `eat()` L1595 | Gherkin REQ-OBJ-006 | P-OBJ-01 | Automática |
| REQ-OBJ-007 | `hud()` L3733 | Gherkin REQ-OBJ-007 | — | Manual |
| REQ-OBJ-008 | `drawTop()` L3614–L3622 | Gherkin REQ-OBJ-008 | — | Ambas |
| REQ-OBJ-009 | `initNew()` L1341, `drawTop()` L3577, `hud()` L3731 | Gherkin REQ-OBJ-009 | — | Automática |
| REQ-OBJ-011 | `updTop()` L1749–L1751, `talkNpc()` L1660 | Gherkin REQ-OBJ-011 | P-OBJ-04 | Automática |
| REQ-OBJ-018 | `drawTop()` L3577 | Gherkin REQ-OBJ-018 | — | Manual |
| REQ-OBJ-019 | `talkNpc()` L1647–L1654 | Gherkin REQ-OBJ-019 | P-OBJ-05 | Automática |
| REQ-OBJ-020 | `talkNpc()` L1649–L1650; Decisión de Luis 2026-12-11, OBS-19 | Gherkin REQ-OBJ-020 | P-OBJ-01 | Automática |
| REQ-OBJ-021 | `talkNpc()` L1651–L1652 | Gherkin REQ-OBJ-021 | — | Automática |
| REQ-OBJ-022 | `talkNpc()` L1655–L1659 | Gherkin REQ-OBJ-022 | P-OBJ-05 | Automática |
| REQ-OBJ-023 | `talkNpc()` L1656–L1658 | Gherkin REQ-OBJ-023 | — | Automática |

## Certificación del desarrollador

Definición de terminado de la parte OBJ: los 16 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 5 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 16 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
