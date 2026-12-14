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

- Suite completa (`test/`, unitarias y e2e): 667 casos en 74 suites, 0 fallos, 109 omitidos (108 de la 4.1 antigua, con el
  motivo «Retirada: 4.1 antigua (fase final, E5)», y el pendiente C6).
- Matriz 14 de la fase final (`recursos/plan/cierre/fase-final/matriz-14-resultados.md`, 392 requisitos):
  274 pasan su prueba automática, 54 pasan la automática y les falta la manual y 64 son solo manuales
  (pendientes). Ninguno falla, ninguno queda sin prueba y ninguno espera una decisión: los pendientes 05 a 11
  ya estaban cerrados (2026-12-11) y ahora tienen prueba (`test_decisiones_cerradas.gd`).
  Ojo: la matriz cruza por ID; algunas pruebas heredadas de la fase 1 citan IDs cuyo texto cambió en la fase
  final, así que unos pocos «pasa» pueden estar probando la versión anterior del requisito.
- Hoja de pruebas manuales nueva (`recursos/plan/cierre/fase-final/hoja-pruebas-manuales.md`): 118 requisitos.
- Al probar las decisiones cerradas aparecieron tres diferencias con edits51, ya corregidas: el pie de los
  códices dependía de la etapa y no del códice (PEND-07); el paso 6 del tutorial no esperaba su tiempo mínimo y
  llenaba la vida en el acto en vez de guardar `tutFull` (PEND-10); y el campamento no ofrecía la subida de
  nivel pendiente (PEND-11, `updCamp()` L4095). También el registro del reparto en la consola de depuración
  quedó como en edits51 (REQ-NIV-004).
- Huecos del port encontrados al escribir las pruebas y corregidos: aves que acompañan a Etsa (halcón y
  eufonia, D-22), parámetros de personajes y obstáculos en `data/personajes.json` (D-21), pasos sobre hojas en
  la vista desde arriba, hojas y polvo de ambiente, botones táctiles de edits51 y el gancho `nl()`/`iwp()`.
- Corridas al azar: en cada nivel Etsa recorre entre 3.900 y 6.100 px y recibe daño; ningún invariante falla
  (vida acotada, Etsa dentro del mapa, escena conocida, valores finitos en la pelea).
- `tools/check.ps1` (formato, lint, scripts y pruebas) en verde en cada commit.
- Capturas reales (Godot con ventana) de b1, mini, a2 y la pelea con Iwia: HUD, etiqueta de plumas/subregiones,
  oscuridad, diálogo con retrato del Emboscado de corteza y barra de Iwia se ven bien.

## Pendientes (no probado o no terminado)

1. **Navegador.** Hecho en la página publicada (commit 28c67a2). La pestaña automatizada de Chrome frena
   `requestAnimationFrame` a ~1 cuadro por segundo (también con la Page), así que se cambió por un temporizador
   de 16 ms en la pestaña (~20 cuadros por segundo). Con eso, en el Nivel 1: Etsa camina con D, dispara con J
   (8 → 5 dardos), golpea a una sombra y sube la racha a 3; y 40 s de teclas al azar (mover, atacar, dash,
   cambiar de arma, recargar, Tantar, comer, Enter) no dejan ningún error en la consola. Falta que una persona lo
   juegue a velocidad real.
2. **Publicar.** Hecho con permiso de Luis: `git push` de `main` (GitHub Pages publica `docs/`).
3. **Comparación lado a lado con la Page:** hecha en parte (capturas en `cierre/fase-final/lado-a-lado/`). El
   título, «Controles», «Leyenda e invención», los primeros códices y la entrada del Nivel 1 (mapa, río,
   palmera, cartel, aviso, HUD, minimapa y racha) coinciden. La captura del port del Nivel 1 usa el progreso
   simulado (Nv 2, 104 de vida); la Page empieza en Nv 1 con 100. **Falta** el resto de mapas, el mini jefe,
   Iwia y los créditos: la pestaña automatizada de Chrome corre a ~1 cuadro por segundo también con la Page
   (así que no es un problema del build) y la Page de release no tiene «Elegir sección» para saltar etapas.
   Para esa revisión ya están las capturas del port de cada etapa que falta (`port-b2`, `port-b3`, `port-mini`,
   `port-a1`, `port-a2`, `port-iwia` y `port-creditos`): solo hay que capturar lo mismo en la Page jugándola.
4. **Juego a mano completo.** El recorrido e2e hace trampa en los niveles (revive plumas, vence enemigos); la
   dificultad y el balance de cada nivel no se probaron jugando.
5. **Táctil.** Los botones ya siguen `touchUI` de edits51 (Revivir, Hablar, Abrir, Cosechar, Comer; Tantar en K) y
   el resaltado de los mensajes del nivel llega al botón (`test_touch_layout`), pero no se probaron en un celular.
6. **118 requisitos con prueba manual pendiente** (hoja de pruebas manuales): los ve u oye una persona
   (dibujo, sonido, sensación). La parte de release de REQ-NIV-004 (que el build de release no escriba el
   registro) tampoco se prueba sola: el código lo protege con `OS.is_debug_build()`.
7. **Pruebas que no mueven los cuerpos.** Las pruebas que llaman a `_physics_process` del juego a mano con el
   juego desactivado no hacen avanzar los cuerpos con nodos (Etsa y enemigos); por eso el recorrido de punta a
   punta hace trampa y las corridas al azar usan el bucle real del motor (más rápido, con dt = 1/60).
8. **`test_data_strings`**: la rama del diálogo traía una excepción `EDITS51`; quedó la versión de main (los datos
   ya salen del .tsx edits51).
9. **Cinemática r1** y el resto de las cinemáticas nuevas: corren (e2e), pero no se revisaron a ojo.

## Desvíos nuevos

D-16 a D-20 en [`desvios.md`](desvios.md).
