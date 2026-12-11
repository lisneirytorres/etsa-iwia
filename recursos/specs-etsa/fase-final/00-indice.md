## Qué se especifica

- **Parte:** IDX · Índice de las especificaciones de "Etsa y el demonio Iwia", juego completo.
- **Alcance:** lista de archivos, alcance, lo que queda fuera, convenciones, decisiones de Luis, Pendientes abiertos, observaciones (diferencias o problemas vistos en el prototipo), diferencias entre el prototipo y la conversación de diseño, e IDs retirados.
- **Fuera de alcance:** el contenido detallado de cada parte (está en 01 a 15).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714) (fuente de verdad, leída completa con su código el 2026-12-11, versión `edits51`, publicada ≈ 5:00 PM hora de Ecuador); decisiones de diseño: conversación del bot Juegos · Leyendas; formato: FORMATO.md.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 y alcance ampliado por Luis a todo el juego (pedido del 2026-12-11).

### Para qué sirven estas specs

La fábrica de desarrollo construye en Godot 4.3 o superior (GDScript) un juego igual al prototipo, del título a los créditos, y certifica su propio trabajo con los criterios de aceptación. Si algo no está aquí, manda la Page; si la Page y estas specs no coinciden, se reporta a Luis antes de decidir, salvo en un requisito con estado "Pendiente de reflejar en el prototipo" (en esta versión no queda ninguno), donde manda la spec.

Nota de formato: FORMATO.md todavía describe el alcance "nivel 1 a 4.1" y 16 archivos; por pedido de Luis del 2026-12-11 el alcance es todo el juego y se agregan los archivos 12a a 12g (numerados dentro del bloque de niveles para que 14 y 15 sigan al final). FORMATO.md no se cambió; Luis puede actualizarlo.

### Archivos

| Archivo | Parte | Código | Requisitos | Propiedades |
|---|---|---|---|---|
| 00-indice.md | Índice | IDX | — | — |
| 01-alcance-y-vision.md | Alcance y visión | ALC | 10 | 5 |
| 02-presentacion-tecnica.md | Presentación técnica | TEC | 49 | 11 |
| 03-controles.md | Controles | CTL | 29 | 4 |
| 04-jugador.md | Jugador (Etsa) | JUG | 21 | 7 |
| 05-combate-y-armas.md | Combate y armas | CMB | 25 | 6 |
| 06-objetos-y-recursos.md | Objetos y recursos | OBJ | 16 | 5 |
| 07-aves-y-yapankam.md | Aves, plumas y Yápankam | AVE | 30 | 8 |
| 08-enemigos.md | Enemigos | ENE | 17 | 4 |
| 09-ui-hud-y-textos.md | Interfaz, HUD y textos | UI | 29 | 4 |
| 10-flujo-menus-y-cinematicas.md | Flujo, menús y cinemáticas | FLU | 30 | 5 |
| 11-tutorial.md | Tutorial | TUT | 17 | 4 |
| 12-nivel-4-1-rio-crecido.md | Amazonía Baja · Nivel 1 (antes 4.1) | RIO | 6 | 1 |
| 12a-reglas-comunes-de-niveles.md | Reglas comunes de los niveles 1 a 6 (nuevo) | NIV | 19 | 5 |
| 12b-nivel-2.md | Amazonía Baja · Nivel 2 (nuevo) | DSH | 6 | 2 |
| 12c-nivel-3.md | Amazonía Baja · Nivel 3 (nuevo) | EMB | 4 | 1 |
| 12d-mini-jefe-emboscado-de-corteza.md | Nivel 4 · Mini jefe: Emboscado de corteza (nuevo) | MJF | 19 | 3 |
| 12e-nivel-5.md | Amazonía Alta · Nivel 5 (nuevo) | DER | 7 | 1 |
| 12f-nivel-6-meganivel.md | Amazonía Alta · Nivel 6 (meganivel) (nuevo) | MEG | 7 | 3 |
| 12g-pelea-con-iwia.md | Pelea con Iwia (vista lateral) (nuevo) | IWI | 35 | 5 |
| 13-campamento-y-progresion.md | Campamento y progresión | CAM | 16 | 3 |
| 14-matriz-de-trazabilidad.md | Matriz de trazabilidad global | MAT | (reúne los anteriores) | — |
| 15-definicion-de-terminado.md | Definición de terminado y certificación | DOD | 12 condiciones DOD | 3 |
| **Total** | | | **392** | **87** |

El archivo 12 conserva su nombre `12-nivel-4-1-rio-crecido.md` para no romper enlaces, pero ahora especifica el "Amazonía Baja · Nivel 1".

### Alcance

Todo el juego, en este orden: título (con "Elegir sección" solo en el build de depuración, "Controles" y "Leyenda e invención"), "Pesadilla (cinemática)", "Tutorial: tras la paloma", "La verdad (cinemática)", "Amazonía Baja · Nivel 1", "Amazonía Baja · Nivel 2", "Amazonía Baja · Nivel 3", "Nivel 4 · Mini jefe: Emboscado de corteza", "Reflexión con las aves (cinemática)", "Amazonía Alta · Nivel 5", "Amazonía Alta · Nivel 6 (meganivel)", "Encuentro con Iwia (cinemática)", "Pelea con Iwia" y "Final y créditos", con el campamento después de cada nivel y del mini jefe. Incluye pausa, "Mis aves", códices, diálogos, derrota y reintento, subida de nivel y controles de teclado, mouse y táctiles.

### Fuera de alcance (solo se lista, no se especifica)

- Código sin uso que la Page todavía conserva (OBS-22): niveles por salas `LV` (4.1 a 4.6 antiguos), río con troncos y canoas, cueva, ceibo, pantano, trampas, cascada como mecánica, persecución de la sombra ("caza"), monstruitos "lazo", ojo de piedra, cofre sellado y paso secreto, palanca y atajo, jaulas con perico, arena por radio, aparición continua de enemigos, anillo de aves `P.orb`, marca de enemigo `e.mark`.
- Lo que solo existió en la conversación de diseño y no está en la Page (por ejemplo, la propuesta de Panki la anaconda).

### Convenciones

- Requisitos REQ-[PARTE]-NNN en EARS con un solo "deberá"; criterios en Gherkin (Dado/Cuando/Entonces) con resultado observable; propiedades P-[PARTE]-NN de seguridad, acotación o causalidad.
- "L####" = número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11 (para ubicar la fuente; si la Page cambia, manda el nombre de la función o constante citada).
- Verificación: "Automática" = prueba automatizada en Godot; "Manual" = una persona jugando o mirando; "Ambas".
- Coordenadas en px de la pantalla nativa de 320 × 180; casillas de 16 px (en los mapas de texto, (x, y) en casillas); colores en hexadecimal tal como en la Page.
- Textos entre comillas = copia literal de la Page (tildes, signos y espacios incluidos). Variante táctil entre paréntesis.
- Origen leyenda / invento: según "Leyenda e invención" (L3893) y los créditos (`CREDITS` L495) de la Page.
- Estado de un requisito: "Vigente" = coincide con la Page; "Pendiente de reflejar en el prototipo" = comportamiento exigido por una decisión de Luis que la Page todavía no tiene; mientras difieran, manda el requisito (en esta versión, con la Page `edits51`, no queda ningún requisito en ese estado). "Pendiente" = falta que Luis lo defina; no se inventa. Los requisitos de arquitectura de la decisión de contenido modificable (REQ-ALC-010, REQ-TEC-041 a REQ-TEC-048) no describen comportamiento del prototipo: están "Vigente" y mandan siempre.
- Builds: "depuración" = con ganchos de prueba y "Elegir sección"; "release" = sin ninguno de los dos.

### Decisiones de Luis

| ID | Decisión | Dónde quedó | Estado con la Page publicada (`edits51`) |
|---|---|---|---|
| PEND-01 | Ganchos de prueba equivalentes a `window.__etsa`, solo en builds de depuración. | REQ-TEC-027 a REQ-TEC-034, REQ-TEC-040, REQ-ALC-009 | Reflejada en la Page (`edits51`): release por defecto y depuración con `?debug=1`; Vigente |
| PEND-02 | Generador de mapas idéntico al de la Page (misma semilla por nivel). | REQ-TEC-021, REQ-NIV-001 | Vigente |
| PEND-03 | "Elegir sección (para el equipo)" solo en builds de depuración. La parte de "etapas posteriores a la 4.1 en gris" queda superada: con el alcance ampliado, todas las etapas se eligen, como en la Page. | REQ-FLU-001 a REQ-FLU-004, REQ-FLU-025 | Gris superado; solo depuración: reflejada en la Page (`edits51`); Vigente |
| PEND-04 | Entrega en escritorio, web y celular táctil; los requisitos táctiles se certifican en esta entrega. | REQ-ALC-008, DOD-09, DOD-10 | Vigente |
| OBS-01 | Se quita el cartel "AMAZONÍA BAJA" del final de La verdad. | REQ-FLU-010 | Reflejada en la Page (`edits51`); Vigente |
| OBS-02 | En el Nivel 1 todos los códices llevan el pie de tradición shuar, incluso los de texto inventado. | REQ-UI-016, REQ-UI-023 | Decidida; texto y clasificación definidos 2026-12-11 (PEND-07 cerrado); reflejada en la Page (`edits51`); Vigente |
| OBS-04 | Daño base del Nanki 22, sin la mejora `nankiF`. | REQ-CMB-009 | Reflejada en la Page (`edits51`): `const dmg = 22;`; Vigente |
| OBS-05 | La puntería sigue al mouse aunque no se toque. | REQ-CTL-003 | Decidida; 2 s de reposo y puntería automática (PEND-09 cerrado 2026-12-11); reflejada en la Page (`edits51`) |
| OBS-06 | El consejo de entrada dura 3,2 s. | REQ-RIO-016, REQ-NIV-014 | Vigente en la práctica (el tope de 3,2 s lo acorta; ver OBS-25) |
| OBS-07 | El paso 6 del tutorial se completa al recoger el chontaduro. | REQ-TUT-016 | Decidida; texto y vida definidos 2026-12-11 (PEND-10 cerrado); reflejada en la Page (`edits51`) |
| OBS-13, OBS-18 | El camino de Yápankam no abre espinas, tierra, troncos ni el ojo de piedra; palmeras como la Page. | REQ-AVE-015 | Vigente (la Page ya lo hace) |
| OBS-15 | Una subida de nivel pendiente se borraba al cambiar de etapa. | REQ-FLU-009 | Decidida; momento definido 2026-12-11 (PEND-11 cerrado); reflejada en la Page (`edits51`) |
| OBS-16 | La caja de diálogo con opciones no se especificaba. | REQ-UI-025 a REQ-UI-029 | Superada por el alcance ampliado: ahora se especifica |
| PEND-12 | El registro del reparto de enemigos en la consola ("Ok, este nivel tiene…") va solo en builds de depuración (decisión de Luis 2026-12-11). | REQ-NIV-004 | Reflejada en la Page (`edits51`): solo con `DEBUG`; Vigente |
| OBS-19 | La Garza, sin chontaduros, dice "con G" (táctil: "tocando Cosechar") en lugar de "con E" ("tocando Hablar") (decisión de Luis 2026-12-11). | REQ-OBJ-020 | Reflejada en la Page (`edits51`); Vigente |
| OBS-20 | El códice táctil de la chonta dice "toca Comer", el nombre real del botón (decisión de Luis 2026-12-11). | REQ-UI-015 (tabla de códices en 09) | Reflejada en la Page (`edits51`); Vigente |
| OBS-21 | El Emboscado de corteza (J) tiene su propio retrato en lugar del felino (decisión de Luis 2026-12-11; diseño aprobado por Luis 2026-12-11, PEND-14: cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojos amarillos brillantes (#ffd21a), coherente con su sprite en el mapa). | REQ-UI-014, REQ-MJF-004 | Reflejada en la Page (`edits51`); Vigente |
| OBS-23 | El códice "cueva" del Nivel 2 habla de rocas en lugar de una cueva pequeña (decisión de Luis 2026-12-11; texto aprobado por Luis 2026-12-11, PEND-13: "El claro de rocas (invento del juego)"). | REQ-DSH-005, REQ-UI-015 | Reflejada en la Page (`edits51`); Vigente |
| OBS-25 | Tope uniforme de 3,2 s en todos los avisos de la vista desde arriba (decisión de Luis 2026-12-11). | REQ-NIV-014, REQ-NIV-018, REQ-MJF-015, REQ-MJF-017 | Vigente (como la Page) |
| OBS-26 | La grafía "Lisneiry Torres" de los créditos queda tal cual (decisión de Luis 2026-12-11). | REQ-FLU-028 | Vigente |
| OBS-27 | Mini jefe: la salida se dibuja recién cuando se abre la jaula y se quita el aviso "La jaula está cerrada…" (decisión de Luis 2026-12-11). | REQ-NIV-017, REQ-MJF-016, REQ-MJF-019 | Reflejada en la Page (`edits51`); Vigente |
| OBS-28 | Cuando coinciden el aviso de emboscada o de la 4.ª subregión con "¡El sendero de luz se abrió!…", se encolan y salen en orden: primero el de la emboscada o subregión (decisión de Luis 2026-12-11). | REQ-NIV-008, REQ-NIV-012, REQ-MEG-004 | Reflejada en la Page (`edits51`); Vigente |
| PEND-06 | Título de release: marco (78, 76, 164 × 49) con las 3 opciones cada 13 px desde y = 82 (decisión de Luis 2026-12-11). | REQ-FLU-025 | Reflejada en la Page (`edits51`); Vigente |
| PEND-07 | Pie de códice: "Basado en relatos de la tradición shuar." para leyenda shuar real; "Creado para el juego." para los inventados, en todas las etapas (decisión de Luis 2026-12-11). | REQ-UI-016, REQ-UI-023 | Reflejada en la Page (`edits51`); Vigente |
| PEND-09 | Mouse quieto: 2 s de reposo y luego puntería automática activa (decisión de Luis 2026-12-11). | REQ-CTL-003, REQ-CTL-004 | Reflejada en la Page (`edits51`); Vigente |
| PEND-10 | Paso 6: textos "Recoge el chontaduro y presiona Z para comerlo" (corregido por OBS-31) / "Recoge el chontaduro y toca Comer"; si se acaba el tiempo, el Nivel 1 empieza con vida 100 (decisión de Luis 2026-12-11). | REQ-TUT-016, REQ-TUT-017 | Reflejada en la Page (`edits51`); Vigente |
| PEND-11 | Subida pendiente al cambiar de etapa: la elección se ofrece al entrar al campamento o al inicio de la siguiente etapa jugable, antes del combate (decisión de Luis 2026-12-11). | REQ-FLU-009 | Reflejada en la Page (`edits51`); Vigente |
| PEND-15 | Datos faltantes o inválidos: críticos con aviso "No se pudieron cargar los datos del juego. Reinstala o verifica los archivos."; menores con el valor por defecto de las tablas; depuración nombra archivo y campo (decisión de Luis 2026-12-11). | REQ-TEC-049 | Vigente |
| Contenido modificable | El juego permite modificar personajes, diálogos, escenas, obstáculos y, en general, todo el contenido editando archivos de datos, sin tocar la lógica; se certifica con los datos originales fieles al prototipo (decisión de Luis 2026-12-11). | REQ-ALC-010, REQ-TEC-041 a REQ-TEC-048, DOD-12 | Vigente (requisito de arquitectura; la Page lo tiene todo en código) |
| OBS-29 | Las modificaciones de contenido son para que el equipo edite archivos de datos del proyecto en Godot sin tocar la lógica; no incluyen mods externos en el build exportado ni un editor dentro del juego (confirmación de Luis 2026-12-11). | REQ-ALC-010, REQ-TEC-041 a REQ-TEC-048 | Vigente |
| OBS-30 | Si falta un archivo de datos o un valor es inválido o vacío: en depuración se detiene la carga o se reporta el error con archivo y campo; en release el juego no se cuelga ni falla en silencio, usa un valor seguro por defecto para un parámetro menor y muestra un aviso legible si falta un archivo crítico (decisión de Luis 2026-12-11; detalle Pendiente, PEND-15). | REQ-TEC-049 | Vigente (requisito de arquitectura) |
| OBS-10, OBS-17 | Cofre sellado visible desde fuera; sin palmera en la emboscada de la 4.1. | — | Ya no aplican: ese contenido ya no existe en la Page |
| PEND-13 | Códice del Nivel 2 (clave `cueva`): título "El claro de rocas (invento del juego)"; texto "Invento del equipo: este rincón de rocas no sale en la leyenda de Etsa. En la selva amazónica, los claros rodeados de piedras sirven de refugio natural."; "En el juego: en el nivel 2, el cofre de la isla está rodeado de rocas." (teclado y táctil); pie "Creado para el juego." (texto aprobado por Luis 2026-12-11). | REQ-DSH-005, REQ-UI-015 | Reflejada en la Page (`edits51`); Vigente |
| PEND-14 | Retrato J del Emboscado de corteza: cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojos amarillos brillantes (#ffd21a), coherente con su sprite en el mapa (diseño aprobado por Luis 2026-12-11). | REQ-UI-014, REQ-MJF-004 | Reflejada en la Page (`edits51`); Vigente |
| OBS-31 | Texto teclado del paso 6 del tutorial: "Recoge el chontaduro y presiona Z para comerlo"; se come con Z (táctil: "Recoge el chontaduro y toca Comer") (corrección aprobada por Luis 2026-12-11). | REQ-TUT-016 | Reflejada en la Page (`edits51`); Vigente |

### Pendientes para Luis (todos cerrados)

**Quedan 0 Pendientes abiertos: PEND-01 a PEND-15 están todos cerrados.** La tabla es el registro de cada pregunta y de cómo se cerró. También quedan 0 observaciones sin decidir (ver la tabla de observaciones).

| ID | Pregunta concreta | Afecta | Estado |
|---|---|---|---|
| PEND-05 | Gris de las etapas posteriores a la 4.1 en "Elegir sección". | REQ-FLU-003 | Cerrado: ya no aplica (todas las etapas se eligen) |
| PEND-06 | En el build de release el título tiene 3 opciones: ¿se queda el marco (78, 76, 164 × 62) con las opciones cada 13 px desde y 82, o se reacomoda? | REQ-FLU-025 | Cerrado (decidido 2026-12-11): marco (78, 76, 164 × 49), 3 opciones cada 13 px desde y = 82, sin hueco vacío abajo; la Page ya lo refleja (`edits51`) |
| PEND-07 | ¿Qué texto lleva el pie de los códices con texto inventado, y cuáles son? | REQ-UI-016, REQ-UI-023 | Cerrado (decidido 2026-12-11): leyenda shuar real "Basado en relatos de la tradición shuar."; inventados "Creado para el juego." en todas las etapas, incluido el Nivel 1 (clasificación por códice en la tabla de 09); la Page ya lo refleja (`edits51`) |
| PEND-08 | Distancia del mensaje del cofre sellado. | REQ-OBJ-010 (retirado) | Cerrado: el cofre sellado ya no existe |
| PEND-09 | Mouse quieto: ¿cuántos segundos de reposo? Y al volver, ¿apunta en la dirección de Etsa o usa la puntería automática? | REQ-CTL-003, REQ-CTL-004 | Cerrado (decidido 2026-12-11): 2 s de reposo; después, puntería automática activa, igual que jugando solo con teclado; la Page ya lo refleja (`edits51`) |
| PEND-10 | Paso 6 del tutorial: ¿cuál es el texto nuevo (teclado y táctil)? Si se acaba el tiempo sin comer, ¿con cuánta vida empieza el Nivel 1? | REQ-TUT-016, REQ-TUT-017 | Cerrado (decidido 2026-12-11): "Recoge el chontaduro y presiona Z para comerlo" (corregido por OBS-31) / táctil "Recoge el chontaduro y toca Comer"; si se acaba el tiempo, al entrar al Nivel 1 la vida es 100; la Page ya lo refleja (`edits51`) |
| PEND-11 | Si queda una subida de nivel pendiente al cambiar de etapa, ¿cuándo se ofrece la elección? | REQ-FLU-009 | Cerrado (decidido 2026-12-11): al entrar al campamento o al inicio de la siguiente etapa jugable, antes de que empiece el combate; la Page ya lo refleja (`edits51`) |
| PEND-12 | ¿El registro del reparto de enemigos en la consola ("Ok, este nivel tiene…") va también en el build de release, o solo en depuración? | REQ-NIV-004 | Cerrado (decidido 2026-12-11): solo en depuración; la Page ya lo refleja (`edits51`) |
| PEND-13 | Texto literal del códice del Nivel 2 que habla de rocas (título, texto de leyenda y línea "En el juego"), que lo redacta Juegos · Leyendas. | REQ-DSH-005, REQ-UI-015 | Cerrado (aprobado por Luis 2026-12-11): "El claro de rocas (invento del juego)" con su texto, línea de juego y pie "Creado para el juego." (ver tabla de decisiones); la Page ya lo refleja (`edits51`) |
| PEND-14 | Diseño del retrato del Emboscado de corteza (reemplaza al felino), que lo define Juegos · Leyendas. | REQ-UI-014, REQ-MJF-004 | Cerrado (aprobado por Luis 2026-12-11): cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojos amarillos brillantes (#ffd21a), coherente con su sprite en el mapa; la Page ya lo refleja (`edits51`) |
| PEND-15 | Archivos de datos faltantes o inválidos en release (REQ-TEC-049): parámetros menores, archivos críticos, valor por defecto y texto del aviso. | REQ-TEC-049 | Cerrado (decidido 2026-12-11): críticos = mapas/escenas de niveles, archivo principal de diálogos/UI y definiciones de personajes/jefes, con el aviso "No se pudieron cargar los datos del juego. Reinstala o verifica los archivos."; menores = números o campos opcionales, que usan el valor por defecto de las tablas de estas specs; en depuración el error nombra archivo y campo; REQ-TEC-049 Vigente y certificable |

### Observaciones (informativas o decididas; la columna "Estado" dice cuál)

| ID | Observación | Dónde | Estado |
|---|---|---|---|
| OBS-01 | "AMAZONÍA BAJA" sale dos veces seguidas: al final de La verdad y al entrar al Nivel 1. | REQ-FLU-010, REQ-RIO-016 | Decidida (quitar el de La verdad); reflejada en la Page (`edits51`) |
| OBS-02 | En el Nivel 1 todos los códices llevan el pie de tradición shuar, incluso los de texto inventado. | REQ-UI-016, REQ-UI-023 | Decidida; texto y clasificación definidos 2026-12-11 (PEND-07 cerrado); reflejada en la Page (`edits51`); Vigente |
| OBS-03 | `LCF.b1` y `LV.b1` tenían anchos distintos. | — | Ya no aplica (el Nivel 1 usa su mapa de texto de 70 casillas) |
| OBS-04 | El daño del Nanki usaba `nankiF`, que no existe en `PERKS`. | REQ-CMB-009 | Decidida (base 22); reflejada en la Page (`edits51`) |
| OBS-05 | La puntería sigue al mouse aunque no se toque. | REQ-CTL-003 | Decidida; 2 s de reposo y puntería automática (PEND-09 cerrado 2026-12-11); reflejada en la Page (`edits51`) |
| OBS-06 | El consejo de entrada se pide por 5 s y el tope lo corta a 3,2 s. | REQ-RIO-016, REQ-NIV-014 | Decidida: 3,2 s |
| OBS-07 | El paso 6 del tutorial se completa al recoger el chontaduro. | REQ-TUT-016 | Decidida; texto y vida definidos 2026-12-11 (PEND-10 cerrado; texto corregido por OBS-31); reflejada en la Page (`edits51`) |
| OBS-08 | Duración del tutorial ≈ 55 a 110 s; meta ≈ 1,5 min. | 11 | Informativa; no requiere decisión de Luis |
| OBS-09 | En la conversación se dijo por un tiempo que R recarga; la Page usa C. | REQ-CTL-010 | Informativa; no requiere decisión de Luis |
| OBS-10 | Mensaje del cofre sellado casi invisible. | — | Ya no aplica |
| OBS-11 | Créditos con "Integrante 1…" de relleno. | REQ-FLU-028 | Resuelta en la Page (nombres reales; ver OBS-26) |
| OBS-12 | Monstruitos "azules" dibujados negros. | — | Ya no aplica (los "lazo" ya no aparecen) |
| OBS-13 | El camino de Yápankam abría espinas. | REQ-AVE-015 | Resuelta en la Page |
| OBS-14 | La página "Controles" solo usa el título de `INFO[0]`/`INFOT`. | REQ-FLU-005 | Informativa; no requiere decisión de Luis |
| OBS-15 | Una subida de nivel pendiente se borraba al cambiar de etapa. | REQ-FLU-009 | Decidida; momento definido 2026-12-11 (PEND-11 cerrado); reflejada en la Page (`edits51`) |
| OBS-16 | Caja de diálogo con opciones fuera de la entrega anterior. | REQ-UI-025 a REQ-UI-029 | Superada: ahora en alcance |
| OBS-17 | Palmera en la sala de la emboscada de la 4.1. | — | Ya no aplica |
| OBS-18 | El camino de Yápankam abría el ojo de piedra. | REQ-AVE-015 | Ya no aplica (el ojo de piedra no existe) |
| OBS-19 | La Garza, si no tienes chontaduros, dice "Cosecha en las palmeras de chonta con E", pero cosechar es G (táctil dice "tocando Hablar"). | REQ-OBJ-020 | Decidida 2026-12-11: se corrige a "G" y "Cosechar"; reflejada en la Page (`edits51`) |
| OBS-20 | El códice táctil de la chonta dice "toca Chontaduro para comer", pero el botón se llama "Comer". | 09 (códices) | Decidida 2026-12-11: "toca Comer"; reflejada en la Page (`edits51`) |
| OBS-21 | El retrato del Emboscado de corteza (J) era el dibujo felino del jaguar anterior. | REQ-UI-014, REQ-MJF-004 | Decidida 2026-12-11: cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojos amarillos brillantes (#ffd21a), coherente con su sprite en el mapa (PEND-14 cerrado); reflejada en la Page (`edits51`) |
| OBS-22 | La Page conserva mucho código sin uso (lista en "Fuera de alcance"); `CUTF` incluye "a3", que ya no es una etapa, y el Nivel 6 no tiene plumas. | 01, 06, 07, 12 | Informativa; no requiere decisión de Luis |
| OBS-23 | El códice "cueva" dice que el cofre del Nivel 2 está "en la boca de una cueva pequeña", pero el mapa solo lo rodea de rocas. | REQ-DSH-005 | Decidida 2026-12-11: el códice pasa a ser "El claro de rocas (invento del juego)" (PEND-13 cerrado); reflejada en la Page (`edits51`) |
| OBS-24 | El gancho `map()` devuelve campos de troncos, islas, jaulas, ojo de piedra y arena que en los niveles nuevos vienen vacíos. | REQ-TEC-029 | Informativa; no requiere decisión de Luis |
| OBS-25 | `say()` acota a 3,2 s todos los avisos de la vista desde arriba, así que se acortan los que piden más: consejo de nivel (5 s), jaula abierta (4,2 s), victoria sobre el mini jefe (3,4 s), consejo del dash (3,6 s) y otros. | REQ-NIV-014, REQ-NIV-018, REQ-MJF-015, REQ-MJF-017 | Decidida 2026-12-11: se deja 3,2 s uniforme (Vigente) |
| OBS-26 | Créditos: "Germain García · Lisneiry Torres". Por confirmar la grafía de "Lisneiry". | REQ-FLU-028 | Confirmada 2026-12-11: se deja "Lisneiry Torres" (Vigente) |
| OBS-27 | Mini jefe: la salida se dibuja en cuanto muere el jefe pero solo funciona después de abrir la jaula; y el aviso "La jaula está cerrada…" no se puede ver, porque la arena cerrada no deja llegar a la jaula con el jefe vivo. | REQ-NIV-017, REQ-MJF-016, REQ-MJF-019 | Decidida 2026-12-11: salida al abrir la jaula y sin aviso inalcanzable; reflejada en la Page (`edits51`) |
| OBS-28 | Cuando lo último que falta es una emboscada o subregión, su aviso ("¡Emboscada superada!…", "¡Despejaste las 4 subregiones!…") sale en el mismo instante que "¡El sendero de luz se abrió!…" y queda tapado por este. | REQ-NIV-008, REQ-NIV-012, REQ-MEG-004 | Decidida 2026-12-11: se encolan los dos avisos; reflejada en la Page (`edits51`) |
| OBS-29 | "Permitir modificaciones" se interpreta como: el equipo edita archivos de datos del proyecto (.tres, .tscn, .json o tablas) sin tocar la lógica. No se piden mods de jugadores en el build exportado ni un editor dentro del juego, y un comportamiento que el juego no tiene todavía (p. ej. un ataque nuevo) sigue necesitando código. | REQ-ALC-010, REQ-TEC-041 a REQ-TEC-049 | Confirmada por Luis 2026-12-11: el equipo edita archivos de datos del proyecto en Godot sin tocar la lógica; no incluye mods externos en el build exportado ni un editor dentro del juego |
| OBS-30 | No está definido qué hace el juego si un archivo de datos falta o trae un valor inválido: la Page no tiene datos externos, así que no hay comportamiento que copiar. | REQ-TEC-049 | Decidida y cerrada por Luis 2026-12-11; detalle definido en PEND-15 (cerrado) |
| OBS-31 | El texto decidido para el paso 6 del tutorial decía "presiona R para comerlo", pero comer es Z (R es soplar o revivir). | REQ-TUT-016 | Decidida y cerrada por Luis 2026-12-11: "Recoge el chontaduro y presiona Z para comerlo"; reflejada en la Page (`edits51`) |

### Diferencias entre la Page y la conversación de Juegos · Leyendas

Manda la Page publicada; no requieren decisión de Luis porque la spec ya sigue la Page en los tres casos.

| Tema | Conversación | Page publicada | Dónde |
|---|---|---|---|
| Recarga manual | "la recarga con `C` desde el Nivel 2 en adelante" | La recarga es manual desde el Nivel 1 (y el mini jefe), con el aviso "C: recargar" 4 s al entrar al Nivel 1. | REQ-CMB-003, REQ-CMB-004 |
| Paso a la fase 2 de Iwia | "aparece la segunda barra morada sin aviso" / "segunda barra sorpresa" | Al pasar del 50 % Iwia ruge, se vuelve invulnerable 1,6 s, la barra parpadea 1,2 s y sale un diálogo automático ("¡Esas aves eran MÍAS!…") seguido de un aviso. | REQ-IWI-014, REQ-IWI-032 |
| Nivel 6 | Primero 20 enemigos (5 por subregión) | 12 (3 por subregión); el recorte se acordó después en la misma conversación, así que coincide. | REQ-MEG-002 |

### IDs retirados

No se reutilizan. Motivo: su contenido ya no existe en la Page publicada (OBS-22) o se movió a otra parte.

| ID | Motivo / reemplazo |
|---|---|
| REQ-OBJ-010, REQ-OBJ-012 a REQ-OBJ-017 | Cofre sellado, ojo de piedra, espinas y paso del cofre, palanca y jaulas con perico: código sin uso. |
| REQ-ENE-007, REQ-ENE-008, REQ-ENE-009, REQ-ENE-012, REQ-ENE-013 | Monstruito "lazo" y aparición continua de enemigos: ya no existen. El reparto por nivel está en REQ-NIV-002 y REQ-NIV-003. |
| REQ-RIO-001 a REQ-RIO-007, REQ-RIO-010 a REQ-RIO-015, REQ-RIO-017 | Mapa por salas, río con troncos y canoas, palanca del puente, nombres de zona, emboscada por radio y ambiente del río de la antigua 4.1. |
| REQ-RIO-008, REQ-RIO-009 | Caída al agua y última posición segura: pasan a REQ-NIV-011. |
| REQ-RIO-018 | Salida: pasa a REQ-NIV-017. |
| P-RIO-01 a P-RIO-05 | Propiedades de la antigua 4.1; la nueva es P-RIO-06. |

## Requisitos

No aplica: este archivo no define requisitos.

## Propiedades e invariantes

No aplica.

## Tabla de valores de ajuste

No aplica: cada parte tiene la suya.

## Prueba jugable manual

No aplica: ver cada parte y 15-definicion-de-terminado.md.

## Checklist de fidelidad al prototipo

- [ ] Antes de empezar, el desarrollador abrió la Page y jugó del título a los créditos.
- [ ] Decisiones de Luis reflejadas en las specs y no quedan Pendientes abiertos (PEND-01 a PEND-15 cerrados) ni observaciones sin decidir.

## Trazabilidad

Ver 14-matriz-de-trazabilidad.md.

## Certificación del desarrollador

Ver 15-definicion-de-terminado.md.

