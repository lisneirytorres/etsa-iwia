# Matriz 14 con resultados (fase final)

Generada por `tools/matriz_resultados.py` a partir de la matriz 14, de las citas de
requisitos en los comentarios de `test/` y del último reporte de GdUnit4 (`reports/report_269`).
Un caso no probado cuenta como no pasa (DOD-01). Las pruebas manuales quedan pendientes:
las hace una persona que no hizo el desarrollo (DOD-05), también en un celular real (DOD-09).

## Resumen

| Resultado | Requisitos |
|---|---|
| Pasa (automática) | 274 |
| Automática: pasa · Manual: pendiente | 54 |
| Manual: pendiente | 64 |
| Pendiente de decisión | 0 |
| No probado | 0 |
| No pasa | 0 |
| **Total** | **392** |

Propiedades citadas por alguna prueba: 60 de 87.

## Por archivo

| Archivo | Requisitos | Automática en pasa | Manual pendiente | Pendiente de decisión | No probado o no pasa |
|---|---|---|---|---|---|
| 01-alcance-y-vision.md | 10 | 7 | 7 | 0 | 0 |
| 02-presentacion-tecnica.md | 49 | 37 | 22 | 0 | 0 |
| 03-controles.md | 29 | 23 | 8 | 0 | 0 |
| 04-jugador.md | 21 | 18 | 5 | 0 | 0 |
| 05-combate-y-armas.md | 25 | 21 | 6 | 0 | 0 |
| 06-objetos-y-recursos.md | 16 | 13 | 4 | 0 | 0 |
| 07-aves-y-yapankam.md | 30 | 27 | 5 | 0 | 0 |
| 08-enemigos.md | 17 | 13 | 6 | 0 | 0 |
| 09-ui-hud-y-textos.md | 29 | 22 | 14 | 0 | 0 |
| 10-flujo-menus-y-cinematicas.md | 30 | 24 | 15 | 0 | 0 |
| 11-tutorial.md | 17 | 16 | 3 | 0 | 0 |
| 12-nivel-4-1-rio-crecido.md | 6 | 5 | 1 | 0 | 0 |
| 12a-reglas-comunes-de-niveles.md | 19 | 16 | 4 | 0 | 0 |
| 12b-nivel-2.md | 6 | 5 | 1 | 0 | 0 |
| 12c-nivel-3.md | 4 | 4 | 0 | 0 | 0 |
| 12d-mini-jefe-emboscado-de-corteza.md | 19 | 17 | 6 | 0 | 0 |
| 12e-nivel-5.md | 7 | 6 | 1 | 0 | 0 |
| 12f-nivel-6-meganivel.md | 7 | 7 | 0 | 0 | 0 |
| 12g-pelea-con-iwia.md | 35 | 32 | 7 | 0 | 0 |
| 13-campamento-y-progresion.md | 16 | 15 | 3 | 0 | 0 |

## Por requisito

| REQ | Título | Verificación | Resultado | Pruebas |
|---|---|---|---|---|
| REQ-ALC-001 | Secuencia de etapas | Ambas | Automática: pasa · Manual: pendiente | `test_fase_final_e2e.gd` |
| REQ-ALC-002 | Nombres de etapa literales | Automática | Pasa (automática) | `test_data_values.gd` |
| REQ-ALC-003 | Lo que viene de la leyenda | Ambas | Automática: pasa · Manual: pendiente | `test_data_values.gd` |
| REQ-ALC-004 | Lo inventado para el juego | Manual | Manual: pendiente | — |
| REQ-ALC-005 | Aves reales | Automática | Pasa (automática) | `test_data_values.gd` |
| REQ-ALC-006 | Sin recursos de terceros | Manual | Manual: pendiente | — |
| REQ-ALC-007 | Textos sobre cultura shuar con respeto | Manual | Manual: pendiente | — |
| REQ-ALC-008 | Plataformas de la entrega | Ambas | Automática: pasa · Manual: pendiente | `test_game_scene.gd` |
| REQ-ALC-009 | Build de depuración y build de release | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-ALC-010 | Contenido modificable | Ambas | Automática: pasa · Manual: pendiente | `test_datos_editables.gd` |
| REQ-TEC-001 | Resolución nativa | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-TEC-002 | Tamaño de tile y de personajes | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-TEC-003 | Escalado con vecino más cercano | Ambas | Automática: pasa · Manual: pendiente | `test_touch_layout.gd` |
| REQ-TEC-004 | Escala entera en escritorio | Gherkin REQ-TEC-004 | Pasa (automática) | `test_touch_layout.gd` |
| REQ-TEC-005 | Escala fraccional en pantallas ajustadas o táctiles | Manual | Manual: pendiente | `test_touch_layout.gd` |
| REQ-TEC-006 | Márgenes laterales para controles táctiles | Ambas | Automática: pasa · Manual: pendiente | `test_touch_layout.gd` |
| REQ-TEC-007 | Pantalla vertical en táctil | Manual | Manual: pendiente | `test_touch_layout.gd` |
| REQ-TEC-008 | Paso de tiempo acotado | Automática | Pasa (automática) | `test_game_clock.gd` |
| REQ-TEC-009 | Congelamiento por impacto (hit-stop) | Automática | Pasa (automática) | `test_game_clock.gd` |
| REQ-TEC-010 | Temblor de cámara | Automática | Pasa (automática) | `test_screen_shake.gd` |
| REQ-TEC-011 | Fuente de píxeles propia | Ambas | Automática: pasa · Manual: pendiente | `test_pixel_font.gd` |
| REQ-TEC-012 | Caracteres sin glifo propio | Automática | Pasa (automática) | `test_pixel_font.gd` |
| REQ-TEC-013 | Ajuste de líneas por palabras | Automática | Pasa (automática) | `test_pixel_font.gd` |
| REQ-TEC-014 | Audio sintetizado | Ambas | Automática: pasa · Manual: pendiente | `test_synth.gd` |
| REQ-TEC-015 | Audio tras la primera interacción | Manual | Manual: pendiente | `test_synth.gd` |
| REQ-TEC-016 | Silencio con M | Ambas | Automática: pasa · Manual: pendiente | `test_synth.gd` |
| REQ-TEC-017 | Música por escena | Manual | Manual: pendiente | `test_synth.gd` |
| REQ-TEC-018 | Pausa al perder el foco | Manual | Manual: pendiente | — |
| REQ-TEC-019 | Sin menú contextual ni desplazamiento | Manual | Manual: pendiente | — |
| REQ-TEC-020 | Partículas y textos flotantes acotados | Automática | Pasa (automática) | `test_pools.gd` |
| REQ-TEC-021 | Generador pseudoaleatorio con semilla para mapas | Automática | Pasa (automática) | `test_map_gen.gd`, `test_seeded_rng.gd` |
| REQ-TEC-022 | Orden de dibujo por profundidad | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-TEC-023 | Copas de árboles encima de los personajes | Manual | Manual: pendiente | — |
| REQ-TEC-024 | Cámara que sigue a Etsa | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-TEC-025 | Sprites desde cadenas de píxeles | Automática | Pasa (automática) | `test_sprites.gd` |
| REQ-TEC-026 | Destello blanco y parpadeo de Etsa | Manual | Manual: pendiente | — |
| REQ-TEC-027 | Sin ganchos de prueba en el build de release | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-028 | Gancho: leer el estado de la partida | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-029 | Gancho: leer el mapa | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-030 | Gancho: leer jugador, partida y entidades | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-031 | Gancho: saltar a una etapa y mover a Etsa | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-032 | Gancho: forzar eventos de la partida | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-033 | Gancho: tutorial y cinemáticas | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-034 | Gancho: controles táctiles | Automática | Pasa (automática) | `test_debug_hooks.gd` |
| REQ-TEC-040 | Gancho: niveles y pelea con Iwia | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-TEC-035 | Rugido y gruñido de Iwia | Manual | Manual: pendiente | — |
| REQ-TEC-036 | Aleteo al revivir un ave | Manual | Manual: pendiente | — |
| REQ-TEC-037 | Pasos sobre hojas | Ambas | Automática: pasa · Manual: pendiente | `test_movimiento_fase_final.gd` |
| REQ-TEC-038 | Goteo de selva en el Nivel 2 | Manual | Manual: pendiente | — |
| REQ-TEC-039 | Crepitar de fuego en cinemáticas | Manual | Manual: pendiente | — |
| REQ-TEC-041 | Contenido separado de la lógica | Ambas | Automática: pasa · Manual: pendiente | `test_datos_editables.gd` |
| REQ-TEC-042 | Personajes y sus parámetros en datos | Automática | Pasa (automática) | `test_datos_editables.gd` |
| REQ-TEC-043 | Diálogos y textos en datos | Automática | Pasa (automática) | `test_datos_editables.gd` |
| REQ-TEC-044 | Escenas, niveles y mapas en datos | Automática | Pasa (automática) | `test_datos_editables.gd` |
| REQ-TEC-045 | Obstáculos, objetos y armas en datos | Automática | Pasa (automática) | `test_datos_editables.gd` |
| REQ-TEC-046 | Agregar contenido sin tocar la lógica | Automática | Pasa (automática) | `test_datos_editables.gd` |
| REQ-TEC-047 | Datos iniciales fieles al prototipo | Ambas | Automática: pasa · Manual: pendiente | `test_datos.gd` |
| REQ-TEC-048 | Cambiar los datos se refleja sin tocar la lógica | Ambas | Automática: pasa · Manual: pendiente | `test_datos.gd`, `test_datos_editables.gd` |
| REQ-TEC-049 | Archivo de datos faltante o valor inválido | Ambas | Automática: pasa · Manual: pendiente | `test_datos.gd` |
| REQ-CTL-001 | Moverse con WASD o flechas | Automática | Pasa (automática) | `test_input_movement.gd` |
| REQ-CTL-002 | Apuntar con el mouse | Ambas | Automática: pasa · Manual: pendiente | `test_input_movement.gd` |
| REQ-CTL-003 | Vuelta de la puntería a la dirección de Etsa | Automática | Pasa (automática) | `test_decisiones_cerradas.gd` |
| REQ-CTL-004 | Puntería automática | Automática | Pasa (automática) | `test_decisiones_cerradas.gd`, `test_dod_gaps.gd` |
| REQ-CTL-005 | Atacar | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-006 | Cambiar de arma | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-007 | Levantar el Tantar | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-008 | Hablar con E | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-026 | Abrir con F | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-CTL-027 | Cosechar con G | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-CTL-028 | Revivir con R | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-CTL-029 | Tecla equivocada cerca de algo | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-CTL-009 | Comer con Z | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-010 | Recargar con C en niveles, mini jefe y pelea final | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-011 | Llamar a Yápankam con V | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-012 | Dash bloqueado antes del ermitaño | Automática | Pasa (automática) | `test_input_actions.gd`, `test_nivel.gd` |
| REQ-CTL-013 | Pausa | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-014 | Teclas de diálogo y cinemática | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-015 | Guarda tras cerrar un diálogo | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-016 | Pulsaciones sin autorrepetición | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-017 | Activar el modo táctil | Manual | Manual: pendiente | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-018 | Joystick flotante | Manual | Manual: pendiente | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-019 | Botones táctiles de la vista desde arriba | Ambas | Automática: pasa · Manual: pendiente | `test_touch_layout.gd` |
| REQ-CTL-020 | Tamaño mínimo de botón táctil | Automática | Pasa (automática) | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-021 | Aspecto de los botones táctiles | Manual | Manual: pendiente | `test_touch_layout.gd` |
| REQ-CTL-022 | Botón Saltar en diálogos y cinemáticas | Manual | Manual: pendiente | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-023 | Toque normal como clic | Manual | Manual: pendiente | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-024 | Resaltado del botón del que se habla | Manual | Manual: pendiente | `test_touch_layout.gd` |
| REQ-CTL-025 | Textos según el modo de control | Automática | Pasa (automática) | `test_input_movement.gd` |
| REQ-JUG-001 | Valores iniciales de una partida nueva | Automática | Pasa (automática) | `test_run_state.gd` |
| REQ-JUG-002 | Velocidad base | Automática | Pasa (automática) | `test_player_move.gd` |
| REQ-JUG-003 | Velocidad con el Tantar | Automática | Pasa (automática) | `test_player_move.gd` |
| REQ-JUG-004 | Sin moverse al soplar | Automática | Pasa (automática) | `test_player_move.gd` |
| REQ-JUG-005 | Colisión con el mapa | Automática | Pasa (automática) | `test_player_move.gd` |
| REQ-JUG-006 | Orientación | Automática | Pasa (automática) | `test_player_move.gd` |
| REQ-JUG-007 | Animación de Etsa | Ambas | Automática: pasa · Manual: pendiente | `test_player_move.gd` |
| REQ-JUG-008 | Dibujo del arma en mano | Manual | Manual: pendiente | — |
| REQ-JUG-009 | Collar del amuleto | Manual | Manual: pendiente | — |
| REQ-JUG-010 | Recibir daño | Ambas | Automática: pasa · Manual: pendiente | `test_player_damage.gd` |
| REQ-JUG-011 | Invulnerabilidad | Automática | Pasa (automática) | `test_player_damage.gd` |
| REQ-JUG-012 | Sin daño en el tutorial | Automática | Pasa (automática) | `test_player_damage.gd` |
| REQ-JUG-013 | Derrota | Automática | Pasa (automática) | `test_player_damage.gd` |
| REQ-JUG-014 | Reintento desde el inicio de la etapa | Automática | Pasa (automática) | `test_run_state.gd` |
| REQ-JUG-015 | Resistencia del Tantar | Automática | Pasa (automática) | `test_player_move.gd` |
| REQ-JUG-016 | Curación | Automática | Pasa (automática) | `test_player_damage.gd` |
| REQ-JUG-017 | Sombra bajo Etsa | Manual | Manual: pendiente | — |
| REQ-JUG-018 | Tiempo de partida | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-JUG-019 | Dash | Automática | Pasa (automática) | `test_movimiento_fase_final.gd` |
| REQ-JUG-020 | Velocidad sobre espinas del suelo | Automática | Pasa (automática) | `test_movimiento_fase_final.gd` |
| REQ-JUG-021 | Pasar troncos bajos con dash | Automática | Pasa (automática) | `test_movimiento_fase_final.gd` |
| REQ-CMB-001 | Disparo de dardo | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-002 | Sin dardos | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-003 | Recarga automática en el tutorial | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-004 | Recarga manual en niveles y mini jefe | Ambas | Automática: pasa · Manual: pendiente | `test_combat_ranged.gd` |
| REQ-CMB-005 | Aviso de recarga al entrar al Nivel 1 | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-006 | Aviso fijo la primera vez sin dardos | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-007 | Aviso parpadeante sin dardos | Manual | Manual: pendiente | `test_combat_ranged.gd` |
| REQ-CMB-008 | Choque del dardo | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-009 | Golpe de Nanki | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-010 | El Nanki rompe proyectiles | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-011 | Fórmula de daño | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-012 | Efectos del golpe crítico | Ambas | Automática: pasa · Manual: pendiente | `test_combat_melee.gd` |
| REQ-CMB-013 | Reacción del enemigo golpeado | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-014 | Barra de vida del enemigo | Manual | Manual: pendiente | — |
| REQ-CMB-015 | Bloqueo cuerpo a cuerpo | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-CMB-016 | Bloqueo de proyectiles | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-017 | Parada | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-018 | Proyectil enemigo sin bloqueo | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-019 | Daño en el tiempo | Automática | Pasa (automática) | `test_combat_melee.gd` |
| REQ-CMB-020 | Aspecto de los proyectiles | Manual | Manual: pendiente | — |
| REQ-CMB-022 | Racha: sumar | Automática | Pasa (automática) | `test_lateral_combate.gd`, `test_nivel.gd` |
| REQ-CMB-023 | Racha: avisos | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-CMB-024 | Racha: perder | Automática | Pasa (automática) | `test_lateral_combate.gd`, `test_nivel.gd` |
| REQ-CMB-025 | Racha: reinicio por etapa | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-CMB-021 | Aspecto del Tantar levantado | Manual | Manual: pendiente | — |
| REQ-OBJ-001 | Chontaduro que cae de enemigos | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-002 | Recoger chontaduro | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-003 | Chontaduro que se pierde | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-004 | Aspecto del chontaduro | Manual | Manual: pendiente | — |
| REQ-OBJ-005 | Cosechar palmera de chonta | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-006 | Comer chontaduro | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-007 | Contador de chontaduros en el HUD | Manual | Manual: pendiente | — |
| REQ-OBJ-008 | Pista de interacción | Ambas | Automática: pasa · Manual: pendiente | `test_mechanisms.gd` |
| REQ-OBJ-009 | Cofre visible del Nivel 2 | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-011 | Abrir el cofre | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-018 | Signo de exclamación | Manual | Manual: pendiente | — |
| REQ-OBJ-019 | Garza: diálogo | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-OBJ-020 | Garza: darle un chontaduro | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-OBJ-021 | Garza: otras respuestas | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-OBJ-022 | Altar: diálogo | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-OBJ-023 | Altar: respuestas | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-AVE-001 | Plumas de cada nivel | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-002 | Aspecto de la pluma | Manual | Manual: pendiente | `test_birds.gd` |
| REQ-AVE-003 | Soplar la pluma | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-004 | Progreso visible y pérdida al soltar | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-005 | Revivir un ave | Ambas | Automática: pasa · Manual: pendiente | `test_birds.gd` |
| REQ-AVE-006 | Mensaje al revivir | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-007 | Bono de la ronda de recortes | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-008 | Se abre la salida | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-009 | Canto de cada especie | Manual | Manual: pendiente | `test_birds.gd` |
| REQ-AVE-010 | Amuleto de Yápankam | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-AVE-011 | Llamar a Yápankam sin amuleto o sin llamadas | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-012 | Ayuda de Yápankam en la vista desde arriba | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-013 | Mensaje tras la ayuda | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-014 | Revelación de 12 s | Manual | Manual: pendiente | — |
| REQ-AVE-015 | Camino abierto por Yápankam | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-016 | Ranura V del HUD | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-AVE-017 | Contador de aves | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-018 | Pantalla "Mis aves" | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-AVE-019 | Navegar "Mis aves" | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-AVE-020 | Códices de la paloma y las aves al entrar a un nivel | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-AVE-021 | El ermitaño da el dash al revivir | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-AVE-022 | El carpintero da velocidad de ataque al revivir | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-AVE-023 | Entrega de dones al terminar la etapa | Automática | Pasa (automática) | `test_huecos_matriz.gd` |
| REQ-AVE-024 | Don del guacamayo: escudo de plumas | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-AVE-025 | Don del mirlo: defensa | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-AVE-026 | Dones del vencejo y del hoacín: velocidad | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-AVE-027 | Don del tucán: ataque | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-AVE-028 | Don del halcón: ave cazadora | Automática | Pasa (automática) | `test_acompanantes.gd` |
| REQ-AVE-029 | Don de la eufonia: frutos que curan | Automática | Pasa (automática) | `test_acompanantes.gd` |
| REQ-AVE-030 | Don del hoacín: olor que frena | Automática | Pasa (automática) | `test_dones_aves.gd` |
| REQ-ENE-001 | Estadísticas base | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-002 | Enemigos debilitados en el tutorial | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-003 | Sombra | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-004 | Murciélago: acercarse ondulando | Ambas | Automática: pasa · Manual: pendiente | `test_enemies.gd` |
| REQ-ENE-005 | Murciélago: picada | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-006 | Espinero: disparo | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-010 | Movimiento por el mapa | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-011 | Daño por contacto | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-014 | Muerte de un enemigo | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-015 | Dibujo de la sombra | Manual | Manual: pendiente | — |
| REQ-ENE-016 | Dibujo del murciélago y del espinero | Manual | Manual: pendiente | — |
| REQ-ENE-017 | Sombra, destello y aturdido | Manual | Manual: pendiente | — |
| REQ-ENE-018 | Guardián: perseguir y cargar | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-ENE-019 | Guardián: punto débil | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-ENE-020 | Dibujo del guardián | Manual | Manual: pendiente | — |
| REQ-ENE-021 | Enemigos de la Amazonía Alta | Automática | Pasa (automática) | `test_reglas_fase_final.gd` |
| REQ-ENE-022 | Enemigos élite | Ambas | Automática: pasa · Manual: pendiente | `test_reglas_fase_final.gd` |
| REQ-UI-001 | Marco de los cuadros | Manual | Manual: pendiente | — |
| REQ-UI-002 | Botón Menú y reloj | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-003 | Panel inferior: arma | Manual | Manual: pendiente | — |
| REQ-UI-004 | Barra de vida | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-005 | Dardos en el panel | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-006 | Barra de experiencia | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-007 | Ranuras de habilidades | Manual | Manual: pendiente | — |
| REQ-UI-008 | Minimapa | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-009 | Cartel superior del nivel | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-010 | Mensajes de aviso | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-011 | Cartel grande de región | Manual | Manual: pendiente | — |
| REQ-UI-012 | Flecha guía | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-013 | Textos flotantes | Manual | Manual: pendiente | — |
| REQ-UI-014 | Retratos | Manual | Manual: pendiente | `test_dialogo.gd` |
| REQ-UI-015 | Capa de códice | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-016 | Pie del códice sin texto inventado | Automática | Pasa (automática) | `test_decisiones_cerradas.gd` |
| REQ-UI-017 | Cola de códices | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-018 | Orden de capas en cada cuadro | Automática | Pasa (automática) | `test_overlays.gd` |
| REQ-UI-019 | Pantalla de pausa | Ambas | Automática: pasa · Manual: pendiente | `test_overlays.gd` |
| REQ-UI-020 | Navegar la pausa | Automática | Pasa (automática) | `test_overlays.gd` |
| REQ-UI-021 | Acciones de la pausa | Automática | Pasa (automática) | `test_overlays.gd` |
| REQ-UI-022 | Pantalla de derrota | Ambas | Automática: pasa · Manual: pendiente | `test_overlays.gd` |
| REQ-UI-023 | Pie del códice con texto inventado | Automática | Pasa (automática) | `test_decisiones_cerradas.gd` |
| REQ-UI-024 | Indicador de racha | Ambas | Automática: pasa · Manual: pendiente | `test_movimiento_fase_final.gd` |
| REQ-UI-025 | Caja de diálogo del juego | Manual | Manual: pendiente | `test_dialogo.gd` |
| REQ-UI-026 | Leer un diálogo del juego | Automática | Pasa (automática) | `test_dialogo.gd` |
| REQ-UI-027 | Opciones de un diálogo | Automática | Pasa (automática) | `test_dialogo.gd` |
| REQ-UI-028 | Diálogo automático | Automática | Pasa (automática) | `test_dialogo.gd` |
| REQ-UI-029 | Ayuda del primer diálogo | Automática | Pasa (automática) | `test_dialogo.gd` |
| REQ-FLU-001 | Pantalla de título | Ambas | Automática: pasa · Manual: pendiente | `test_flow.gd` |
| REQ-FLU-002 | Navegar el título | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-003 | Elegir sección (solo depuración) | Automática | Pasa (automática) | `test_decisiones_cerradas.gd`, `test_flow.gd` |
| REQ-FLU-004 | Progreso simulado | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-005 | Página de controles | Ambas | Automática: pasa · Manual: pendiente | `test_flow.gd` |
| REQ-FLU-006 | Página Leyenda e invención | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-007 | Volver de las páginas de información | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-008 | Punto de guardado por etapa | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-009 | Inicio limpio de etapa | Automática | Pasa (automática) | `test_decisiones_cerradas.gd`, `test_flow.gd` |
| REQ-FLU-010 | Líneas de las cinemáticas | Ambas | Automática: pasa · Manual: pendiente | `test_cinematic.gd`, `test_data_values.gd` |
| REQ-FLU-011 | Avanzar en las cinemáticas | Automática | Pasa (automática) | `test_cinematic.gd` |
| REQ-FLU-012 | Retroceder en las cinemáticas | Automática | Pasa (automática) | `test_cinematic.gd` |
| REQ-FLU-013 | Saltar una cinemática | Automática | Pasa (automática) | `test_cinematic.gd` |
| REQ-FLU-014 | Carteles | Ambas | Automática: pasa · Manual: pendiente | `test_cinematic.gd` |
| REQ-FLU-015 | Entrada de cada toma | Manual | Manual: pendiente | `test_cinematic.gd` |
| REQ-FLU-016 | Canto de Yápankam al hablar | Manual | Manual: pendiente | `test_cinematic.gd` |
| REQ-FLU-017 | Caja de diálogo de cinemática | Manual | Manual: pendiente | — |
| REQ-FLU-018 | Ayudas en cinemáticas | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-FLU-019 | Etiquetas ANTES y AHORA | Manual | Manual: pendiente | — |
| REQ-FLU-020 | Escenario y personajes de las cinemáticas | Manual | Manual: pendiente | — |
| REQ-FLU-021 | Animación del amuleto | Ambas | Automática: pasa · Manual: pendiente | `test_cinematic.gd` |
| REQ-FLU-022 | Confirmar durante el vuelo del amuleto | Automática | Pasa (automática) | `test_cinematic.gd` |
| REQ-FLU-023 | Retroceder alrededor del amuleto | Automática | Pasa (automática) | `test_cinematic.gd` |
| REQ-FLU-024 | Collar de la paloma | Ambas | Automática: pasa · Manual: pendiente | `test_cinematic.gd` |
| REQ-FLU-025 | Título del build de release | Ambas | Automática: pasa · Manual: pendiente | `test_decisiones_cerradas.gd`, `test_flow.gd` |
| REQ-FLU-026 | Escenario de Reflexión, Encuentro y Final | Manual | Manual: pendiente | — |
| REQ-FLU-027 | Del Final a los créditos | Automática | Pasa (automática) | `test_fase_final_e2e.gd` |
| REQ-FLU-028 | Pantalla de créditos | Ambas | Automática: pasa · Manual: pendiente | `test_movimiento_fase_final.gd` |
| REQ-FLU-029 | Salir de los créditos | Automática | Pasa (automática) | `test_movimiento_fase_final.gd` |
| REQ-FLU-030 | Avance entre etapas | Automática | Pasa (automática) | `test_fase_final_e2e.gd`, `test_juego_fase_final.gd` |
| REQ-TUT-001 | Mapa del tutorial | Ambas | Automática: pasa · Manual: pendiente | `test_map_gen.gd` |
| REQ-TUT-002 | Inicio del tutorial | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-003 | Panel del paso | Ambas | Automática: pasa · Manual: pendiente | `test_tutorial.gd` |
| REQ-TUT-004 | Avance de pasos | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-005 | Paso completado | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-006 | Paso 2: sombra de práctica | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-007 | Paso 3: cambiar al Nanki | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-008 | Paso 4: espinero de práctica | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-009 | Paso 5: pluma del perico | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-010 | Paso 6: chontaduro | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-011 | Paso 7: hablar con la paloma | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-012 | Paloma guía | Manual | Manual: pendiente | `test_tutorial.gd` |
| REQ-TUT-013 | Saltar el tutorial | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-014 | Fin del tutorial | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-015 | Sin chontaduros de enemigos en el tutorial | Automática | Pasa (automática) | `test_tutorial.gd` |
| REQ-TUT-016 | Paso 6: comer el chontaduro | Automática | Pasa (automática) | `test_decisiones_cerradas.gd`, `test_tutorial.gd` |
| REQ-TUT-017 | Paso 6: tiempo máximo sin comer | Automática | Pasa (automática) | `test_decisiones_cerradas.gd`, `test_tutorial.gd` |
| REQ-RIO-016 | Entrada al Nivel 1 | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-019 | Agua en movimiento | Manual | Manual: pendiente | — |
| REQ-RIO-020 | Mapa del Nivel 1 | Automática | Pasa (automática) | `test_mapa_texto.gd`, `test_niveles_detalle.gd` |
| REQ-RIO-021 | Enemigos que ya esperan en el Nivel 1 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-RIO-022 | Sala cerrada del Nivel 1 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-RIO-023 | Salida del Nivel 1 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-NIV-001 | Mapas de texto | Automática | Pasa (automática) | `test_mapa_texto.gd`, `test_nivel.gd` |
| REQ-NIV-002 | Total de enemigos por nivel | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-003 | Grupos que ya esperan | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-NIV-004 | Registro del reparto | Automática | Pasa (automática) | `test_huecos_matriz.gd` |
| REQ-NIV-005 | Emboscada: cierre | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-006 | Emboscada: aparición de una oleada | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-NIV-007 | Emboscada: siguiente oleada | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-008 | Emboscada superada | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-009 | Subregión ya poblada | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-NIV-010 | Derrumbe: tierra que cae | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-011 | Caer al agua | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-012 | Salida cuando lo último es la emboscada | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-013 | Espinas del suelo | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-014 | Entrada a un nivel | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-NIV-015 | Oscuridad por nivel | Manual | Manual: pendiente | — |
| REQ-NIV-016 | Dibujo de las casillas | Manual | Manual: pendiente | — |
| REQ-NIV-017 | Dibujo de la salida | Ambas | Automática: pasa · Manual: pendiente | `test_huecos_matriz.gd` |
| REQ-NIV-018 | Consejo del dash | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-NIV-019 | Hojas que caen en la Amazonía Baja | Manual | Manual: pendiente | `test_ambiente_niveles.gd` |
| REQ-DSH-001 | Mapa del Nivel 2 | Automática | Pasa (automática) | `test_mapa_texto.gd` |
| REQ-DSH-002 | Enemigos que ya esperan en el Nivel 2 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-DSH-003 | Emboscada de abajo | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-DSH-004 | Pistas de dash | Manual | Manual: pendiente | — |
| REQ-DSH-005 | Entrada al Nivel 2 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-DSH-006 | Salida del Nivel 2 | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-EMB-001 | Mapa del Nivel 3 | Automática | Pasa (automática) | `test_mapa_texto.gd` |
| REQ-EMB-002 | Gran emboscada | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-EMB-003 | Entrada al Nivel 3 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-EMB-004 | Salida del Nivel 3 | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MJF-001 | Mapa del mini jefe | Automática | Pasa (automática) | `test_mapa_texto.gd`, `test_mini_jefe.gd` |
| REQ-MJF-002 | Arena cerrada desde el inicio | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MJF-003 | Creación del mini jefe | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MJF-004 | Diálogo de entrada | Ambas | Automática: pasa · Manual: pendiente | `test_niveles_detalle.gd` |
| REQ-MJF-005 | Acecho | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-006 | Elección de ataque | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-007 | Lengua | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-008 | Embestida | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-009 | Romper árboles | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-010 | Zarzas | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-011 | Camuflaje | Ambas | Automática: pasa · Manual: pendiente | `test_mini_jefe.gd` |
| REQ-MJF-012 | Recuperación | Automática | Pasa (automática) | `test_mini_jefe.gd` |
| REQ-MJF-013 | Dibujo del Emboscado de corteza | Manual | Manual: pendiente | — |
| REQ-MJF-014 | Barra del mini jefe | Ambas | Automática: pasa · Manual: pendiente | `test_huecos_matriz.gd` |
| REQ-MJF-015 | Victoria sobre el mini jefe | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MJF-016 | Sin aviso de jaula cerrada | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-MJF-017 | Abrir la jaula | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MJF-018 | Dibujo de la jaula | Manual | Manual: pendiente | — |
| REQ-MJF-019 | Salida del mini jefe | Ambas | Automática: pasa · Manual: pendiente | `test_niveles_detalle.gd` |
| REQ-DER-001 | Mapa del Nivel 5 | Automática | Pasa (automática) | `test_mapa_texto.gd` |
| REQ-DER-002 | Enemigos que ya esperan en el Nivel 5 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-DER-003 | Derrumbe 1 | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-DER-004 | Derrumbe 2 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-DER-005 | Entrada al Nivel 5 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-DER-006 | Salida del Nivel 5 | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-DER-007 | Ambiente de la Amazonía Alta | Manual | Manual: pendiente | `test_ambiente_niveles.gd` |
| REQ-MEG-001 | Mapa del Nivel 6 | Automática | Pasa (automática) | `test_mapa_texto.gd` |
| REQ-MEG-002 | Subregiones ya pobladas | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MEG-003 | Despejar una subregión | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MEG-004 | Última subregión | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MEG-005 | Cartel superior del meganivel | Automática | Pasa (automática) | `test_nivel.gd` |
| REQ-MEG-006 | Disparo de espineros entre subregiones | Automática | Pasa (automática) | `test_huecos_matriz.gd` |
| REQ-MEG-007 | Entrada al Nivel 6 | Automática | Pasa (automática) | `test_niveles_detalle.gd` |
| REQ-IWI-001 | Inicio de la pelea | Automática | Pasa (automática) | `test_lateral_extra.gd` |
| REQ-IWI-002 | Escenario lateral | Manual | Manual: pendiente | — |
| REQ-IWI-003 | Correr en la vista lateral | Automática | Pasa (automática) | `test_lateral_fisica.gd` |
| REQ-IWI-004 | Salto | Automática | Pasa (automática) | `test_lateral_fisica.gd` |
| REQ-IWI-005 | Plataformas | Automática | Pasa (automática) | `test_lateral_fisica.gd` |
| REQ-IWI-006 | Dash lateral | Automática | Pasa (automática) | `test_lateral_fisica.gd` |
| REQ-IWI-007 | Apuntar en la vista lateral | Automática | Pasa (automática) | `test_lateral_extra.gd` |
| REQ-IWI-008 | Atacar en la vista lateral | Automática | Pasa (automática) | `test_lateral_extra.gd` |
| REQ-IWI-009 | Recarga en la vista lateral | Automática | Pasa (automática) | `test_lateral_extra.gd` |
| REQ-IWI-010 | Dónde se golpea a Iwia | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-011 | Daño a Iwia | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-012 | Soplo del Sol listo | Automática | Pasa (automática) | `test_lateral_combate.gd`, `test_lateral_iwia.gd` |
| REQ-IWI-013 | Usar el Soplo del Sol | Automática | Pasa (automática) | `test_lateral_combate.gd`, `test_lateral_iwia.gd` |
| REQ-IWI-014 | Paso a la fase 2 | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-015 | Furia | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-016 | Elección de ataque de Iwia | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-017 | Preparación y avisos | Ambas | Automática: pasa · Manual: pendiente | `test_lateral_extra.gd` |
| REQ-IWI-018 | Golpe al suelo | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-019 | Lanzar rocas | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-020 | Barrido | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-021 | Escombros | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-022 | Aliento | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-023 | Espíritus | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-024 | Espera y cambio de posición | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-025 | Contacto con Iwia | Automática | Pasa (automática) | `test_lateral_extra.gd` |
| REQ-IWI-026 | Daño a Etsa en la vista lateral | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-027 | Aves aliadas en la pelea | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-028 | Yápankam en la pelea | Automática | Pasa (automática) | `test_lateral_combate.gd` |
| REQ-IWI-029 | Iwia aturdido | Ambas | Automática: pasa · Manual: pendiente | `test_huecos_matriz.gd` |
| REQ-IWI-030 | Derrota de Iwia | Automática | Pasa (automática) | `test_lateral_iwia.gd` |
| REQ-IWI-031 | Dibujo de Iwia en la pelea | Manual | Manual: pendiente | — |
| REQ-IWI-032 | Barra de Iwia | Ambas | Automática: pasa · Manual: pendiente | `test_huecos_matriz.gd` |
| REQ-IWI-033 | HUD de la pelea | Ambas | Automática: pasa · Manual: pendiente | `test_lateral_extra.gd` |
| REQ-IWI-034 | Avisos en la vista lateral | Automática | Pasa (automática) | `test_lateral_extra.gd` |
| REQ-IWI-035 | Dibujo de Etsa y del Tantar en la pelea | Manual | Manual: pendiente | — |
| REQ-CAM-001 | EXP para subir de nivel | Automática | Pasa (automática) | `test_progression.gd` |
| REQ-CAM-002 | Subir de nivel | Automática | Pasa (automática) | `test_progression.gd` |
| REQ-CAM-003 | Opciones de mejora | Automática | Pasa (automática) | `test_progression.gd` |
| REQ-CAM-004 | Pantalla de mejora | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-CAM-005 | Elegir mejora | Automática | Pasa (automática) | `test_progression.gd` |
| REQ-CAM-006 | Efecto de cada mejora | Automática | Pasa (automática) | `test_progression.gd` |
| REQ-CAM-007 | Llegar al campamento | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-008 | Melodía de agradecimiento | Manual | Manual: pendiente | `test_camp.gd` |
| REQ-CAM-009 | Ofertas del campamento | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-010 | Pantalla del campamento | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-CAM-011 | Aves que agradecen | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-012 | Filas del campamento | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-013 | Selección inicial | Automática | Pasa (automática) | `test_fase_final_e2e.gd`, `test_camp.gd` |
| REQ-CAM-014 | Comprar | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-015 | Sin chontaduros suficientes | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-016 | Navegar y continuar | Automática | Pasa (automática) | `test_camp.gd` |

## Propiedades sin prueba que las cite

P-ALC-01, P-ALC-04, P-ALC-05, P-TEC-06, P-TEC-08, P-TEC-09, P-TEC-10, P-TEC-11, P-CMB-06, P-OBJ-05, P-AVE-08, P-UI-04, P-RIO-06, P-NIV-02, P-NIV-03, P-NIV-04, P-NIV-05, P-DSH-01, P-DSH-02, P-EMB-01, P-MJF-01, P-MJF-02, P-MJF-03, P-DER-01, P-MEG-01, P-MEG-02, P-MEG-03
