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
| 9 | Corridas largas, hoja manual, matriz | Parcial | Ver pendientes |

## Verificación

- Pruebas unitarias: más de 540 casos, 0 fallos (las de la 4.1 antigua se omiten con el motivo «Retirada: 4.1 antigua (fase final, E5)»).
- `tools/check.ps1` (formato, lint, scripts y pruebas) en verde en cada commit.
- Capturas reales (Godot con ventana) de b1, mini, a2 y la pelea con Iwia: HUD, etiqueta de plumas/subregiones,
  oscuridad, diálogo con retrato del Emboscado de corteza y barra de Iwia se ven bien.

## Pendientes (no probado o no terminado)

1. **Navegador.** No se pudo abrir el build web exportado en Chrome desde esta sesión (el navegador no llega al
   servidor local). Hay que abrir `docs/index.html` publicado y jugarlo. El `.pck` se verificó en escritorio.
2. **Publicar.** `docs/` está exportado y en commit local; falta `git push` para que GitHub Pages lo publique.
3. **Comparación lado a lado con la Page** (título, cada mapa, HUD, mini jefe, Iwia, créditos): no se hizo.
4. **Juego a mano completo.** El recorrido e2e hace trampa en los niveles (revive plumas, vence enemigos); la
   dificultad y el balance de cada nivel no se probaron jugando.
5. **Táctil.** Los botones nuevos (Hablar, Abrir, Cosechar, Revivir, Dash en niveles) y su resaltado (`hl`) no
   se probaron en un celular; el orden de REQ-CTL-019 no se revisó.
6. **Corridas largas aleatorias** sobre los niveles nuevos (iteración 9) y la prueba REQ-TEC-048 con SHA del
   código: no se hicieron.
7. **Hoja de pruebas manuales nueva y matriz 14** regenerada con `tools/matriz_resultados.py`: no se hicieron.
8. **`test_data_strings`**: la rama del diálogo traía una excepción `EDITS51`; quedó la versión de main (los datos
   ya salen del .tsx edits51).
9. **Cinemática r1** y el resto de las cinemáticas nuevas: corren (e2e), pero no se revisaron a ojo.

## Desvíos nuevos

D-16 a D-20 en [`desvios.md`](desvios.md).
