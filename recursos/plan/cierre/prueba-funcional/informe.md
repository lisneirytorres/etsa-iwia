# Prueba funcional del desarrollo (2026-12-06)

- **Build:** commit `4e700f4` de `main`, Godot 4.7.2.
- **Quién la hizo:** Claude (asistente de desarrollo), a pedido del equipo.

> Esta prueba la hizo quien desarrolló el port. **No reemplaza** la prueba de una persona ajena al desarrollo
> (DOD-05) ni la del celular táctil real (DOD-09). Tampoco firma nada (DOD-03). Sirve como evidencia previa.

## 1. Pruebas automáticas (`tools/check.ps1`)

| Revisión | Resultado |
|---|---|
| Formato (`gdformat --check`) | Pasa |
| Lint (`gdlint`) | Pasa: sin problemas |
| Análisis de scripts en Godot | Pasa |
| GdUnit4: 47 suites, 420 casos | **411 pasan, 0 fallan, 0 errores, 0 huérfanos.** Se omiten 9 porque esperan PEND-05 a PEND-11. |
| Bots de la 4.1 (incluidos arriba) | Pasan: decent gana al menos 9 de 10 y mediocre al menos 7 de 10, en tiempos de ±30 % del prototipo |
| Corrida aleatoria larga, 10 min (incluida arriba) | Pasa: sin errores y se cumplen los invariantes |
| CI de GitHub sobre `4e700f4` | Verde |

## 2. Recorrido en la web (GitHub Pages, Chrome, teclado y mouse)

Recorrido hecho a mano en https://lisneirytorres.github.io/etsa-iwia/ con recarga forzada. Las capturas están en esta
carpeta.

| # | Paso | Resultado | Captura |
|---|---|---|---|
| 1 | Carga la página y muestra el título: «Jugar», «Controles» y «Leyenda e invención», sin «Elegir sección» (es el release) | Pasa | 00 |
| 2 | Clic en «Controles» abre la pantalla de controles; Esc vuelve al título | Pasa | 01 |
| 3 | Clic en «Leyenda e invención» abre su texto; Esc vuelve | Pasa | 02 |
| 4 | Flechas y Enter sobre «Jugar» empiezan la Pesadilla | Pasa | 04 |
| 5 | Primer Enter completa la línea y el segundo pasa a la siguiente; Retroceso vuelve a la línea anterior | Pasa | — |
| 6 | Tab salta la cinemática | Pasa | — |
| 7 | Tutorial, paso 1: caminar con WASD | Pasa | 07 |
| 8 | Paso 2: disparar con clic a la sombra | Pasa | 08 |
| 9 | Paso 3: Q cambia al Nanki y J golpea hacia el mouse | Pasa | — |
| 10 | Paso 4: F levanta el Tantar y bloquea una espina | Pasa | — |
| 11 | Paso 5: mantener E sobre la pluma revive el ave | Pasa | — |
| 12 | Paso 6: chontaduro. No comí; al vencer los 13 s el paso avanzó y la vida se llenó, como en el prototipo (depende de PEND-10) | Pasa (pendiente de PEND-10) | — |
| 13 | Paso 7: E junto a la paloma termina el tutorial y empieza «La verdad» | Pasa | 09 |
| 14 | «La verdad»: diálogos con retratos y cambio a la escena «AHORA» | Pasa | 10 |
| 15 | Llegada a la 4.1: códices de Nanki, Tantar y Yápankam; Enter cierra cada uno | Pasa | — |
| 16 | HUD de la 4.1: vida, munición 8/8, «C: recargar», «Plumas 0/2», minimapa y reloj | Pasa | 13 |
| 17 | Esc abre la pausa con sus 5 botones y «Mis aves 1/10»; Esc la cierra | Pasa | 14 |
| 18 | Disparo con clic: gasta munición (8/8 → 6/8) y los enemigos atacan y quitan vida | Pasa | 15 |
| 19 | Derrota: muestra «ETSA CAYÓ» y sus opciones; Enter reintenta desde el inicio de la etapa, con códices de nuevo como en el prototipo | Pasa | 16 |
| 20 | La consola del navegador no muestra errores ni excepciones | Pasa | — |

**No lo hice a mano:** ganar la 4.1 hasta el campamento. Jugar en tiempo real a partir de capturas no alcanza. Esa
parte la cubren los bots (`test/e2e/test_bot41.gd`) y `test_game_scene.gd`, que va del título al campamento.

## 3. Ejecutable de Windows

| Paso | Resultado |
|---|---|
| Exportar `Windows-Release` | Pasa: `etsa.exe` de 109 MB, con el `.pck` adentro |
| Arrancar 600 cuadros (`--quit-after 600`) | Pasa: termina con código 0 y sin errores en la salida (OpenGL 3.3, Compatibility) |

## 4. Hallazgos

Ninguno nuevo. Hay dos comportamientos que parecen raros pero siguen al prototipo:

- Paso 6 del tutorial: si se acaba el tiempo, la vida se llena sola (PEND-10).
- Los códices vuelven a aparecer al reintentar la etapa.

## 5. Qué sigue faltando para certificar

- La prueba con `hoja-pruebas-manuales.md` por una persona ajena al desarrollo: escritorio, web y celular táctil real.
- Edge e incógnito.
- Las decisiones de Luis sobre PEND-05 a PEND-11 y los desvíos D-01 a D-13.
- El video junto al prototipo.
- Las firmas.
