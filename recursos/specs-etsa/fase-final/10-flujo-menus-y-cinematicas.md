## Qué se especifica

- **Parte:** FLU · Flujo, menús y cinemáticas
- **Alcance:** título, "Elegir sección", páginas de controles y de leyenda, orden de etapas, punto de guardado, las 5 cinemáticas (Pesadilla, La verdad, Reflexión con las aves, Encuentro con Iwia y Final) con su escenario, controles y animación del amuleto, y créditos.
- **Fuera de alcance:** el campamento (ver 13); la pelea con Iwia (ver 12g); los niveles (ver 12 a 12f).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `STAGES` L74–L88, `CINE` L405–L430, `CREDITS` L495, `drawCredits()` L4112–L4118, `preset()` L891–L904, `goStage()`/`startStage()`/`restartStage()`/`completeStage()` L907–L929, `amuFinish()` L944–L956, `endCine()` L977–L982, `drawTitle()`/`drawSelect()`/`drawInfo()` L3871–L3940, `drawCine()`/`updCine()` L3993–L4077, `update()` L4218–L4236.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Secuencia de etapas (copiada de `STAGES` L74–L88)
| Índice | id | Nombre (literal) | Tipo | Región | Especificado en |
|---|---|---|---|---|---|
| 0 | c1 | Pesadilla (cinemática) | cinemática | — | 10 |
| 1 | tut | Tutorial | tutorial | — | 11 |
| 2 | c3 | La verdad (cinemática) | cinemática | — | 10 |
| 3 | b1 | Amazonía Baja · Nivel 1 | nivel | Baja | 12 (+ campamento, 13) |
| 4 | b2 | Amazonía Baja · Nivel 2 | nivel | Baja | 12b (+ campamento) |
| 5 | b3 | Amazonía Baja · Nivel 3 | nivel | Baja | 12c (+ campamento) |
| 6 | mini | Nivel 4 · Mini jefe: Emboscado de corteza | mini jefe | Baja | 12d (+ campamento) |
| 7 | r1 | Reflexión con las aves (cinemática) | cinemática | — | 10 |
| 8 | a1 | Amazonía Alta · Nivel 5 | nivel | Alta | 12e (+ campamento) |
| 9 | a2 | Amazonía Alta · Nivel 6 (meganivel) | nivel | Alta | 12f (+ campamento) |
| 10 | c5 | Encuentro con Iwia (cinemática) | cinemática | Alta | 10 |
| 11 | boss | Pelea con Iwia | pelea lateral | Alta | 12g |
| 12 | end | Final y créditos | cinemática + créditos | Alta | 10 |

Las reglas comunes a los niveles 1 a 6 están en 12a.

### Progreso simulado por etapa (resultado de `preset()` L891–L904, REQ-FLU-004)
| Etapa elegida | lv | Aves revividas | Nivel | Vida | Daño | Chontaduros | Mejoras | Aves | Amuleto |
|---|---|---|---|---|---|---|---|---|---|
| Pesadilla, Tutorial | 0 | 0 | 1 | 100 | 1 | 2 | — | — | No |
| La verdad | 1 | 1 | 2 | 104 | 1 | 3 | — | — | No |
| Nivel 1 | 1 | 1 | 2 | 104 | 1 | 3 | — | — | Sí, 3 llamadas |
| Nivel 2 | 2 | 4 | 3 | 108 | 1 | 4 | — | mirlo, guacamayo | Sí |
| Nivel 3 | 3 | 7 | 4 | 112 | 1,12 | 5 | Veneno | + ermitaño, vencejo | Sí |
| Mini jefe | 4 | 10 | 5 | 136 | 1,12 | 6 | Veneno | + carpintero | Sí |
| Reflexión, Nivel 5 | 5 | 13 | 7 | 144 | 1,12 | 7 | Veneno, Dardo perforante | + halcón, eufonia | Sí |
| Nivel 6 | 6 | 16 | 8 | 148 | 1,61 | 8 | Veneno, Dardo perforante | + tucán, hoacín (las 9) | Sí |
| Encuentro, Pelea con Iwia, Final | 7 | 19 | 9 | 152 | 1,61 | 9 | Veneno, Dardo perforante | las 9 | Sí |

### Cinemática 1 · Pesadilla (`CINE.c1`, L406–L413)
Origen (L495, L3893): que Iwia mató a los padres, crio a Etsa y se comía las aves es de la leyenda; la pesadilla y "Pasaron muchos años..." son invento del juego.

| Toma | Fondo y personajes | Líneas (hablante: texto literal) |
|---|---|---|
| 0 | selva SC(1, 0.05, 0, 3, true, 0, true) (aldea en llamas, noche); Iwia en (252, 126) de espaldas/silueta | N: Cada noche, Etsa tenía el mismo sueño. · N: La aldea ardía entre gritos, e Iwia avanzaba entre las casas. · N: Plumas cayendo por todas partes, y ni un solo pájaro en el cielo. · E: ¡Mamá! ¡Papá! ¿Dónde están? |
| 1 | interior de la casa (jea); Etsa en (118, 126) cuadro 5 | E: Otra vez ese sueño... · N: Etsa era apenas un niño. Vivía con Iwia, el gigante que lo crio desde pequeño. |
| 2 | interior de la casa; Etsa (100, 126) cuadro 0; Iwia (198, 126) | E: Buenos días, padre Iwia. · I: Etsa, tengo hambre. · I: Ve a la selva. Tráeme aves. · E: Sí, padre. Voy a buscar aves, vuelvo antes de que anochezca. |
| 3 | selva SC(0.35, 0.35, 0, 0, false, 1, false); Etsa desde (88, 126) caminando | N: Etsa se internó en la selva, cada vez más lejos. · N: Pero no se oía ningún canto, solo silencio y sombras. · E: ¿Por qué ya no cantan los pájaros? |
| 4 | selva SC(0.3, 0.55, 0, 0, false, 0, false) con haz de luz; paloma grande en (236, 86); Etsa (86, 126) | Q: Etsa... · E: ¿Quién anda ahí? · N: Una paloma de pecho claro lo miró un instante y se perdió entre los árboles. |
| 5 | cartel | "Pasaron muchos años..." 3,5 s |

### Cinemática 3 · La verdad (`CINE.c3`, L414–L420)
Origen: Yápankam le cuenta la verdad a Etsa y Etsa revive aves soplando plumas: leyenda; el amuleto y las 3 llamadas: invento (L3893).

| Toma | Fondo y personajes | Líneas (hablante: texto literal) |
|---|---|---|
| 0 | selva SC(0.7, 0.05, 0, 0, false, 1, false); paloma (236, 86); Etsa (86, 126) | Y: Al fin llegaste, Etsa. Soy Yápankam. · Y: Ya eres un cazador. Es hora de que conozcas la verdad. · E: ¿Qué verdad? |
| 1 | selva SC(1, 0, 16, 3, false, 2, false) (aldea feliz, 16 aves); etiqueta "ANTES" | Y: Así era la selva antes: llena de cantos, de colores y de vida. · Y: Aquí vivías con tus padres. Tu aldea era feliz. |
| 2 | selva SC(1, 0.05, 0, 3, true, 0, true); Iwia (252, 126) | Y: Iwia los mató. Luego te llevó con él y te crio como si fuera tu padre. |
| 3 | selva SC(0, 0.15, 0, 3, false, 1, true) (gris, en ruinas); etiqueta "AHORA" | Y: Cada ave que le llevas, se la come. Por eso la selva está en silencio. · E: Mis pesadillas no eran sueños... eran recuerdos. |
| 4 | igual a la toma 0 | Y: Pero las plumas todavía guardan el aliento de las aves. Sopla sobre ellas y volverán a vivir. · E: Entonces devolveré las aves a la selva. Y Iwia pagará por lo que hizo. · Y: Lleva este amuleto. Cuando de verdad me necesites, llámame y vendré. · N: Recibiste el amuleto de Yápankam. |

Decisión de Luis 2026-12-06 (OBS-01): la toma 5 de La verdad (cartel "AMAZONÍA BAJA" 2,5 s, `CINE.c3` L420) se quitó; La verdad termina en la toma 4 y el único cartel "AMAZONÍA BAJA" es el de entrada al Nivel 1 (REQ-RIO-016). La Page ya lo refleja (verificado en `edits51`): `CINE.c3` ya no tiene esa toma.

### Cinemática Reflexión con las aves (`CINE.r1`, L421–L424)
Origen: invento del juego (comentario L421: "invento del juego (no está en la leyenda): Etsa piensa en el caos junto a las aves que salvó"; créditos: "la reflexión").

| Toma | Fondo y personajes | Líneas (hablante: texto literal) |
|---|---|---|
| 0 | selva SC(0.85, 0.08, 12, 0, false, 1, false) (12 aves volando); Etsa en (118, 126) cuadro 0 | N: Al dejar la Amazonía Baja, Etsa descansó junto a las aves que había salvado. · E: Sombras, emboscadas, jaulas... Iwia llenó la selva de caos. · E: Y yo le llevaba aves sin saber nada. También fui parte de ese caos. · N: Las aves se posaron a su lado y cantaron bajito. · E: Gracias. Ahora subamos juntos a la Amazonía Alta. |

### Cinemática Encuentro con Iwia (`CINE.c5`, L425–L427)
Origen: que Etsa enfrenta a Iwia es de la leyenda; el diálogo es del juego.

| Toma | Fondo y personajes | Líneas (hablante: texto literal) |
|---|---|---|
| 0 | guarida: selva SC(0.55, 0.1, 0, 0, false, 3, false) (tormenta) con rocas #16121a, 6 huesos #c8bca8 y relámpagos (destello blanco 35 % cuando sin(t·1,3) > 0,985); Iwia (sprite de 16 px) en (262, 126); Etsa en (80, 126) cuadro 0 | N: Tras la gran cascada, en la cumbre, bajo un cielo de tormenta, Iwia esperaba. · I: Volviste, hijo. ¿Dónde están mis aves? · E: No soy tu hijo. Mataste a mis padres. · I: Te di techo y comida. Sin mí no eres nada. · E: Me diste mentiras. Te comiste el canto de toda la selva. · E: Te desprecio, Iwia. Y ya no te tengo miedo. · IE: ¡Entonces también te devoraré a ti! |

### Cinemática Final (`CINE.end`, L428–L430)
Origen: que Etsa venció a Iwia es de la leyenda; las líneas son del juego.

| Toma | Fondo y personajes | Líneas (hablante: texto literal) |
|---|---|---|
| 0 | selva SC(1, 0, 20, 2, false, 2, false) (día, 20 aves); Etsa en (150, 126) cuadro 0; paloma grande en (196, 84) | N: Iwia cayó, y su sombra se deshizo con la luz del amanecer. · N: Las aves que Etsa revivió volvieron a llenar el cielo. · Y: Lo lograste, Etsa. Escucha: la selva canta otra vez. · E: Que nunca vuelva el silencio. |

### Créditos (copiados literalmente de `CREDITS`, L495, en este orden)
| # | Línea | # | Línea |
|---|---|---|---|
| 1 | ETSA Y EL DEMONIO IWIA | 22 | el Emboscado de corteza, los enemigos, la reflexión, |
| 2 | Equipo Pluma viva | 23 | la garza, el espíritu ancestral, el Soplo del Sol, |
| 3 | (vacía) | 24 | el amuleto y la ayuda de la paloma, |
| 4 | Marcelo Loor · César Lino | 25 | y los dones y la ayuda de cada ave. |
| 5 | Germain García · Lisneiry Torres | 26 | (vacía) |
| 6 | (vacía) | 27 | LAS 10 AVES |
| 7 | ESPOL | 28 | Especies reales de la Amazonía ecuatoriana: |
| 8 | PyWeekend 19na edición | 29 | Guacamayo azul y amarillo · Mirlo piconegro |
| 9 | (vacía) | 30 | Vencejo de morete · Ermitaño piquigrande |
| 10 | Basado en la leyenda | 31 | Carpintero crestirrojo · Halcón cazamurciélagos |
| 11 | "Etsa y el demonio Iwia" (tradición shuar) | 32 | Eufonia ventrinaranja · Tucán goliblanco |
| 12 | (vacía) | 33 | Hoacín · Paloma ventriblanca (Yápankam) |
| 13 | DE LA LEYENDA | 34 | Fuente: guiapuyo.com (aves de la región amazónica) |
| 14 | Iwia mató a los padres de Etsa y lo crio como suyo. | 35 | (vacía) |
| 15 | Iwia se comía a las aves; Etsa las cazaba para él. | 36 | Arte, sonido y código hechos en código. |
| 16 | La paloma Yápankam le contó la verdad. | 37 | Sonidos sintetizados en código (Web Audio), |
| 17 | Etsa revivió a las aves soplando sus plumas. | 38 | inspirados en referencias de sfxmint.com y YouTube |
| 18 | Etsa venció a Iwia. | 39 | sugeridas por el equipo (no se usan sus archivos). |
| 19 | (vacía) | 40 | Sin recursos de terceros. |
| 20 | INVENTADO PARA EL JUEGO | 41 | (vacía) |
| 21 | La pesadilla, los años que pasan, las regiones, | 42 | Gracias por jugar |

`SC(sat, dark, birds, huts, fire, sky, ruin)`: saturación, oscuridad, número de aves volando, número de casas, fuego, cielo (0 noche, 1 atardecer, 2 día, 3 tormenta) y ruinas (L404, L3960–L3991).

## Requisitos

### REQ-FLU-001 · Pantalla de título
- **EARS:** Mientras está el título, el juego deberá dibujar la selva SC(0.9, 0.1, 6, 1, false, 1, false) oscurecida 25 %, "ETSA" #ffd27a tamaño 30 en y 16, "y el demonio Iwia" #f4ead8 tamaño 12 en y 50, una línea de puntos #b5201c/#ffd21a en y 68, un marco (78, 76, 164 × 62) con las opciones "Jugar", "Elegir sección (para el equipo)" (solo en build de depuración; en release ver REQ-FLU-025), "Controles" y "Leyenda e invención" cada 13 px desde y 82, "Equipo Pluma viva · ESPOL PyWeekend" y "Flechas/W/S y Enter, o clic · M: sonido" (táctil: "Toca una opción").
- **Fuente:** `drawTitle()` L3871–L3884, `scenery()` L2117–L2132 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que abro un build de depuración
  Cuando aparece el título
  Entonces leo "ETSA", "y el demonio Iwia" y las 4 opciones con "▸ Jugar" resaltado
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** textos literales.

### REQ-FLU-002 · Navegar el título
- **EARS:** Mientras está el título, el juego deberá mover la selección en ciclo con ↑/W y ↓/S, marcar la elegida con "▸ " en #ffd27a, y ejecutarla con Enter, Espacio o clic: "Jugar" partida nueva desde la cinemática 1; "Elegir sección…" abre esa lista; "Controles" y "Leyenda e invención" abren su página de información. "Elegir sección…" solo existe en el build de depuración.
- **Fuente:** `update()` L4218–L4224 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el título en "Jugar"
  Cuando pulso ↑
  Entonces queda seleccionado "Leyenda e invención"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-003 · Elegir sección (solo depuración)
- **EARS:** Mientras está "Elegir sección" en un build de depuración, el juego deberá mostrar sobre fondo #0e0a08 un marco (4, 2, 312 × 176) con el título "Elegir sección" #ffd27a tamaño 9, los 13 nombres de etapa cada 11 px desde y 20 (x 16, #e8dcc0; la elegida en #ffd27a sobre una franja rgba(181,32,28,0.4)) y "Enter: jugar desde ahí (con progreso simulado) · Esc: volver" (táctil: "Toca una sección para jugarla (con progreso simulado)"); con ↑/↓ (o W/S) en ciclo, Enter/Espacio/clic para jugar la etapa elegida y Esc para volver al título con "Elegir sección (para el equipo)" seleccionada.
- **Fuente:** `drawSelect()` L3885–L3890, `update()` L4227–L4233 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el título de un build de depuración
  Cuando elijo "Elegir sección (para el equipo)"
  Entonces veo 13 etapas, de "Pesadilla (cinemática)" a "Final y créditos"
  Cuando elijo "Pelea con Iwia" con Enter
  Entonces empieza la pelea con Iwia con el progreso simulado de REQ-FLU-004
  ```
- **Verificación:** Automática.
- **Fidelidad:** reflejado en el prototipo del 2026-12-11: todas las etapas se pueden elegir (el gris de PEND-05 ya no aplica). En el build de release esta lista no existe (REQ-FLU-025).

### REQ-FLU-004 · Progreso simulado
- **EARS:** Cuando el jugador elige una etapa i en "Elegir sección" (solo depuración), el juego deberá empezarla con una partida nueva ajustada así, siendo lv el número de etapas de tipo tutorial, nivel o mini jefe anteriores a i: aves revividas max(0, 3·lv − 2); nivel 1 + piso(1,2·lv); vida máxima 100 + 4·(nivel − 1) + 20 si lv ≥ 4, con la vida llena; multiplicador de daño 1 + 0,12 si lv ≥ 3 + 0,24 si lv ≥ 6; chontaduros 2 + lv; mejora "Veneno" (y códice "flechas" visto) si lv ≥ 3; mejora "Dardo perforante" si lv ≥ 5; códices Nanki y Tantar vistos si lv ≥ 1 y Chonta si lv ≥ 2; todas las aves de las etapas anteriores; amuleto y 3 llamadas si i > 2; y códices Paloma y Aves vistos si i > 3.
- **Fuente:** `preset()` L891–L904 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en "Elegir sección"
  Cuando elijo "Amazonía Baja · Nivel 1"
  Entonces empiezo el Nivel 1 con Nv 2, 104/104, 3 chontaduros y 3 llamadas a Yápankam
  Cuando elijo "Amazonía Alta · Nivel 6 (meganivel)"
  Entonces empiezo con Nv 8, 148/148, 8 chontaduros, las 9 aves y multiplicador de daño 1,61
  ```
- **Verificación:** Automática.
- **Fidelidad:** ver la tabla "Progreso simulado por etapa". El tucán suma 0,25 al multiplicador al darse (REQ-AVE-027).

### REQ-FLU-005 · Página de controles
- **EARS:** Mientras está la página de controles, el juego deberá mostrar el título "CONTROLES (teclado y mouse)" (táctil: "CONTROLES (pantalla táctil)") y la ayuda en columnas (`HELP` o `HELPT`) con todas sus filas, y "Enter o Esc: volver" (táctil: "Toca para volver").
- **Fuente:** `drawInfo()` L3930–L3939, `helpRows()` L3899, `INFO[0]` L3892, `INFOT` L442 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el título con teclado
  Cuando elijo "Controles"
  Entonces veo la fila "C recargar dardos" sin ninguna marca "(solo en el nivel 1)"
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** ver OBS-14: `INFO[0]` (salvo el título) e `INFOT` (salvo el título) no se muestran.

### REQ-FLU-006 · Página Leyenda e invención
- **EARS:** Mientras está la página "Leyenda e invención", el juego deberá mostrar el título "LEYENDA E INVENCIÓN" #ffd27a tamaño 9 y las 10 líneas de `INFO[1]` literalmente, en #e8dcc0 tamaño 8 cada 13 px, y "Enter o Esc: volver" (táctil: "Toca para volver").
- **Fuente:** `drawInfo()` L3935–L3939, `INFO[1]` L3893 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en el título
  Cuando elijo "Leyenda e invención"
  Entonces leo "De la tradición shuar: Iwia mató a los padres de Etsa" y "Inventado: pesadilla, regiones, mini jefe, enemigos,"
  ```
- **Verificación:** Automática.
- **Fidelidad:** textos literales; separa leyenda e invento.

### REQ-FLU-007 · Volver de las páginas de información
- **EARS:** Mientras está una página de información, cuando el jugador pulsa Enter, Esc, Espacio o hace clic, el juego deberá volver al título con seleccionada la opción de esa página ("Controles" o "Leyenda e invención").
- **Fuente:** `update()` L4234 (`TITLE_IDS.indexOf(infoPage ? 3 : 2)`) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en "Leyenda e invención"
  Cuando pulso Esc
  Entonces vuelvo al título con "▸ Leyenda e invención"
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-008 · Punto de guardado por etapa
- **EARS:** Cuando empieza una etapa, el juego deberá guardar una copia completa del progreso de la partida; y cuando el jugador reintenta o reinicia, restaurar esa copia y empezar la misma etapa otra vez.
- **Fuente:** `goStage()` L907, `restartStage()` L916 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entré al Nivel 1 con 3 chontaduros y gané 2 más
  Cuando caigo y reintento
  Entonces vuelvo al inicio del Nivel 1 con 3 chontaduros
  ```
- **Verificación:** Automática.
- **Fidelidad:** "Se guarda tu progreso al empezar la siguiente etapa" (campamento).

### REQ-FLU-009 · Inicio limpio de etapa
- **EARS:** Cuando empieza una etapa, el juego deberá cerrar cualquier capa y diálogo, vaciar la cola de códices, el aviso a la vista y la cola de avisos pendientes, conservar las subidas de nivel pendientes y, si la etapa no es cinemática ni tutorial, pasar a la cola los códices guardados del tutorial; y cuando queda una subida de nivel pendiente al cambiar de etapa, ofrece su elección de mejora al entrar al campamento o, si no hay campamento, al inicio de la siguiente etapa jugable, antes de que empiece el combate.
- **Fuente:** `startStage()` L908–L915 (sin `pendLv = 0`; `sayQs.length = 0` L909), `updCamp()` L4097–L4100, `update()` L4246; decisión de Luis 2026-12-06 (OBS-15); decisión de Luis 2026-12-11 (PEND-11) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que quedó una subida de nivel pendiente al completar el Nivel 1
  Cuando empieza la etapa siguiente
  Entonces la subida de nivel no se pierde: al entrar al campamento el juego me ofrece su elección de mejora y puedo elegirla antes de salir del campamento
  Dado que quedó una subida de nivel pendiente y la etapa siguiente no tiene campamento
  Cuando empieza esa etapa jugable
  Entonces el juego me ofrece la elección de mejora al inicio, antes de que empiece el combate
  Dado que hay un aviso en cola al terminar una etapa
  Cuando empieza la etapa siguiente
  Entonces ese aviso no aparece
  ```
- **Verificación:** Automática.
- **Fidelidad:** la Page ya lo refleja (verificado): `startStage()` ya no borra `pendLv` (L909–L911) y vacía la cola de avisos (`sayQs.length = 0`, L909); la elección pendiente se abre al entrar al campamento (`updCamp()` L4100, que se dibuja sobre el campamento: L4255) o, en una etapa jugable, antes de que corra `updTop()`/`updSide()` y por tanto antes del combate (`update()` L4246, después de los códices en cola). Decisión de Luis 2026-12-11 (PEND-11, cerrado). Ninguna subida se pierde (P-FLU-04).

### REQ-FLU-010 · Líneas de las cinemáticas
- **EARS:** Mientras corre una cinemática, el juego deberá mostrar sus tomas y líneas en el orden de las tablas de esta parte (Pesadilla, La verdad —que termina en la toma 4, sin cartel final—, Reflexión con las aves, Encuentro con Iwia y Final), con el hablante, el texto literal, el fondo y los personajes indicados.
- **Fuente:** `CINE` L405–L430; decisión de Luis 2026-12-06 (OBS-01) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empiezo con "Jugar"
  Cuando avanzo la Pesadilla
  Entonces leo las 16 líneas de la tabla en orden y luego "Pasaron muchos años..."
  Dado que llego a la última línea de La verdad ("Recibiste el amuleto de Yápankam.")
  Cuando la completo y avanzo
  Entonces empieza el Nivel 1 sin ningún cartel antes del cartel "AMAZONÍA BAJA" de entrada
  Dado que llego a la Reflexión con las aves
  Entonces leo sus 5 líneas en orden y luego empieza el Nivel 5
  ```
- **Verificación:** Automática (secuencia) + Manual (escena).
- **Fidelidad:** textos literales; la Page ya lo refleja (verificado en `edits51`): `CINE.c3` termina en la toma de la paloma con "Recibiste el amuleto de Yápankam." y ya no tiene el cartel final (OBS-01).

### REQ-FLU-011 · Avanzar en las cinemáticas
- **EARS:** Mientras una línea de cinemática se escribe a 45 caracteres/s (×3 con Shift), cuando el jugador pulsa Enter, Espacio, E o hace clic, el juego deberá completarla si está incompleta o pasar a la siguiente si está completa, sin avanzar solo.
- **Fuente:** `updCine()` L4047, L4071–L4076 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una línea de la cinemática ya está completa
  Cuando espero 10 s sin tocar nada
  Entonces la línea sigue en pantalla
  ```
- **Verificación:** Automática.
- **Fidelidad:** decisión de diseño: el jugador controla el ritmo.

### REQ-FLU-012 · Retroceder en las cinemáticas
- **EARS:** Mientras corre una cinemática, cuando el jugador pulsa Retroceso, el juego deberá mostrar completa la línea anterior; si está en la primera línea de una toma y la toma anterior tiene líneas y no es cartel, ir a la última línea de esa toma; y sonar un tono cuadrado de 330 Hz de 0,04 s.
- **Fuente:** `updCine()` L4049–L4052 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la primera línea de la toma 2 de la Pesadilla
  Cuando pulso Retroceso
  Entonces veo completa "Etsa era apenas un niño. Vivía con Iwia, el gigante que lo crio desde pequeño."
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-013 · Saltar una cinemática
- **EARS:** Mientras corre una cinemática, cuando el jugador pulsa Tab (o Saltar), el juego deberá terminarla y pasar a la etapa siguiente (o a los créditos si es el Final); si es La verdad y Etsa no tiene el amuleto, dárselo con 3 llamadas.
- **Fuente:** `updCine()` L4042, `endCine()` L977–L982 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la toma 1 de La verdad
  Cuando pulso Tab
  Entonces empieza el Nivel 1 y tengo el amuleto con 3 llamadas
  Dado que estoy en el Final
  Cuando pulso Tab
  Entonces empiezan los créditos
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-014 · Carteles
- **EARS:** Mientras la toma es un cartel, el juego deberá dibujar fondo negro, el texto #f4ead8 tamaño 14 centrado en y 78 y una línea de puntos #b5201c en y 100 de x 100 a 220, con opacidad min(t, duración − t); y pasar a la toma siguiente cuando se cumple la duración o, después de 0,6 s, al pulsar confirmar o clic.
- **Fuente:** `drawCine()` L3995, `updCine()` L4045 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que aparece "Pasaron muchos años..."
  Cuando no toco nada
  Entonces se ve, se desvanece y a los 3,5 s empieza el tutorial
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** con la decisión OBS-01 el único cartel de todo el juego es "Pasaron muchos años...".

### REQ-FLU-015 · Entrada de cada toma
- **EARS:** Cuando empieza una toma, el juego deberá cubrirla con negro que se desvanece linealmente en 0,4 s.
- **Fuente:** `drawCine()` L4038 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que paso a la toma siguiente
  Cuando miro los primeros 0,4 s
  Entonces la escena aparece desde negro
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-FLU-016 · Canto de Yápankam al hablar
- **EARS:** Cuando empieza una línea de Yápankam en una cinemática, el juego deberá sonar el canto de la paloma.
- **Fuente:** `updCine()` L4048 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llego a "Al fin llegaste, Etsa. Soy Yápankam."
  Cuando empieza a escribirse
  Entonces suena el canto de la paloma
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-FLU-017 · Caja de diálogo de cinemática
- **EARS:** Mientras corre una cinemática con una línea, el juego deberá dibujar una sola caja (x 4, ancho 312, pegada abajo a 4 px) con el nombre del hablante en su color arriba a la izquierda, el texto #f4ead8 tamaño 8 cada 9 px, y si el hablante no es el Narrador, su retrato de 40 × 40 a la derecha dentro de la caja separado por una línea #8a5a2a.
- **Fuente:** `dlgBoxCine()` L3800–L3825 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Iwia dice "Etsa, tengo hambre."
  Cuando miro la caja
  Entonces veo "Iwia" en rojo anaranjado y su retrato a la derecha
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-FLU-018 · Ayudas en cinemáticas
- **EARS:** Mientras corre una cinemática, el juego deberá mostrar "Tab: saltar" arriba a la derecha (solo con teclado); mientras la línea se escribe, "Shift »  Retroceso ◂  Tab saltar" (táctil: "Saltar: omitir") abajo en la caja; y con la línea completa, "Enter ▸" (táctil: "Toca ▸") en #ffd27a parpadeando 2,5 veces por s.
- **Fuente:** `drawCine()` L4037, `dlgBoxCine()` L3826–L3828 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una línea de la Pesadilla se está escribiendo
  Cuando miro la pantalla
  Entonces veo "Tab: saltar" arriba y "Shift »  Retroceso ◂  Tab saltar" en la caja
  ```
- **Verificación:** Automática (textos) + Manual.
- **Fidelidad:** —

### REQ-FLU-019 · Etiquetas ANTES y AHORA
- **EARS:** Mientras una toma tiene etiqueta, el juego deberá dibujarla arriba a la izquierda en un marco en (6, 6) de alto 15, en #ffd27a tamaño 9.
- **Fuente:** `drawCine()` L4015 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llego a la toma 1 de La verdad
  Cuando miro arriba a la izquierda
  Entonces leo "ANTES"
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-FLU-020 · Escenario y personajes de las cinemáticas
- **EARS:** Mientras corre la Pesadilla o La verdad, el juego deberá dibujar los fondos con el escenario de cinemática (árboles, matas y casas en sitios fijos, suelo en y 126), Iwia con el sprite de 16 px a 2×, la paloma grande con destellos, el haz de luz centrado en la paloma, y Etsa a 2× solo en la Pesadilla; en la toma 3 de la Pesadilla, hacer avanzar a Etsa 7 px/s con los cuadros de caminar 1–4 a 7 por s.
- **Fuente:** `drawCine()` L3996–L4014, `sceneryCine()` L3960–L3991, `jeaInCine()` L3949–L3959, `doveBig()` L653–L660, `drawIwia16()` L2165, `IW16_ST` L2149, `IW16_FR` L2155, `IP` L2205, `portraitIwia16()` L2173 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la toma 3 de la Pesadilla
  Cuando espero 2 s
  Entonces Etsa avanzó unos 14 px caminando por la selva
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** escenas idénticas a la Page.

### REQ-FLU-021 · Animación del amuleto
- **EARS:** Mientras se muestra la línea "Lleva este amuleto…", el juego deberá hacer brillar el amuleto en el cuello de la paloma 0,4 s y luego llevarlo en 1,6 s por un arco cuadrático suavizado (punto de control 42 px sobre el más alto de los extremos) hasta el pecho de Etsa, con una estela de hasta 18 puntos #ffe28a/#fff6c8 que se apagan a 1,8 por s; al llegar, dar el amuleto y 3 llamadas, un destello #fff6c8 de 0,4 s en el pecho y los tonos 784, 1046 y 1318 Hz.
- **Fuente:** `updCine()` L4055–L4070, `amuFinish()` L944–L956, `amuArcPt()` L971–L976, `drawAmulet()`/`drawPendant()` L565–L593, `drawCine()` L4017–L4036 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que llego a "Lleva este amuleto. Cuando de verdad me necesites, llámame y vendré."
  Cuando espero 2 s
  Entonces el amuleto vuela de la paloma a Etsa y destella en su pecho
  ```
- **Verificación:** Automática (estado) + Manual (animación).
- **Fidelidad:** —

### REQ-FLU-022 · Confirmar durante el vuelo del amuleto
- **EARS:** Mientras el amuleto está en vuelo, cuando el jugador confirma, el juego deberá terminar la animación (dar el amuleto con sus efectos) y pasar a la línea siguiente.
- **Fuente:** `updCine()` L4073 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el amuleto está a medio vuelo
  Cuando pulso Enter
  Entonces Etsa ya tiene el amuleto y leo "Recibiste el amuleto de Yápankam."
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-023 · Retroceder alrededor del amuleto
- **EARS:** Mientras corre La verdad, cuando el jugador retrocede, el juego deberá dejar el amuleto entregado si la línea mostrada es posterior a la del amuleto, repetir el vuelo si vuelve a la línea del amuleto sin haberlo entregado, y no mostrar vuelo en líneas anteriores.
- **Fuente:** `syncAmuCine()` L957–L961 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que ya recibí el amuleto
  Cuando retrocedo a "Lleva este amuleto…"
  Entonces el amuleto no vuelve a volar y sigo teniéndolo
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-024 · Collar de la paloma
- **EARS:** Mientras se dibuja a la paloma, el juego deberá mostrar su collar (píxeles #e8c860, #b08830, #a8e0f0 y #6eb4d2) solo si Etsa aún no tiene el amuleto; en La verdad, quitarlo cuando el amuleto sale del cuello (0,4 s después de empezar la línea del amuleto) y no mostrarlo en las líneas posteriores.
- **Fuente:** `doveCollarVis()` L640–L647, `doveFrm()` L648–L651, `DPAL`/`DPALB` L58, L638 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la toma 0 de La verdad
  Cuando miro a la paloma
  Entonces lleva un collar dorado y celeste
  Y después de que el amuleto vuela a Etsa ya no lo lleva
  ```
- **Verificación:** Automática (estado) + Manual.
- **Fidelidad:** último cambio publicado de la Page (collar).

### REQ-FLU-025 · Título del build de release
- **EARS:** El juego deberá mostrar en el build de release el título con las opciones "Jugar", "Controles" y "Leyenda e invención", sin la opción "Elegir sección (para el equipo)" ni la lista de etapas, con el marco de las opciones en (78, 76, 164 × 49) y las 3 opciones cada 13 px desde y = 82.
- **Fuente:** decisión de Luis 2026-12-06 (PEND-03); `drawTitle()` L3871–L3884; decisión de Luis 2026-12-11 (PEND-06) · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el build de release
  Cuando aparece el título
  Entonces veo "Jugar", "Controles" y "Leyenda e invención"
  Y no existe "Elegir sección (para el equipo)", ni con el teclado ni con el mouse ni en táctil
  Y el marco de las opciones mide 164 × 49 px desde (78, 76), con las opciones en y 82, 95 y 108, sin espacio vacío para una cuarta opción
  ```
- **Verificación:** Automática + Manual (marco a la vista).
- **Fidelidad:** la Page ya lo refleja (verificado): `TITLE_IDS` es [0, 2, 3] en release (L3872), el marco es `frameBox(78, 76, 164, DEBUG ? 62 : 49)` (L3880), las opciones se dibujan en y = 82 + 13·i (L3881) y la navegación recorre solo esas 3 (`update()` L4219–L4223). Si en release se llegara a la escena "Elegir sección", la Page vuelve al título con "Jugar" seleccionado (L4226). Decisión de Luis 2026-12-11 (PEND-06, cerrado): en release el marco mide 49 px de alto y las 3 opciones siguen cada 13 px desde y = 82, sin hueco vacío abajo.

### REQ-FLU-026 · Escenario de Reflexión, Encuentro y Final
- **EARS:** Mientras corre la Reflexión con las aves, el Encuentro con Iwia o el Final, el juego deberá dibujar la selva con su SC, Etsa a tamaño normal (32 px), la paloma grande en el Final y, en el Encuentro, la guarida (rocas #16121a, 6 huesos #c8bca8 y destellos de relámpago) con Iwia en su sprite de 16 px a 2×.
- **Fuente:** `drawCine()` L3993–L4010, `iwV16()` L2157 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el Encuentro con Iwia
  Cuando miro la escena
  Entonces veo el cielo de tormenta, rocas oscuras, huesos y a Iwia a la derecha
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** escenas idénticas a la Page.

### REQ-FLU-027 · Del Final a los créditos
- **EARS:** Cuando termina la cinemática Final (por avanzar la última línea o con Tab), el juego deberá pasar a los créditos y sonar un tono triangular de 523 Hz de 0,6 s.
- **Fuente:** `endCine()` L978–L979 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en la última línea del Final ("Que nunca vuelva el silencio.")
  Cuando la completo y avanzo
  Entonces empiezan los créditos
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-028 · Pantalla de créditos
- **EARS:** Mientras están los créditos, el juego deberá dibujar la selva SC(1, 0.35, 12, 2, false, 2, false) oscurecida 45 % y hacer subir las líneas de la tabla "Créditos" a 30 px/s desde el borde inferior, cada 12 px, centradas (la primera en tamaño 12 y las que están en mayúsculas en #ffd27a; el resto en #f4ead8 tamaño 8); al pasar la última, mostrar "Tu tiempo: {m:ss} · Aves rescatadas: {n}/10 · Nivel {nivel}" en #a8e8b0 (y ≥ 70); y arriba a la derecha "Enter: volver al título" (táctil: "Toca: volver al título").
- **Fuente:** `drawCredits()` L4112–L4118, `CREDITS` L495 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empiezan los créditos
  Cuando espero a que pasen todas las líneas
  Entonces leo "Gracias por jugar" y luego "Tu tiempo: …" con mis aves y mi nivel
  ```
- **Verificación:** Automática (textos) + Manual (desplazamiento).
- **Fidelidad:** textos literales. La música del título suena también en los créditos (ver 02). La grafía "Lisneiry Torres" quedó confirmada por Luis el 2026-12-11 (OBS-26) y se copia exacta.

### REQ-FLU-029 · Salir de los créditos
- **EARS:** Mientras están los créditos, cuando el jugador pulsa Enter o Esc, o hace clic después de 2 s, el juego deberá volver al título con "Jugar" seleccionado.
- **Fuente:** `update()` L4235 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy en los créditos desde hace 1 s
  Cuando hago clic
  Entonces sigo en los créditos
  Cuando pulso Enter
  Entonces vuelvo al título con "Jugar" seleccionado
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-FLU-030 · Avance entre etapas
- **EARS:** Cuando termina una etapa, el juego deberá pasar a la siguiente de la tabla "Secuencia de etapas": tras un nivel o el mini jefe, primero el campamento (ver 13); tras una cinemática distinta del Final, directamente; tras vencer a Iwia, al Final (ver 12g).
- **Fuente:** `completeStage()` L917–L929 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que abro la jaula del mini jefe y llego a la salida
  Cuando paso el campamento
  Entonces empieza la Reflexión con las aves
  Dado que termina el Encuentro con Iwia
  Entonces empieza la Pelea con Iwia
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

## Propiedades e invariantes

- **P-FLU-01 (causalidad):** jugando desde "Jugar", cada etapa solo empieza después de terminar la anterior de la secuencia (salvo con "Elegir sección" en el build de depuración).
- **P-FLU-02 (seguridad):** reintentar una etapa nunca conserva lo ganado dentro de ese intento.
- **P-FLU-03 (acotación):** en una cinemática nunca se muestra más de una línea a la vez.
- **P-FLU-04 (seguridad):** ninguna subida de nivel pendiente se pierde al cambiar de etapa: si hay n subidas pendientes al cambiar de etapa, el jugador recibe después exactamente n elecciones de mejora.
- **P-FLU-05 (seguridad):** en el build de release no existe "Elegir sección" ni forma de empezar una etapa distinta de la primera (salvo con el progreso normal).

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Título: "ETSA" | tamaño 30, y 16, #ffd27a | — | L3878 | Vigente |
| Título: opciones | marco (78, 76, 164 × 62); cada 13 px desde y 82 | px | L3880–L3881 | Vigente |
| Título del build de release (3 opciones) | marco (78, 76, 164 × 49); opciones cada 13 px desde y 82 | px | decisión de Luis 2026-12-11 (PEND-06); L3880 | Vigente |
| Elegir sección: filas | cada 11 px desde y 20; marco (4, 2, 312 × 176) | px | L3886–L3888 | Vigente |
| Progreso simulado | fórmula de REQ-FLU-004; ver tabla por etapa | — | L891–L904 | Vigente |
| Escritura | 45 caracteres/s; Shift ×3 | — | L4047, L4053 | Vigente |
| Cartel "Pasaron muchos años..." | 3,5 | s | L412 | Vigente |
| Cartel "AMAZONÍA BAJA" (cinemática 3) | eliminado | — | L420; decisión OBS-01 (ya reflejado en la Page) | Vigente |
| Confirmar en cartel tras | 0,6 | s | L4045 | Vigente |
| Entrada de toma | 0,4 s desde negro | s | L4038 | Vigente |
| Etsa caminando (toma 3) | 7 px/s; cuadros 1–4 a 7 por s | — | L4005 | Vigente |
| Amuleto: brillo / vuelo | 0,4 s / 1,6 s | s | L4057–L4065 | Vigente |
| Amuleto: punto de control | 42 px sobre el extremo más alto | px | L973 | Vigente |
| Amuleto: estela | 18 puntos; se apagan 1,8 por s | — | L4063, L4069 | Vigente |
| Amuleto: destello y tonos | 0,4 s; 784, 1046, 1318 Hz | — | L951–L954 | Vigente |
| Tono de retroceso | 330 Hz cuadrada 0,04 s | — | L4051 | Vigente |
| Créditos: desplazamiento | 30 px/s; 12 px por línea; clic tras 2 s | — | L4114–L4115, L4235 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Ritmo | Cinemáticas | Se leen a mi ritmo y se pueden saltar | Se sienten largas o avanzan solas |
| Narrativa | Reflexión, Encuentro y Final | Cierran la historia con sentido | Se sienten sueltas o repetidas |
| Feel | Entrega del amuleto | El vuelo y el destello se sienten como un regalo | Pasa desapercibido |
| Legibilidad | Textos de las cinemáticas | Cada línea cabe y se lee completa | Líneas cortadas |
| Legibilidad | Título y menús | Se entiende qué hace cada opción | Opciones confusas |

## Checklist de fidelidad al prototipo

- [ ] Mismas tomas, fondos, personajes y líneas en el mismo orden (sin el cartel final de La verdad).
- [ ] Mismos carteles y duraciones.
- [ ] Misma animación del amuleto.
- [ ] Mismo título (en depuración con "Elegir sección"; en release sin ella) y páginas de información.
- [ ] En "Elegir sección" se pueden elegir las 13 etapas con el progreso simulado de la Page.
- [ ] Créditos con las mismas líneas, en el mismo orden.
- [ ] La verdad termina en la toma 4, sin cartel final.
- [ ] Mismo orden de etapas y punto de guardado.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-FLU-001 | `drawTitle()` L3871–L3884, `scenery()` L2117–L2132 | Gherkin REQ-FLU-001 | — | Ambas |
| REQ-FLU-002 | `update()` L4218–L4224 | Gherkin REQ-FLU-002 | — | Automática |
| REQ-FLU-003 | `drawSelect()` L3885–L3890, `update()` L4227–L4233 | Gherkin REQ-FLU-003 | P-FLU-01 | Automática |
| REQ-FLU-004 | `preset()` L891–L904 | Gherkin REQ-FLU-004 | P-FLU-01 | Automática |
| REQ-FLU-005 | `drawInfo()` L3930–L3939, `helpRows()` L3899, `INFO[0]` L3892, `INFOT` L442 | Gherkin REQ-FLU-005 | — | Ambas |
| REQ-FLU-006 | `drawInfo()` L3935–L3939, `INFO[1]` L3893 | Gherkin REQ-FLU-006 | — | Automática |
| REQ-FLU-007 | `update()` L4234 (`TITLE_IDS.indexOf(infoPage ? 3 : 2)`) | Gherkin REQ-FLU-007 | — | Automática |
| REQ-FLU-008 | `goStage()` L907, `restartStage()` L916 | Gherkin REQ-FLU-008 | P-FLU-02 | Automática |
| REQ-FLU-009 | `startStage()` L908–L915 (sin `pendLv = 0`; `sayQs.length = 0` L909), `updCamp()` L4097–L4100, `update()` L4246; decisión de Luis 2026-12-06 (OBS-15); decisión de Luis 2026-12-11 (PEND-11) | Gherkin REQ-FLU-009 | P-FLU-04 | Automática |
| REQ-FLU-010 | `CINE` L405–L430; decisión de Luis 2026-12-06 (OBS-01) | Gherkin REQ-FLU-010 | — | Ambas |
| REQ-FLU-011 | `updCine()` L4047, L4071–L4076 | Gherkin REQ-FLU-011 | — | Automática |
| REQ-FLU-012 | `updCine()` L4049–L4052 | Gherkin REQ-FLU-012 | — | Automática |
| REQ-FLU-013 | `updCine()` L4042, `endCine()` L977–L982 | Gherkin REQ-FLU-013 | — | Automática |
| REQ-FLU-014 | `drawCine()` L3995, `updCine()` L4045 | Gherkin REQ-FLU-014 | — | Ambas |
| REQ-FLU-015 | `drawCine()` L4038 | Gherkin REQ-FLU-015 | — | Manual |
| REQ-FLU-016 | `updCine()` L4048 | Gherkin REQ-FLU-016 | — | Manual |
| REQ-FLU-017 | `dlgBoxCine()` L3800–L3825 | Gherkin REQ-FLU-017 | — | Manual |
| REQ-FLU-018 | `drawCine()` L4037, `dlgBoxCine()` L3826–L3828 | Gherkin REQ-FLU-018 | — | Ambas |
| REQ-FLU-019 | `drawCine()` L4015 | Gherkin REQ-FLU-019 | — | Manual |
| REQ-FLU-020 | `drawCine()` L3996–L4014, `sceneryCine()` L3960–L3991, `jeaInCine()` L3949–L3959, `doveBig()` L653–L660, `drawIwia16()` L2165, `IW16_ST` L2149, `IW16_FR` L2155, `IP` L2205, `portraitIwia16()` L2173 | Gherkin REQ-FLU-020 | — | Manual |
| REQ-FLU-021 | `updCine()` L4055–L4070, `amuFinish()` L944–L956, `amuArcPt()` L971–L976, `drawAmulet()`/`drawPendant()` L565–L593, `drawCine()` L4017–L4036 | Gherkin REQ-FLU-021 | — | Ambas |
| REQ-FLU-022 | `updCine()` L4073 | Gherkin REQ-FLU-022 | — | Automática |
| REQ-FLU-023 | `syncAmuCine()` L957–L961 | Gherkin REQ-FLU-023 | — | Automática |
| REQ-FLU-024 | `doveCollarVis()` L640–L647, `doveFrm()` L648–L651, `DPAL`/`DPALB` L58, L638 | Gherkin REQ-FLU-024 | — | Ambas |
| REQ-FLU-025 | decisión de Luis 2026-12-06 (PEND-03); `drawTitle()` L3871–L3884; decisión de Luis 2026-12-11 (PEND-06) | Gherkin REQ-FLU-025 | P-FLU-05 | Ambas |
| REQ-FLU-026 | `drawCine()` L3993–L4010, `iwV16()` L2157 | Gherkin REQ-FLU-026 | — | Manual |
| REQ-FLU-027 | `endCine()` L978–L979 | Gherkin REQ-FLU-027 | — | Automática |
| REQ-FLU-028 | `drawCredits()` L4112–L4118, `CREDITS` L495 | Gherkin REQ-FLU-028 | — | Ambas |
| REQ-FLU-029 | `update()` L4235 | Gherkin REQ-FLU-029 | — | Automática |
| REQ-FLU-030 | `completeStage()` L917–L929 | Gherkin REQ-FLU-030 | P-FLU-01 | Automática |

## Certificación del desarrollador

Definición de terminado de la parte FLU: los 30 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 5 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 30 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
