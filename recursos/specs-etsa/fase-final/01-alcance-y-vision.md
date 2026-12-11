## Qué se especifica

- **Parte:** ALC · Alcance y visión del juego "Etsa y el demonio Iwia", juego completo.
- **Alcance:** el juego completo, desde la pantalla de título hasta los créditos (las 13 etapas de `STAGES`, con los campamentos tras cada nivel y el mini jefe), la separación entre lo que viene de la leyenda shuar y lo inventado para el juego, y los textos de origen que el juego muestra, y el principio de que el contenido se pueda modificar editando datos.
- **Fuera de alcance:** el código sin uso que el prototipo aún conserva (niveles por zonas `LV`, río con troncos, cueva, ceibo, pantano, trampas, lazo, ojo de piedra, palanca, aparición continua de enemigos; ver OBS-22 en 00-indice.md).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): constantes `STAGES`, `CREDITS`, `INFO`, `CODEX`, cabecera del archivo (L7–L12). Decisiones: conversación del bot Juegos · Leyendas.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.

### Visión en una línea
Juego de acción y aventura 2D en pixel art (vista desde arriba en los niveles y vista lateral en la pelea final), basado en la leyenda shuar "Etsa y el demonio Iwia": Etsa, criado por Iwia, descubre por la paloma Yápankam que Iwia mató a sus padres y se come a las aves, las revive soplando sus plumas, cruza la Amazonía Baja y la Alta, y vence a Iwia.

### Principio de mantenibilidad: contenido modificable
Decisión de Luis 2026-12-11: el juego debe permitir modificaciones en los personajes, los diálogos, las escenas, los obstáculos y, en general, en todo su contenido. Por eso el contenido vive en archivos de datos o recursos estructurados de Godot (.tres, .tscn, .json o tablas de datos), separado de la lógica del motor, y se puede modificar, agregar o ajustar editando esos archivos sin tocar ni recompilar la lógica central. La entrega se certifica con los datos originales, que reproducen el prototipo más las decisiones de Luis. El detalle verificable está en REQ-TEC-041 a REQ-TEC-049 (02-presentacion-tecnica.md). Luis confirmó el 2026-12-11 (OBS-29) que estas modificaciones son para que el equipo edite archivos de datos del proyecto en Godot sin tocar la lógica; no incluyen mods externos en el build exportado ni un editor dentro del juego.

### Plataforma objetivo
El prototipo se declara "prototipo completo de referencia (para portar a Godot 4.3)" (L8). La conversación de diseño confirma: el juego final se construye en Godot 4.3 o superior con GDScript; el prototipo HTML es la referencia de cómo se ve y se comporta.

Decisión de Luis 2026-12-06 (PEND-04): esta entrega sale en escritorio, web y celular táctil, y los requisitos táctiles se certifican en esta entrega (no se dejan para después). Decisión de Luis 2026-12-06 (PEND-01, PEND-03): el juego tiene un build de depuración (con ganchos de prueba y "Elegir sección") y un build de release (sin ninguno de los dos).

## Requisitos

### REQ-ALC-001 · Secuencia de etapas
- **EARS:** Cuando el jugador elige "Jugar" en el título, el juego deberá ejecutar en este orden las etapas "Pesadilla (cinemática)", "Tutorial", "La verdad (cinemática)", "Amazonía Baja · Nivel 1", "Amazonía Baja · Nivel 2", "Amazonía Baja · Nivel 3", "Nivel 4 · Mini jefe: Emboscado de corteza", "Reflexión con las aves (cinemática)", "Amazonía Alta · Nivel 5", "Amazonía Alta · Nivel 6 (meganivel)", "Encuentro con Iwia (cinemática)", "Pelea con Iwia" y "Final y créditos", con un campamento después de cada nivel y del mini jefe.
- **Fuente:** `STAGES` L74–L88, `completeStage()` L917–L929 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la pantalla de título
  Cuando elijo "Jugar" y completo cada etapa sin saltar nada
  Entonces veo en orden: Pesadilla, tutorial, La verdad, Nivel 1, campamento, Nivel 2, campamento, Nivel 3, campamento, mini jefe, campamento, Reflexión, Nivel 5, campamento, Nivel 6, campamento (o paso directo, REQ-CAM-013), Encuentro con Iwia, Pelea con Iwia, Final y créditos
  Y al terminar los créditos vuelvo al título
  ```
- **Verificación:** Ambas (prueba automática de transición de estados + recorrido manual).
- **Fidelidad:** el orden y los nombres coinciden con la lista de "Elegir sección" de la Page.

### REQ-ALC-002 · Nombres de etapa literales
- **EARS:** El juego deberá usar para las 13 etapas exactamente los nombres de la tabla de valores de este archivo.
- **Fuente:** `STAGES[0..12].n` L75–L87 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que abro "Elegir sección" (build de depuración) o la pausa dentro de una etapa
  Cuando leo el nombre de la etapa
  Entonces el texto coincide carácter por carácter con la tabla de valores de este archivo
  ```
- **Verificación:** Automática (comparación de cadenas).
- **Fidelidad:** el menú de pausa muestra "Etapa: Amazonía Baja · Nivel 1" en el Nivel 1.

### REQ-ALC-003 · Lo que viene de la leyenda
- **EARS:** El juego deberá presentar como "DE LA LEYENDA" solo estos hechos: "Iwia mató a los padres de Etsa y lo crio como suyo.", "Iwia se comía a las aves; Etsa las cazaba para él.", "La paloma Yápankam le contó la verdad.", "Etsa revivió a las aves soplando sus plumas.", "Etsa venció a Iwia.".
- **Fuente:** `CREDITS` L495, `INFO[1]` L3893 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que abro "Leyenda e invención" desde el título
  Cuando leo el bloque de la tradición shuar
  Entonces solo aparecen como leyenda: la muerte de los padres, la crianza por Iwia, que Iwia comía las aves que Etsa cazaba, que Yápankam contó la verdad, que Etsa revivió las aves soplando sus plumas y que venció a Iwia
  ```
- **Verificación:** Manual (revisión de textos) + Automática (comparación de cadenas de INFO[1]).
- **Fidelidad:** texto literal de la página "LEYENDA E INVENCIÓN" (ver 10-flujo-menus-y-cinematicas.md).

### REQ-ALC-004 · Lo inventado para el juego
- **EARS:** El juego deberá tratar como invento del juego, y no atribuirlos a la leyenda: la pesadilla, los años que pasan, las regiones, el Emboscado de corteza (mini jefe), los enemigos, la reflexión, la garza, el espíritu ancestral, la cueva y la gran cascada, el Soplo del Sol, el amuleto y la ayuda de la paloma, y los dones y la ayuda de cada ave.
- **Fuente:** `CREDITS` L495 ("INVENTADO PARA EL JUEGO"), `INFO[1]` L3893, `CODEX` L374–L383 (corteza, cueva, cascada, aves) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que reviso todos los textos visibles de todas las etapas
  Cuando un texto describe la pesadilla, el amuleto, la ayuda de Yápankam, el Emboscado de corteza, la cueva, la cascada, los enemigos o los dones de las aves
  Entonces ese texto no afirma que provenga de la leyenda shuar
  ```
- **Verificación:** Manual.
- **Fidelidad:** en la Page la página "LEYENDA E INVENCIÓN" lista: "Inventado: pesadilla, regiones, mini jefe, enemigos, / reflexión, garza, espíritu, Soplo del Sol, amuleto, / la ayuda de Yápankam y los dones de las aves."; los créditos dicen "La pesadilla, los años que pasan, las regiones, / el Emboscado de corteza, los enemigos, la reflexión, / la garza, el espíritu ancestral, el Soplo del Sol, / el amuleto y la ayuda de la paloma, / y los dones y la ayuda de cada ave."; y los códices de la cueva y la cascada se titulan "(invento del juego)".

### REQ-ALC-005 · Aves reales
- **EARS:** El juego deberá usar como aves rescatables las 9 especies reales de `AB` más la paloma Yápankam, con sus nombres comunes y científicos literales.
- **Fuente:** `SPL`, `AB` L61–L73 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que abro "Mis aves" desde la pausa
  Cuando paso por las 2 páginas
  Entonces veo 10 filas: la paloma y las 9 especies en el orden guacamayo, mirlo, vencejo, ermitaño, carpintero, halcón, eufonia, tucán, hoacín
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver tabla de aves en 07-aves-y-yapankam.md.

### REQ-ALC-006 · Sin recursos de terceros
- **EARS:** El juego deberá generar su arte de personajes, tiles, fuente y sonido a partir de los datos y reglas de la Page, sin usar recursos gráficos ni sonoros de terceros.
- **Fuente:** `CREDITS` L495 ("Arte, sonido y código hechos en código. Sin recursos de terceros."), sprites `EF`, `DOVE`, `IW16_DAT`, fuente `GLY`, audio `tone()/noise()` · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el proyecto Godot entregado
  Cuando reviso la carpeta de recursos
  Entonces no hay imágenes, fuentes ni audios descargados de terceros; los sprites salen de las cadenas de píxeles de la Page y el sonido es sintetizado
  ```
- **Verificación:** Manual (auditoría del repositorio).
- **Fidelidad:** sprites y glifos idénticos píxel a píxel a los de la Page.

### REQ-ALC-007 · Textos sobre cultura shuar con respeto
- **EARS:** El juego deberá mostrar la tzantza solo como texto de códice y nunca como objeto, trofeo ni recompensa.
- **Fuente:** `CODEX.tzantza` L381 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que juego todas las etapas completas
  Cuando reviso objetos, recompensas y pantallas
  Entonces no existe ningún objeto, trofeo ni recompensa llamado tzantza
  ```
- **Verificación:** Manual.
- **Fidelidad:** en la Page la tzantza solo aparece en el códice que se abre tras el altar del Nivel 5 y en la respuesta "Preguntar por la historia del lugar".

### REQ-ALC-008 · Plataformas de la entrega
- **EARS:** El juego deberá ejecutarse con todas sus funciones de todo el juego, incluidos los controles táctiles, en escritorio, en web y en celular táctil.
- **Fuente:** decisión de Luis 2026-12-06 (PEND-04); `isTight()` L4440–L4444 (modo táctil) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el build de release en escritorio, en web y en un celular táctil
  Cuando juego de "Jugar" hasta los créditos en cada plataforma
  Entonces completo el recorrido sin errores y en el celular uso los controles táctiles de 03-controles.md
  ```
- **Verificación:** Manual (un recorrido por plataforma) + Automática (pruebas de controles táctiles en depuración).
- **Fidelidad:** en la Page los controles táctiles se activan con pantalla táctil o `touchOn`.

### REQ-ALC-009 · Build de depuración y build de release
- **EARS:** El juego deberá entregarse en dos variantes: un build de depuración con los ganchos de prueba (REQ-TEC-028 a REQ-TEC-034 y REQ-TEC-040) y "Elegir sección" (REQ-FLU-003), y un build de release sin ninguno de los dos.
- **Fuente:** decisión de Luis 2026-12-06 (PEND-01, PEND-03); `DEBUG` L772, `window.__etsa` L4497, `TITLE_IDS` L3872 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que exporto el juego en las dos variantes
  Cuando abro cada una
  Entonces el build de depuración tiene los ganchos y "Elegir sección", y el build de release no tiene ninguno de los dos
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado en la Page publicada con `edits51`, leída el 2026-12-11 ≈ 5:00 PM, hora de Ecuador): es release por defecto y pasa a depuración solo con `?debug=1` en la URL (`DEBUG` L772); en release no expone `window.__etsa` (L4497), no muestra "Elegir sección (para el equipo)" (`TITLE_IDS` L3872, redirección L4226) y no escribe el registro de enemigos en la consola (L1343). En Godot el build de depuración y el de release son dos exportaciones distintas.

### REQ-ALC-010 · Contenido modificable
- **EARS:** El juego deberá permitir modificar, agregar y ajustar sus personajes, diálogos, escenas, obstáculos y el resto de su contenido editando archivos de datos del proyecto, sin modificar la lógica central del juego.
- **Fuente:** decisión de Luis 2026-12-11 (contenido modificable por datos); detalle en REQ-TEC-041 a REQ-TEC-048 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el juego con sus datos originales
  Cuando cambio en los datos un personaje, un diálogo, una escena y un obstáculo
  Entonces el juego muestra los cuatro cambios sin que cambie ningún script de lógica
  ```
- **Verificación:** Automática (REQ-TEC-048) + Manual (los cambios a la vista).
- **Fidelidad:** requisito de arquitectura del juego en Godot: la Page tiene todo en un solo archivo de código, así que no hay equivalente que copiar. Los textos, valores y comportamientos con los que se entrega siguen siendo los de la Page (REQ-TEC-047).

## Propiedades e invariantes
- **P-ALC-01 (seguridad):** ningún texto de todas las etapas atribuye a la leyenda un elemento de la lista "INVENTADO PARA EL JUEGO".
- **P-ALC-02 (acotación):** el número de aves del juego es siempre 10 (9 rescatables + Yápankam); el contador "Aves x/10" nunca supera 10.
- **P-ALC-03 (causalidad):** los créditos solo se alcanzan después de vencer a Iwia y ver el Final (o al elegir el Final vía "Elegir sección" del build de depuración).
- **P-ALC-04 (seguridad):** el build de release nunca contiene herramientas de equipo (ganchos de prueba ni "Elegir sección").
- **P-ALC-05 (seguridad):** el contenido del juego (personajes, diálogos, escenas, obstáculos, objetos y armas) nunca está escrito dentro de la lógica del motor: siempre se lee de archivos de datos.

## Tabla de valores de ajuste
| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Nombre etapa 0 | `Pesadilla (cinemática)` | texto | `STAGES[0].n` L75 | Vigente |
| Nombre etapa 1 | `Tutorial` | texto | `STAGES[1].n` L76 | Vigente |
| Nombre etapa 2 | `La verdad (cinemática)` | texto | `STAGES[2].n` L77 | Vigente |
| Nombre etapa 3 | `Amazonía Baja · Nivel 1` | texto | `STAGES[3].n` L78 | Vigente |
| Nombre etapa 4 | `Amazonía Baja · Nivel 2` | texto | `STAGES[4].n` L79 | Vigente |
| Nombre etapa 5 | `Amazonía Baja · Nivel 3` | texto | `STAGES[5].n` L80 | Vigente |
| Nombre etapa 6 | `Nivel 4 · Mini jefe: Emboscado de corteza` | texto | `STAGES[6].n` L81 | Vigente |
| Nombre etapa 7 | `Reflexión con las aves (cinemática)` | texto | `STAGES[7].n` L82 | Vigente |
| Nombre etapa 8 | `Amazonía Alta · Nivel 5` | texto | `STAGES[8].n` L83 | Vigente |
| Nombre etapa 9 | `Amazonía Alta · Nivel 6 (meganivel)` | texto | `STAGES[9].n` L84 | Vigente |
| Nombre etapa 10 | `Encuentro con Iwia (cinemática)` | texto | `STAGES[10].n` L85 | Vigente |
| Nombre etapa 11 | `Pelea con Iwia` | texto | `STAGES[11].n` L86 | Vigente |
| Nombre etapa 12 | `Final y créditos` | texto | `STAGES[12].n` L87 | Vigente |
| Región | Baja (reg 0): etapas 0–7; Alta (reg 1): etapas 8–12 | índice | `STAGES[].reg` | Vigente |
| Motor destino | Godot 4.3 o superior, GDScript | — | L8 + conversación | Vigente |
| Plataformas de la entrega | escritorio, web y celular táctil | — | decisión de Luis 2026-12-06 (PEND-04) | Vigente |
| Contenido del juego | en archivos de datos o recursos de Godot, separado de la lógica; modificable sin tocar la lógica | — | decisión de Luis 2026-12-11 | Vigente |
| Variantes del build | depuración (ganchos + "Elegir sección") y release (sin ellos) | — | decisión de Luis 2026-12-06 (PEND-01, PEND-03); `DEBUG` L772 | Vigente |

## Prueba jugable manual
| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | El arco pesadilla → tutorial → verdad → niveles → Iwia se entiende como una historia | Un jugador nuevo explica con sus palabras por qué Etsa revive aves y por qué pelea con Iwia | No entiende la relación entre Iwia, la paloma y las plumas |
| Ritmo | Duración de cada etapa comparada con la Page jugada lado a lado | No se nota una diferencia de ritmo con la Page | Se nota que el juego va más lento o más rápido que la Page |
| Dificultad | Un principiante juega de "Jugar" a los créditos | Termina el juego sin ayuda externa (puede reintentar etapas) | No logra pasar alguna etapa sin ayuda |
| Legibilidad | Se distingue leyenda de invento | Identifica 3 elementos inventados tras leer "Leyenda e invención" | No los distingue |
| Modificabilidad | Cambiar en los datos un personaje, un diálogo, una escena y un obstáculo | Los 4 cambios se ven al abrir el juego sin editar scripts | Algún cambio exige tocar la lógica |

## Checklist de fidelidad al prototipo
- [ ] Orden de etapas idéntico a `STAGES` 0–12.
- [ ] Nombres de etapa idénticos.
- [ ] Bloques "DE LA LEYENDA" e "INVENTADO PARA EL JUEGO" idénticos en texto.
- [ ] Las 10 aves con nombre común y científico idénticos.
- [ ] Sin recursos de terceros.
- [ ] Juego completo en escritorio, web y celular táctil.
- [ ] Build de release sin ganchos de prueba ni "Elegir sección".
- [ ] Contenido en archivos de datos y modificable sin tocar la lógica (REQ-ALC-010, REQ-TEC-041 a REQ-TEC-048).

## Trazabilidad
| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-ALC-001 | `STAGES`, `completeStage()` | Gherkin REQ-ALC-001 | P-ALC-03 | Ambas |
| REQ-ALC-002 | `STAGES[].n` | Gherkin REQ-ALC-002 | — | Automática |
| REQ-ALC-003 | `CREDITS`, `INFO[1]` | Gherkin REQ-ALC-003 | P-ALC-01 | Ambas |
| REQ-ALC-004 | `CREDITS`, `INFO[1]`, `CODEX.aves` | Gherkin REQ-ALC-004 | P-ALC-01 | Manual |
| REQ-ALC-005 | `SPL`, `AB` | Gherkin REQ-ALC-005 | P-ALC-02 | Automática |
| REQ-ALC-006 | `EF`, `DOVE`, `IW16_DAT`, `GLY`, `tone()` | Gherkin REQ-ALC-006 | — | Manual |
| REQ-ALC-007 | `CODEX.tzantza` | Gherkin REQ-ALC-007 | P-ALC-01 | Manual |
| REQ-ALC-008 | decisión de Luis 2026-12-06 (PEND-04); `isTight()` L4440–L4444 | Gherkin REQ-ALC-008 | — | Ambas |
| REQ-ALC-009 | decisión de Luis 2026-12-06 (PEND-01, PEND-03); `DEBUG` L772, `window.__etsa` L4497, `TITLE_IDS` L3872 | Gherkin REQ-ALC-009 | P-ALC-04 | Automática |
| REQ-ALC-010 | decisión de Luis 2026-12-11 (contenido modificable por datos) | Gherkin REQ-ALC-010 | P-ALC-05 | Ambas |

## Certificación del desarrollador
Definición de terminado de la parte ALC: los 10 requisitos tienen su criterio ejecutado y en "pasa", las 5 propiedades se cumplen, el checklist de fidelidad está completo y la prueba jugable manual pasó.

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 10 |
| Firma | |
