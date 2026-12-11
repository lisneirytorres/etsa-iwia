## Qué se especifica

- **Parte:** MAT · Matriz de trazabilidad global.
- **Alcance:** todos los requisitos REQ y propiedades P de los archivos 01 a 13 (incluidos 12a a 12g), con su archivo, elemento del prototipo, criterio, propiedad y verificación.
- **Fuera de alcance:** el código sin uso del prototipo (ver 00-indice.md, OBS-22) y los IDs retirados (lista en 00-indice.md).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714); archivos 01 a 13 y 12a a 12g de estas specs.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** generada a partir de los archivos 01 a 13 y 12a a 12g; si cambia un requisito, se regenera esta matriz. "Ambas" = automática + manual.

## Requisitos

Este archivo no define requisitos nuevos; reúne los de 01 a 13 y 12a a 12g.

### Resumen por archivo

| Archivo | Requisitos | Propiedades |
|---|---|---|
| 01-alcance-y-vision.md | 10 | 5 |
| 02-presentacion-tecnica.md | 49 | 11 |
| 03-controles.md | 29 | 4 |
| 04-jugador.md | 21 | 7 |
| 05-combate-y-armas.md | 25 | 6 |
| 06-objetos-y-recursos.md | 16 | 5 |
| 07-aves-y-yapankam.md | 30 | 8 |
| 08-enemigos.md | 17 | 4 |
| 09-ui-hud-y-textos.md | 29 | 4 |
| 10-flujo-menus-y-cinematicas.md | 30 | 5 |
| 11-tutorial.md | 17 | 4 |
| 12-nivel-4-1-rio-crecido.md | 6 | 1 |
| 12a-reglas-comunes-de-niveles.md | 19 | 5 |
| 12b-nivel-2.md | 6 | 2 |
| 12c-nivel-3.md | 4 | 1 |
| 12d-mini-jefe-emboscado-de-corteza.md | 19 | 3 |
| 12e-nivel-5.md | 7 | 1 |
| 12f-nivel-6-meganivel.md | 7 | 3 |
| 12g-pelea-con-iwia.md | 35 | 5 |
| 13-campamento-y-progresion.md | 16 | 3 |
| **Total** | **392** | **87** |

### Resumen por verificación

| Verificación | Requisitos |
|---|---|
| Ambas | 54 |
| Automática | 274 |
| Manual | 64 |

### Requisitos en estado distinto de Vigente

- Ninguno.

## Propiedades e invariantes

| Propiedad | Tipo | Archivo | Enunciado |
|---|---|---|---|
| P-ALC-01 | seguridad | 01-alcance-y-vision.md | ningún texto de todas las etapas atribuye a la leyenda un elemento de la lista "INVENTADO PARA EL JUEGO". |
| P-ALC-02 | acotación | 01-alcance-y-vision.md | el número de aves del juego es siempre 10 (9 rescatables + Yápankam); el contador "Aves x/10" nunca supera 10. |
| P-ALC-03 | causalidad | 01-alcance-y-vision.md | los créditos solo se alcanzan después de vencer a Iwia y ver el Final (o al elegir el Final vía "Elegir sección" del build de depuración). |
| P-ALC-04 | seguridad | 01-alcance-y-vision.md | el build de release nunca contiene herramientas de equipo (ganchos de prueba ni "Elegir sección"). |
| P-ALC-05 | seguridad | 01-alcance-y-vision.md | el contenido del juego (personajes, diálogos, escenas, obstáculos, objetos y armas) nunca está escrito dentro de la lógica del motor: siempre se lee de archivos de datos. |
| P-TEC-01 | acotación | 02-presentacion-tecnica.md | el búfer interno siempre mide 320 × 180, en todas las escenas. |
| P-TEC-02 | acotación | 02-presentacion-tecnica.md | dt por cuadro ∈ [0; 0,05] s. |
| P-TEC-03 | acotación | 02-presentacion-tecnica.md | partículas ≤ 400 y textos flotantes ≤ 60 en todo momento. |
| P-TEC-04 | seguridad | 02-presentacion-tecnica.md | con la misma semilla, la generación del mapa es determinista. |
| P-TEC-05 | seguridad | 02-presentacion-tecnica.md | el mapa del tutorial y los de los niveles 1 a 6 son idénticos casilla por casilla a los de la Page. |
| P-TEC-06 | seguridad | 02-presentacion-tecnica.md | el build de release no contiene ningún gancho de prueba (REQ-TEC-028 a REQ-TEC-034 y REQ-TEC-040). |
| P-TEC-07 | seguridad | 02-presentacion-tecnica.md | leer con un gancho no cambia la partida; los ganchos de acción (saltar, mover, completar, llamar, cerrar capas, fijar paso, modo táctil) solo existen en depuración. |
| P-TEC-08 | seguridad | 02-presentacion-tecnica.md | ningún script de lógica contiene textos mostrados al jugador, valores de ajuste ni mapas del juego: todo eso vive en archivos de datos o recursos. |
| P-TEC-09 | causalidad | 02-presentacion-tecnica.md | todo cambio válido en un archivo de datos se ve en el juego en la siguiente ejecución, y no cambia ningún script de lógica. |
| P-TEC-10 | seguridad | 02-presentacion-tecnica.md | con los archivos de datos originales de la entrega, el juego cumple los criterios de las partes 01 a 13 (equivale a la Page más las decisiones de Luis). |
| P-TEC-11 | seguridad | 02-presentacion-tecnica.md | un archivo de datos faltante o un valor inválido nunca deja el juego colgado ni falla en silencio: en depuración se detiene o se reporta con archivo y campo, y en release se usa un valor seguro por defecto o se muestra un aviso legible. |
| P-CTL-01 | acotación | 03-controles.md | la magnitud del vector de movimiento de entrada es siempre ≤ 1. |
| P-CTL-02 | seguridad | 03-controles.md | en el tutorial la tecla C y el botón Recargar no existen ni tienen efecto. |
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
| P-CMB-02 | seguridad | 05-combate-y-armas.md | en niveles y mini jefe los dardos solo aumentan por recarga manual (o por la mejora "Carcaj grande"). |
| P-CMB-06 | acotación | 05-combate-y-armas.md | 0 ≤ racha ≤ 10; probabilidad de crítico ≤ 0,6 (sin contar la marca); multiplicador crítico entre 2 y 3. |
| P-CMB-03 | acotación | 05-combate-y-armas.md | todo golpe directo del jugador resta al menos 1 de vida. |
| P-CMB-04 | causalidad | 05-combate-y-armas.md | un bloqueo siempre resta resistencia. |
| P-CMB-05 | acotación | 05-combate-y-armas.md | la base de daño del Nanki es siempre 22; ninguna mejora la modifica; el multiplicador general de daño (REQ-CMB-011) sigue aplicando. |
| P-OBJ-01 | acotación | 06-objetos-y-recursos.md | el contador de chontaduros nunca es negativo. |
| P-OBJ-02 | seguridad | 06-objetos-y-recursos.md | en el tutorial ningún enemigo deja chontaduro. |
| P-OBJ-03 | seguridad | 06-objetos-y-recursos.md | cada palmera se cosecha como máximo una vez por intento de etapa. |
| P-OBJ-04 | acotación | 06-objetos-y-recursos.md | el cofre da su recompensa una sola vez por intento de etapa. |
| P-OBJ-05 | acotación | 06-objetos-y-recursos.md | la garza y el altar se usan una sola vez por intento de etapa. |
| P-AVE-01 | acotación | 07-aves-y-yapankam.md | plumas obligatorias por etapa: Nivel 1: 2, Nivel 2: 2, Nivel 3: 1, Nivel 4: 0, Nivel 5: 2, Nivel 6: 0. |
| P-AVE-02 | acotación | 07-aves-y-yapankam.md | 0 ≤ progreso de soplido ≤ 1. |
| P-AVE-03 | seguridad | 07-aves-y-yapankam.md | una pluma revivida no se puede volver a soplar ni da EXP otra vez. |
| P-AVE-04 | causalidad | 07-aves-y-yapankam.md | la salida de un nivel solo se abre después de revivir todas sus plumas obligatorias y superar todas sus emboscadas. |
| P-AVE-05 | acotación | 07-aves-y-yapankam.md | 0 ≤ llamadas a Yápankam ≤ 3 en toda la partida; sin amuleto, 0 efecto. |
| P-AVE-06 | causalidad | 07-aves-y-yapankam.md | cada ayuda de Yápankam resta exactamente 1 llamada. |
| P-AVE-07 | seguridad | 07-aves-y-yapankam.md | la ayuda de Yápankam nunca convierte en sendero una casilla de espinas de Iwia (14), tierra (19) ni tronco bajo (21). |
| P-AVE-08 | acotación | 07-aves-y-yapankam.md | cada especie se da a Etsa una sola vez por partida. |
| P-ENE-01 | acotación | 08-enemigos.md | la vida de un enemigo nunca supera su vida máxima. |
| P-ENE-02 | acotación | 08-enemigos.md | en ningún nivel aparecen enemigos de forma periódica: el total de un nivel es el de cantidad_enemigos (12a), más las escoltas del mini jefe y las sombras del altar. |
| P-ENE-03 | seguridad | 08-enemigos.md | un enemigo aturdido no hace daño por contacto. |
| P-ENE-04 | acotación | 08-enemigos.md | la vida de un élite es 1,6 veces la de su tipo en la misma etapa. |
| P-UI-01 | acotación | 09-ui-hud-y-textos.md | un aviso en la vista desde arriba nunca dura más de 3,2 s ni ocupa más de 2 líneas. |
| P-UI-02 | seguridad | 09-ui-hud-y-textos.md | cada códice se muestra como máximo una vez por partida. |
| P-UI-03 | seguridad | 09-ui-hud-y-textos.md | con una capa abierta (diálogo, códice, mejora, pausa, aves o derrota) el mundo no avanza. |
| P-UI-04 | seguridad | 09-ui-hud-y-textos.md | ningún códice con texto inventado muestra el pie "Basado en relatos de la tradición shuar.". |
| P-FLU-01 | causalidad | 10-flujo-menus-y-cinematicas.md | jugando desde "Jugar", cada etapa solo empieza después de terminar la anterior de la secuencia (salvo con "Elegir sección" en el build de depuración). |
| P-FLU-02 | seguridad | 10-flujo-menus-y-cinematicas.md | reintentar una etapa nunca conserva lo ganado dentro de ese intento. |
| P-FLU-03 | acotación | 10-flujo-menus-y-cinematicas.md | en una cinemática nunca se muestra más de una línea a la vez. |
| P-FLU-04 | seguridad | 10-flujo-menus-y-cinematicas.md | ninguna subida de nivel pendiente se pierde al cambiar de etapa: si hay n subidas pendientes al cambiar de etapa, el jugador recibe después exactamente n elecciones de mejora. |
| P-FLU-05 | seguridad | 10-flujo-menus-y-cinematicas.md | en el build de release no existe "Elegir sección" ni forma de empezar una etapa distinta de la primera (salvo con el progreso normal). |
| P-TUT-01 | acotación | 11-tutorial.md | cada paso dura entre su mínimo y su máximo más un cuadro, más 1,8 s de espera; el tutorial completo dura como máximo 99 s + 6 × 1,8 s. |
| P-TUT-02 | seguridad | 11-tutorial.md | en el tutorial la vida de Etsa nunca baja por golpes (regla REQ-JUG-012). |
| P-TUT-03 | causalidad | 11-tutorial.md | el paso n+1 solo empieza después de completar el paso n. |
| P-TUT-04 | causalidad | 11-tutorial.md | el paso 6 solo se completa al comer un chontaduro con Z o al llegar a su tiempo máximo; recoger el chontaduro no lo completa. |
| P-RIO-06 | acotación | 12-nivel-4-1-rio-crecido.md | el Nivel 1 tiene exactamente 12 enemigos en total: 7 que ya esperan y 5 de la sala cerrada. |
| P-NIV-01 | seguridad | 12a-reglas-comunes-de-niveles.md | un mismo nivel genera siempre el mismo mapa. |
| P-NIV-02 | acotación | 12a-reglas-comunes-de-niveles.md | la suma de enemigos de grupos y oleadas de un nivel es exactamente su valor de cantidad_enemigos (salvo casillas libres insuficientes); no hay aparición periódica de enemigos. |
| P-NIV-03 | causalidad | 12a-reglas-comunes-de-niveles.md | las compuertas de una emboscada solo se abren después de vencer a todos sus enemigos de todas sus oleadas. |
| P-NIV-04 | seguridad | 12a-reglas-comunes-de-niveles.md | Etsa nunca queda dentro del agua ni dentro de un bloque de tierra sólida. |
| P-NIV-05 | causalidad | 12a-reglas-comunes-de-niveles.md | la salida de un nivel solo se abre con todas las plumas obligatorias revividas y todas las emboscadas superadas. |
| P-DSH-01 | acotación | 12b-nivel-2.md | el Nivel 2 tiene exactamente 14 enemigos: 7 que ya esperan y 7 de la emboscada de abajo. |
| P-DSH-02 | causalidad | 12b-nivel-2.md | sin el ermitaño no hay forma de cruzar el agua hacia la isla, porque el agua solo se cruza con dash. |
| P-EMB-01 | acotación | 12c-nivel-3.md | el Nivel 3 tiene exactamente 12 enemigos, todos en la gran emboscada (5 + 7), y la segunda oleada nunca sale antes de vencer a la primera. |
| P-MJF-01 | causalidad | 12d-mini-jefe-emboscado-de-corteza.md | la arena solo se abre después de que muere el Emboscado de corteza. |
| P-MJF-02 | seguridad | 12d-mini-jefe-emboscado-de-corteza.md | el Emboscado de corteza nunca rompe casillas del borde del mapa ni la pared de espinas. |
| P-MJF-03 | causalidad | 12d-mini-jefe-emboscado-de-corteza.md | la salida del mini jefe solo funciona después de abrir la jaula, y la jaula solo se abre con el jefe muerto. |
| P-DER-01 | acotación | 12e-nivel-5.md | el Nivel 5 tiene exactamente 16 enemigos: 4 que ya esperan y 6 por cada derrumbe. |
| P-MEG-01 | acotación | 12f-nivel-6-meganivel.md | el Nivel 6 tiene exactamente 12 enemigos, 3 por subregión, creados al inicio; no aparecen más. |
| P-MEG-02 | causalidad | 12f-nivel-6-meganivel.md | la salida del Nivel 6 solo se abre con las 4 subregiones despejadas. |
| P-MEG-03 | seguridad | 12f-nivel-6-meganivel.md | un espinero nunca dispara a Etsa cuando ella está en la zona opuesta a la suya. |
| P-IWI-01 | seguridad | 12g-pelea-con-iwia.md | Iwia no recibe daño mientras está invulnerable (inicio, cambio de fase, furia) ni después de morir. |
| P-IWI-02 | acotación | 12g-pelea-con-iwia.md | Etsa nunca sale de x 10 a pie de Iwia − 50 ni baja del suelo (y 160). |
| P-IWI-03 | acotación | 12g-pelea-con-iwia.md | la carga del Soplo del Sol está siempre entre 0 y 100. |
| P-IWI-04 | causalidad | 12g-pelea-con-iwia.md | la fase 2 empieza exactamente al 50 % de vida y la furia una sola vez, por debajo del 25 %. |
| P-IWI-05 | causalidad | 12g-pelea-con-iwia.md | el Final solo empieza 3 s después de que la vida de Iwia llega a 0. |
| P-CAM-01 | acotación | 13-campamento-y-progresion.md | 0 ≤ EXP < EXP necesaria del nivel actual después de cada ganancia. |
| P-CAM-02 | acotación | 13-campamento-y-progresion.md | ninguna mejora se aplica más veces que su máximo. |
| P-CAM-03 | seguridad | 13-campamento-y-progresion.md | los chontaduros nunca quedan negativos y cada oferta se compra como máximo una vez por campamento. |

## Tabla de valores de ajuste

No aplica: los valores están en la tabla de cada archivo (01 a 13 y 12a a 12g).

## Prueba jugable manual

No aplica: cada archivo tiene la suya; la prueba completa de punta a punta está en 15-definicion-de-terminado.md.

## Checklist de fidelidad al prototipo

- [ ] Cada requisito de esta matriz tiene su criterio ejecutado y marcado pasa o no pasa.
- [ ] Ningún requisito quedó sin propiedad o con "—" sin revisar si necesita una.
- [ ] La matriz se regeneró después del último cambio en 01 a 13 o 12a a 12g.

## Trazabilidad

| REQ | Título | Archivo | Elemento del prototipo | Criterio | Propiedad | Verificación | Prioridad | Estado |
|---|---|---|---|---|---|---|---|---|
| REQ-ALC-001 | Secuencia de etapas | 01-alcance-y-vision.md | `STAGES` L74–L88, `completeStage()` L917–L929 | Gherkin REQ-ALC-001 | P-ALC-03 | Ambas | Alta | Vigente |
| REQ-ALC-002 | Nombres de etapa literales | 01-alcance-y-vision.md | `STAGES[0..12].n` L75–L87 | Gherkin REQ-ALC-002 | — | Automática | Alta | Vigente |
| REQ-ALC-003 | Lo que viene de la leyenda | 01-alcance-y-vision.md | `CREDITS` L495, `INFO[1]` L3893 | Gherkin REQ-ALC-003 | P-ALC-01 | Ambas | Alta | Vigente |
| REQ-ALC-004 | Lo inventado para el juego | 01-alcance-y-vision.md | `CREDITS` L495 ("INVENTADO PARA EL JUEGO"), `INFO[1]` L3893, `CODEX` L374–L383 (corteza, cueva, cascada, aves) | Gherkin REQ-ALC-004 | P-ALC-01 | Manual | Alta | Vigente |
| REQ-ALC-005 | Aves reales | 01-alcance-y-vision.md | `SPL`, `AB` L61–L73 | Gherkin REQ-ALC-005 | P-ALC-02 | Automática | Alta | Vigente |
| REQ-ALC-006 | Sin recursos de terceros | 01-alcance-y-vision.md | `CREDITS` L495 ("Arte, sonido y código hechos en código. Sin recursos de terceros."), sprites `EF`, `DOVE`, `IW16_DAT`, fuente `GLY`, audio `tone()/noise()` | Gherkin REQ-ALC-006 | — | Manual | Alta | Vigente |
| REQ-ALC-007 | Textos sobre cultura shuar con respeto | 01-alcance-y-vision.md | `CODEX.tzantza` L381 | Gherkin REQ-ALC-007 | P-ALC-01 | Manual | Alta | Vigente |
| REQ-ALC-008 | Plataformas de la entrega | 01-alcance-y-vision.md | decisión de Luis 2026-12-06 (PEND-04); `isTight()` L4440–L4444 (modo táctil) | Gherkin REQ-ALC-008 | — | Ambas | Alta | Vigente |
| REQ-ALC-009 | Build de depuración y build de release | 01-alcance-y-vision.md | decisión de Luis 2026-12-06 (PEND-01, PEND-03); `DEBUG` L772, `window.__etsa` L4497, `TITLE_IDS` L3872 | Gherkin REQ-ALC-009 | P-ALC-04 | Automática | Alta | Vigente |
| REQ-ALC-010 | Contenido modificable | 01-alcance-y-vision.md | decisión de Luis 2026-12-11 (contenido modificable por datos); detalle en REQ-TEC-041 a REQ-TEC-048 | Gherkin REQ-ALC-010 | P-ALC-05 | Ambas | Alta | Vigente |
| REQ-TEC-001 | Resolución nativa | 02-presentacion-tecnica.md | `W = 320, H = 180` L499, cabecera L9 | Gherkin REQ-TEC-001 | P-TEC-01 | Automática | Alta | Vigente |
| REQ-TEC-002 | Tamaño de tile y de personajes | 02-presentacion-tecnica.md | `TS = 16` L499, `EF` L46–L56, `drawEtsa()` L631–L633 (`drawImage(im, -11, -31)`) | Gherkin REQ-TEC-002 | — | Automática | Alta | Vigente |
| REQ-TEC-003 | Escalado con vecino más cercano | 02-presentacion-tecnica.md | `render()` L4257–L4258, `imageRendering: "pixelated"` L4519, `resize()` L4449–L4465 | Gherkin REQ-TEC-003 | — | Ambas | Alta | Vigente |
| REQ-TEC-004 | Escala entera en escritorio | 02-presentacion-tecnica.md | `resize()` L4460 (`K = tight || gut ? fit : (fit >= 1 ? Math.floor(fit) : fit)`), `isTight()` L4440–L4444 | Gherkin REQ-TEC-004 | — | Automática | Alta | Vigente |
| REQ-TEC-005 | Escala fraccional en pantallas ajustadas o táctiles | 02-presentacion-tecnica.md | `isTight()` L4440–L4444, `resize()` L4452–L4464 | Gherkin REQ-TEC-005 | — | Manual | Alta | Vigente |
| REQ-TEC-006 | Márgenes laterales para controles táctiles | 02-presentacion-tecnica.md | `touchNeed()` L4279–L4281, `rightSafe()` L4439, `safeInsets()` L4266–L4277, `resize()` L4457–L4463 | Gherkin REQ-TEC-006 | — | Ambas | Alta | Vigente |
| REQ-TEC-007 | Pantalla vertical en táctil | 02-presentacion-tecnica.md | `vertical()` L4264, `frame()` L4488, `drawTouch()` L4389–L4394 | Gherkin REQ-TEC-007 | — | Manual | Alta | Vigente |
| REQ-TEC-008 | Paso de tiempo acotado | 02-presentacion-tecnica.md | `frame()` L4486 | Gherkin REQ-TEC-008 | P-TEC-02 | Automática | Alta | Vigente |
| REQ-TEC-009 | Congelamiento por impacto (hit-stop) | 02-presentacion-tecnica.md | `stop` en `hitE()` L1531–L1533, `hurtP()` L1560, parada L1796, `frame()` L4488 | Gherkin REQ-TEC-009 | — | Automática | Alta | Vigente |
| REQ-TEC-010 | Temblor de cámara | 02-presentacion-tecnica.md | `shake` L4213, `drawTop()` L3555 | Gherkin REQ-TEC-010 | — | Automática | Alta | Vigente |
| REQ-TEC-011 | Fuente de píxeles propia | 02-presentacion-tecnica.md | `GLY` L518, `fsc()` L523, `tw()` L525, `timg()` L527–L534, `tx()` L536–L542 | Gherkin REQ-TEC-011 | — | Ambas | Alta | Vigente |
| REQ-TEC-012 | Caracteres sin glifo propio | 02-presentacion-tecnica.md | `glyph()` L521 | Gherkin REQ-TEC-012 | — | Automática | Alta | Vigente |
| REQ-TEC-013 | Ajuste de líneas por palabras | 02-presentacion-tecnica.md | `wrapT()` L544–L548 | Gherkin REQ-TEC-013 | — | Automática | Alta | Vigente |
| REQ-TEC-014 | Audio sintetizado | 02-presentacion-tecnica.md | `ensureAudio()` L713–L718, `tone()` L719–L722, `noise()` L723–L726 | Gherkin REQ-TEC-014 | — | Ambas | Alta | Vigente |
| REQ-TEC-015 | Audio tras la primera interacción | 02-presentacion-tecnica.md | `onKD()` L4469, `onPD()` L4471 (`ensureAudio()`) | Gherkin REQ-TEC-015 | — | Manual | Alta | Vigente |
| REQ-TEC-016 | Silencio con M | 02-presentacion-tecnica.md | `update()` L4217, `hud()` L3751 | Gherkin REQ-TEC-016 | — | Ambas | Alta | Vigente |
| REQ-TEC-017 | Música por escena | 02-presentacion-tecnica.md | `music()` L4189–L4208, `PEN` L767, `MOT` L748, `BOSSB` L749 | Gherkin REQ-TEC-017 | — | Manual | Alta | Vigente |
| REQ-TEC-018 | Pausa al perder el foco | 02-presentacion-tecnica.md | `onBlur()` L4476 | Gherkin REQ-TEC-018 | — | Manual | Alta | Vigente |
| REQ-TEC-019 | Sin menú contextual ni desplazamiento | 02-presentacion-tecnica.md | `noCtx` L4477, `lockPage()` L4445, `onKD()` L4469, `noTouch` L4474 | Gherkin REQ-TEC-019 | — | Manual | Alta | Vigente |
| REQ-TEC-020 | Partículas y textos flotantes acotados | 02-presentacion-tecnica.md | `burst()` L874, `flo()` L875, `update()` L4216, `drawTop()` L3610 | Gherkin REQ-TEC-020 | P-TEC-03 | Automática | Alta | Vigente |
| REQ-TEC-021 | Generador pseudoaleatorio con semilla para mapas | 02-presentacion-tecnica.md | `sr()` L507, `genMap()` L991, `genNew()` L1292–L1303, `paintMap()` L1216; decisión de Luis 2026-12-06 (PEND-02) | Gherkin REQ-TEC-021 | P-TEC-04, P-TEC-05 | Automática | Alta | Vigente |
| REQ-TEC-022 | Orden de dibujo por profundidad | 02-presentacion-tecnica.md | `drawTop()` L3574–L3580 | Gherkin REQ-TEC-022 | — | Automática | Alta | Vigente |
| REQ-TEC-023 | Copas de árboles encima de los personajes | 02-presentacion-tecnica.md | `drawTop()` L3588–L3597 | Gherkin REQ-TEC-023 | — | Manual | Alta | Vigente |
| REQ-TEC-024 | Cámara que sigue a Etsa | 02-presentacion-tecnica.md | `updTop()` L1838, `loadLevel()` L1517 | Gherkin REQ-TEC-024 | — | Automática | Alta | Vigente |
| REQ-TEC-025 | Sprites desde cadenas de píxeles | 02-presentacion-tecnica.md | `EF` L47, `DOVE` L57, `DPAL` L58, `EPAL` L59, `IW16_DAT` L2151–L2153, `spr()` L551 | Gherkin REQ-TEC-025 | — | Automática | Alta | Vigente |
| REQ-TEC-026 | Destello blanco y parpadeo de Etsa | 02-presentacion-tecnica.md | `drawPlayerTop()` L3241–L3244, `EWH` L557 | Gherkin REQ-TEC-026 | — | Manual | Alta | Vigente |
| REQ-TEC-027 | Sin ganchos de prueba en el build de release | 02-presentacion-tecnica.md | `DEBUG` L772, `window.__etsa` L4497; decisión de Luis 2026-12-06 (PEND-01) | Gherkin REQ-TEC-027 | P-TEC-06 | Automática | Alta | Vigente |
| REQ-TEC-028 | Gancho: leer el estado de la partida | 02-presentacion-tecnica.md | `state()` L4496 | Gherkin REQ-TEC-028 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-029 | Gancho: leer el mapa | 02-presentacion-tecnica.md | `map()` L4496 | Gherkin REQ-TEC-029 | P-TEC-05, P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-030 | Gancho: leer jugador, partida y entidades | 02-presentacion-tecnica.md | `P`, `R()`, `ents()`, `npcs()`, `feas()` L4496 | Gherkin REQ-TEC-030 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-031 | Gancho: saltar a una etapa y mover a Etsa | 02-presentacion-tecnica.md | `go()` L4496, `preset()` L891–L904, `warp()` L4496 | Gherkin REQ-TEC-031 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-032 | Gancho: forzar eventos de la partida | 02-presentacion-tecnica.md | `done()`, `dove()`, `clearOv()`, `camp()` L4496 | Gherkin REQ-TEC-032 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-033 | Gancho: tutorial y cinemáticas | 02-presentacion-tecnica.md | `tut()`, `tutGo()`, `tutSkip()`, `cineSt()`, `cineTo()` L4496 | Gherkin REQ-TEC-033 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-034 | Gancho: controles táctiles | 02-presentacion-tecnica.md | `touch()`, `touchLay()`, `setTouch()`, `hl()` L4496 | Gherkin REQ-TEC-034 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-040 | Gancho: niveles y pelea con Iwia | 02-presentacion-tecnica.md | `nl()`, `iwp()` L4496 | Gherkin REQ-TEC-040 | P-TEC-07 | Automática | Alta | Vigente |
| REQ-TEC-035 | Rugido y gruñido de Iwia | 02-presentacion-tecnica.md | `roar()` L729–L734, `growl()` L735, `startSide()` L1949, `hitIw()` L1973, L1977, `updSide()` L2029 | Gherkin REQ-TEC-035 | — | Manual | Alta | Vigente |
| REQ-TEC-036 | Aleteo al revivir un ave | 02-presentacion-tecnica.md | `revive()` L1629, `flap()` L736 | Gherkin REQ-TEC-036 | — | Manual | Alta | Vigente |
| REQ-TEC-037 | Pasos sobre hojas | 02-presentacion-tecnica.md | `footstep()` L738–L742, `updTop()` L1772, `updSide()` L2001 | Gherkin REQ-TEC-037 | — | Ambas | Alta | Vigente |
| REQ-TEC-038 | Goteo de selva en el Nivel 2 | 02-presentacion-tecnica.md | `ambience()` L743–L745 | Gherkin REQ-TEC-038 | — | Manual | Alta | Vigente |
| REQ-TEC-039 | Crepitar de fuego en cinemáticas | 02-presentacion-tecnica.md | `ambience()` L746 | Gherkin REQ-TEC-039 | — | Manual | Alta | Vigente |
| REQ-TEC-041 | Contenido separado de la lógica | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-041 | P-TEC-08 | Ambas | Alta | Vigente |
| REQ-TEC-042 | Personajes y sus parámetros en datos | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-042 | P-TEC-08, P-TEC-09 | Automática | Alta | Vigente |
| REQ-TEC-043 | Diálogos y textos en datos | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-043 | P-TEC-08, P-TEC-09 | Automática | Alta | Vigente |
| REQ-TEC-044 | Escenas, niveles y mapas en datos | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-044 | P-TEC-08, P-TEC-09 | Automática | Alta | Vigente |
| REQ-TEC-045 | Obstáculos, objetos y armas en datos | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-045 | P-TEC-08, P-TEC-09 | Automática | Alta | Vigente |
| REQ-TEC-046 | Agregar contenido sin tocar la lógica | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-046 | P-TEC-08, P-TEC-09 | Automática | Alta | Vigente |
| REQ-TEC-047 | Datos iniciales fieles al prototipo | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-047 | P-TEC-10 | Ambas | Alta | Vigente |
| REQ-TEC-048 | Cambiar los datos se refleja sin tocar la lógica | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-TEC-048 | P-TEC-08, P-TEC-09 | Ambas | Alta | Vigente |
| REQ-TEC-049 | Archivo de datos faltante o valor inválido | 02-presentacion-tecnica.md | Decisión de Luis 2026-12-11, OBS-30; decisión de Luis 2026-12-11 (PEND-15) | Gherkin REQ-TEC-049 | P-TEC-11 | Ambas | Alta | Vigente |
| REQ-CTL-001 | Moverse con WASD o flechas | 03-controles.md | `updTop()` L1713–L1716 | Gherkin REQ-CTL-001 | P-CTL-01 | Automática | Alta | Vigente |
| REQ-CTL-002 | Apuntar con el mouse | 03-controles.md | `onPM()` L4473 (`mUsed = 2`), `updTop()` L1716–L1717, `hud()` L3750 | Gherkin REQ-CTL-002 | — | Ambas | Alta | Vigente |
| REQ-CTL-003 | Vuelta de la puntería a la dirección de Etsa | 03-controles.md | `update()` L4249, `onPM()` L4473, `aimDir()` L1566; decisión de Luis 2026-12-06 (OBS-05); decisión de Luis 2026-12-11 (PEND-09) | Gherkin REQ-CTL-003 | — | Automática | Alta | Vigente |
| REQ-CTL-004 | Puntería automática | 03-controles.md | `aimDir()` L1565–L1572 | Gherkin REQ-CTL-004 | — | Automática | Alta | Vigente |
| REQ-CTL-005 | Atacar | 03-controles.md | `updTop()` L1781, `attack()` L1573 | Gherkin REQ-CTL-005 | — | Automática | Alta | Vigente |
| REQ-CTL-006 | Cambiar de arma | 03-controles.md | `updTop()` L1727, `onWh()` L4475 | Gherkin REQ-CTL-006 | — | Automática | Alta | Vigente |
| REQ-CTL-007 | Levantar el Tantar | 03-controles.md | `updTop()` L1721 | Gherkin REQ-CTL-007 | — | Automática | Alta | Vigente |
| REQ-CTL-008 | Hablar con E | 03-controles.md | `updTop()` L1736–L1744 | Gherkin REQ-CTL-008 | — | Automática | Alta | Vigente |
| REQ-CTL-026 | Abrir con F | 03-controles.md | `updTop()` L1749–L1751 | Gherkin REQ-CTL-026 | — | Automática | Alta | Vigente |
| REQ-CTL-027 | Cosechar con G | 03-controles.md | `updTop()` L1756–L1758 | Gherkin REQ-CTL-027 | — | Automática | Alta | Vigente |
| REQ-CTL-028 | Revivir con R | 03-controles.md | `updTop()` L1762–L1767 | Gherkin REQ-CTL-028 | — | Automática | Alta | Vigente |
| REQ-CTL-029 | Tecla equivocada cerca de algo | 03-controles.md | `updTop()` L1741–L1760 (`keyTip`) | Gherkin REQ-CTL-029 | — | Automática | Alta | Vigente |
| REQ-CTL-009 | Comer con Z | 03-controles.md | `updTop()` L1728, `eat()` L1595 | Gherkin REQ-CTL-009 | — | Automática | Alta | Vigente |
| REQ-CTL-010 | Recargar con C en niveles, mini jefe y pelea final | 03-controles.md | `manRel()` L871, `updTop()` L1729, `updSide()` L1993, `update()` L4240 | Gherkin REQ-CTL-010 | P-CTL-02 | Automática | Alta | Vigente |
| REQ-CTL-011 | Llamar a Yápankam con V | 03-controles.md | `updTop()` L1732, `callDove()` L1609 | Gherkin REQ-CTL-011 | — | Automática | Alta | Vigente |
| REQ-CTL-012 | Dash bloqueado antes del ermitaño | 03-controles.md | `updTop()` L1725 | Gherkin REQ-CTL-012 | — | Automática | Alta | Vigente |
| REQ-CTL-013 | Pausa | 03-controles.md | `update()` L4243–L4244, `hud()` L3703 | Gherkin REQ-CTL-013 | — | Automática | Alta | Vigente |
| REQ-CTL-014 | Teclas de diálogo y cinemática | 03-controles.md | `updDlg()` L3849–L3868, `updCine()` L4040–L4077, `confirmP()` L794 | Gherkin REQ-CTL-014 | — | Automática | Alta | Vigente |
| REQ-CTL-015 | Guarda tras cerrar un diálogo | 03-controles.md | `close()` L3867, `endCine()` L978, `update()` L4250 | Gherkin REQ-CTL-015 | P-CTL-03 | Automática | Alta | Vigente |
| REQ-CTL-016 | Pulsaciones sin autorrepetición | 03-controles.md | `onKD()` L4469 (`if (!e.repeat) hit[e.code] = true`) | Gherkin REQ-CTL-016 | — | Automática | Alta | Vigente |
| REQ-CTL-017 | Activar el modo táctil | 03-controles.md | `touchOn` L789, `tPress()` L4349 | Gherkin REQ-CTL-017 | — | Manual | Alta | Vigente |
| REQ-CTL-018 | Joystick flotante | 03-controles.md | `tPress()` L4354, `tMove()` L4357–L4362, `updTop()` L1715 | Gherkin REQ-CTL-018 | — | Manual | Alta | Vigente |
| REQ-CTL-019 | Botones táctiles de la vista desde arriba | 03-controles.md | `touchUI()` L4305–L4344 | Gherkin REQ-CTL-019 | P-CTL-04 | Ambas | Alta | Vigente |
| REQ-CTL-020 | Tamaño mínimo de botón táctil | 03-controles.md | `TMIN = 44` L4278, `touchUI()` L4331, `tPress()` L4353 | Gherkin REQ-CTL-020 | — | Automática | Alta | Vigente |
| REQ-CTL-021 | Aspecto de los botones táctiles | 03-controles.md | `drawTouch()` L4382–L4388, L4413–L4417 | Gherkin REQ-CTL-021 | — | Manual | Alta | Vigente |
| REQ-CTL-022 | Botón Saltar en diálogos y cinemáticas | 03-controles.md | `touchUI()` L4298–L4301 | Gherkin REQ-CTL-022 | — | Manual | Alta | Vigente |
| REQ-CTL-023 | Toque normal como clic | 03-controles.md | `tPress()` L4355 | Gherkin REQ-CTL-023 | — | Manual | Alta | Vigente |
| REQ-CTL-024 | Resaltado del botón del que se habla | 03-controles.md | `drawTouch()` L4403–L4412, `hl()` L848, `sayB()` L849, `drawTop()` L3622, `updTop()` L1731 | Gherkin REQ-CTL-024 | — | Manual | Alta | Vigente |
| REQ-CTL-025 | Textos según el modo de control | 03-controles.md | `T()` L846 y todos sus usos | Gherkin REQ-CTL-025 | — | Automática | Alta | Vigente |
| REQ-JUG-001 | Valores iniciales de una partida nueva | 04-jugador.md | `newRun()` L775, `update()` L4221 | Gherkin REQ-JUG-001 | P-JUG-01 | Automática | Alta | Vigente |
| REQ-JUG-002 | Velocidad base | 04-jugador.md | `updTop()` L1771 | Gherkin REQ-JUG-002 | — | Automática | Alta | Vigente |
| REQ-JUG-003 | Velocidad con el Tantar | 04-jugador.md | `updTop()` L1771 | Gherkin REQ-JUG-003 | — | Automática | Alta | Vigente |
| REQ-JUG-004 | Sin moverse al soplar | 04-jugador.md | `updTop()` L1772 | Gherkin REQ-JUG-004 | — | Automática | Alta | Vigente |
| REQ-JUG-005 | Colisión con el mapa | 04-jugador.md | `solidT` L985, `boxHit()` L989, `moveC()` L990, `updTop()` L1776 | Gherkin REQ-JUG-005 | P-JUG-02 | Automática | Alta | Vigente |
| REQ-JUG-006 | Orientación | 04-jugador.md | `updTop()` L1717–L1718 | Gherkin REQ-JUG-006 | — | Automática | Alta | Vigente |
| REQ-JUG-007 | Animación de Etsa | 04-jugador.md | `etsaFrame()` L3233–L3237, `drawPlayerTop()` L3242–L3244 | Gherkin REQ-JUG-007 | — | Ambas | Alta | Vigente |
| REQ-JUG-008 | Dibujo del arma en mano | 04-jugador.md | `drawPlayerTop()` L3245–L3247 | Gherkin REQ-JUG-008 | — | Manual | Alta | Vigente |
| REQ-JUG-009 | Collar del amuleto | 04-jugador.md | `drawWornCollar()` L616–L622, `drawEtsaCollar()` L594–L615, `etsaAmuLocal()` L558–L564 | Gherkin REQ-JUG-009 | — | Manual | Alta | Vigente |
| REQ-JUG-010 | Recibir daño | 04-jugador.md | `hurtP()` L1555–L1564, `drawTop()` L3611 | Gherkin REQ-JUG-010 | P-JUG-03 | Ambas | Alta | Vigente |
| REQ-JUG-011 | Invulnerabilidad | 04-jugador.md | `hurtP()` L1556 | Gherkin REQ-JUG-011 | P-JUG-03 | Automática | Alta | Vigente |
| REQ-JUG-012 | Sin daño en el tutorial | 04-jugador.md | `hurtP()` L1557 | Gherkin REQ-JUG-012 | P-JUG-04 | Automática | Alta | Vigente |
| REQ-JUG-013 | Derrota | 04-jugador.md | `hurtP()` L1562, `drawOverlays()` L4154–L4155 | Gherkin REQ-JUG-013 | — | Automática | Alta | Vigente |
| REQ-JUG-014 | Reintento desde el inicio de la etapa | 04-jugador.md | `goStage()` L907, `restartStage()` L916, `updOverlay()` L4169, L4184 | Gherkin REQ-JUG-014 | P-JUG-05 | Automática | Alta | Vigente |
| REQ-JUG-015 | Resistencia del Tantar | 04-jugador.md | `updTop()` L1721–L1723 | Gherkin REQ-JUG-015 | P-JUG-06 | Automática | Alta | Vigente |
| REQ-JUG-016 | Curación | 04-jugador.md | `heal()` L1594 | Gherkin REQ-JUG-016 | P-JUG-01 | Automática | Alta | Vigente |
| REQ-JUG-017 | Sombra bajo Etsa | 04-jugador.md | `drawPlayerTop()` L3240 | Gherkin REQ-JUG-017 | — | Manual | Alta | Vigente |
| REQ-JUG-018 | Tiempo de partida | 04-jugador.md | `updTop()` L1712, `updCine()` L4041, `updCamp()` L4101, `update()` L4242 | Gherkin REQ-JUG-018 | P-JUG-07 | Automática | Alta | Vigente |
| REQ-JUG-019 | Dash | 04-jugador.md | `updTop()` L1726, L1773 | Gherkin REQ-JUG-019 | P-JUG-02 | Automática | Alta | Vigente |
| REQ-JUG-020 | Velocidad sobre espinas del suelo | 04-jugador.md | `updTop()` L1771 | Gherkin REQ-JUG-020 | — | Automática | Alta | Vigente |
| REQ-JUG-021 | Pasar troncos bajos con dash | 04-jugador.md | `updTop()` L1776–L1777, `solidT` L986 | Gherkin REQ-JUG-021 | — | Automática | Alta | Vigente |
| REQ-CMB-001 | Disparo de dardo | 05-combate-y-armas.md | `attack()` L1577–L1581 | Gherkin REQ-CMB-001 | P-CMB-01 | Automática | Alta | Vigente |
| REQ-CMB-002 | Sin dardos | 05-combate-y-armas.md | `attack()` L1578 | Gherkin REQ-CMB-002 | P-CMB-01 | Automática | Alta | Vigente |
| REQ-CMB-003 | Recarga automática en el tutorial | 05-combate-y-armas.md | `manRel()` L871, `updTop()` L1720 | Gherkin REQ-CMB-003 | — | Automática | Alta | Vigente |
| REQ-CMB-004 | Recarga manual en niveles y mini jefe | 05-combate-y-armas.md | `manRel()` L871, `startRel()` L1596, `updTop()` L1720, `hud()` L3710, `drawPlayerTop()` L3251 | Gherkin REQ-CMB-004 | P-CMB-02 | Ambas | Alta | Vigente |
| REQ-CMB-005 | Aviso de recarga al entrar al Nivel 1 | 05-combate-y-armas.md | `loadLevel()` L1512, `hud()` L3714 | Gherkin REQ-CMB-005 | — | Automática | Alta | Vigente |
| REQ-CMB-006 | Aviso fijo la primera vez sin dardos | 05-combate-y-armas.md | `updTop()` L1730–L1731, `update()` L4239–L4241, `render()` L4256, `hud()` L3714 | Gherkin REQ-CMB-006 | — | Automática | Alta | Vigente |
| REQ-CMB-007 | Aviso parpadeante sin dardos | 05-combate-y-armas.md | `hud()` L3714 | Gherkin REQ-CMB-007 | — | Manual | Alta | Vigente |
| REQ-CMB-008 | Choque del dardo | 05-combate-y-armas.md | `updTop()` L1786–L1805 | Gherkin REQ-CMB-008 | — | Automática | Alta | Vigente |
| REQ-CMB-009 | Golpe de Nanki | 05-combate-y-armas.md | `attack()` L1583–L1589 (`const dmg = 22;` L1586), `drawPlayerTop()` L3249; decisión de Luis 2026-12-06 (OBS-04) | Gherkin REQ-CMB-009 | P-CMB-03, P-CMB-05 | Automática | Alta | Vigente |
| REQ-CMB-010 | El Nanki rompe proyectiles | 05-combate-y-armas.md | `attack()` L1590 | Gherkin REQ-CMB-010 | — | Automática | Alta | Vigente |
| REQ-CMB-011 | Fórmula de daño | 05-combate-y-armas.md | `critCh()` L858, `critMul()` L859, `hitE()` L1522–L1527 | Gherkin REQ-CMB-011 | P-CMB-03, P-CMB-05 | Automática | Alta | Vigente |
| REQ-CMB-012 | Efectos del golpe crítico | 05-combate-y-armas.md | `hitE()` L1530–L1531 | Gherkin REQ-CMB-012 | — | Ambas | Alta | Vigente |
| REQ-CMB-013 | Reacción del enemigo golpeado | 05-combate-y-armas.md | `hitE()` L1527–L1535, `updEnt()` L1936, `drawEnt()` L3219 | Gherkin REQ-CMB-013 | — | Automática | Alta | Vigente |
| REQ-CMB-014 | Barra de vida del enemigo | 05-combate-y-armas.md | `drawEnt()` L3227–L3228 | Gherkin REQ-CMB-014 | — | Manual | Alta | Vigente |
| REQ-CMB-015 | Bloqueo cuerpo a cuerpo | 05-combate-y-armas.md | `hurtP()` L1559 | Gherkin REQ-CMB-015 | P-CMB-04 | Automática | Alta | Vigente |
| REQ-CMB-016 | Bloqueo de proyectiles | 05-combate-y-armas.md | `updTop()` L1792–L1796 | Gherkin REQ-CMB-016 | P-CMB-04 | Automática | Alta | Vigente |
| REQ-CMB-017 | Parada | 05-combate-y-armas.md | `updTop()` L1796 | Gherkin REQ-CMB-017 | — | Automática | Alta | Vigente |
| REQ-CMB-018 | Proyectil enemigo sin bloqueo | 05-combate-y-armas.md | `updTop()` L1797 | Gherkin REQ-CMB-018 | — | Automática | Alta | Vigente |
| REQ-CMB-019 | Daño en el tiempo | 05-combate-y-armas.md | `hitE()` L1532–L1533, `updEnt()` L1879, `dotHit()` L1538, `drawEnt()` L3229 | Gherkin REQ-CMB-019 | — | Automática | Alta | Vigente |
| REQ-CMB-020 | Aspecto de los proyectiles | 05-combate-y-armas.md | `foeShot()` L3210–L3217, `drawTop()` L3585 | Gherkin REQ-CMB-020 | — | Manual | Alta | Vigente |
| REQ-CMB-022 | Racha: sumar | 05-combate-y-armas.md | `rachaUp()` L860–L861, `hitE()` L1525, `hitIw()` L1964 | Gherkin REQ-CMB-022 | P-CMB-06 | Automática | Alta | Vigente |
| REQ-CMB-023 | Racha: avisos | 05-combate-y-armas.md | `rachaUp()` L862–L863 | Gherkin REQ-CMB-023 | — | Automática | Alta | Vigente |
| REQ-CMB-024 | Racha: perder | 05-combate-y-armas.md | `rachaReset()` L865, `hurtP()` L1560, `sHurt()` L2079 | Gherkin REQ-CMB-024 | P-CMB-06 | Automática | Alta | Vigente |
| REQ-CMB-025 | Racha: reinicio por etapa | 05-combate-y-armas.md | `loadLevel()` L1475, `startSide()` L1942 | Gherkin REQ-CMB-025 | — | Automática | Alta | Vigente |
| REQ-CMB-021 | Aspecto del Tantar levantado | 05-combate-y-armas.md | `drawPlayerTop()` L3250 | Gherkin REQ-CMB-021 | — | Manual | Alta | Vigente |
| REQ-OBJ-001 | Chontaduro que cae de enemigos | 06-objetos-y-recursos.md | `killE()` L1546 | Gherkin REQ-OBJ-001 | P-OBJ-02 | Automática | Alta | Vigente |
| REQ-OBJ-002 | Recoger chontaduro | 06-objetos-y-recursos.md | `updTop()` L1826, `codex()` L876 | Gherkin REQ-OBJ-002 | P-OBJ-01 | Automática | Alta | Vigente |
| REQ-OBJ-003 | Chontaduro que se pierde | 06-objetos-y-recursos.md | `updTop()` L1827 | Gherkin REQ-OBJ-003 | — | Automática | Alta | Vigente |
| REQ-OBJ-004 | Aspecto del chontaduro | 06-objetos-y-recursos.md | `drawTop()` L3573 | Gherkin REQ-OBJ-004 | — | Manual | Alta | Vigente |
| REQ-OBJ-005 | Cosechar palmera de chonta | 06-objetos-y-recursos.md | `updTop()` L1756–L1758, `drawPalm()` L1264–L1269 | Gherkin REQ-OBJ-005 | P-OBJ-03 | Automática | Alta | Vigente |
| REQ-OBJ-006 | Comer chontaduro | 06-objetos-y-recursos.md | `eat()` L1595 | Gherkin REQ-OBJ-006 | P-OBJ-01 | Automática | Alta | Vigente |
| REQ-OBJ-007 | Contador de chontaduros en el HUD | 06-objetos-y-recursos.md | `hud()` L3733 | Gherkin REQ-OBJ-007 | — | Manual | Alta | Vigente |
| REQ-OBJ-008 | Pista de interacción | 06-objetos-y-recursos.md | `drawTop()` L3614–L3622 | Gherkin REQ-OBJ-008 | — | Ambas | Alta | Vigente |
| REQ-OBJ-009 | Cofre visible del Nivel 2 | 06-objetos-y-recursos.md | `initNew()` L1341, `drawTop()` L3577, `hud()` L3731 | Gherkin REQ-OBJ-009 | — | Automática | Alta | Vigente |
| REQ-OBJ-011 | Abrir el cofre | 06-objetos-y-recursos.md | `updTop()` L1749–L1751, `talkNpc()` L1660 | Gherkin REQ-OBJ-011 | P-OBJ-04 | Automática | Alta | Vigente |
| REQ-OBJ-018 | Signo de exclamación | 06-objetos-y-recursos.md | `drawTop()` L3577 | Gherkin REQ-OBJ-018 | — | Manual | Alta | Vigente |
| REQ-OBJ-019 | Garza: diálogo | 06-objetos-y-recursos.md | `talkNpc()` L1647–L1654 | Gherkin REQ-OBJ-019 | P-OBJ-05 | Automática | Alta | Vigente |
| REQ-OBJ-020 | Garza: darle un chontaduro | 06-objetos-y-recursos.md | `talkNpc()` L1649–L1650; Decisión de Luis 2026-12-11, OBS-19 | Gherkin REQ-OBJ-020 | P-OBJ-01 | Automática | Alta | Vigente |
| REQ-OBJ-021 | Garza: otras respuestas | 06-objetos-y-recursos.md | `talkNpc()` L1651–L1652 | Gherkin REQ-OBJ-021 | — | Automática | Alta | Vigente |
| REQ-OBJ-022 | Altar: diálogo | 06-objetos-y-recursos.md | `talkNpc()` L1655–L1659 | Gherkin REQ-OBJ-022 | P-OBJ-05 | Automática | Alta | Vigente |
| REQ-OBJ-023 | Altar: respuestas | 06-objetos-y-recursos.md | `talkNpc()` L1656–L1658 | Gherkin REQ-OBJ-023 | — | Automática | Alta | Vigente |
| REQ-AVE-001 | Plumas de cada nivel | 07-aves-y-yapankam.md | `genNew()` L1297, `loadLevel()` L1480–L1481, `STAGES` L74–L88 | Gherkin REQ-AVE-001 | P-AVE-01 | Automática | Alta | Vigente |
| REQ-AVE-002 | Aspecto de la pluma | 07-aves-y-yapankam.md | `drawTop()` L3572, `featherIco()` L686–L690 | Gherkin REQ-AVE-002 | — | Manual | Alta | Vigente |
| REQ-AVE-003 | Soplar la pluma | 07-aves-y-yapankam.md | `updTop()` L1735–L1767 | Gherkin REQ-AVE-003 | P-AVE-02 | Automática | Alta | Vigente |
| REQ-AVE-004 | Progreso visible y pérdida al soltar | 07-aves-y-yapankam.md | `drawTop()` L3572, `updTop()` L1768 | Gherkin REQ-AVE-004 | P-AVE-02 | Automática | Alta | Vigente |
| REQ-AVE-005 | Revivir un ave | 07-aves-y-yapankam.md | `revive()` L1628–L1635 | Gherkin REQ-AVE-005 | P-AVE-03 | Ambas | Alta | Vigente |
| REQ-AVE-006 | Mensaje al revivir | 07-aves-y-yapankam.md | `revive()` L1636–L1640 | Gherkin REQ-AVE-006 | — | Automática | Alta | Vigente |
| REQ-AVE-007 | Bono de la ronda de recortes | 07-aves-y-yapankam.md | `CUTF` L110–L111, `revive()` L1631 | Gherkin REQ-AVE-007 | — | Automática | Alta | Vigente |
| REQ-AVE-008 | Se abre la salida | 07-aves-y-yapankam.md | `revive()` L1641 (`sayQ()` L844) | Gherkin REQ-AVE-008 | P-AVE-04 | Automática | Alta | Vigente |
| REQ-AVE-009 | Canto de cada especie | 07-aves-y-yapankam.md | `chirp()` L750–L763 | Gherkin REQ-AVE-009 | — | Manual | Alta | Vigente |
| REQ-AVE-010 | Amuleto de Yápankam | 07-aves-y-yapankam.md | `amuFinish()` L944–L956, `endCine()` L980 | Gherkin REQ-AVE-010 | P-AVE-05 | Automática | Alta | Vigente |
| REQ-AVE-011 | Llamar a Yápankam sin amuleto o sin llamadas | 07-aves-y-yapankam.md | `callDove()` L1610–L1611 | Gherkin REQ-AVE-011 | P-AVE-05 | Automática | Alta | Vigente |
| REQ-AVE-012 | Ayuda de Yápankam en la vista desde arriba | 07-aves-y-yapankam.md | `callDove()` L1612–L1622 | Gherkin REQ-AVE-012 | P-AVE-06 | Automática | Alta | Vigente |
| REQ-AVE-013 | Mensaje tras la ayuda | 07-aves-y-yapankam.md | `callDove()` L1626 | Gherkin REQ-AVE-013 | — | Automática | Alta | Vigente |
| REQ-AVE-014 | Revelación de 12 s | 07-aves-y-yapankam.md | `callDove()` L1613, `drawTop()` L3628–L3636 | Gherkin REQ-AVE-014 | — | Manual | Alta | Vigente |
| REQ-AVE-015 | Camino abierto por Yápankam | 07-aves-y-yapankam.md | `shortcut()` L1598–L1608, `callDove()` L1624; decisión de Luis 2026-12-06 (OBS-13, OBS-18) | Gherkin REQ-AVE-015 | P-AVE-06, P-AVE-07 | Automática | Alta | Vigente |
| REQ-AVE-016 | Ranura V del HUD | 07-aves-y-yapankam.md | `hud()` L3719–L3720 | Gherkin REQ-AVE-016 | — | Automática | Alta | Vigente |
| REQ-AVE-017 | Contador de aves | 07-aves-y-yapankam.md | `birdCount()` L853 | Gherkin REQ-AVE-017 | P-ALC-02 | Automática | Alta | Vigente |
| REQ-AVE-018 | Pantalla "Mis aves" | 07-aves-y-yapankam.md | `drawOverlays()` L4136–L4153 | Gherkin REQ-AVE-018 | — | Ambas | Alta | Vigente |
| REQ-AVE-019 | Navegar "Mis aves" | 07-aves-y-yapankam.md | `updOverlay()` L4180–L4183, `drawOverlays()` L4149–L4153 | Gherkin REQ-AVE-019 | — | Automática | Alta | Vigente |
| REQ-AVE-020 | Códices de la paloma y las aves al entrar a un nivel | 07-aves-y-yapankam.md | `loadLevel()` L1514, `codex()` L876 | Gherkin REQ-AVE-020 | — | Automática | Alta | Vigente |
| REQ-AVE-021 | El ermitaño da el dash al revivir | 07-aves-y-yapankam.md | `revive()` L1638 | Gherkin REQ-AVE-021 | P-AVE-08 | Automática | Alta | Vigente |
| REQ-AVE-022 | El carpintero da velocidad de ataque al revivir | 07-aves-y-yapankam.md | `revive()` L1638 | Gherkin REQ-AVE-022 | P-AVE-08 | Automática | Alta | Vigente |
| REQ-AVE-023 | Entrega de dones al terminar la etapa | 07-aves-y-yapankam.md | `completeStage()` L920, `grant()` L873 | Gherkin REQ-AVE-023 | P-AVE-08 | Automática | Alta | Vigente |
| REQ-AVE-024 | Don del guacamayo: escudo de plumas | 07-aves-y-yapankam.md | `shieldHit()` L1549–L1553, `shieldRegen()` L1554, `loadLevel()` L1478, `startSide()` L1943 | Gherkin REQ-AVE-024 | — | Automática | Alta | Vigente |
| REQ-AVE-025 | Don del mirlo: defensa | 07-aves-y-yapankam.md | `hurtP()` L1560, `sHurt()` L2079 | Gherkin REQ-AVE-025 | — | Automática | Alta | Vigente |
| REQ-AVE-026 | Dones del vencejo y del hoacín: velocidad | 07-aves-y-yapankam.md | `spdM()` L872 | Gherkin REQ-AVE-026 | — | Automática | Alta | Vigente |
| REQ-AVE-027 | Don del tucán: ataque | 07-aves-y-yapankam.md | `grant()` L873 | Gherkin REQ-AVE-027 | — | Automática | Alta | Vigente |
| REQ-AVE-028 | Don del halcón: ave cazadora | 07-aves-y-yapankam.md | `rebuildFols()` L1519, `updTop()` L1818–L1823 | Gherkin REQ-AVE-028 | — | Automática | Alta | Vigente |
| REQ-AVE-029 | Don de la eufonia: frutos que curan | 07-aves-y-yapankam.md | `updTop()` L1814–L1817 | Gherkin REQ-AVE-029 | — | Automática | Alta | Vigente |
| REQ-AVE-030 | Don del hoacín: olor que frena | 07-aves-y-yapankam.md | `updEnt()` L1933 | Gherkin REQ-AVE-030 | — | Automática | Alta | Vigente |
| REQ-ENE-001 | Estadísticas base | 08-enemigos.md | `mkEnt()` L1271–L1278, `killE()` L1542 | Gherkin REQ-ENE-001 | P-ENE-01 | Automática | Alta | Vigente |
| REQ-ENE-002 | Enemigos debilitados en el tutorial | 08-enemigos.md | `mkEnt()` L1276–L1278 | Gherkin REQ-ENE-002 | — | Automática | Alta | Vigente |
| REQ-ENE-003 | Sombra | 08-enemigos.md | `updEnt()` L1884 | Gherkin REQ-ENE-003 | — | Automática | Alta | Vigente |
| REQ-ENE-004 | Murciélago: acercarse ondulando | 08-enemigos.md | `updEnt()` L1889 | Gherkin REQ-ENE-004 | — | Ambas | Alta | Vigente |
| REQ-ENE-005 | Murciélago: picada | 08-enemigos.md | `updEnt()` L1887–L1889, `drawEnt()` L3223 | Gherkin REQ-ENE-005 | — | Automática | Alta | Vigente |
| REQ-ENE-006 | Espinero: disparo | 08-enemigos.md | `updEnt()` L1890–L1892, `drawEnt()` L3224 | Gherkin REQ-ENE-006 | — | Automática | Alta | Vigente |
| REQ-ENE-010 | Movimiento por el mapa | 08-enemigos.md | `updEnt()` L1934–L1935, `moveE()` L1024, `fallTile()` L1023 | Gherkin REQ-ENE-010 | — | Automática | Alta | Vigente |
| REQ-ENE-011 | Daño por contacto | 08-enemigos.md | `updEnt()` L1881–L1937 | Gherkin REQ-ENE-011 | P-ENE-03 | Automática | Alta | Vigente |
| REQ-ENE-014 | Muerte de un enemigo | 08-enemigos.md | `killE()` L1539–L1545 | Gherkin REQ-ENE-014 | — | Automática | Alta | Vigente |
| REQ-ENE-015 | Dibujo de la sombra | 08-enemigos.md | `drawEnt()` L3222 | Gherkin REQ-ENE-015 | — | Manual | Alta | Vigente |
| REQ-ENE-016 | Dibujo del murciélago y del espinero | 08-enemigos.md | `drawEnt()` L3223–L3224 | Gherkin REQ-ENE-016 | — | Manual | Alta | Vigente |
| REQ-ENE-017 | Sombra, destello y aturdido | 08-enemigos.md | `drawEnt()` L3220–L3230, `hitE()` L1527 | Gherkin REQ-ENE-017 | — | Manual | Alta | Vigente |
| REQ-ENE-018 | Guardián: perseguir y cargar | 08-enemigos.md | `updEnt()` L1894–L1899 | Gherkin REQ-ENE-018 | — | Automática | Alta | Vigente |
| REQ-ENE-019 | Guardián: punto débil | 08-enemigos.md | `hitE()` L1526, `drawEnt()` L3225 | Gherkin REQ-ENE-019 | — | Automática | Alta | Vigente |
| REQ-ENE-020 | Dibujo del guardián | 08-enemigos.md | `drawEnt()` L3225–L3227 | Gherkin REQ-ENE-020 | — | Manual | Alta | Vigente |
| REQ-ENE-021 | Enemigos de la Amazonía Alta | 08-enemigos.md | `mkEnt()` L1275–L1278, `updEnt()` L1891 | Gherkin REQ-ENE-021 | — | Automática | Alta | Vigente |
| REQ-ENE-022 | Enemigos élite | 08-enemigos.md | `mkEnt()` L1275, `killE()` L1543, `drawEnt()` L3221 | Gherkin REQ-ENE-022 | — | Ambas | Alta | Vigente |
| REQ-UI-001 | Marco de los cuadros | 09-ui-hud-y-textos.md | `frameBox()` L697–L705 | Gherkin REQ-UI-001 | — | Manual | Alta | Vigente |
| REQ-UI-002 | Botón Menú y reloj | 09-ui-hud-y-textos.md | `hud()` L3703–L3704, `fmt` L511, `update()` L4244 | Gherkin REQ-UI-002 | — | Automática | Alta | Vigente |
| REQ-UI-003 | Panel inferior: arma | 09-ui-hud-y-textos.md | `hud()` L3707–L3708, `wIcon()` L706–L709 | Gherkin REQ-UI-003 | — | Manual | Alta | Vigente |
| REQ-UI-004 | Barra de vida | 09-ui-hud-y-textos.md | `hud()` L3709 | Gherkin REQ-UI-004 | — | Automática | Alta | Vigente |
| REQ-UI-005 | Dardos en el panel | 09-ui-hud-y-textos.md | `hud()` L3710–L3713 | Gherkin REQ-UI-005 | — | Automática | Alta | Vigente |
| REQ-UI-006 | Barra de experiencia | 09-ui-hud-y-textos.md | `hud()` L3715 | Gherkin REQ-UI-006 | — | Automática | Alta | Vigente |
| REQ-UI-007 | Ranuras de habilidades | 09-ui-hud-y-textos.md | `slot()` L3682–L3687, `hud()` L3716–L3721 | Gherkin REQ-UI-007 | — | Manual | Alta | Vigente |
| REQ-UI-008 | Minimapa | 09-ui-hud-y-textos.md | `hud()` L3724–L3732 | Gherkin REQ-UI-008 | — | Ambas | Alta | Vigente |
| REQ-UI-009 | Cartel superior del nivel | 09-ui-hud-y-textos.md | `nlLabel()` L1405–L1412, `hud()` L3734–L3735 | Gherkin REQ-UI-009 | — | Automática | Alta | Vigente |
| REQ-UI-010 | Mensajes de aviso | 09-ui-hud-y-textos.md | `say()` L841, `hud()` L3743–L3746 | Gherkin REQ-UI-010 | P-UI-01 | Ambas | Alta | Vigente |
| REQ-UI-011 | Cartel grande de región | 09-ui-hud-y-textos.md | `hud()` L3745 | Gherkin REQ-UI-011 | — | Manual | Alta | Vigente |
| REQ-UI-012 | Flecha guía | 09-ui-hud-y-textos.md | `drawTop()` L3623–L3626, `edgeP()` L3255 | Gherkin REQ-UI-012 | — | Ambas | Alta | Vigente |
| REQ-UI-013 | Textos flotantes | 09-ui-hud-y-textos.md | `flo()` L875, `update()` L4216, `drawTop()` L3610 | Gherkin REQ-UI-013 | — | Manual | Alta | Vigente |
| REQ-UI-014 | Retratos | 09-ui-hud-y-textos.md | `portrait()` L3782–L3798, `portraitCorteza()` L3756–L3781; Decisión de Luis 2026-12-11, OBS-21 y PEND-14 | Gherkin REQ-UI-014 | — | Manual | Alta | Vigente |
| REQ-UI-015 | Capa de códice | 09-ui-hud-y-textos.md | `drawOverlays()` L4121–L4126, `updOverlay()` L4160; `CODEX` L373–L384, `CODEXT` L436–L441; Decisión de Luis 2026-12-11, OBS-20, OBS-23 y PEND-13 | Gherkin REQ-UI-015 | — | Ambas | Alta | Vigente |
| REQ-UI-016 | Pie del códice sin texto inventado | 09-ui-hud-y-textos.md | `drawOverlays()` L4126; decisión de Luis 2026-12-06 (OBS-02); decisión de Luis 2026-12-11 (PEND-07) | Gherkin REQ-UI-016 | P-UI-04 | Automática | Alta | Vigente |
| REQ-UI-017 | Cola de códices | 09-ui-hud-y-textos.md | `codex()` L876, `startStage()` L909 | Gherkin REQ-UI-017 | P-UI-02 | Automática | Alta | Vigente |
| REQ-UI-018 | Orden de capas en cada cuadro | 09-ui-hud-y-textos.md | `update()` L4242–L4250 | Gherkin REQ-UI-018 | — | Automática | Alta | Vigente |
| REQ-UI-019 | Pantalla de pausa | 09-ui-hud-y-textos.md | `drawOverlays()` L4130–L4135, `drawHelp()` L3915–L3929, `helpRows()` L3895–L3903, `HELP` L443–L470, `HELPT` L471–L494 | Gherkin REQ-UI-019 | — | Ambas | Alta | Vigente |
| REQ-UI-020 | Navegar la pausa | 09-ui-hud-y-textos.md | `updOverlay()` L4165–L4168 | Gherkin REQ-UI-020 | — | Automática | Alta | Vigente |
| REQ-UI-021 | Acciones de la pausa | 09-ui-hud-y-textos.md | `updOverlay()` L4169–L4179 | Gherkin REQ-UI-021 | — | Automática | Alta | Vigente |
| REQ-UI-022 | Pantalla de derrota | 09-ui-hud-y-textos.md | `drawOverlays()` L4154–L4155 | Gherkin REQ-UI-022 | — | Ambas | Alta | Vigente |
| REQ-UI-023 | Pie del códice con texto inventado | 09-ui-hud-y-textos.md | decisión de Luis 2026-12-06 (OBS-02); `drawOverlays()` L4126; decisión de Luis 2026-12-11 (PEND-07) | Gherkin REQ-UI-023 | P-UI-04 | Automática | Alta | Vigente |
| REQ-UI-024 | Indicador de racha | 09-ui-hud-y-textos.md | `rachaHud()` L866–L870, `hud()` L3703–L3705 | Gherkin REQ-UI-024 | — | Ambas | Alta | Vigente |
| REQ-UI-025 | Caja de diálogo del juego | 09-ui-hud-y-textos.md | `dlgBox()` L3830–L3844, `WHO` L399–L402 | Gherkin REQ-UI-025 | — | Manual | Alta | Vigente |
| REQ-UI-026 | Leer un diálogo del juego | 09-ui-hud-y-textos.md | `updDlg()` L3849–L3868 | Gherkin REQ-UI-026 | — | Automática | Alta | Vigente |
| REQ-UI-027 | Opciones de un diálogo | 09-ui-hud-y-textos.md | `dlgBox()` L3841, `updDlg()` L3856–L3862 | Gherkin REQ-UI-027 | — | Automática | Alta | Vigente |
| REQ-UI-028 | Diálogo automático | 09-ui-hud-y-textos.md | `updDlg()` L3863 | Gherkin REQ-UI-028 | — | Automática | Alta | Vigente |
| REQ-UI-029 | Ayuda del primer diálogo | 09-ui-hud-y-textos.md | `dlgBox()` L3842, `updDlg()` L3867 | Gherkin REQ-UI-029 | — | Automática | Alta | Vigente |
| REQ-FLU-001 | Pantalla de título | 10-flujo-menus-y-cinematicas.md | `drawTitle()` L3871–L3884, `scenery()` L2117–L2132 | Gherkin REQ-FLU-001 | — | Ambas | Alta | Vigente |
| REQ-FLU-002 | Navegar el título | 10-flujo-menus-y-cinematicas.md | `update()` L4218–L4224 | Gherkin REQ-FLU-002 | — | Automática | Alta | Vigente |
| REQ-FLU-003 | Elegir sección (solo depuración) | 10-flujo-menus-y-cinematicas.md | `drawSelect()` L3885–L3890, `update()` L4227–L4233 | Gherkin REQ-FLU-003 | P-FLU-01 | Automática | Alta | Vigente |
| REQ-FLU-004 | Progreso simulado | 10-flujo-menus-y-cinematicas.md | `preset()` L891–L904 | Gherkin REQ-FLU-004 | P-FLU-01 | Automática | Alta | Vigente |
| REQ-FLU-005 | Página de controles | 10-flujo-menus-y-cinematicas.md | `drawInfo()` L3930–L3939, `helpRows()` L3899, `INFO[0]` L3892, `INFOT` L442 | Gherkin REQ-FLU-005 | — | Ambas | Alta | Vigente |
| REQ-FLU-006 | Página Leyenda e invención | 10-flujo-menus-y-cinematicas.md | `drawInfo()` L3935–L3939, `INFO[1]` L3893 | Gherkin REQ-FLU-006 | — | Automática | Alta | Vigente |
| REQ-FLU-007 | Volver de las páginas de información | 10-flujo-menus-y-cinematicas.md | `update()` L4234 (`TITLE_IDS.indexOf(infoPage ? 3 : 2)`) | Gherkin REQ-FLU-007 | — | Automática | Alta | Vigente |
| REQ-FLU-008 | Punto de guardado por etapa | 10-flujo-menus-y-cinematicas.md | `goStage()` L907, `restartStage()` L916 | Gherkin REQ-FLU-008 | P-FLU-02 | Automática | Alta | Vigente |
| REQ-FLU-009 | Inicio limpio de etapa | 10-flujo-menus-y-cinematicas.md | `startStage()` L908–L915 (sin `pendLv = 0`; `sayQs.length = 0` L909), `updCamp()` L4097–L4100, `update()` L4246; decisión de Luis 2026-12-06 (OBS-15); decisión de Luis 2026-12-11 (PEND-11) | Gherkin REQ-FLU-009 | P-FLU-04 | Automática | Alta | Vigente |
| REQ-FLU-010 | Líneas de las cinemáticas | 10-flujo-menus-y-cinematicas.md | `CINE` L405–L430; decisión de Luis 2026-12-06 (OBS-01) | Gherkin REQ-FLU-010 | — | Ambas | Alta | Vigente |
| REQ-FLU-011 | Avanzar en las cinemáticas | 10-flujo-menus-y-cinematicas.md | `updCine()` L4047, L4071–L4076 | Gherkin REQ-FLU-011 | — | Automática | Alta | Vigente |
| REQ-FLU-012 | Retroceder en las cinemáticas | 10-flujo-menus-y-cinematicas.md | `updCine()` L4049–L4052 | Gherkin REQ-FLU-012 | — | Automática | Alta | Vigente |
| REQ-FLU-013 | Saltar una cinemática | 10-flujo-menus-y-cinematicas.md | `updCine()` L4042, `endCine()` L977–L982 | Gherkin REQ-FLU-013 | — | Automática | Alta | Vigente |
| REQ-FLU-014 | Carteles | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3995, `updCine()` L4045 | Gherkin REQ-FLU-014 | — | Ambas | Alta | Vigente |
| REQ-FLU-015 | Entrada de cada toma | 10-flujo-menus-y-cinematicas.md | `drawCine()` L4038 | Gherkin REQ-FLU-015 | — | Manual | Alta | Vigente |
| REQ-FLU-016 | Canto de Yápankam al hablar | 10-flujo-menus-y-cinematicas.md | `updCine()` L4048 | Gherkin REQ-FLU-016 | — | Manual | Alta | Vigente |
| REQ-FLU-017 | Caja de diálogo de cinemática | 10-flujo-menus-y-cinematicas.md | `dlgBoxCine()` L3800–L3825 | Gherkin REQ-FLU-017 | — | Manual | Alta | Vigente |
| REQ-FLU-018 | Ayudas en cinemáticas | 10-flujo-menus-y-cinematicas.md | `drawCine()` L4037, `dlgBoxCine()` L3826–L3828 | Gherkin REQ-FLU-018 | — | Ambas | Alta | Vigente |
| REQ-FLU-019 | Etiquetas ANTES y AHORA | 10-flujo-menus-y-cinematicas.md | `drawCine()` L4015 | Gherkin REQ-FLU-019 | — | Manual | Alta | Vigente |
| REQ-FLU-020 | Escenario y personajes de las cinemáticas | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3996–L4014, `sceneryCine()` L3960–L3991, `jeaInCine()` L3949–L3959, `doveBig()` L653–L660, `drawIwia16()` L2165, `IW16_ST` L2149, `IW16_FR` L2155, `IP` L2205, `portraitIwia16()` L2173 | Gherkin REQ-FLU-020 | — | Manual | Alta | Vigente |
| REQ-FLU-021 | Animación del amuleto | 10-flujo-menus-y-cinematicas.md | `updCine()` L4055–L4070, `amuFinish()` L944–L956, `amuArcPt()` L971–L976, `drawAmulet()`/`drawPendant()` L565–L593, `drawCine()` L4017–L4036 | Gherkin REQ-FLU-021 | — | Ambas | Alta | Vigente |
| REQ-FLU-022 | Confirmar durante el vuelo del amuleto | 10-flujo-menus-y-cinematicas.md | `updCine()` L4073 | Gherkin REQ-FLU-022 | — | Automática | Alta | Vigente |
| REQ-FLU-023 | Retroceder alrededor del amuleto | 10-flujo-menus-y-cinematicas.md | `syncAmuCine()` L957–L961 | Gherkin REQ-FLU-023 | — | Automática | Alta | Vigente |
| REQ-FLU-024 | Collar de la paloma | 10-flujo-menus-y-cinematicas.md | `doveCollarVis()` L640–L647, `doveFrm()` L648–L651, `DPAL`/`DPALB` L58, L638 | Gherkin REQ-FLU-024 | — | Ambas | Alta | Vigente |
| REQ-FLU-025 | Título del build de release | 10-flujo-menus-y-cinematicas.md | decisión de Luis 2026-12-06 (PEND-03); `drawTitle()` L3871–L3884; decisión de Luis 2026-12-11 (PEND-06) | Gherkin REQ-FLU-025 | P-FLU-05 | Ambas | Alta | Vigente |
| REQ-FLU-026 | Escenario de Reflexión, Encuentro y Final | 10-flujo-menus-y-cinematicas.md | `drawCine()` L3993–L4010, `iwV16()` L2157 | Gherkin REQ-FLU-026 | — | Manual | Alta | Vigente |
| REQ-FLU-027 | Del Final a los créditos | 10-flujo-menus-y-cinematicas.md | `endCine()` L978–L979 | Gherkin REQ-FLU-027 | — | Automática | Alta | Vigente |
| REQ-FLU-028 | Pantalla de créditos | 10-flujo-menus-y-cinematicas.md | `drawCredits()` L4112–L4118, `CREDITS` L495 | Gherkin REQ-FLU-028 | — | Ambas | Alta | Vigente |
| REQ-FLU-029 | Salir de los créditos | 10-flujo-menus-y-cinematicas.md | `update()` L4235 | Gherkin REQ-FLU-029 | — | Automática | Alta | Vigente |
| REQ-FLU-030 | Avance entre etapas | 10-flujo-menus-y-cinematicas.md | `completeStage()` L917–L929 | Gherkin REQ-FLU-030 | P-FLU-01 | Automática | Alta | Vigente |
| REQ-TUT-001 | Mapa del tutorial | 11-tutorial.md | `genMap()` L991–L1021, `LCF.tut` L90 | Gherkin REQ-TUT-001 | — | Ambas | Alta | Vigente |
| REQ-TUT-002 | Inicio del tutorial | 11-tutorial.md | `loadLevel()` L1504 | Gherkin REQ-TUT-002 | — | Automática | Alta | Vigente |
| REQ-TUT-003 | Panel del paso | 11-tutorial.md | `hud()` L3736 | Gherkin REQ-TUT-003 | — | Ambas | Alta | Vigente |
| REQ-TUT-004 | Avance de pasos | 11-tutorial.md | `updTut()` L1695–L1705, `TUT_MIN`/`TUT_MAX` L1666 | Gherkin REQ-TUT-004 | P-TUT-01 | Automática | Alta | Vigente |
| REQ-TUT-005 | Paso completado | 11-tutorial.md | `tutDone()` L1689, `updTut()` L1694 | Gherkin REQ-TUT-005 | — | Automática | Alta | Vigente |
| REQ-TUT-006 | Paso 2: sombra de práctica | 11-tutorial.md | `tutGo()` L1670–L1671, `tutAh()` L1690 | Gherkin REQ-TUT-006 | — | Automática | Alta | Vigente |
| REQ-TUT-007 | Paso 3: cambiar al Nanki | 11-tutorial.md | `tutGo()` L1672, `updTut()` L1700–L1701 | Gherkin REQ-TUT-007 | — | Automática | Alta | Vigente |
| REQ-TUT-008 | Paso 4: espinero de práctica | 11-tutorial.md | `tutGo()` L1673 | Gherkin REQ-TUT-008 | — | Automática | Alta | Vigente |
| REQ-TUT-009 | Paso 5: pluma del perico | 11-tutorial.md | `tutGo()` L1674, `updTut()` L1703 | Gherkin REQ-TUT-009 | — | Automática | Alta | Vigente |
| REQ-TUT-010 | Paso 6: chontaduro | 11-tutorial.md | `tutGo()` L1675–L1686 | Gherkin REQ-TUT-010 | — | Automática | Alta | Vigente |
| REQ-TUT-011 | Paso 7: hablar con la paloma | 11-tutorial.md | `tutGo()` L1687, `talkNpc()` L1663, `updTut()` L1705 | Gherkin REQ-TUT-011 | — | Automática | Alta | Vigente |
| REQ-TUT-012 | Paloma guía | 11-tutorial.md | `updTut()` L1706–L1708, `drawTop()` L3581 | Gherkin REQ-TUT-012 | — | Manual | Alta | Vigente |
| REQ-TUT-013 | Saltar el tutorial | 11-tutorial.md | `updTop()` L1830, `tutSkip()` L1691 | Gherkin REQ-TUT-013 | — | Automática | Alta | Vigente |
| REQ-TUT-014 | Fin del tutorial | 11-tutorial.md | `completeStage()` L919, L928 | Gherkin REQ-TUT-014 | — | Automática | Alta | Vigente |
| REQ-TUT-015 | Sin chontaduros de enemigos en el tutorial | 11-tutorial.md | `killE()` L1546 | Gherkin REQ-TUT-015 | — | Automática | Alta | Vigente |
| REQ-TUT-016 | Paso 6: comer el chontaduro | 11-tutorial.md | decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1704, `eat()` L1595 (`tutAte`), `tutGo()` L1676, `TUT` L432, `TUTT` L434; decisión de Luis 2026-12-11 (PEND-10, OBS-31) | Gherkin REQ-TUT-016 | P-TUT-04 | Automática | Alta | Vigente |
| REQ-TUT-017 | Paso 6: tiempo máximo sin comer | 11-tutorial.md | decisión de Luis 2026-12-06 (OBS-07); `updTut()` L1704, `startStage()` L911; decisión de Luis 2026-12-11 (PEND-10) | Gherkin REQ-TUT-017 | P-TUT-04 | Automática | Alta | Vigente |
| REQ-RIO-016 | Entrada al Nivel 1 | 12-nivel-4-1-rio-crecido.md | `loadLevel()` L1509–L1513, `NL.b1.intro/tk` L143 | Gherkin REQ-RIO-016 | — | Automática | Alta | Vigente |
| REQ-RIO-019 | Agua en movimiento | 12-nivel-4-1-rio-crecido.md | `drawTop()` L3429 | Gherkin REQ-RIO-019 | — | Manual | Media | Vigente |
| REQ-RIO-020 | Mapa del Nivel 1 | 12-nivel-4-1-rio-crecido.md | `NL.b1.map` L124–L139, `genNew()` L1292 | Gherkin REQ-RIO-020 | P-RIO-06 | Automática | Alta | Vigente |
| REQ-RIO-021 | Enemigos que ya esperan en el Nivel 1 | 12-nivel-4-1-rio-crecido.md | `NL.b1.g` L141 | Gherkin REQ-RIO-021 | P-RIO-06 | Automática | Alta | Vigente |
| REQ-RIO-022 | Sala cerrada del Nivel 1 | 12-nivel-4-1-rio-crecido.md | `NL.b1.a` L142 | Gherkin REQ-RIO-022 | — | Automática | Alta | Vigente |
| REQ-RIO-023 | Salida del Nivel 1 | 12-nivel-4-1-rio-crecido.md | `updNew()` L1443, REQ-AVE-007 | Gherkin REQ-RIO-023 | — | Automática | Alta | Vigente |
| REQ-NIV-001 | Mapas de texto | 12a-reglas-comunes-de-niveles.md | `genNew()` L1292–L1303, `NLT` L1286, `LCF` L99–L107 | Gherkin REQ-NIV-001 | P-NIV-01 | Automática | Alta | Vigente |
| REQ-NIV-002 | Total de enemigos por nivel | 12a-reglas-comunes-de-niveles.md | `cantidad_enemigos` L16, `initNew()` L1321–L1327, `nlSplit()` L1315–L1319 | Gherkin REQ-NIV-002 | P-NIV-02 | Automática | Alta | Vigente |
| REQ-NIV-003 | Grupos que ya esperan | 12a-reglas-comunes-de-niveles.md | `initNew()` L1328–L1330, `nlFree()` L1304–L1314 | Gherkin REQ-NIV-003 | — | Automática | Alta | Vigente |
| REQ-NIV-004 | Registro del reparto | 12a-reglas-comunes-de-niveles.md | `initNew()` L1330–L1344; Decisión de Luis 2026-12-11, PEND-12 | Gherkin REQ-NIV-004 | — | Automática | Baja | Vigente |
| REQ-NIV-005 | Emboscada: cierre | 12a-reglas-comunes-de-niveles.md | `updNew()` L1420–L1424, `closeAmb()` L1348–L1353 | Gherkin REQ-NIV-005 | P-NIV-03 | Automática | Alta | Vigente |
| REQ-NIV-006 | Emboscada: aparición de una oleada | 12a-reglas-comunes-de-niveles.md | `spawnWave()` L1354–L1358, `updNew()` L1426–L1427 | Gherkin REQ-NIV-006 | — | Automática | Alta | Vigente |
| REQ-NIV-007 | Emboscada: siguiente oleada | 12a-reglas-comunes-de-niveles.md | `updNew()` L1429–L1430 | Gherkin REQ-NIV-007 | — | Automática | Alta | Vigente |
| REQ-NIV-008 | Emboscada superada | 12a-reglas-comunes-de-niveles.md | `openAmb()` L1359–L1370; Decisión de Luis 2026-12-11, OBS-28 | Gherkin REQ-NIV-008 | P-NIV-03 | Automática | Alta | Vigente |
| REQ-NIV-009 | Subregión ya poblada | 12a-reglas-comunes-de-niveles.md | `updNew()` L1422–L1423, `zoneOf()` L1291 | Gherkin REQ-NIV-009 | — | Automática | Alta | Vigente |
| REQ-NIV-010 | Derrumbe: tierra que cae | 12a-reglas-comunes-de-niveles.md | `updSlide()` L1375–L1395, `pushOut()` L1371–L1374, `drawNewT()` L1472–L1476 | Gherkin REQ-NIV-010 | — | Automática | Alta | Vigente |
| REQ-NIV-011 | Caer al agua | 12a-reglas-comunes-de-niveles.md | `updNew()` L1415–L1416, `fallP()` L3260–L3266 | Gherkin REQ-NIV-011 | P-NIV-04 | Automática | Alta | Vigente |
| REQ-NIV-012 | Salida cuando lo último es la emboscada | 12a-reglas-comunes-de-niveles.md | `updNew()` L1443; Decisión de Luis 2026-12-11, OBS-28 | Gherkin REQ-NIV-012 | P-NIV-05 | Automática | Alta | Vigente |
| REQ-NIV-013 | Espinas del suelo | 12a-reglas-comunes-de-niveles.md | `updNew()` L1417 | Gherkin REQ-NIV-013 | — | Automática | Alta | Vigente |
| REQ-NIV-014 | Entrada a un nivel | 12a-reglas-comunes-de-niveles.md | `loadLevel()` L1509–L1513, `say()` L841, `sayQ()` L844, cola en `update()` L4213 | Gherkin REQ-NIV-014 | — | Automática | Alta | Vigente |
| REQ-NIV-015 | Oscuridad por nivel | 12a-reglas-comunes-de-niveles.md | `drawTop()` L3601–L3607, `LCF` L102–L106 | Gherkin REQ-NIV-015 | — | Manual | Alta | Vigente |
| REQ-NIV-016 | Dibujo de las casillas | 12a-reglas-comunes-de-niveles.md | `paintT()` L1221–L1254, `GRASS` L1126 | Gherkin REQ-NIV-016 | — | Manual | Alta | Vigente |
| REQ-NIV-017 | Dibujo de la salida | 12a-reglas-comunes-de-niveles.md | `drawTop()` L3564, `updTop()` L1832; Decisión de Luis 2026-12-11, OBS-27 | Gherkin REQ-NIV-017 | — | Ambas | Alta | Vigente |
| REQ-NIV-018 | Consejo del dash | 12a-reglas-comunes-de-niveles.md | `loadLevel()` L1514 | Gherkin REQ-NIV-018 | — | Automática | Alta | Vigente |
| REQ-NIV-019 | Hojas que caen en la Amazonía Baja | 12a-reglas-comunes-de-niveles.md | `drawAmb()` L3547 | Gherkin REQ-NIV-019 | — | Manual | Media | Vigente |
| REQ-DSH-001 | Mapa del Nivel 2 | 12b-nivel-2.md | `NL.b2.map` L147–L178, `genNew()` L1292, `initNew()` L1340 | Gherkin REQ-DSH-001 | P-DSH-01 | Automática | Alta | Vigente |
| REQ-DSH-002 | Enemigos que ya esperan en el Nivel 2 | 12b-nivel-2.md | `NL.b2.g` L180 | Gherkin REQ-DSH-002 | P-DSH-01 | Automática | Alta | Vigente |
| REQ-DSH-003 | Emboscada de abajo | 12b-nivel-2.md | `NL.b2.a` L181 | Gherkin REQ-DSH-003 | — | Automática | Alta | Vigente |
| REQ-DSH-004 | Pistas de dash | 12b-nivel-2.md | `NL.b2.hint` L183, `drawNewG()` L1445–L1452 | Gherkin REQ-DSH-004 | — | Manual | Alta | Vigente |
| REQ-DSH-005 | Entrada al Nivel 2 | 12b-nivel-2.md | `loadLevel()` L1511–L1514, `NL.b2` L182; Decisión de Luis 2026-12-11, OBS-23 y PEND-13 | Gherkin REQ-DSH-005 | — | Automática | Alta | Vigente |
| REQ-DSH-006 | Salida del Nivel 2 | 12b-nivel-2.md | `updNew()` L1443 | Gherkin REQ-DSH-006 | — | Automática | Alta | Vigente |
| REQ-EMB-001 | Mapa del Nivel 3 | 12c-nivel-3.md | `NL.b3.map` L187–L210, `genNew()` L1292 | Gherkin REQ-EMB-001 | P-EMB-01 | Automática | Alta | Vigente |
| REQ-EMB-002 | Gran emboscada | 12c-nivel-3.md | `NL.b3.a` L213 | Gherkin REQ-EMB-002 | P-EMB-01 | Automática | Alta | Vigente |
| REQ-EMB-003 | Entrada al Nivel 3 | 12c-nivel-3.md | `loadLevel()` L1511–L1513, `NL.b3` L214 | Gherkin REQ-EMB-003 | — | Automática | Alta | Vigente |
| REQ-EMB-004 | Salida del Nivel 3 | 12c-nivel-3.md | `updNew()` L1443 | Gherkin REQ-EMB-004 | — | Automática | Alta | Vigente |
| REQ-MJF-001 | Mapa del mini jefe | 12d-mini-jefe-emboscado-de-corteza.md | `NL.mini.map` L218–L237, `genNew()` L1292, `initNew()` L1340 | Gherkin REQ-MJF-001 | — | Automática | Alta | Vigente |
| REQ-MJF-002 | Arena cerrada desde el inicio | 12d-mini-jefe-emboscado-de-corteza.md | `initNew()` L1339, `closeAmb()` L1348, `updNew()` L1428–L1430 | Gherkin REQ-MJF-002 | P-MJF-01 | Automática | Alta | Vigente |
| REQ-MJF-003 | Creación del mini jefe | 12d-mini-jefe-emboscado-de-corteza.md | `initNew()` L1335–L1338, `mkEnt()` L1271–L1279 | Gherkin REQ-MJF-003 | — | Automática | Alta | Vigente |
| REQ-MJF-004 | Diálogo de entrada | 12d-mini-jefe-emboscado-de-corteza.md | `loadLevel()` L1505–L1507; Decisión de Luis 2026-12-11, OBS-21 y PEND-14 | Gherkin REQ-MJF-004 | — | Ambas | Alta | Vigente |
| REQ-MJF-005 | Acecho | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1909–L1911 | Gherkin REQ-MJF-005 | — | Automática | Alta | Vigente |
| REQ-MJF-006 | Elección de ataque | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1912–L1917 | Gherkin REQ-MJF-006 | — | Automática | Alta | Vigente |
| REQ-MJF-007 | Lengua | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1913, L1920–L1925, `drawCorteza()` L1873 | Gherkin REQ-MJF-007 | — | Automática | Alta | Vigente |
| REQ-MJF-008 | Embestida | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1915, L1926–L1927, L1935 | Gherkin REQ-MJF-008 | P-MJF-02 | Automática | Alta | Vigente |
| REQ-MJF-009 | Romper árboles | 12d-mini-jefe-emboscado-de-corteza.md | `breakTree()` L1843–L1847 | Gherkin REQ-MJF-009 | P-MJF-02 | Automática | Alta | Vigente |
| REQ-MJF-010 | Zarzas | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1916, L1928 | Gherkin REQ-MJF-010 | — | Automática | Alta | Vigente |
| REQ-MJF-011 | Camuflaje | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1917–L1919, `drawEnt()` L3226 | Gherkin REQ-MJF-011 | — | Ambas | Alta | Vigente |
| REQ-MJF-012 | Recuperación | 12d-mini-jefe-emboscado-de-corteza.md | `updEnt()` L1929 | Gherkin REQ-MJF-012 | — | Automática | Alta | Vigente |
| REQ-MJF-013 | Dibujo del Emboscado de corteza | 12d-mini-jefe-emboscado-de-corteza.md | `drawCorteza()` L1848–L1874 | Gherkin REQ-MJF-013 | — | Manual | Alta | Vigente |
| REQ-MJF-014 | Barra del mini jefe | 12d-mini-jefe-emboscado-de-corteza.md | `hud()` L3737–L3738 | Gherkin REQ-MJF-014 | — | Ambas | Alta | Vigente |
| REQ-MJF-015 | Victoria sobre el mini jefe | 12d-mini-jefe-emboscado-de-corteza.md | `killE()` L1547, `updNew()` L1428–L1430 | Gherkin REQ-MJF-015 | P-MJF-01 | Automática | Alta | Vigente |
| REQ-MJF-016 | Sin aviso de jaula cerrada | 12d-mini-jefe-emboscado-de-corteza.md | `updTop()` L1752, `drawTop()` L3618; Decisión de Luis 2026-12-11, OBS-27 | Gherkin REQ-MJF-016 | — | Automática | Baja | Vigente |
| REQ-MJF-017 | Abrir la jaula | 12d-mini-jefe-emboscado-de-corteza.md | `updTop()` L1752, `updNew()` L1432–L1440 | Gherkin REQ-MJF-017 | P-MJF-03 | Automática | Alta | Vigente |
| REQ-MJF-018 | Dibujo de la jaula | 12d-mini-jefe-emboscado-de-corteza.md | `drawNewG()` L1454–L1466 | Gherkin REQ-MJF-018 | — | Manual | Alta | Vigente |
| REQ-MJF-019 | Salida del mini jefe | 12d-mini-jefe-emboscado-de-corteza.md | `updTop()` L1832, `drawTop()` L3564; Decisión de Luis 2026-12-11, OBS-27 | Gherkin REQ-MJF-019 | P-MJF-03 | Ambas | Alta | Vigente |
| REQ-DER-001 | Mapa del Nivel 5 | 12e-nivel-5.md | `NL.a1.map` L245–L262, `genNew()` L1292 | Gherkin REQ-DER-001 | P-DER-01 | Automática | Alta | Vigente |
| REQ-DER-002 | Enemigos que ya esperan en el Nivel 5 | 12e-nivel-5.md | `NL.a1.g` L264 | Gherkin REQ-DER-002 | P-DER-01 | Automática | Alta | Vigente |
| REQ-DER-003 | Derrumbe 1 | 12e-nivel-5.md | `NL.a1.a[0]` L265 | Gherkin REQ-DER-003 | — | Automática | Alta | Vigente |
| REQ-DER-004 | Derrumbe 2 | 12e-nivel-5.md | `NL.a1.a[1]` L266 | Gherkin REQ-DER-004 | — | Automática | Alta | Vigente |
| REQ-DER-005 | Entrada al Nivel 5 | 12e-nivel-5.md | `loadLevel()` L1509–L1513, `NL.a1` L267 | Gherkin REQ-DER-005 | — | Automática | Alta | Vigente |
| REQ-DER-006 | Salida del Nivel 5 | 12e-nivel-5.md | `updNew()` L1443 | Gherkin REQ-DER-006 | — | Automática | Alta | Vigente |
| REQ-DER-007 | Ambiente de la Amazonía Alta | 12e-nivel-5.md | `drawAmb()` L3548 | Gherkin REQ-DER-007 | — | Manual | Media | Vigente |
| REQ-MEG-001 | Mapa del Nivel 6 | 12f-nivel-6-meganivel.md | `NL.a2.map` L271–L314, `genNew()` L1292 | Gherkin REQ-MEG-001 | P-MEG-01 | Automática | Alta | Vigente |
| REQ-MEG-002 | Subregiones ya pobladas | 12f-nivel-6-meganivel.md | `initNew()` L1332, `nlFree()` L1310 | Gherkin REQ-MEG-002 | P-MEG-01 | Automática | Alta | Vigente |
| REQ-MEG-003 | Despejar una subregión | 12f-nivel-6-meganivel.md | `openAmb()` L1361–L1370, `NL.a2.a` L317–L320 | Gherkin REQ-MEG-003 | P-MEG-02 | Automática | Alta | Vigente |
| REQ-MEG-004 | Última subregión | 12f-nivel-6-meganivel.md | `openAmb()` L1368–L1369, `updNew()` L1443; Decisión de Luis 2026-12-11, OBS-28 | Gherkin REQ-MEG-004 | P-MEG-02 | Automática | Alta | Vigente |
| REQ-MEG-005 | Cartel superior del meganivel | 12f-nivel-6-meganivel.md | `nlLabel()` L1405–L1411 | Gherkin REQ-MEG-005 | — | Automática | Alta | Vigente |
| REQ-MEG-006 | Disparo de espineros entre subregiones | 12f-nivel-6-meganivel.md | `nlShoot()` L1398–L1404, `updEnt()` L1891–L1892, `updTop()` L1789 | Gherkin REQ-MEG-006 | P-MEG-03 | Automática | Alta | Vigente |
| REQ-MEG-007 | Entrada al Nivel 6 | 12f-nivel-6-meganivel.md | `loadLevel()` L1511–L1514, `NL.a2` L321 | Gherkin REQ-MEG-007 | — | Automática | Alta | Vigente |
| REQ-IWI-001 | Inicio de la pelea | 12g-pelea-con-iwia.md | `startSide()` L1941–L1952, `goStage()` L913 | Gherkin REQ-IWI-001 | P-IWI-01 | Automática | Alta | Vigente |
| REQ-IWI-002 | Escenario lateral | 12g-pelea-con-iwia.md | `drawSide()` L3640–L3646, `PLAT` L829 | Gherkin REQ-IWI-002 | — | Manual | Media | Vigente |
| REQ-IWI-003 | Correr en la vista lateral | 12g-pelea-con-iwia.md | `updSide()` L1994–L2009 | Gherkin REQ-IWI-003 | P-IWI-02 | Automática | Alta | Vigente |
| REQ-IWI-004 | Salto | 12g-pelea-con-iwia.md | `updSide()` L1995, L2002–L2004 | Gherkin REQ-IWI-004 | — | Automática | Alta | Vigente |
| REQ-IWI-005 | Plataformas | 12g-pelea-con-iwia.md | `updSide()` L2009 | Gherkin REQ-IWI-005 | — | Automática | Alta | Vigente |
| REQ-IWI-006 | Dash lateral | 12g-pelea-con-iwia.md | `updSide()` L1992–L1994, L2000 | Gherkin REQ-IWI-006 | — | Automática | Alta | Vigente |
| REQ-IWI-007 | Apuntar en la vista lateral | 12g-pelea-con-iwia.md | `sideAim()` L1954–L1961 | Gherkin REQ-IWI-007 | — | Automática | Alta | Vigente |
| REQ-IWI-008 | Atacar en la vista lateral | 12g-pelea-con-iwia.md | `attack()` L1573–L1587 | Gherkin REQ-IWI-008 | — | Automática | Alta | Vigente |
| REQ-IWI-009 | Recarga en la vista lateral | 12g-pelea-con-iwia.md | `updSide()` L1990, L1991 | Gherkin REQ-IWI-009 | — | Automática | Alta | Vigente |
| REQ-IWI-010 | Dónde se golpea a Iwia | 12g-pelea-con-iwia.md | `updSide()` L2012–L2018 | Gherkin REQ-IWI-010 | — | Automática | Alta | Vigente |
| REQ-IWI-011 | Daño a Iwia | 12g-pelea-con-iwia.md | `hitIw()` L1963–L1970 | Gherkin REQ-IWI-011 | P-IWI-03 | Automática | Alta | Vigente |
| REQ-IWI-012 | Soplo del Sol listo | 12g-pelea-con-iwia.md | `hitIw()` L1971 | Gherkin REQ-IWI-012 | — | Automática | Alta | Vigente |
| REQ-IWI-013 | Usar el Soplo del Sol | 12g-pelea-con-iwia.md | `updSide()` L1992–L1993 | Gherkin REQ-IWI-013 | P-IWI-03 | Automática | Alta | Vigente |
| REQ-IWI-014 | Paso a la fase 2 | 12g-pelea-con-iwia.md | `hitIw()` L1973–L1978 | Gherkin REQ-IWI-014 | P-IWI-04 | Automática | Alta | Vigente |
| REQ-IWI-015 | Furia | 12g-pelea-con-iwia.md | `hitIw()` L1980 | Gherkin REQ-IWI-015 | P-IWI-04 | Automática | Alta | Vigente |
| REQ-IWI-016 | Elección de ataque de Iwia | 12g-pelea-con-iwia.md | `pickAtk()` L1983–L1987 | Gherkin REQ-IWI-016 | — | Automática | Alta | Vigente |
| REQ-IWI-017 | Preparación y avisos | 12g-pelea-con-iwia.md | `updSide()` L2031–L2036, `drawSide()` L3647–L3652 | Gherkin REQ-IWI-017 | — | Ambas | Alta | Vigente |
| REQ-IWI-018 | Golpe al suelo | 12g-pelea-con-iwia.md | `fireIw()` L2066, `updSide()` L2043–L2044 | Gherkin REQ-IWI-018 | — | Automática | Alta | Vigente |
| REQ-IWI-019 | Lanzar rocas | 12g-pelea-con-iwia.md | `fireIw()` L2067, `updSide()` L2045–L2046 | Gherkin REQ-IWI-019 | — | Automática | Alta | Vigente |
| REQ-IWI-020 | Barrido | 12g-pelea-con-iwia.md | `fireIw()` L2068, `updSide()` L2047–L2048 | Gherkin REQ-IWI-020 | — | Automática | Alta | Vigente |
| REQ-IWI-021 | Escombros | 12g-pelea-con-iwia.md | `updSide()` L2034, L2050–L2052, `fireIw()` L2071 | Gherkin REQ-IWI-021 | — | Automática | Alta | Vigente |
| REQ-IWI-022 | Aliento | 12g-pelea-con-iwia.md | `updSide()` L2006, L2041, `fireIw()` L2069 | Gherkin REQ-IWI-022 | — | Automática | Alta | Vigente |
| REQ-IWI-023 | Espíritus | 12g-pelea-con-iwia.md | `fireIw()` L2070, `updSide()` L2051–L2053, L2017 | Gherkin REQ-IWI-023 | — | Automática | Alta | Vigente |
| REQ-IWI-024 | Espera y cambio de posición | 12g-pelea-con-iwia.md | `updSide()` L2024, L2038 | Gherkin REQ-IWI-024 | — | Automática | Alta | Vigente |
| REQ-IWI-025 | Contacto con Iwia | 12g-pelea-con-iwia.md | `updSide()` L2055 | Gherkin REQ-IWI-025 | — | Automática | Alta | Vigente |
| REQ-IWI-026 | Daño a Etsa en la vista lateral | 12g-pelea-con-iwia.md | `sHurt()` L2074–L2081 | Gherkin REQ-IWI-026 | P-IWI-02 | Automática | Alta | Vigente |
| REQ-IWI-027 | Aves aliadas en la pelea | 12g-pelea-con-iwia.md | `updSide()` L2057–L2061 | Gherkin REQ-IWI-027 | — | Automática | Alta | Vigente |
| REQ-IWI-028 | Yápankam en la pelea | 12g-pelea-con-iwia.md | `callDove()` L1609–L1620 | Gherkin REQ-IWI-028 | — | Automática | Alta | Vigente |
| REQ-IWI-029 | Iwia aturdido | 12g-pelea-con-iwia.md | `updSide()` L2029, `drawSide()` L3656 | Gherkin REQ-IWI-029 | — | Ambas | Alta | Vigente |
| REQ-IWI-030 | Derrota de Iwia | 12g-pelea-con-iwia.md | `hitIw()` L1972, `updSide()` L2040, `drawSide()` L3654–L3655 | Gherkin REQ-IWI-030 | P-IWI-05 | Automática | Alta | Vigente |
| REQ-IWI-031 | Dibujo de Iwia en la pelea | 12g-pelea-con-iwia.md | `drawIwiaBoss()` L2183–L2201 | Gherkin REQ-IWI-031 | — | Manual | Alta | Vigente |
| REQ-IWI-032 | Barra de Iwia | 12g-pelea-con-iwia.md | `hud()` L3740 | Gherkin REQ-IWI-032 | — | Ambas | Alta | Vigente |
| REQ-IWI-033 | HUD de la pelea | 12g-pelea-con-iwia.md | `sideStrip()` L3682–L3694, `hud()` L3703–L3705, L3741 | Gherkin REQ-IWI-033 | — | Ambas | Alta | Vigente |
| REQ-IWI-034 | Avisos en la vista lateral | 12g-pelea-con-iwia.md | `hud()` L3747, `say()` L841 | Gherkin REQ-IWI-034 | — | Automática | Alta | Vigente |
| REQ-IWI-035 | Dibujo de Etsa y del Tantar en la pelea | 12g-pelea-con-iwia.md | `drawSide()` L3662–L3677 | Gherkin REQ-IWI-035 | — | Manual | Media | Vigente |
| REQ-CAM-001 | EXP para subir de nivel | 13-campamento-y-progresion.md | `nextExp` L779 | Gherkin REQ-CAM-001 | P-CAM-01 | Automática | Alta | Vigente |
| REQ-CAM-002 | Subir de nivel | 13-campamento-y-progresion.md | `gainExp()` L878 | Gherkin REQ-CAM-002 | P-CAM-01 | Automática | Alta | Vigente |
| REQ-CAM-003 | Opciones de mejora | 13-campamento-y-progresion.md | `openLvlUp()` L886–L890 | Gherkin REQ-CAM-003 | — | Automática | Alta | Vigente |
| REQ-CAM-004 | Pantalla de mejora | 13-campamento-y-progresion.md | `drawOverlays()` L4127–L4129 | Gherkin REQ-CAM-004 | — | Ambas | Alta | Vigente |
| REQ-CAM-005 | Elegir mejora | 13-campamento-y-progresion.md | `updOverlay()` L4161–L4164 | Gherkin REQ-CAM-005 | — | Automática | Alta | Vigente |
| REQ-CAM-006 | Efecto de cada mejora | 13-campamento-y-progresion.md | `applyPerk()` L879–L884 | Gherkin REQ-CAM-006 | P-CAM-02 | Automática | Alta | Vigente |
| REQ-CAM-007 | Llegar al campamento | 13-campamento-y-progresion.md | `completeStage()` L920, `grant()` L873, `thanks()` L765 | Gherkin REQ-CAM-007 | — | Automática | Alta | Vigente |
| REQ-CAM-008 | Melodía de agradecimiento | 13-campamento-y-progresion.md | `thanks()` L765, `PEN` L767 | Gherkin REQ-CAM-008 | — | Manual | Alta | Vigente |
| REQ-CAM-009 | Ofertas del campamento | 13-campamento-y-progresion.md | `completeStage()` L920, `SHOP` L398 | Gherkin REQ-CAM-009 | — | Automática | Alta | Vigente |
| REQ-CAM-010 | Pantalla del campamento | 13-campamento-y-progresion.md | `drawCamp()` L4078–L4085, `scenery()` L2117–L2132 | Gherkin REQ-CAM-010 | — | Ambas | Alta | Vigente |
| REQ-CAM-011 | Aves que agradecen | 13-campamento-y-progresion.md | `drawCamp()` L4087–L4088 | Gherkin REQ-CAM-011 | — | Automática | Alta | Vigente |
| REQ-CAM-012 | Filas del campamento | 13-campamento-y-progresion.md | `drawCamp()` L4089–L4095 | Gherkin REQ-CAM-012 | — | Automática | Alta | Vigente |
| REQ-CAM-013 | Selección inicial | 13-campamento-y-progresion.md | `completeStage()` L923–L926, `updCamp()` L4102–L4107 | Gherkin REQ-CAM-013 | — | Automática | Alta | Vigente |
| REQ-CAM-014 | Comprar | 13-campamento-y-progresion.md | `updCamp()` L4103–L4109 | Gherkin REQ-CAM-014 | P-CAM-03 | Automática | Alta | Vigente |
| REQ-CAM-015 | Sin chontaduros suficientes | 13-campamento-y-progresion.md | `updCamp()` L4109 | Gherkin REQ-CAM-015 | — | Automática | Alta | Vigente |
| REQ-CAM-016 | Navegar y continuar | 13-campamento-y-progresion.md | `updCamp()` L4102, L4110 | Gherkin REQ-CAM-016 | — | Automática | Alta | Vigente |

## Certificación del desarrollador

La matriz se da por cerrada cuando los 20 archivos de partes están firmados (ver 15-definicion-de-terminado.md) y cada fila de la tabla anterior tiene su resultado.

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Requisitos pasados / total | / 392 |
| Firma | |
