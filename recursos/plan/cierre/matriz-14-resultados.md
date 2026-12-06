# Matriz 14 con resultados (Fase D)

Generada por `tools/matriz_resultados.py` a partir de la matriz 14, de las citas de
requisitos en los comentarios de `test/` y del último reporte de GdUnit4 (`reports/report_131`).
Un caso no probado cuenta como no pasa (DOD-01). Las pruebas manuales quedan pendientes:
las hace una persona que no hizo el desarrollo (DOD-05), también en un celular real (DOD-09).

## Resumen

| Resultado | Requisitos |
|---|---|
| Pasa (automática) | 166 |
| Automática: pasa · Manual: pendiente | 35 |
| Manual: pendiente | 51 |
| Pendiente de decisión | 10 |
| No probado | 0 |
| No pasa | 0 |
| **Total** | **262** |

Propiedades citadas por alguna prueba: 59 de 63.

## Por archivo

| Archivo | Requisitos | Automática en pasa | Manual pendiente | Pendiente de decisión | No probado o no pasa |
|---|---|---|---|---|---|
| 01-alcance-y-vision.md | 9 | 6 | 6 | 0 | 0 |
| 02-presentacion-tecnica.md | 34 | 26 | 13 | 0 | 0 |
| 03-controles.md | 25 | 17 | 8 | 2 | 0 |
| 04-jugador.md | 18 | 15 | 5 | 0 | 0 |
| 05-combate-y-armas.md | 21 | 17 | 6 | 0 | 0 |
| 06-objetos-y-recursos.md | 18 | 13 | 5 | 1 | 0 |
| 07-aves-y-yapankam.md | 20 | 17 | 5 | 0 | 0 |
| 08-enemigos.md | 17 | 13 | 5 | 0 | 0 |
| 09-ui-hud-y-textos.md | 23 | 15 | 12 | 2 | 0 |
| 10-flujo-menus-y-cinematicas.md | 25 | 17 | 12 | 3 | 0 |
| 11-tutorial.md | 17 | 14 | 3 | 2 | 0 |
| 12-nivel-4-1-rio-crecido.md | 19 | 16 | 3 | 0 | 0 |
| 13-campamento-y-progresion.md | 16 | 15 | 3 | 0 | 0 |

## Por requisito

| REQ | Título | Verificación | Resultado | Pruebas |
|---|---|---|---|---|
| REQ-ALC-001 | Secuencia de etapas en alcance | Ambas | Automática: pasa · Manual: pendiente | `test_bot41.gd` |
| REQ-ALC-002 | Nombres de etapa literales | Automática | Pasa (automática) | `test_data_values.gd` |
| REQ-ALC-003 | Lo que viene de la leyenda | Ambas | Automática: pasa · Manual: pendiente | `test_data_values.gd` |
| REQ-ALC-004 | Lo inventado para el juego | Manual | Manual: pendiente | — |
| REQ-ALC-005 | Aves reales | Automática | Pasa (automática) | `test_data_values.gd` |
| REQ-ALC-006 | Sin recursos de terceros | Manual | Manual: pendiente | — |
| REQ-ALC-007 | Textos sobre cultura shuar con respeto | Manual | Manual: pendiente | — |
| REQ-ALC-008 | Plataformas de la entrega | Ambas | Automática: pasa · Manual: pendiente | `test_game_scene.gd` |
| REQ-ALC-009 | Build de depuración y build de release | Automática | Pasa (automática) | `test_debug_hooks.gd` |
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
| REQ-CTL-001 | Moverse con WASD o flechas | Automática | Pasa (automática) | `test_input_movement.gd` |
| REQ-CTL-002 | Apuntar con el mouse | Ambas | Automática: pasa · Manual: pendiente | `test_input_movement.gd` |
| REQ-CTL-003 | Vuelta de la puntería a la dirección de Etsa | Automática | Pendiente de decisión | — |
| REQ-CTL-004 | Puntería automática | Automática | Pendiente de decisión | `test_dod_gaps.gd` |
| REQ-CTL-005 | Atacar | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-006 | Cambiar de arma | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-007 | Levantar el Tantar | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-008 | Interactuar y soplar con E | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-009 | Comer con R | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-010 | Recargar con C solo en 4.1 | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-011 | Llamar a Yápankam con V | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-012 | Dash bloqueado antes del ermitaño | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-013 | Pausa | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-014 | Teclas de diálogo y cinemática | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-015 | Guarda tras cerrar un diálogo | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-016 | Pulsaciones sin autorrepetición | Automática | Pasa (automática) | `test_input_actions.gd` |
| REQ-CTL-017 | Activar el modo táctil | Manual | Manual: pendiente | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-018 | Joystick flotante | Manual | Manual: pendiente | `test_touch_controls.gd`, `test_touch_layout.gd` |
| REQ-CTL-019 | Botones táctiles de la vista desde arriba | Ambas | Automática: pasa · Manual: pendiente | `test_touch_layout.gd` |
| REQ-CTL-020 | Tamaño mínimo de botón táctil | Automática | Pasa (automática) | `test_touch_layout.gd` |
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
| REQ-CMB-001 | Disparo de dardo | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-002 | Sin dardos | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-003 | Recarga automática fuera de la 4.1 | Automática | Pasa (automática) | `test_combat_ranged.gd` |
| REQ-CMB-004 | Recarga manual en la 4.1 | Ambas | Automática: pasa · Manual: pendiente | `test_combat_ranged.gd` |
| REQ-CMB-005 | Aviso de recarga al entrar a la 4.1 | Automática | Pasa (automática) | `test_combat_ranged.gd` |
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
| REQ-CMB-021 | Aspecto del Tantar levantado | Manual | Manual: pendiente | — |
| REQ-OBJ-001 | Chontaduro que cae de enemigos | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-002 | Recoger chontaduro | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-003 | Chontaduro que se pierde | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-004 | Aspecto del chontaduro | Manual | Manual: pendiente | — |
| REQ-OBJ-005 | Cosechar palmera de chonta | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-006 | Comer chontaduro | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-007 | Contador de chontaduros en el HUD | Manual | Manual: pendiente | — |
| REQ-OBJ-008 | Pista de interacción | Ambas | Automática: pasa · Manual: pendiente | `test_mechanisms.gd` |
| REQ-OBJ-009 | Cofre secreto oculto | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-010 | Cofre sellado | Automática | Pendiente de decisión | `test_mechanisms.gd` |
| REQ-OBJ-011 | Abrir el cofre | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-012 | Espinas de Iwia alrededor del objetivo secreto | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-OBJ-013 | Paso secreto disfrazado | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-OBJ-014 | Ojo de piedra | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-OBJ-015 | Aspecto del ojo de piedra | Manual | Manual: pendiente | — |
| REQ-OBJ-016 | Activar el ojo de piedra | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-017 | Palanca del atajo | Automática | Pasa (automática) | `test_mechanisms.gd` |
| REQ-OBJ-018 | Signo de exclamación | Manual | Manual: pendiente | — |
| REQ-AVE-001 | Plumas de la 4.1 | Automática | Pasa (automática) | `test_birds.gd` |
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
| REQ-AVE-020 | Códices de la paloma y las aves al entrar a la 4.1 | Automática | Pasa (automática) | `test_birds.gd` |
| REQ-ENE-001 | Estadísticas base | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-002 | Enemigos debilitados en el tutorial | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-003 | Sombra | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-004 | Murciélago: acercarse ondulando | Ambas | Automática: pasa · Manual: pendiente | `test_enemies.gd` |
| REQ-ENE-005 | Murciélago: picada | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-006 | Espinero: disparo | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-007 | Monstruito: patrulla | Manual | Manual: pendiente | `test_enemies.gd` |
| REQ-ENE-008 | Monstruito: persecución | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-009 | Monstruitos de cada pluma | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-010 | Movimiento por el mapa | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-011 | Daño por contacto | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-012 | Aparición inicial en la 4.1 | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-ENE-013 | Refuerzos en la 4.1 | Automática | Pasa (automática) | `test_spawner.gd` |
| REQ-ENE-014 | Muerte de un enemigo | Automática | Pasa (automática) | `test_enemies.gd` |
| REQ-ENE-015 | Dibujo de la sombra y del monstruito | Manual | Manual: pendiente | — |
| REQ-ENE-016 | Dibujo del murciélago y del espinero | Manual | Manual: pendiente | — |
| REQ-ENE-017 | Sombra, destello y aturdido | Manual | Manual: pendiente | — |
| REQ-UI-001 | Marco de los cuadros | Manual | Manual: pendiente | — |
| REQ-UI-002 | Botón Menú y reloj | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-003 | Panel inferior: arma | Manual | Manual: pendiente | — |
| REQ-UI-004 | Barra de vida | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-005 | Dardos en el panel | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-006 | Barra de experiencia | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-007 | Ranuras de habilidades | Manual | Manual: pendiente | — |
| REQ-UI-008 | Minimapa | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-009 | Contador de plumas | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-010 | Mensajes de aviso | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-011 | Cartel grande de región | Manual | Manual: pendiente | — |
| REQ-UI-012 | Flecha guía | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-013 | Textos flotantes | Manual | Manual: pendiente | — |
| REQ-UI-014 | Retratos | Manual | Manual: pendiente | — |
| REQ-UI-015 | Capa de códice | Ambas | Automática: pasa · Manual: pendiente | `test_dod_gaps.gd` |
| REQ-UI-016 | Pie del códice sin texto inventado | Automática | Pendiente de decisión | — |
| REQ-UI-017 | Cola de códices | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-UI-018 | Orden de capas en cada cuadro | Automática | Pasa (automática) | `test_overlays.gd` |
| REQ-UI-019 | Pantalla de pausa | Ambas | Automática: pasa · Manual: pendiente | `test_overlays.gd` |
| REQ-UI-020 | Navegar la pausa | Automática | Pasa (automática) | `test_overlays.gd` |
| REQ-UI-021 | Acciones de la pausa | Automática | Pasa (automática) | `test_overlays.gd` |
| REQ-UI-022 | Pantalla de derrota | Ambas | Automática: pasa · Manual: pendiente | `test_overlays.gd` |
| REQ-UI-023 | Pie del códice con texto inventado | Automática | Pendiente de decisión | — |
| REQ-FLU-001 | Pantalla de título | Ambas | Automática: pasa · Manual: pendiente | `test_flow.gd` |
| REQ-FLU-002 | Navegar el título | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-003 | Elegir sección (solo depuración) | Ambas | Pendiente de decisión | `test_flow.gd` |
| REQ-FLU-004 | Progreso simulado | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-005 | Página de controles | Ambas | Automática: pasa · Manual: pendiente | `test_flow.gd` |
| REQ-FLU-006 | Página Leyenda e invención | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-007 | Volver de las páginas de información | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-008 | Punto de guardado por etapa | Automática | Pasa (automática) | `test_flow.gd` |
| REQ-FLU-009 | Inicio limpio de etapa | Automática | Pendiente de decisión | `test_flow.gd` |
| REQ-FLU-010 | Líneas de las cinemáticas | Ambas | Automática: pasa · Manual: pendiente | `test_cinematic.gd` |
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
| REQ-FLU-025 | Título del build de release | Automática | Pendiente de decisión | `test_flow.gd` |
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
| REQ-TUT-016 | Paso 6: comer el chontaduro | Automática | Pendiente de decisión | `test_tutorial.gd` |
| REQ-TUT-017 | Paso 6: tiempo máximo sin comer | Automática | Pendiente de decisión | `test_tutorial.gd` |
| REQ-RIO-001 | Trazado del mapa | Automática | Pasa (automática) | `test_map_gen.gd` |
| REQ-RIO-002 | Decoración del mapa | Automática | Pasa (automática) | `test_map_gen.gd` |
| REQ-RIO-003 | Río | Automática | Pasa (automática) | `test_map_gen.gd` |
| REQ-RIO-004 | Palmera de la orilla | Automática | Pasa (automática) | `test_map_gen.gd` |
| REQ-RIO-005 | Troncos y canoas | Automática | Pasa (automática) | `test_map_gen.gd` |
| REQ-RIO-006 | Corriente | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-007 | Viajar en un tronco | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-008 | Caer al río | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-009 | Última posición segura | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-010 | Dibujo de troncos y canoas | Manual | Manual: pendiente | — |
| REQ-RIO-011 | Puente cerrado y palanca | Automática | Pasa (automática) | `test_dod_gaps.gd` |
| REQ-RIO-012 | Bajar el puente | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-013 | Nombres de zona | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-014 | Emboscada: cierre | Automática | Pasa (automática) | `test_ambush.gd` |
| REQ-RIO-015 | Emboscada: apertura | Automática | Pasa (automática) | `test_ambush.gd` |
| REQ-RIO-016 | Entrada a la 4.1 | Automática | Pasa (automática) | `test_river.gd` |
| REQ-RIO-017 | Ambiente del río | Manual | Manual: pendiente | — |
| REQ-RIO-018 | Salida | Automática | Pasa (automática) | `test_dod_gaps.gd`, `test_game_scene.gd` |
| REQ-RIO-019 | Agua en movimiento | Manual | Manual: pendiente | — |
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
| REQ-CAM-013 | Selección inicial | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-014 | Comprar | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-015 | Sin chontaduros suficientes | Automática | Pasa (automática) | `test_camp.gd` |
| REQ-CAM-016 | Navegar y continuar | Automática | Pasa (automática) | `test_camp.gd` |

## Propiedades sin prueba que las cite

P-ALC-01, P-ALC-04, P-TEC-06, P-UI-04
