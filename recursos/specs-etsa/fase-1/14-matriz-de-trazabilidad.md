## Qué se especifica

- **Parte:** MAT · Matriz de trazabilidad global.
- **Alcance:** todos los requisitos REQ y propiedades P de los archivos 01 a 13, con su archivo, elemento del prototipo, criterio, propiedad y verificación.
- **Fuera de alcance:** lo posterior a la 4.1 (ver 00-indice.md).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714); archivos 01 a 13 de estas specs.
- **Versión:** 1.1 · **Fecha:** 2026-12-06 · **Estado:** Borrador con las decisiones de Luis del 2026-12-06.
- **Convención:** generada a partir de los archivos 01 a 13; si cambia un requisito, se regenera esta matriz. "Ambas" = automática + manual.

## Requisitos

Este archivo no define requisitos nuevos; reúne los de 01 a 13.

### Resumen por archivo

| Archivo | Requisitos | Propiedades |
|---|---|---|
| 01-alcance-y-vision.md | 9 | 4 |
| 02-presentacion-tecnica.md | 34 | 7 |
| 03-controles.md | 25 | 4 |
| 04-jugador.md | 18 | 7 |
| 05-combate-y-armas.md | 21 | 5 |
| 06-objetos-y-recursos.md | 18 | 4 |
| 07-aves-y-yapankam.md | 20 | 7 |
| 08-enemigos.md | 17 | 4 |
| 09-ui-hud-y-textos.md | 23 | 4 |
| 10-flujo-menus-y-cinematicas.md | 25 | 5 |
| 11-tutorial.md | 17 | 4 |
| 12-nivel-4-1-rio-crecido.md | 19 | 5 |
| 13-campamento-y-progresion.md | 16 | 3 |
| **Total** | **262** | **63** |

### Resumen por verificación

| Verificación | Requisitos |
|---|---|
| Ambas | 36 |
| Automática | 175 |
| Manual | 51 |

### Requisitos en estado distinto de Vigente

- REQ-ALC-009 (01-alcance-y-vision.md): Pendiente de reflejar en el prototipo
- REQ-TEC-027 (02-presentacion-tecnica.md): Pendiente de reflejar en el prototipo
- REQ-CTL-003 (03-controles.md): Pendiente de reflejar en el prototipo
- REQ-CMB-009 (05-combate-y-armas.md): Pendiente de reflejar en el prototipo
- REQ-OBJ-010 (06-objetos-y-recursos.md): Pendiente de reflejar en el prototipo
- REQ-AVE-015 (07-aves-y-yapankam.md): Pendiente de reflejar en el prototipo
- REQ-UI-016 (09-ui-hud-y-textos.md): Pendiente de reflejar en el prototipo
- REQ-UI-023 (09-ui-hud-y-textos.md): Pendiente de reflejar en el prototipo
- REQ-FLU-003 (10-flujo-menus-y-cinematicas.md): Pendiente de reflejar en el prototipo
- REQ-FLU-004 (10-flujo-menus-y-cinematicas.md): Pendiente de reflejar en el prototipo
- REQ-FLU-009 (10-flujo-menus-y-cinematicas.md): Pendiente de reflejar en el prototipo
- REQ-FLU-010 (10-flujo-menus-y-cinematicas.md): Pendiente de reflejar en el prototipo
- REQ-FLU-025 (10-flujo-menus-y-cinematicas.md): Pendiente de reflejar en el prototipo
- REQ-TUT-016 (11-tutorial.md): Pendiente de reflejar en el prototipo
- REQ-TUT-017 (11-tutorial.md): Pendiente de reflejar en el prototipo
- REQ-RIO-016 (12-nivel-4-1-rio-crecido.md): Pendiente de reflejar en el prototipo

## Propiedades e invariantes

| Propiedad | Tipo | Archivo | Enunciado |
|---|---|---|---|
| P-ALC-01 | seguridad | 01-alcance-y-vision.md | ningún texto de las etapas 1 a 4.1 atribuye a la leyenda un elemento de la lista "INVENTADO PARA EL JUEGO". |
| P-ALC-02 | acotación | 01-alcance-y-vision.md | el número de aves del juego es siempre 10 (9 rescatables + Yápankam); el contador "Aves x/10" nunca supera 10. |
| P-ALC-03 | causalidad | 01-alcance-y-vision.md | el campamento posterior a la 4.1 solo se alcanza después de completar la 4.1 (o al elegirlo vía "Elegir sección" del build de depuración + completar). |
| P-ALC-04 | seguridad | 01-alcance-y-vision.md | el build de release nunca contiene herramientas de equipo (ganchos de prueba ni "Elegir sección"). |
| P-TEC-01 | acotación | 02-presentacion-tecnica.md | el búfer interno siempre mide 320 × 180, en todas las escenas. |
| P-TEC-02 | acotación | 02-presentacion-tecnica.md | dt por cuadro ∈ [0; 0,05] s. |
| P-TEC-03 | acotación | 02-presentacion-tecnica.md | partículas ≤ 400 y textos flotantes ≤ 60 en todo momento. |
| P-TEC-04 | seguridad | 02-presentacion-tecnica.md | con la misma semilla, la generación del mapa es determinista. |
| P-TEC-05 | seguridad | 02-presentacion-tecnica.md | el mapa del tutorial y el de la 4.1 son idénticos casilla por casilla a los de la Page. |
| P-TEC-06 | seguridad | 02-presentacion-tecnica.md | el build de release no contiene ningún gancho de prueba (REQ-TEC-028 a REQ-TEC-034). |
| P-TEC-07 | seguridad | 02-presentacion-tecnica.md | leer con un gancho no cambia la partida; los ganchos de acción (saltar, mover, completar, llamar, cerrar capas, fijar paso, modo táctil) solo existen en depuración. |
| P-CTL-01 | acotación | 03-controles.md | la magnitud del vector de movimiento de entrada es siempre ≤ 1. |
| P-CTL-02 | seguridad | 03-controles.md | fuera de la 4.1 la tecla C y el botón Recargar no existen ni tienen efecto. |
| P-CTL-03 | seguridad | 03-controles.md | durante los 0,25 s posteriores a cerrar un diálogo no se produce ningún ataque. |
| P-CTL-04 | causalidad | 03-controles.md | el botón "Paloma" solo aparece después de recibir el amuleto. |
| P-JUG-01 | acotación | 04-jugador.md | 0 ≤ vida ≤ vida máxima en todo momento. |
| P-JUG-02 | seguridad | 04-jugador.md | los pies de Etsa nunca están dentro de una casilla sólida. |
| P-JUG-03 | seguridad | 04-jugador.md | entre dos pérdidas de vida por daño pasan al menos 0,7 s (salvo la caída al río, que fuerza el daño). |
| P-JUG-04 | seguridad | 04-jugador.md | en el tutorial la vida nunca baja por daño. |
| P-JUG-05 | causalidad | 04-jugador.md | tras reintentar, el estado de la partida es igual al guardado al entrar a la etapa. |
| P-JUG-06 | acotación | 04-jugador.md | 0 ≤ resistencia ≤ 100. |
| P-JUG-07 | acotación | 04-jugador.md | el reloj de partida nunca disminuye. |
| P-CMB-01 | acotación | 05-combate-y-armas.md | 0 ≤ dardos ≤ máximo de dardos. |
| P-CMB-02 | seguridad | 05-combate-y-armas.md | en la 4.1 los dardos solo aumentan por recarga manual (o por la mejora "Carcaj grande"). |
| P-CMB-03 | acotación | 05-combate-y-armas.md | todo golpe directo del jugador resta al menos 1 de vida. |
| P-CMB-04 | causalidad | 05-combate-y-armas.md | un bloqueo siempre resta resistencia. |
| P-CMB-05 | acotación | 05-combate-y-armas.md | la base de daño del Nanki es siempre 22; ninguna mejora la modifica; el multiplicador general de daño (REQ-CMB-011) sigue aplicando. |
| P-OBJ-01 | acotación | 06-objetos-y-recursos.md | el contador de chontaduros nunca es negativo. |
| P-OBJ-02 | seguridad | 06-objetos-y-recursos.md | en el tutorial ningún enemigo deja chontaduro. |
| P-OBJ-03 | seguridad | 06-objetos-y-recursos.md | cada palmera se cosecha como máximo una vez por intento de etapa. |
| P-OBJ-04 | causalidad | 06-objetos-y-recursos.md | el cofre solo se abre después de activar el ojo de piedra (o si el nivel no tiene ojo). |
| P-AVE-01 | acotación | 07-aves-y-yapankam.md | en la 4.1 hay exactamente 2 plumas obligatorias. |
| P-AVE-02 | acotación | 07-aves-y-yapankam.md | 0 ≤ progreso de soplido ≤ 1. |
| P-AVE-03 | seguridad | 07-aves-y-yapankam.md | una pluma revivida no se puede volver a soplar ni da EXP otra vez. |
| P-AVE-04 | causalidad | 07-aves-y-yapankam.md | la salida de la 4.1 solo se abre después de revivir todas las plumas obligatorias. |
| P-AVE-05 | acotación | 07-aves-y-yapankam.md | 0 ≤ llamadas a Yápankam ≤ 3 en toda la partida; sin amuleto, 0 efecto. |
| P-AVE-06 | causalidad | 07-aves-y-yapankam.md | cada ayuda de Yápankam resta exactamente 1 llamada. |
| P-AVE-07 | seguridad | 07-aves-y-yapankam.md | la ayuda de Yápankam nunca convierte en sendero una casilla de espinas de Iwia (14) ni el ojo de piedra (15); el anillo del cofre solo se abre al activar el ojo de piedra. |
| P-ENE-01 | acotación | 08-enemigos.md | la vida de un enemigo nunca supera su vida máxima. |
| P-ENE-02 | acotación | 08-enemigos.md | en la 4.1 hay como máximo 4 enemigos que no son monstruitos por aparición periódica (la emboscada puede sumar 2 más). |
| P-ENE-03 | seguridad | 08-enemigos.md | un enemigo aturdido no hace daño por contacto. |
| P-ENE-04 | causalidad | 08-enemigos.md | con la salida abierta no aparecen refuerzos. |
| P-UI-01 | acotación | 09-ui-hud-y-textos.md | un aviso en la vista desde arriba nunca dura más de 3,2 s ni ocupa más de 2 líneas. |
| P-UI-02 | seguridad | 09-ui-hud-y-textos.md | cada códice se muestra como máximo una vez por partida. |
| P-UI-03 | seguridad | 09-ui-hud-y-textos.md | con una capa abierta (diálogo, códice, mejora, pausa, aves o derrota) el mundo no avanza. |
| P-UI-04 | seguridad | 09-ui-hud-y-textos.md | ningún códice con texto inventado muestra el pie "Basado en relatos de la tradición shuar.". |
| P-FLU-01 | causalidad | 10-flujo-menus-y-cinematicas.md | la 4.1 solo empieza después del tutorial y de La verdad (salvo con "Elegir sección" en el build de depuración). |
| P-FLU-02 | seguridad | 10-flujo-menus-y-cinematicas.md | reintentar una etapa nunca conserva lo ganado dentro de ese intento. |
| P-FLU-03 | acotación | 10-flujo-menus-y-cinematicas.md | en una cinemática nunca se muestra más de una línea a la vez. |
| P-FLU-04 | seguridad | 10-flujo-menus-y-cinematicas.md | ninguna subida de nivel pendiente se pierde al cambiar de etapa: si hay n subidas pendientes al cambiar de etapa, el jugador recibe después exactamente n elecciones de mejora. |
| P-FLU-05 | seguridad | 10-flujo-menus-y-cinematicas.md | en el build de release no existe "Elegir sección" ni forma de empezar una etapa distinta de la primera (salvo con el progreso normal). |
| P-TUT-01 | acotación | 11-tutorial.md | cada paso dura entre su mínimo y su máximo más un cuadro, más 1,8 s de espera; el tutorial completo dura como máximo 99 s + 6 × 1,8 s. |
| P-TUT-02 | seguridad | 11-tutorial.md | en el tutorial la vida de Etsa nunca baja por golpes (regla REQ-JUG-012). |
| P-TUT-03 | causalidad | 11-tutorial.md | el paso n+1 solo empieza después de completar el paso n. |
| P-TUT-04 | causalidad | 11-tutorial.md | el paso 6 solo se completa al comer un chontaduro con R o al llegar a su tiempo máximo; recoger el chontaduro no lo completa. |
| P-RIO-01 | acotación | 12-nivel-4-1-rio-crecido.md | Etsa nunca sale de las casillas 2 a 57 en x ni 2 a 12 en y (borde sólido). |
| P-RIO-02 | acotación | 12-nivel-4-1-rio-crecido.md | siempre hay 4 objetos flotantes por columna de río y su y está en [−6, 208] px. |
| P-RIO-03 | seguridad | 12-nivel-4-1-rio-crecido.md | caer al río nunca deja a Etsa en el agua: siempre vuelve a una posición segura. |
| P-RIO-04 | seguridad | 12-nivel-4-1-rio-crecido.md | la palanca solo se puede usar una vez; el puente no se vuelve a cerrar. |
| P-RIO-05 | causalidad | 12-nivel-4-1-rio-crecido.md | la emboscada se activa una sola vez y sus espinas solo se retiran cuando mueren sus 2 enemigos. |
| P-CAM-01 | acotación | 13-campamento-y-progresion.md | 0 ≤ EXP < EXP necesaria del nivel actual después de cada ganancia. |
| P-CAM-02 | acotación | 13-campamento-y-progresion.md | ninguna mejora se aplica más veces que su máximo. |
| P-CAM-03 | seguridad | 13-campamento-y-progresion.md | los chontaduros nunca quedan negativos y cada oferta se compra como máximo una vez por campamento. |

## Tabla de valores de ajuste

No aplica: los valores están en la tabla de cada archivo (01 a 13).

## Prueba jugable manual

No aplica: cada archivo tiene la suya; la prueba completa de punta a punta está en 15-definicion-de-terminado.md.

## Checklist de fidelidad al prototipo

- [ ] Cada requisito de esta matriz tiene su criterio ejecutado y marcado pasa o no pasa.
- [ ] Ningún requisito quedó sin propiedad o con "—" sin revisar si necesita una.
- [ ] La matriz se regeneró después del último cambio en 01 a 13.

## Trazabilidad

| REQ | Título | Archivo | Elemento del prototipo | Criterio | Propiedad | Verificación | Prioridad | Estado |
|---|---|---|---|---|---|---|---|---|
| REQ-ALC-001 | Secuencia de etapas en alcance | 01-alcance-y-vision.md | `STAGES` L70–L74, `completeStage()` L632–L644 | Gherkin REQ-ALC-001 | P-ALC-03 | Ambas | Alta | Vigente |
| REQ-ALC-002 | Nombres de etapa literales | 01-alcance-y-vision.md | `STAGES[0..3].n` L71–L74 | Gherkin REQ-ALC-002 | — | Automática | Alta | Vigente |
| REQ-ALC-003 | Lo que viene de la leyenda | 01-alcance-y-vision.md | `CREDITS` L260, `INFO[1]` L3267 | Gherkin REQ-ALC-003 | P-ALC-01 | Ambas | Alta | Vigente |
| REQ-ALC-004 | Lo inventado para el juego | 01-alcance-y-vision.md | `CREDITS` L260 ("INVENTADO PARA EL JUEGO"), `INFO[1]` L3267, `CODEX.aves.g` L156 | Gherkin REQ-ALC-004 | P-ALC-01 | Manual | Alta | Vigente |
| REQ-ALC-005 | Aves reales | 01-alcance-y-vision.md | `SPL`, `AB` L57–L69 | Gherkin REQ-ALC-005 | P-ALC-02 | Automática | Alta | Vigente |
| REQ-ALC-006 | Sin recursos de terceros | 01-alcance-y-vision.md | `CREDITS` L260 ("Arte, sonido y código hechos en código. Sin recursos de terceros."), sprites `EF`, `DOVE`, `IW16_DAT`, fuente `GLY`, audio `tone()/noise()` | Gherkin REQ-ALC-006 | — | Manual | Alta | Vigente |
| REQ-ALC-007 | Textos sobre cultura shuar con respeto | 01-alcance-y-vision.md | `CODEX.tzantza` L154 | Gherkin REQ-ALC-007 | P-ALC-01 | Manual | Alta | Vigente |
| REQ-ALC-008 | Plataformas de la entrega | 01-alcance-y-vision.md | decisión de Luis 2026-12-06 (PEND-04); `isTight()` L3793–L3797 (modo táctil) | Gherkin REQ-ALC-008 | — | Ambas | Alta | Vigente |
| REQ-ALC-009 | Build de depuración y build de release | 01-alcance-y-vision.md | decisión de Luis 2026-12-06 (PEND-01, PEND-03); `window.__etsa` L3849–L3850 | Gherkin REQ-ALC-009 | P-ALC-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-TEC-001 | Resolución nativa | 02-presentacion-tecnica.md | `W = 320, H = 180` L264, cabecera L9 | Gherkin REQ-TEC-001 | P-TEC-01 | Automática | Alta | Vigente |
| REQ-TEC-002 | Tamaño de tile y de personajes | 02-presentacion-tecnica.md | `TS = 16` L264, `EF` L42–L52, `drawEtsa()` L396–L398 (`drawImage(im, -11, -31)`) | Gherkin REQ-TEC-002 | — | Automática | Alta | Vigente |
| REQ-TEC-003 | Escalado con vecino más cercano | 02-presentacion-tecnica.md | `render()` L3610–L3611, `imageRendering: "pixelated"` L3872, `resize()` L3802–L3818 | Gherkin REQ-TEC-003 | — | Ambas | Alta | Vigente |
| REQ-TEC-004 | Escala entera en escritorio | 02-presentacion-tecnica.md | `resize()` L3813 (`K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit)`), `isTight()` L3793–L3797 | Gherkin REQ-TEC-004 | — | Automática | Alta | Vigente |
| REQ-TEC-005 | Escala fraccional en pantallas ajustadas o táctiles | 02-presentacion-tecnica.md | `isTight()` L3793–L3797, `resize()` L3805–L3817 | Gherkin REQ-TEC-005 | — | Manual | Alta | Vigente |
| REQ-TEC-006 | Márgenes laterales para controles táctiles | 02-presentacion-tecnica.md | `touchNeed()` L3632–L3634, `rightSafe()` L3792, `safeInsets()` L3619–L3630, `resize()` L3810–L3816 | Gherkin REQ-TEC-006 | — | Ambas | Alta | Vigente |
| REQ-TEC-007 | Pantalla vertical en táctil | 02-presentacion-tecnica.md | `vertical()` L3617, `frame()` L3841, `drawTouch()` L3742–L3747 | Gherkin REQ-TEC-007 | — | Manual | Alta | Vigente |
| REQ-TEC-008 | Paso de tiempo acotado | 02-presentacion-tecnica.md | `frame()` L3839 | Gherkin REQ-TEC-008 | P-TEC-02 | Automática | Alta | Vigente |
| REQ-TEC-009 | Congelamiento por impacto (hit-stop) | 02-presentacion-tecnica.md | `stop` en `hitE()` L1050–L1052, `hurtP()` L1079, parada L1290, `frame()` L3841 | Gherkin REQ-TEC-009 | — | Automática | Alta | Vigente |
| REQ-TEC-010 | Temblor de cámara | 02-presentacion-tecnica.md | `shake` L3571, `drawTop()` L2962 | Gherkin REQ-TEC-010 | — | Automática | Alta | Vigente |
| REQ-TEC-011 | Fuente de píxeles propia | 02-presentacion-tecnica.md | `GLY` L283, `fsc()` L288, `tw()` L290, `timg()` L292–L299, `tx()` L301–L307 | Gherkin REQ-TEC-011 | — | Ambas | Alta | Vigente |
| REQ-TEC-012 | Caracteres sin glifo propio | 02-presentacion-tecnica.md | `glyph()` L286 | Gherkin REQ-TEC-012 | — | Automática | Alta | Vigente |
| REQ-TEC-013 | Ajuste de líneas por palabras | 02-presentacion-tecnica.md | `wrapT()` L309–L313 | Gherkin REQ-TEC-013 | — | Automática | Alta | Vigente |
| REQ-TEC-014 | Audio sintetizado | 02-presentacion-tecnica.md | `ensureAudio()` L478–L483, `tone()` L484–L487, `noise()` L488–L491 | Gherkin REQ-TEC-014 | — | Ambas | Alta | Vigente |
| REQ-TEC-015 | Audio tras la primera interacción | 02-presentacion-tecnica.md | `onKD()` L3822, `onPD()` L3824 (`ensureAudio()`) | Gherkin REQ-TEC-015 | — | Manual | Alta | Vigente |
| REQ-TEC-016 | Silencio con M | 02-presentacion-tecnica.md | `update()` L3575, `hud()` L3155 | Gherkin REQ-TEC-016 | — | Ambas | Alta | Vigente |
| REQ-TEC-017 | Música por escena | 02-presentacion-tecnica.md | `music()` L3559–L3566, `PEN` L509 | Gherkin REQ-TEC-017 | — | Manual | Alta | Vigente |
| REQ-TEC-018 | Pausa al perder el foco | 02-presentacion-tecnica.md | `onBlur()` L3829 | Gherkin REQ-TEC-018 | — | Manual | Alta | Vigente |
| REQ-TEC-019 | Sin menú contextual ni desplazamiento | 02-presentacion-tecnica.md | `noCtx` L3830, `lockPage()` L3798, `onKD()` L3822, `noTouch` L3827 | Gherkin REQ-TEC-019 | — | Manual | Alta | Vigente |
| REQ-TEC-020 | Partículas y textos flotantes acotados | 02-presentacion-tecnica.md | `burst()` L591, `flo()` L592, `update()` L3574, `drawTop()` L3017 | Gherkin REQ-TEC-020 | P-TEC-03 | Automática | Alta | Vigente |
| REQ-TEC-021 | Generador pseudoaleatorio con semilla para mapas | 02-presentacion-tecnica.md | `sr()` L272, `genMap()` L706, `genLevel()` L740, `paintMap()` L932; decisión de Luis 2026-12-06 (PEND-02) | Gherkin REQ-TEC-021 | P-TEC-04, P-TEC-05 | Automática | Alta | Vigente |
| REQ-TEC-022 | Orden de dibujo por profundidad | 02-presentacion-tecnica.md | `drawTop()` L2981–L2987 | Gherkin REQ-TEC-022 | — | Automática | Alta | Vigente |
| REQ-TEC-023 | Copas de árboles encima de los personajes | 02-presentacion-tecnica.md | `drawTop()` L2995–L3004 | Gherkin REQ-TEC-023 | — | Manual | Alta | Vigente |
| REQ-TEC-024 | Cámara que sigue a Etsa | 02-presentacion-tecnica.md | `updTop()` L1332, `loadLevel()` L1037 | Gherkin REQ-TEC-024 | — | Automática | Alta | Vigente |
| REQ-TEC-025 | Sprites desde PNG | 02-presentacion-tecnica.md | `EF` L43, `DOVE` L53, `DPAL` L54, `EPAL` L55, `IW16_DAT` L1595–L1597, `spr()` L316 (exportados a `assets/personajes/`) | Gherkin REQ-TEC-025 | — | Automática | Alta | Vigente |
| REQ-TEC-026 | Destello blanco y parpadeo de Etsa | 02-presentacion-tecnica.md | `drawPlayerTop()` L2650–L2653, `EWH` L322 | Gherkin REQ-TEC-026 | — | Manual | Alta | Vigente |
| REQ-TEC-027 | Sin ganchos de prueba en el build de release | 02-presentacion-tecnica.md | `window.__etsa` L3849–L3850; decisión de Luis 2026-12-06 (PEND-01) | Gherkin REQ-TEC-027 | P-TEC-06 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-TEC-028 | Gancho: leer el estado de la partida | 02-presentacion-tecnica.md | `state()` L3849 | Gherkin REQ-TEC-028 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-029 | Gancho: leer el mapa | 02-presentacion-tecnica.md | `map()` L3849 | Gherkin REQ-TEC-029 | P-TEC-05, P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-030 | Gancho: leer jugador, partida y entidades | 02-presentacion-tecnica.md | `P`, `R()`, `ents()`, `npcs()`, `feas()` L3849 | Gherkin REQ-TEC-030 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-031 | Gancho: saltar a una etapa y mover a Etsa | 02-presentacion-tecnica.md | `go()` L3849, `preset()` L608–L621, `warp()` L3849 | Gherkin REQ-TEC-031 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-032 | Gancho: forzar eventos de la partida | 02-presentacion-tecnica.md | `done()`, `dove()`, `clearOv()`, `camp()` L3849 | Gherkin REQ-TEC-032 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-033 | Gancho: tutorial y cinemáticas | 02-presentacion-tecnica.md | `tut()`, `tutGo()`, `tutSkip()`, `cineSt()`, `cineTo()` L3849 | Gherkin REQ-TEC-033 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-034 | Gancho: controles táctiles | 02-presentacion-tecnica.md | `touch()`, `touchLay()`, `setTouch()`, `hl()` L3849 | Gherkin REQ-TEC-034 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-CTL-001 | Moverse con WASD o flechas | 03-controles.md | `updTop()` L1231–L1234 | Gherkin REQ-CTL-001 | P-CTL-01 | Automática | Alta | Vigente |
| REQ-CTL-002 | Apuntar con el mouse | 03-controles.md | `onPM()` L3826 (`mUsed = 3`), `updTop()` L1234–L1235, `hud()` L3154 | Gherkin REQ-CTL-002 | — | Ambas | Alta | Vigente |
| REQ-CTL-003 | Vuelta de la puntería a la dirección de Etsa | 03-controles.md | `updTop()` L1234, `onPM()` L3826; decisión de Luis 2026-12-06 (OBS-05) | Gherkin REQ-CTL-003 | — | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-CTL-004 | Puntería automática | 03-controles.md | `aimDir()` L1084–L1091 | Gherkin REQ-CTL-004 | — | Automática | Alta | Vigente |
| REQ-CTL-005 | Atacar | 03-controles.md | `updTop()` L1275, `attack()` L1092 | Gherkin REQ-CTL-005 | — | Automática | Alta | Vigente |
| REQ-CTL-006 | Cambiar de arma | 03-controles.md | `updTop()` L1245, `onWh()` L3828 | Gherkin REQ-CTL-006 | — | Automática | Alta | Vigente |
| REQ-CTL-007 | Levantar el Tantar | 03-controles.md | `updTop()` L1239 | Gherkin REQ-CTL-007 | — | Automática | Alta | Vigente |
| REQ-CTL-008 | Interactuar y soplar con E | 03-controles.md | `updTop()` L1252–L1263 | Gherkin REQ-CTL-008 | — | Automática | Alta | Vigente |
| REQ-CTL-009 | Comer con R | 03-controles.md | `updTop()` L1246, `eat()` L1114 | Gherkin REQ-CTL-009 | — | Automática | Alta | Vigente |
| REQ-CTL-010 | Recargar con C solo en 4.1 | 03-controles.md | `manRel()` L588, `updTop()` L1247, `update()` L3595 | Gherkin REQ-CTL-010 | P-CTL-02 | Automática | Alta | Vigente |
| REQ-CTL-011 | Llamar a Yápankam con V | 03-controles.md | `updTop()` L1250, `callDove()` L1128 | Gherkin REQ-CTL-011 | — | Automática | Alta | Vigente |
| REQ-CTL-012 | Dash bloqueado antes del ermitaño | 03-controles.md | `updTop()` L1243 | Gherkin REQ-CTL-012 | — | Automática | Alta | Vigente |
| REQ-CTL-013 | Pausa | 03-controles.md | `update()` L3598–L3599, `hud()` L3108 | Gherkin REQ-CTL-013 | — | Automática | Alta | Vigente |
| REQ-CTL-014 | Teclas de diálogo y cinemática | 03-controles.md | `updDlg()` L3226–L3245, `updCine()` L3414–L3451, `confirmP()` L532 | Gherkin REQ-CTL-014 | — | Automática | Alta | Vigente |
| REQ-CTL-015 | Guarda tras cerrar un diálogo | 03-controles.md | `close()` L3244, `endCine()` L693, `update()` L3603 | Gherkin REQ-CTL-015 | P-CTL-03 | Automática | Alta | Vigente |
| REQ-CTL-016 | Pulsaciones sin autorrepetición | 03-controles.md | `onKD()` L3822 (`if (!e.repeat) hit[e.code] = true`) | Gherkin REQ-CTL-016 | — | Automática | Alta | Vigente |
| REQ-CTL-017 | Activar el modo táctil | 03-controles.md | `touchOn` L527, `tPress()` L3702 | Gherkin REQ-CTL-017 | — | Manual | Alta | Vigente |
| REQ-CTL-018 | Joystick flotante | 03-controles.md | `tPress()` L3707, `tMove()` L3710–L3715, `updTop()` L1233 | Gherkin REQ-CTL-018 | — | Manual | Alta | Vigente |
| REQ-CTL-019 | Botones táctiles de la vista desde arriba | 03-controles.md | `touchUI()` L3658–L3697 | Gherkin REQ-CTL-019 | P-CTL-04 | Ambas | Alta | Vigente |
| REQ-CTL-020 | Tamaño mínimo de botón táctil | 03-controles.md | `TMIN = 44` L3631, `touchUI()` L3684, `tPress()` L3706 | Gherkin REQ-CTL-020 | — | Automática | Alta | Vigente |
| REQ-CTL-021 | Aspecto de los botones táctiles | 03-controles.md | `drawTouch()` L3735–L3741, L3766–L3770 | Gherkin REQ-CTL-021 | — | Manual | Alta | Vigente |
| REQ-CTL-022 | Botón Saltar en diálogos y cinemáticas | 03-controles.md | `touchUI()` L3651–L3654 | Gherkin REQ-CTL-022 | — | Manual | Alta | Vigente |
| REQ-CTL-023 | Toque normal como clic | 03-controles.md | `tPress()` L3708 | Gherkin REQ-CTL-023 | — | Manual | Alta | Vigente |
| REQ-CTL-024 | Resaltado del botón del que se habla | 03-controles.md | `drawTouch()` L3756–L3765, `hl()` L581, `sayB()` L582, `drawTop()` L3027, `updTop()` L1249 | Gherkin REQ-CTL-024 | — | Manual | Alta | Vigente |
| REQ-CTL-025 | Textos según el modo de control | 03-controles.md | `T()` L579 y todos sus usos | Gherkin REQ-CTL-025 | — | Automática | Alta | Vigente |
| REQ-JUG-001 | Valores iniciales de una partida nueva | 04-jugador.md | `newRun()` L513, `update()` L3579 | Gherkin REQ-JUG-001 | P-JUG-01 | Automática | Alta | Vigente |
| REQ-JUG-002 | Velocidad base | 04-jugador.md | `updTop()` L1266 | Gherkin REQ-JUG-002 | — | Automática | Alta | Vigente |
| REQ-JUG-003 | Velocidad con el Tantar | 04-jugador.md | `updTop()` L1266 | Gherkin REQ-JUG-003 | — | Automática | Alta | Vigente |
| REQ-JUG-004 | Sin moverse al soplar | 04-jugador.md | `updTop()` L1267 | Gherkin REQ-JUG-004 | — | Automática | Alta | Vigente |
| REQ-JUG-005 | Colisión con el mapa | 04-jugador.md | `solidT` L700, `boxHit()` L703, `moveC()` L704, `updTop()` L1271 | Gherkin REQ-JUG-005 | P-JUG-02 | Automática | Alta | Vigente |
| REQ-JUG-006 | Orientación | 04-jugador.md | `updTop()` L1235–L1236 | Gherkin REQ-JUG-006 | — | Automática | Alta | Vigente |
| REQ-JUG-007 | Animación de Etsa | 04-jugador.md | `etsaFrame()` L2642–L2646, `drawPlayerTop()` L2651–L2653 | Gherkin REQ-JUG-007 | — | Ambas | Alta | Vigente |
| REQ-JUG-008 | Dibujo del arma en mano | 04-jugador.md | `drawPlayerTop()` L2654–L2656 | Gherkin REQ-JUG-008 | — | Manual | Alta | Vigente |
| REQ-JUG-009 | Collar del amuleto | 04-jugador.md | `drawWornCollar()` L381–L387, `drawEtsaCollar()` L359–L380, `etsaAmuLocal()` L323–L329 | Gherkin REQ-JUG-009 | — | Manual | Alta | Vigente |
| REQ-JUG-010 | Recibir daño | 04-jugador.md | `hurtP()` L1074–L1083, `drawTop()` L3018 | Gherkin REQ-JUG-010 | P-JUG-03 | Ambas | Alta | Vigente |
| REQ-JUG-011 | Invulnerabilidad | 04-jugador.md | `hurtP()` L1075 | Gherkin REQ-JUG-011 | P-JUG-03 | Automática | Alta | Vigente |
| REQ-JUG-012 | Sin daño en el tutorial | 04-jugador.md | `hurtP()` L1076 | Gherkin REQ-JUG-012 | P-JUG-04 | Automática | Alta | Vigente |
| REQ-JUG-013 | Derrota | 04-jugador.md | `hurtP()` L1081, `drawOverlays()` L3525–L3526 | Gherkin REQ-JUG-013 | — | Automática | Alta | Vigente |
| REQ-JUG-014 | Reintento desde el inicio de la etapa | 04-jugador.md | `goStage()` L624, `restartStage()` L631, `updOverlay()` L3540, L3555 | Gherkin REQ-JUG-014 | P-JUG-05 | Automática | Alta | Vigente |
| REQ-JUG-015 | Resistencia del Tantar | 04-jugador.md | `updTop()` L1239–L1241 | Gherkin REQ-JUG-015 | P-JUG-06 | Automática | Alta | Vigente |
| REQ-JUG-016 | Curación | 04-jugador.md | `heal()` L1113 | Gherkin REQ-JUG-016 | P-JUG-01 | Automática | Alta | Vigente |
| REQ-JUG-017 | Sombra bajo Etsa | 04-jugador.md | `drawPlayerTop()` L2649 | Gherkin REQ-JUG-017 | — | Manual | Alta | Vigente |
| REQ-JUG-018 | Tiempo de partida | 04-jugador.md | `updTop()` L1230, `updCine()` L3415, `updCamp()` L3472, `update()` L3597 | Gherkin REQ-JUG-018 | P-JUG-07 | Automática | Alta | Vigente |
| REQ-CMB-001 | Disparo de dardo | 05-combate-y-armas.md | `attack()` L1096–L1100 | Gherkin REQ-CMB-001 | P-CMB-01 | Automática | Alta | Vigente |
| REQ-CMB-002 | Sin dardos | 05-combate-y-armas.md | `attack()` L1097 | Gherkin REQ-CMB-002 | P-CMB-01 | Automática | Alta | Vigente |
| REQ-CMB-003 | Recarga automática fuera de la 4.1 | 05-combate-y-armas.md | `updTop()` L1238 | Gherkin REQ-CMB-003 | — | Automática | Alta | Vigente |
| REQ-CMB-004 | Recarga manual en la 4.1 | 05-combate-y-armas.md | `manRel()` L588, `startRel()` L1115, `updTop()` L1238, `hud()` L3114, `drawPlayerTop()` L2660 | Gherkin REQ-CMB-004 | P-CMB-02 | Ambas | Alta | Vigente |
| REQ-CMB-005 | Aviso de recarga al entrar a la 4.1 | 05-combate-y-armas.md | `loadLevel()` L1032, `hud()` L3118 | Gherkin REQ-CMB-005 | — | Automática | Alta | Vigente |
| REQ-CMB-006 | Aviso fijo la primera vez sin dardos | 05-combate-y-armas.md | `updTop()` L1248–L1249, `update()` L3594–L3596, `render()` L3609, `hud()` L3118 | Gherkin REQ-CMB-006 | — | Automática | Alta | Vigente |
| REQ-CMB-007 | Aviso parpadeante sin dardos | 05-combate-y-armas.md | `hud()` L3118 | Gherkin REQ-CMB-007 | — | Manual | Alta | Vigente |
| REQ-CMB-008 | Choque del dardo | 05-combate-y-armas.md | `updTop()` L1280–L1299 | Gherkin REQ-CMB-008 | — | Automática | Alta | Vigente |
| REQ-CMB-009 | Golpe de Nanki | 05-combate-y-armas.md | `attack()` L1102–L1108, `drawPlayerTop()` L2658; decisión de Luis 2026-12-06 (OBS-04) | Gherkin REQ-CMB-009 | P-CMB-03, P-CMB-05 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-CMB-010 | El Nanki rompe proyectiles | 05-combate-y-armas.md | `attack()` L1109 | Gherkin REQ-CMB-010 | — | Automática | Alta | Vigente |
| REQ-CMB-011 | Fórmula de daño | 05-combate-y-armas.md | `hitE()` L1042–L1046 | Gherkin REQ-CMB-011 | P-CMB-03, P-CMB-05 | Automática | Alta | Vigente |
| REQ-CMB-012 | Efectos del golpe crítico | 05-combate-y-armas.md | `hitE()` L1049–L1050 | Gherkin REQ-CMB-012 | — | Ambas | Alta | Vigente |
| REQ-CMB-013 | Reacción del enemigo golpeado | 05-combate-y-armas.md | `hitE()` L1046–L1054, `updEnt()` L1386, `drawEnt()` L2628 | Gherkin REQ-CMB-013 | — | Automática | Alta | Vigente |
| REQ-CMB-014 | Barra de vida del enemigo | 05-combate-y-armas.md | `drawEnt()` L2636–L2637 | Gherkin REQ-CMB-014 | — | Manual | Alta | Vigente |
| REQ-CMB-015 | Bloqueo cuerpo a cuerpo | 05-combate-y-armas.md | `hurtP()` L1078 | Gherkin REQ-CMB-015 | P-CMB-04 | Automática | Alta | Vigente |
| REQ-CMB-016 | Bloqueo de proyectiles | 05-combate-y-armas.md | `updTop()` L1286–L1290 | Gherkin REQ-CMB-016 | P-CMB-04 | Automática | Alta | Vigente |
| REQ-CMB-017 | Parada | 05-combate-y-armas.md | `updTop()` L1290 | Gherkin REQ-CMB-017 | — | Automática | Alta | Vigente |
| REQ-CMB-018 | Proyectil enemigo sin bloqueo | 05-combate-y-armas.md | `updTop()` L1291 | Gherkin REQ-CMB-018 | — | Automática | Alta | Vigente |
| REQ-CMB-019 | Daño en el tiempo | 05-combate-y-armas.md | `hitE()` L1051–L1052, `updEnt()` L1337, `dotHit()` L1057, `drawEnt()` L2638 | Gherkin REQ-CMB-019 | — | Automática | Alta | Vigente |
| REQ-CMB-020 | Aspecto de los proyectiles | 05-combate-y-armas.md | `drawTop()` L2992 | Gherkin REQ-CMB-020 | — | Manual | Alta | Vigente |
| REQ-CMB-021 | Aspecto del Tantar levantado | 05-combate-y-armas.md | `drawPlayerTop()` L2659 | Gherkin REQ-CMB-021 | — | Manual | Alta | Vigente |
| REQ-OBJ-001 | Chontaduro que cae de enemigos | 06-objetos-y-recursos.md | `killE()` L1065 | Gherkin REQ-OBJ-001 | P-OBJ-02 | Automática | Alta | Vigente |
| REQ-OBJ-002 | Recoger chontaduro | 06-objetos-y-recursos.md | `updTop()` L1320, `codex()` L593 | Gherkin REQ-OBJ-002 | P-OBJ-01 | Automática | Alta | Vigente |
| REQ-OBJ-003 | Chontaduro que se pierde | 06-objetos-y-recursos.md | `updTop()` L1321 | Gherkin REQ-OBJ-003 | — | Automática | Alta | Vigente |
| REQ-OBJ-004 | Aspecto del chontaduro | 06-objetos-y-recursos.md | `drawTop()` L2980 | Gherkin REQ-OBJ-004 | — | Manual | Alta | Vigente |
| REQ-OBJ-005 | Cosechar palmera de chonta | 06-objetos-y-recursos.md | `updTop()` L1256, `drawPalm()` L974–L979 | Gherkin REQ-OBJ-005 | P-OBJ-03 | Automática | Alta | Vigente |
| REQ-OBJ-006 | Comer chontaduro | 06-objetos-y-recursos.md | `eat()` L1114 | Gherkin REQ-OBJ-006 | P-OBJ-01 | Automática | Alta | Vigente |
| REQ-OBJ-007 | Contador de chontaduros en el HUD | 06-objetos-y-recursos.md | `hud()` L3137 | Gherkin REQ-OBJ-007 | — | Manual | Alta | Vigente |
| REQ-OBJ-008 | Pista de interacción | 06-objetos-y-recursos.md | `drawTop()` L3021–L3027 | Gherkin REQ-OBJ-008 | — | Ambas | Alta | Vigente |
| REQ-OBJ-009 | Cofre secreto oculto | 06-objetos-y-recursos.md | `updTop()` L1325, `callDove()` L1142, `drawTop()` L2984, `hud()` L3135 | Gherkin REQ-OBJ-009 | — | Automática | Alta | Vigente |
| REQ-OBJ-010 | Cofre sellado | 06-objetos-y-recursos.md | `talkNpc()` L1164; decisión de Luis 2026-12-06 (OBS-10) | Gherkin REQ-OBJ-010 | P-OBJ-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-OBJ-011 | Abrir el cofre | 06-objetos-y-recursos.md | `talkNpc()` L1178 | Gherkin REQ-OBJ-011 | P-OBJ-04 | Automática | Alta | Vigente |
| REQ-OBJ-012 | Espinas de Iwia alrededor del objetivo secreto | 06-objetos-y-recursos.md | `genLevel()` L822–L825 | Gherkin REQ-OBJ-012 | P-OBJ-04 | Automática | Alta | Vigente |
| REQ-OBJ-013 | Paso secreto disfrazado | 06-objetos-y-recursos.md | `genLevel()` L826, `paintT()` L948 | Gherkin REQ-OBJ-013 | — | Automática | Alta | Vigente |
| REQ-OBJ-014 | Ojo de piedra | 06-objetos-y-recursos.md | `genLevel()` L827–L836 | Gherkin REQ-OBJ-014 | — | Automática | Alta | Vigente |
| REQ-OBJ-015 | Aspecto del ojo de piedra | 06-objetos-y-recursos.md | `drawMech2()` L2958–L2960 | Gherkin REQ-OBJ-015 | — | Manual | Alta | Vigente |
| REQ-OBJ-016 | Activar el ojo de piedra | 06-objetos-y-recursos.md | `updTop()` L1282, `hitSw()` L2911–L2916 | Gherkin REQ-OBJ-016 | P-OBJ-04 | Automática | Alta | Vigente |
| REQ-OBJ-017 | Palanca del atajo | 06-objetos-y-recursos.md | `talkNpc()` L1179, `openShortcut()` L2917–L2922, `drawTop()` L2984 | Gherkin REQ-OBJ-017 | — | Automática | Alta | Vigente |
| REQ-OBJ-018 | Signo de exclamación | 06-objetos-y-recursos.md | `drawTop()` L2984 | Gherkin REQ-OBJ-018 | — | Manual | Alta | Vigente |
| REQ-AVE-001 | Plumas de la 4.1 | 07-aves-y-yapankam.md | `loadLevel()` L1001, `LV.b1.f = [4, 8]` L106, `STAGES[3].sp` L74 | Gherkin REQ-AVE-001 | P-AVE-01 | Automática | Alta | Vigente |
| REQ-AVE-002 | Aspecto de la pluma | 07-aves-y-yapankam.md | `drawTop()` L2979, `featherIco()` L451–L455 | Gherkin REQ-AVE-002 | — | Manual | Alta | Vigente |
| REQ-AVE-003 | Soplar la pluma | 07-aves-y-yapankam.md | `updTop()` L1253–L1262 | Gherkin REQ-AVE-003 | P-AVE-02 | Automática | Alta | Vigente |
| REQ-AVE-004 | Progreso visible y pérdida al soltar | 07-aves-y-yapankam.md | `drawTop()` L2979, `updTop()` L1263 | Gherkin REQ-AVE-004 | P-AVE-02 | Automática | Alta | Vigente |
| REQ-AVE-005 | Revivir un ave | 07-aves-y-yapankam.md | `revive()` L1147–L1154 | Gherkin REQ-AVE-005 | P-AVE-03 | Ambas | Alta | Vigente |
| REQ-AVE-006 | Mensaje al revivir | 07-aves-y-yapankam.md | `revive()` L1155–L1158 | Gherkin REQ-AVE-006 | — | Automática | Alta | Vigente |
| REQ-AVE-007 | Bono de la ronda de recortes | 07-aves-y-yapankam.md | `CUTF` L97–L98, `revive()` L1150 | Gherkin REQ-AVE-007 | — | Automática | Alta | Vigente |
| REQ-AVE-008 | Se abre la salida | 07-aves-y-yapankam.md | `revive()` L1159 | Gherkin REQ-AVE-008 | P-AVE-04 | Automática | Alta | Vigente |
| REQ-AVE-009 | Canto de cada especie | 07-aves-y-yapankam.md | `chirp()` L492–L505 | Gherkin REQ-AVE-009 | — | Manual | Alta | Vigente |
| REQ-AVE-010 | Amuleto de Yápankam | 07-aves-y-yapankam.md | `amuFinish()` L659–L671, `endCine()` L695 | Gherkin REQ-AVE-010 | P-AVE-05 | Automática | Alta | Vigente |
| REQ-AVE-011 | Llamar a Yápankam sin amuleto o sin llamadas | 07-aves-y-yapankam.md | `callDove()` L1129–L1130 | Gherkin REQ-AVE-011 | P-AVE-05 | Automática | Alta | Vigente |
| REQ-AVE-012 | Ayuda de Yápankam en la vista desde arriba | 07-aves-y-yapankam.md | `callDove()` L1131–L1141 | Gherkin REQ-AVE-012 | P-AVE-06 | Automática | Alta | Vigente |
| REQ-AVE-013 | Mensaje tras la ayuda | 07-aves-y-yapankam.md | `callDove()` L1145 | Gherkin REQ-AVE-013 | — | Automática | Alta | Vigente |
| REQ-AVE-014 | Revelación de 12 s | 07-aves-y-yapankam.md | `callDove()` L1132, `drawTop()` L3033–L3041 | Gherkin REQ-AVE-014 | — | Manual | Alta | Vigente |
| REQ-AVE-015 | Camino abierto por Yápankam | 07-aves-y-yapankam.md | `shortcut()` L1117–L1127, `callDove()` L1142–L1143; decisión de Luis 2026-12-06 (OBS-13, OBS-18) | Gherkin REQ-AVE-015 | P-AVE-06, P-AVE-07 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-AVE-016 | Ranura V del HUD | 07-aves-y-yapankam.md | `hud()` L3123–L3124 | Gherkin REQ-AVE-016 | — | Automática | Alta | Vigente |
| REQ-AVE-017 | Contador de aves | 07-aves-y-yapankam.md | `birdCount()` L586 | Gherkin REQ-AVE-017 | P-ALC-02 | Automática | Alta | Vigente |
| REQ-AVE-018 | Pantalla "Mis aves" | 07-aves-y-yapankam.md | `drawOverlays()` L3507–L3524 | Gherkin REQ-AVE-018 | — | Ambas | Alta | Vigente |
| REQ-AVE-019 | Navegar "Mis aves" | 07-aves-y-yapankam.md | `updOverlay()` L3551–L3554, `drawOverlays()` L3520–L3524 | Gherkin REQ-AVE-019 | — | Automática | Alta | Vigente |
| REQ-AVE-020 | Códices de la paloma y las aves al entrar a la 4.1 | 07-aves-y-yapankam.md | `loadLevel()` L1034, `codex()` L593 | Gherkin REQ-AVE-020 | — | Automática | Alta | Vigente |
| REQ-ENE-001 | Estadísticas base | 08-enemigos.md | `mkEnt()` L981–L988, `killE()` L1061 | Gherkin REQ-ENE-001 | P-ENE-01 | Automática | Alta | Vigente |
| REQ-ENE-002 | Enemigos debilitados en el tutorial | 08-enemigos.md | `mkEnt()` L986–L988 | Gherkin REQ-ENE-002 | — | Automática | Alta | Vigente |
| REQ-ENE-003 | Sombra | 08-enemigos.md | `updEnt()` L1342 | Gherkin REQ-ENE-003 | — | Automática | Alta | Vigente |
| REQ-ENE-004 | Murciélago: acercarse ondulando | 08-enemigos.md | `updEnt()` L1347 | Gherkin REQ-ENE-004 | — | Ambas | Alta | Vigente |
| REQ-ENE-005 | Murciélago: picada | 08-enemigos.md | `updEnt()` L1345–L1347, `drawEnt()` L2632 | Gherkin REQ-ENE-005 | — | Automática | Alta | Vigente |
| REQ-ENE-006 | Espinero: disparo | 08-enemigos.md | `updEnt()` L1348–L1350, `drawEnt()` L2633 | Gherkin REQ-ENE-006 | — | Automática | Alta | Vigente |
| REQ-ENE-007 | Monstruito: patrulla | 08-enemigos.md | `updEnt()` L1357–L1363 | Gherkin REQ-ENE-007 | — | Manual | Alta | Vigente |
| REQ-ENE-008 | Monstruito: persecución | 08-enemigos.md | `updEnt()` L1361–L1362 | Gherkin REQ-ENE-008 | — | Automática | Alta | Vigente |
| REQ-ENE-009 | Monstruitos de cada pluma | 08-enemigos.md | `loadLevel()` L1004–L1005, `LZ` L96 | Gherkin REQ-ENE-009 | P-ENE-02 | Automática | Alta | Vigente |
| REQ-ENE-010 | Movimiento por el mapa | 08-enemigos.md | `updEnt()` L1384–L1385, `moveE()` L738 | Gherkin REQ-ENE-010 | — | Automática | Alta | Vigente |
| REQ-ENE-011 | Daño por contacto | 08-enemigos.md | `updEnt()` L1387 | Gherkin REQ-ENE-011 | P-ENE-03 | Automática | Alta | Vigente |
| REQ-ENE-012 | Aparición inicial en la 4.1 | 08-enemigos.md | `loadLevel()` L1003, `freeSpot()` L990–L992, `LCF.b1` L87 | Gherkin REQ-ENE-012 | — | Automática | Alta | Vigente |
| REQ-ENE-013 | Refuerzos en la 4.1 | 08-enemigos.md | `updTop()` L1323, `LCF.b1` L87 | Gherkin REQ-ENE-013 | P-ENE-04 | Automática | Alta | Vigente |
| REQ-ENE-014 | Muerte de un enemigo | 08-enemigos.md | `killE()` L1058–L1064 | Gherkin REQ-ENE-014 | — | Automática | Alta | Vigente |
| REQ-ENE-015 | Dibujo de la sombra y del monstruito | 08-enemigos.md | `drawEnt()` L2631 | Gherkin REQ-ENE-015 | — | Manual | Alta | Vigente |
| REQ-ENE-016 | Dibujo del murciélago y del espinero | 08-enemigos.md | `drawEnt()` L2632–L2633 | Gherkin REQ-ENE-016 | — | Manual | Alta | Vigente |
| REQ-ENE-017 | Sombra, destello y aturdido | 08-enemigos.md | `drawEnt()` L2629–L2639, `hitE()` L1046 | Gherkin REQ-ENE-017 | — | Manual | Alta | Vigente |
| REQ-UI-001 | Marco de los cuadros | 09-ui-hud-y-textos.md | `frameBox()` L462–L470 | Gherkin REQ-UI-001 | — | Manual | Alta | Vigente |
| REQ-UI-002 | Botón Menú y reloj | 09-ui-hud-y-textos.md | `hud()` L3108–L3109, `fmt` L276, `update()` L3599 | Gherkin REQ-UI-002 | — | Automática | Alta | Vigente |
| REQ-UI-003 | Panel inferior: arma | 09-ui-hud-y-textos.md | `hud()` L3111–L3112, `wIcon()` L471–L474 | Gherkin REQ-UI-003 | — | Manual | Alta | Vigente |
| REQ-UI-004 | Barra de vida | 09-ui-hud-y-textos.md | `hud()` L3113 | Gherkin REQ-UI-004 | — | Automática | Alta | Vigente |
| REQ-UI-005 | Dardos en el panel | 09-ui-hud-y-textos.md | `hud()` L3114–L3117 | Gherkin REQ-UI-005 | — | Automática | Alta | Vigente |
| REQ-UI-006 | Barra de experiencia | 09-ui-hud-y-textos.md | `hud()` L3119 | Gherkin REQ-UI-006 | — | Automática | Alta | Vigente |
| REQ-UI-007 | Ranuras de habilidades | 09-ui-hud-y-textos.md | `slot()` L3087–L3092, `hud()` L3120–L3125 | Gherkin REQ-UI-007 | — | Manual | Alta | Vigente |
| REQ-UI-008 | Minimapa | 09-ui-hud-y-textos.md | `hud()` L3128–L3136 | Gherkin REQ-UI-008 | — | Ambas | Alta | Vigente |
| REQ-UI-009 | Contador de plumas | 09-ui-hud-y-textos.md | `hud()` L3138–L3139 | Gherkin REQ-UI-009 | — | Automática | Alta | Vigente |
| REQ-UI-010 | Mensajes de aviso | 09-ui-hud-y-textos.md | `say()` L577, `hud()` L3147–L3150 | Gherkin REQ-UI-010 | P-UI-01 | Ambas | Alta | Vigente |
| REQ-UI-011 | Cartel grande de región | 09-ui-hud-y-textos.md | `hud()` L3149 | Gherkin REQ-UI-011 | — | Manual | Alta | Vigente |
| REQ-UI-012 | Flecha guía | 09-ui-hud-y-textos.md | `drawTop()` L3028–L3031, `edgeP()` L2664 | Gherkin REQ-UI-012 | — | Ambas | Alta | Vigente |
| REQ-UI-013 | Textos flotantes | 09-ui-hud-y-textos.md | `flo()` L592, `update()` L3574, `drawTop()` L3017 | Gherkin REQ-UI-013 | — | Manual | Alta | Vigente |
| REQ-UI-014 | Retratos | 09-ui-hud-y-textos.md | `portrait()` L3159–L3175 | Gherkin REQ-UI-014 | — | Manual | Alta | Vigente |
| REQ-UI-015 | Capa de códice | 09-ui-hud-y-textos.md | `drawOverlays()` L3492–L3497, `updOverlay()` L3531 | Gherkin REQ-UI-015 | — | Ambas | Alta | Vigente |
| REQ-UI-016 | Pie del códice sin texto inventado | 09-ui-hud-y-textos.md | `drawOverlays()` L3497; decisión de Luis 2026-12-06 (OBS-02) | Gherkin REQ-UI-016 | P-UI-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-UI-017 | Cola de códices | 09-ui-hud-y-textos.md | `codex()` L593, `startStage()` L626 | Gherkin REQ-UI-017 | P-UI-02 | Automática | Alta | Vigente |
| REQ-UI-018 | Orden de capas en cada cuadro | 09-ui-hud-y-textos.md | `update()` L3597–L3603 | Gherkin REQ-UI-018 | — | Automática | Alta | Vigente |
| REQ-UI-019 | Pantalla de pausa | 09-ui-hud-y-textos.md | `drawOverlays()` L3501–L3506, `drawHelp()` L3289–L3303, `helpRows()` L3269–L3277, `HELP` L213–L237, `HELPT` L238–L259 | Gherkin REQ-UI-019 | — | Ambas | Alta | Vigente |
| REQ-UI-020 | Navegar la pausa | 09-ui-hud-y-textos.md | `updOverlay()` L3536–L3539 | Gherkin REQ-UI-020 | — | Automática | Alta | Vigente |
| REQ-UI-021 | Acciones de la pausa | 09-ui-hud-y-textos.md | `updOverlay()` L3540–L3550 | Gherkin REQ-UI-021 | — | Automática | Alta | Vigente |
| REQ-UI-022 | Pantalla de derrota | 09-ui-hud-y-textos.md | `drawOverlays()` L3525–L3526 | Gherkin REQ-UI-022 | — | Ambas | Alta | Vigente |
| REQ-UI-023 | Pie del códice con texto inventado | 09-ui-hud-y-textos.md | decisión de Luis 2026-12-06 (OBS-02); `drawOverlays()` L3497 | Gherkin REQ-UI-023 | P-UI-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-FLU-001 | Pantalla de título | 10-flujo-menus-y-cinematicas.md | `drawTitle()` L3248–L3258, `scenery()` L1561–L1576 | Gherkin REQ-FLU-001 | — | Ambas | Alta | Vigente |
| REQ-FLU-002 | Navegar el título | 10-flujo-menus-y-cinematicas.md | `update()` L3576–L3580 | Gherkin REQ-FLU-002 | — | Automática | Alta | Vigente |
| REQ-FLU-003 | Elegir sección (solo depuración) | 10-flujo-menus-y-cinematicas.md | `drawSelect()` L3259–L3264, `update()` L3582–L3588; decisión de Luis 2026-12-06 (PEND-03) | Gherkin REQ-FLU-003 | — | Ambas | Alta | Pendiente de reflejar en el prototipo |
| REQ-FLU-004 | Progreso simulado | 10-flujo-menus-y-cinematicas.md | `preset()` L608–L621 | Gherkin REQ-FLU-004 | P-FLU-01 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-FLU-005 | Página de controles | 10-flujo-menus-y-cinematicas.md | `drawInfo()` L3304–L3313, `helpRows()` L3273, `INFO[0]` L3266, `INFOT` L212 | Gherkin REQ-FLU-005 | — | Ambas | Alta | Vigente |
| REQ-FLU-006 | Página Leyenda e invención | 10-flujo-menus-y-cinematicas.md | `drawInfo()` L3309–L3313, `INFO[1]` L3267 | Gherkin REQ-FLU-006 | — | Automática | Alta | Vigente |
| REQ-FLU-007 | Volver de las páginas de información | 10-flujo-menus-y-cinematicas.md | `update()` L3589 | Gherkin REQ-FLU-007 | — | Automática | Alta | Vigente |
| REQ-FLU-008 | Punto de guardado por etapa | 10-flujo-menus-y-cinematicas.md | `goStage()` L624, `restartStage()` L631 | Gherkin REQ-FLU-008 | P-FLU-02 | Automática | Alta | Vigente |
| REQ-FLU-009 | Inicio limpio de etapa | 10-flujo-menus-y-cinematicas.md | `startStage()` L625–L630; decisión de Luis 2026-12-06 (OBS-15) | Gherkin REQ-FLU-009 | P-FLU-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-FLU-010 | Líneas de las cinemáticas | 10-flujo-menus-y-cinematicas.md | `CINE` L178–L194; decisión de Luis 2026-12-06 (OBS-01) | Gherkin REQ-FLU-010 | — | Ambas | Alta | Pendiente de reflejar en el prototipo |
| REQ-FLU-011 | Avanzar en las cinemáticas | 10-flujo-menus-y-cinematicas.md | `updCine()` L3421, L3445–L3450 | Gherkin REQ-FLU-011 | — | Automática | Alta | Vigente |
| REQ-FLU-012 | Retroceder en las cinemáticas | 10-flujo-menus-y-cinematicas.md | `updCine()` L3423–L3426 | Gherkin REQ-FLU-012 | — | Automática | Alta | Vigente |
| REQ-FLU-013 | Saltar una cinemática | 10-flujo-menus-y-cinematicas.md | `updCine()` L3416, `endCine()` L692–L697 | Gherkin REQ-FLU-013 | — | Automática | Alta | Vigente |
| REQ-FLU-014 | Carteles | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3369, `updCine()` L3419 | Gherkin REQ-FLU-014 | — | Ambas | Alta | Vigente |
| REQ-FLU-015 | Entrada de cada toma | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3412 | Gherkin REQ-FLU-015 | — | Manual | Alta | Vigente |
| REQ-FLU-016 | Canto de Yápankam al hablar | 10-flujo-menus-y-cinematicas.md | `updCine()` L3422 | Gherkin REQ-FLU-016 | — | Manual | Alta | Vigente |
| REQ-FLU-017 | Caja de diálogo de cinemática | 10-flujo-menus-y-cinematicas.md | `dlgBoxCine()` L3177–L3202 | Gherkin REQ-FLU-017 | — | Manual | Alta | Vigente |
| REQ-FLU-018 | Ayudas en cinemáticas | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3411, `dlgBoxCine()` L3203–L3205 | Gherkin REQ-FLU-018 | — | Ambas | Alta | Vigente |
| REQ-FLU-019 | Etiquetas ANTES y AHORA | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3389 | Gherkin REQ-FLU-019 | — | Manual | Alta | Vigente |
| REQ-FLU-020 | Escenario y personajes de las cinemáticas | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3370–L3388, `sceneryCine()` L3334–L3365, `jeaInCine()` L3323–L3333, `doveBig()` L418–L425, `drawIwia16()` L1608, `IW16_ST` L1593, `IW16_FR` L1599, `IP` L1623, `portraitIwia16()` L1616 | Gherkin REQ-FLU-020 | — | Manual | Alta | Vigente |
| REQ-FLU-021 | Animación del amuleto | 10-flujo-menus-y-cinematicas.md | `updCine()` L3429–L3444, `amuFinish()` L659–L671, `amuArcPt()` L686–L691, `drawAmulet()`/`drawPendant()` L330–L358, `drawCine()` L3391–L3410 | Gherkin REQ-FLU-021 | — | Ambas | Alta | Vigente |
| REQ-FLU-022 | Confirmar durante el vuelo del amuleto | 10-flujo-menus-y-cinematicas.md | `updCine()` L3447 | Gherkin REQ-FLU-022 | — | Automática | Alta | Vigente |
| REQ-FLU-023 | Retroceder alrededor del amuleto | 10-flujo-menus-y-cinematicas.md | `syncAmuCine()` L672–L676 | Gherkin REQ-FLU-023 | — | Automática | Alta | Vigente |
| REQ-FLU-024 | Collar de la paloma | 10-flujo-menus-y-cinematicas.md | `doveCollarVis()` L405–L412, `doveFrm()` L413–L416, `DPAL`/`DPALB` L54, L403 | Gherkin REQ-FLU-024 | — | Ambas | Alta | Vigente |
| REQ-FLU-025 | Título del build de release | 10-flujo-menus-y-cinematicas.md | decisión de Luis 2026-12-06 (PEND-03); `drawTitle()` L3248–L3258 | Gherkin REQ-FLU-025 | P-FLU-05 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-TUT-001 | Mapa del tutorial | 11-tutorial.md | `genMap()` L705–L735, `LCF.tut` L86 | Gherkin REQ-TUT-001 | — | Ambas | Alta | Vigente |
| REQ-TUT-002 | Inicio del tutorial | 11-tutorial.md | `loadLevel()` L1023 | Gherkin REQ-TUT-002 | — | Automática | Alta | Vigente |
| REQ-TUT-003 | Panel del paso | 11-tutorial.md | `hud()` L3140 | Gherkin REQ-TUT-003 | — | Ambas | Alta | Vigente |
| REQ-TUT-004 | Avance de pasos | 11-tutorial.md | `updTut()` L1213–L1223, `TUT_MIN`/`TUT_MAX` L1184 | Gherkin REQ-TUT-004 | P-TUT-01 | Automática | Alta | Vigente |
| REQ-TUT-005 | Paso completado | 11-tutorial.md | `tutDone()` L1207, `updTut()` L1212 | Gherkin REQ-TUT-005 | — | Automática | Alta | Vigente |
| REQ-TUT-006 | Paso 2: sombra de práctica | 11-tutorial.md | `tutGo()` L1188–L1189, `tutAh()` L1208 | Gherkin REQ-TUT-006 | — | Automática | Alta | Vigente |
| REQ-TUT-007 | Paso 3: cambiar al Nanki | 11-tutorial.md | `tutGo()` L1190, `updTut()` L1218–L1219 | Gherkin REQ-TUT-007 | — | Automática | Alta | Vigente |
| REQ-TUT-008 | Paso 4: espinero de práctica | 11-tutorial.md | `tutGo()` L1191 | Gherkin REQ-TUT-008 | — | Automática | Alta | Vigente |
| REQ-TUT-009 | Paso 5: pluma del perico | 11-tutorial.md | `tutGo()` L1192, `updTut()` L1221 | Gherkin REQ-TUT-009 | — | Automática | Alta | Vigente |
| REQ-TUT-010 | Paso 6: chontaduro | 11-tutorial.md | `tutGo()` L1193–L1204 | Gherkin REQ-TUT-010 | — | Automática | Alta | Vigente |
| REQ-TUT-011 | Paso 7: hablar con la paloma | 11-tutorial.md | `tutGo()` L1205, `talkNpc()` L1181, `updTut()` L1223 | Gherkin REQ-TUT-011 | — | Automática | Alta | Vigente |
| REQ-TUT-012 | Paloma guía | 11-tutorial.md | `updTut()` L1224–L1226, `drawTop()` L2988 | Gherkin REQ-TUT-012 | — | Manual | Alta | Vigente |
| REQ-TUT-013 | Saltar el tutorial | 11-tutorial.md | `updTop()` L1324, `tutSkip()` L1209 | Gherkin REQ-TUT-013 | — | Automática | Alta | Vigente |
| REQ-TUT-014 | Fin del tutorial | 11-tutorial.md | `completeStage()` L634, L643 | Gherkin REQ-TUT-014 | — | Automática | Alta | Vigente |
| REQ-TUT-015 | Sin chontaduros de enemigos en el tutorial | 11-tutorial.md | `killE()` L1065 | Gherkin REQ-TUT-015 | — | Automática | Alta | Vigente |
| REQ-TUT-016 | Paso 6: comer el chontaduro | 11-tutorial.md | decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1222, `eat()` L1114, `updTop()` L1320 | Gherkin REQ-TUT-016 | P-TUT-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-TUT-017 | Paso 6: tiempo máximo sin comer | 11-tutorial.md | decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1222–L1223 | Gherkin REQ-TUT-017 | P-TUT-04 | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-RIO-001 | Trazado del mapa | 12-nivel-4-1-rio-crecido.md | `genLevel()` L739–L764, L838, `LV.b1` L104–L106 | Gherkin REQ-RIO-001 | P-RIO-01 | Automática | Alta | Vigente |
| REQ-RIO-002 | Decoración del mapa | 12-nivel-4-1-rio-crecido.md | `genLevel()` L765–L770 | Gherkin REQ-RIO-002 | — | Automática | Alta | Vigente |
| REQ-RIO-003 | Río | 12-nivel-4-1-rio-crecido.md | `genLevel()` L769–L770 | Gherkin REQ-RIO-003 | — | Automática | Alta | Vigente |
| REQ-RIO-004 | Palmera de la orilla | 12-nivel-4-1-rio-crecido.md | `genLevel()` L771 | Gherkin REQ-RIO-004 | — | Automática | Alta | Vigente |
| REQ-RIO-005 | Troncos y canoas | 12-nivel-4-1-rio-crecido.md | `loadLevel()` L1012 | Gherkin REQ-RIO-005 | P-RIO-02 | Automática | Alta | Vigente |
| REQ-RIO-006 | Corriente | 12-nivel-4-1-rio-crecido.md | `updMech()` L2689 | Gherkin REQ-RIO-006 | — | Automática | Alta | Vigente |
| REQ-RIO-007 | Viajar en un tronco | 12-nivel-4-1-rio-crecido.md | `updMech()` L2690 | Gherkin REQ-RIO-007 | — | Automática | Alta | Vigente |
| REQ-RIO-008 | Caer al río | 12-nivel-4-1-rio-crecido.md | `updMech()` L2703, `fallP()` L2669–L2675 | Gherkin REQ-RIO-008 | P-RIO-03 | Automática | Alta | Vigente |
| REQ-RIO-009 | Última posición segura | 12-nivel-4-1-rio-crecido.md | `updMech()` L2704 | Gherkin REQ-RIO-009 | — | Automática | Alta | Vigente |
| REQ-RIO-010 | Dibujo de troncos y canoas | 12-nivel-4-1-rio-crecido.md | `drawTop()` L2844–L2849 | Gherkin REQ-RIO-010 | — | Manual | Alta | Vigente |
| REQ-RIO-011 | Puente cerrado y palanca | 12-nivel-4-1-rio-crecido.md | `genLevel()` L813–L820, `loadLevel()` L1019 | Gherkin REQ-RIO-011 | — | Automática | Alta | Vigente |
| REQ-RIO-012 | Bajar el puente | 12-nivel-4-1-rio-crecido.md | `openShortcut()` L2917–L2921 | Gherkin REQ-RIO-012 | P-RIO-04 | Automática | Alta | Vigente |
| REQ-RIO-013 | Nombres de zona | 12-nivel-4-1-rio-crecido.md | `loadLevel()` L1011, `updMech()` L2686, `drawZone()` L2901 | Gherkin REQ-RIO-013 | — | Automática | Alta | Vigente |
| REQ-RIO-014 | Emboscada: cierre | 12-nivel-4-1-rio-crecido.md | `updArena()` L2924–L2940, `loadLevel()` L1020 | Gherkin REQ-RIO-014 | P-RIO-05 | Automática | Alta | Vigente |
| REQ-RIO-015 | Emboscada: apertura | 12-nivel-4-1-rio-crecido.md | `updArena()` L2942–L2946 | Gherkin REQ-RIO-015 | P-RIO-05 | Automática | Alta | Vigente |
| REQ-RIO-016 | Entrada a la 4.1 | 12-nivel-4-1-rio-crecido.md | `loadLevel()` L1029–L1033; decisión de Luis 2026-12-06 (OBS-01, OBS-06) | Gherkin REQ-RIO-016 | — | Automática | Alta | Pendiente de reflejar en el prototipo |
| REQ-RIO-017 | Ambiente del río | 12-nivel-4-1-rio-crecido.md | `drawAmb()` L2948–L2950 | Gherkin REQ-RIO-017 | — | Manual | Alta | Vigente |
| REQ-RIO-018 | Salida | 12-nivel-4-1-rio-crecido.md | `drawTop()` L2971, `updTop()` L1326 | Gherkin REQ-RIO-018 | P-AVE-04 | Automática | Alta | Vigente |
| REQ-RIO-019 | Agua en movimiento | 12-nivel-4-1-rio-crecido.md | `drawMechG()` L2831–L2838 | Gherkin REQ-RIO-019 | — | Manual | Alta | Vigente |
| REQ-CAM-001 | EXP para subir de nivel | 13-campamento-y-progresion.md | `nextExp` L517 | Gherkin REQ-CAM-001 | P-CAM-01 | Automática | Alta | Vigente |
| REQ-CAM-002 | Subir de nivel | 13-campamento-y-progresion.md | `gainExp()` L595 | Gherkin REQ-CAM-002 | P-CAM-01 | Automática | Alta | Vigente |
| REQ-CAM-003 | Opciones de mejora | 13-campamento-y-progresion.md | `openLvlUp()` L603–L607 | Gherkin REQ-CAM-003 | — | Automática | Alta | Vigente |
| REQ-CAM-004 | Pantalla de mejora | 13-campamento-y-progresion.md | `drawOverlays()` L3498–L3500 | Gherkin REQ-CAM-004 | — | Ambas | Alta | Vigente |
| REQ-CAM-005 | Elegir mejora | 13-campamento-y-progresion.md | `updOverlay()` L3532–L3535 | Gherkin REQ-CAM-005 | — | Automática | Alta | Vigente |
| REQ-CAM-006 | Efecto de cada mejora | 13-campamento-y-progresion.md | `applyPerk()` L596–L601 | Gherkin REQ-CAM-006 | P-CAM-02 | Automática | Alta | Vigente |
| REQ-CAM-007 | Llegar al campamento | 13-campamento-y-progresion.md | `completeStage()` L635, `grant()` L590, `thanks()` L507 | Gherkin REQ-CAM-007 | — | Automática | Alta | Vigente |
| REQ-CAM-008 | Melodía de agradecimiento | 13-campamento-y-progresion.md | `thanks()` L507, `PEN` L509 | Gherkin REQ-CAM-008 | — | Manual | Alta | Vigente |
| REQ-CAM-009 | Ofertas del campamento | 13-campamento-y-progresion.md | `completeStage()` L635, `SHOP` L171 | Gherkin REQ-CAM-009 | — | Automática | Alta | Vigente |
| REQ-CAM-010 | Pantalla del campamento | 13-campamento-y-progresion.md | `drawCamp()` L3452–L3459, `scenery()` L1561–L1576 | Gherkin REQ-CAM-010 | — | Ambas | Alta | Vigente |
| REQ-CAM-011 | Aves que agradecen | 13-campamento-y-progresion.md | `drawCamp()` L3461–L3462 | Gherkin REQ-CAM-011 | — | Automática | Alta | Vigente |
| REQ-CAM-012 | Filas del campamento | 13-campamento-y-progresion.md | `drawCamp()` L3463–L3469 | Gherkin REQ-CAM-012 | — | Automática | Alta | Vigente |
| REQ-CAM-013 | Selección inicial | 13-campamento-y-progresion.md | `completeStage()` L638–L641 | Gherkin REQ-CAM-013 | — | Automática | Alta | Vigente |
| REQ-CAM-014 | Comprar | 13-campamento-y-progresion.md | `updCamp()` L3474–L3480 | Gherkin REQ-CAM-014 | P-CAM-03 | Automática | Alta | Vigente |
| REQ-CAM-015 | Sin chontaduros suficientes | 13-campamento-y-progresion.md | `updCamp()` L3480 | Gherkin REQ-CAM-015 | — | Automática | Alta | Vigente |
| REQ-CAM-016 | Navegar y continuar | 13-campamento-y-progresion.md | `updCamp()` L3473, L3481 | Gherkin REQ-CAM-016 | — | Automática | Alta | Vigente |

## Certificación del desarrollador

La matriz se da por cerrada cuando los 13 archivos de partes están firmados (ver 15-definicion-de-terminado.md) y cada fila de la tabla anterior tiene su resultado.

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Requisitos pasados / total | / 262 |
| Firma | |
