# Cierre de la fase final

Plan: `witty-drifting-eagle` (fase final, «Etsa y el demonio Iwia», port de `edits51` a Godot 4.7.2).
Regla: no se marca como pasa nada que no se probó. Lo que no se terminó queda en «Pendientes».

## Qué se hizo, por iteración

| It. | Qué | Estado | Cómo se probó |
|---|---|---|---|
| 0 | Fuente de verdad: `fuente/etsa_iwia.tsx` = edits51, `edits45/` aparte, `SHA256SUMS.txt` regenerado | Hecho | Sumas SHA256 |
| 1 | `tools/extract_data.py` → `data/*.json` + fachadas (`Stages`, `Texts`, `Birds`…), `Datos` con valores por defecto y error crítico; 13 etapas; se quitó «Próximamente» | Hecho | `test_data_values`, `test_data_strings`, `test_datos` (REQ-TEC-047 a 049), `test_flow` |
| 2 | `MapaTexto` lee los 6 mapas; casillas nuevas 17, 19, 20 y 21 en `MapPainter` y `Terreno` | Hecho | `test_mapa_texto`: mapas dorados contra `referencia_mapas.json` (iguales casilla a casilla), nlSplit, zoneOf |
| 3 | `Nivel` genérico: grupos, emboscadas, oleadas, derrumbes (updSlide), subregiones (zoneOf/nlShoot/nlLabel), agua (fallP), espinas del suelo, troncos bajos, salida y sendero de luz, cartel, consejo, oscuridad | Hecho | `test_nivel` (9 casos) |
| 4 | Teclas E/F/G/R/Z/K/C, consejos de tecla equivocada, dash, racha (REQ-CMB-022 a 025), escudo de plumas del guacamayo, recarga manual en niveles y mini jefe, guardián, élite, garza y altar con opciones | Hecho | `test_nivel`, `test_input_actions`, `test_input_movement` |
| 5 | Mini jefe Emboscado de corteza (lengua, embestida, abanico, camuflaje, rompe árboles) y la jaula | Hecho | `test_nivel` (jefe 1500, jaula y salida), recorrido e2e |
| 6 | Pelea lateral con Iwia (`src/nodes/lateral/`) | Hecho | `test_lateral_fisica`, `test_lateral_iwia`, `test_lateral_combate` (47 casos), `test_juego_fase_final` |
| 7 | Diálogo con opciones (capa `dialog`, retrato J), campamento tras cada nivel, créditos | Hecho | `test_dialogo` (16 casos), `test_camp`, recorrido e2e |
| 8 | Recorrido de punta a punta, export `docs/` (Web-Release) y `build/web-debug/` (Web-Debug), README | Hecho (ver pendientes) | `test_fase_final_e2e`: del título a los créditos por las 13 etapas; el `.pck` de release corre 300 cuadros sin errores |
| 9 | Corridas al azar por nivel y en la pelea, prueba REQ-TEC-048 con SHA256, matriz 14 y hoja manual de la fase final | Hecho | `test_fase_final_azar` (7 corridas de 120 s con el bucle real del motor), `test_datos_editables`, `recursos/plan/cierre/fase-final/` |

## Verificación

- Suite completa (`test/`, unitarias y e2e): 619 casos, 0 fallos, 117 omitidos (las pruebas de la 4.1 antigua,
  con el motivo «Retirada: 4.1 antigua (fase final, E5)»).
- Matriz 14 de la fase final (`recursos/plan/cierre/fase-final/matriz-14-resultados.md`, 392 requisitos):
  263 pasan su prueba automática, 49 pasan la automática y les falta la manual, 64 son solo manuales
  (pendientes), 9 esperan una decisión y **7 no tienen prueba** (cuentan como no pasa, DOD-01). Ninguno falla.
  Ojo: la matriz cruza por ID; algunas pruebas heredadas de la fase 1 citan IDs cuyo texto cambió en la fase
  final, así que unos pocos «pasa» pueden estar probando la versión anterior del requisito.
- Hoja de pruebas manuales nueva (`recursos/plan/cierre/fase-final/hoja-pruebas-manuales.md`): 122 requisitos.
- Huecos del port encontrados al escribir las pruebas y corregidos: aves que acompañan a Etsa (halcón y
  eufonia, D-22), parámetros de personajes y obstáculos en `data/personajes.json` (D-21), pasos sobre hojas en
  la vista desde arriba, hojas y polvo de ambiente, botones táctiles de edits51 y el gancho `nl()`/`iwp()`.
- Corridas al azar: en cada nivel Etsa recorre entre 3.900 y 6.100 px y recibe daño; ningún invariante falla
  (vida acotada, Etsa dentro del mapa, escena conocida, valores finitos en la pelea).
- `tools/check.ps1` (formato, lint, scripts y pruebas) en verde en cada commit.
- Capturas reales (Godot con ventana) de b1, mini, a2 y la pelea con Iwia: HUD, etiqueta de plumas/subregiones,
  oscuridad, diálogo con retrato del Emboscado de corteza y barra de Iwia se ven bien.

## Pendientes (no probado o no terminado)

1. **Navegador.** La página publicada (commit 230af2e, mismo `.pck` que `docs/`) se abrió en Chrome: carga el
   título, «Jugar», las cinemáticas, el tutorial y el Nivel 1 nuevo (cartel AMAZONÍA BAJA, HUD de racha), y Tab y
   Enter funcionan. **No se pudo jugar con el navegador automatizado:** sus pulsaciones duran menos de un cuadro y
   Etsa no se movió. Con eventos de teclado reales del motor en escritorio sí se mueve (72 px en 1 s) y dispara.
   Falta que una persona juegue la página con teclado de verdad.
2. **Publicar.** Hecho con permiso de Luis: `git push` de `main` (GitHub Pages publica `docs/`).
3. **Comparación lado a lado con la Page** (título, cada mapa, HUD, mini jefe, Iwia, créditos): no se hizo.
4. **Juego a mano completo.** El recorrido e2e hace trampa en los niveles (revive plumas, vence enemigos); la
   dificultad y el balance de cada nivel no se probaron jugando.
5. **Táctil.** Los botones ya siguen `touchUI` de edits51 (Revivir, Hablar, Abrir, Cosechar, Comer; Tantar en K) y
   el resaltado de los mensajes del nivel llega al botón (`test_touch_layout`), pero no se probaron en un celular.
6. **7 requisitos sin prueba** en la matriz: REQ-AVE-023 (dones al terminar la etapa), REQ-NIV-004 (registro
   del reparto), REQ-NIV-017 (dibujo de la salida), REQ-MJF-014 (barra del mini jefe), REQ-MEG-006 (disparo
   de espineros entre subregiones), REQ-IWI-029 (estrellas de Iwia aturdido) y REQ-IWI-032 (barra de Iwia).
7. **Pruebas que no mueven los cuerpos.** Las pruebas que llaman a `_physics_process` del juego a mano con el
   juego desactivado no hacen avanzar los cuerpos con nodos (Etsa y enemigos); por eso el recorrido de punta a
   punta hace trampa y las corridas al azar usan el bucle real del motor (más rápido, con dt = 1/60).
8. **`test_data_strings`**: la rama del diálogo traía una excepción `EDITS51`; quedó la versión de main (los datos
   ya salen del .tsx edits51).
9. **Cinemática r1** y el resto de las cinemáticas nuevas: corren (e2e), pero no se revisaron a ojo.

## Desvíos nuevos

D-16 a D-20 en [`desvios.md`](desvios.md).
