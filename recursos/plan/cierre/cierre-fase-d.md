# Cierre de la fase 1 (Fase D): revisión, matriz 14 y certificación

- **Alcance:** del título al campamento de la 4.1 (specs `recursos/specs-etsa/fase-1/`).
- **Fecha de la revisión:** 2026-12-06.
- **Build revisado:** rama `main` de https://github.com/lisneirytorres/etsa-iwia, en el commit que agrega este
  archivo (`git log -1 -- recursos/plan/cierre/cierre-fase-d.md`). Godot 4.7.2.
- **Pruebas:** 420 casos GdUnit4 (411 pasan y 9 se omiten por Pendientes de Luis). Corren en cada commit
  (hook `commit-msg`) y en la CI de GitHub.
- **Matriz con resultados por fila:** `matriz-14-resultados.md` (generada por `tools/matriz_resultados.py`).
- **Prueba funcional del desarrollador (2026-12-06):** `prueba-funcional/informe.md`, con capturas.

> La firma de cada parte y de la entrega le corresponde al desarrollador (P-DOD-01). Este documento deja
> la evidencia automática y lista lo que falta hacer a mano. No firma nada.

## Estado de las condiciones de cierre (DOD)

| ID | Condición (resumen) | Estado | Evidencia o qué falta |
|---|---|---|---|
| DOD-01 | Los 262 requisitos con su criterio ejecutado y en pasa | **Parcial** | Automáticos: 166 pasan y 35 pasan su parte automática. Ninguno falla y todos tienen prueba. Faltan las pruebas manuales de 86 requisitos (51 solo manuales y 35 con parte manual). Hay 10 que dependen de Pendientes. |
| DOD-02 | Propiedades P con pruebas automáticas en cada build, con una corrida aleatoria larga de la 4.1 | **Pasa** (con 4 excepciones) | 59 de 63 propiedades se citan en pruebas. `test/e2e/test_long_random_run.gd` hace 10 min de teclas al azar. P-ALC-04 y P-TEC-06 las comprueba la CI (paso de humo sobre los `.pck`). P-ALC-01 es de revisión manual de textos. P-UI-04 depende de PEND-07. |
| DOD-03 | Certificación firmada de las 13 partes | **Falta** | La tabla de abajo tiene los conteos automáticos; faltan las firmas. |
| DOD-04 | Checklist de fidelidad con capturas lado a lado | **Parcial** | Hay capturas del port (`tools/capture.gd`, 8 pantallas) revisadas contra el prototipo. Falta el recorrido grabado junto a la Page. |
| DOD-05 | Prueba jugable por una persona que no hizo el desarrollo | **Falta** | Necesita a una persona del equipo con la hoja de 15-definicion-de-terminado.md. |
| DOD-06 | Ningún texto difiere del prototipo (comparación automática) | **Pasa** | `test_data_strings.gd`: compara los textos del juego contra el texto crudo de `etsa_iwia.tsx`, sin pasar por el extractor. |
| DOD-07 | Toda diferencia con la Page está aprobada | **Falta la aprobación** | 13 desvíos en `recursos/plan/desvios.md` (D-01 a D-13), la mayoría "Pendiente de aprobación" o "Informativo". Luis los tiene que aprobar. |
| DOD-08 | PEND-05 a PEND-11 respondidos | **Falta** | Siguen abiertos. En `src/data/tuning.gd` son constantes `TODO(PEND-xx)` con el valor del prototipo, y sus pruebas están omitidas. |
| DOD-09 | Corre en escritorio, web y celular táctil real | **Parcial** | Web: Pages en Chrome, con teclado y clic probados. Windows: `Windows-Release` exporta (109 MB, con el `.pck` adentro), arranca sin errores y no trae ganchos ni pruebas. Falta el celular táctil real y probar en Edge y en incógnito. |
| DOD-10 | Partida completa sin errores en las 3 plataformas | **Parcial** | Automático en escritorio: `test_game_scene.gd` va del título al campamento, y los bots de la 4.1 la terminan (decent 10/10, ≈35 s; mediocre 7/10 o más, ≈20 s). Falta jugarla a mano en web y en celular. |
| DOD-11 | Release sin ganchos ni «Elegir sección»; depuración con ambos | **Pasa** | La CI exporta los dos builds: el release no trae `debug/`, `tools/` ni pruebas, y el de depuración trae los ganchos. `test_flow.gd`: el título del release tiene 3 opciones. `test_debug_hooks.gd`: 12 casos. |

## Certificación por parte

«Automática en pasa» cuenta los requisitos cuya prueba automática (o la parte automática) pasa en este
build. Para cerrar una parte faltan las columnas de casos manuales, la firma y la fecha.

| Archivo | Requisitos | Propiedades | Automática en pasa | Manuales pendientes | Pendiente de decisión | Build | Fecha | Firma |
|---|---|---|---|---|---|---|---|---|
| 01-alcance-y-vision.md | 9 | 4 | 6 | 6 | 0 | main | | |
| 02-presentacion-tecnica.md | 34 | 7 | 26 | 13 | 0 | main | | |
| 03-controles.md | 25 | 4 | 17 | 8 | 2 | main | | |
| 04-jugador.md | 18 | 7 | 15 | 5 | 0 | main | | |
| 05-combate-y-armas.md | 21 | 5 | 17 | 6 | 0 | main | | |
| 06-objetos-y-recursos.md | 18 | 4 | 13 | 5 | 1 | main | | |
| 07-aves-y-yapankam.md | 20 | 7 | 17 | 5 | 0 | main | | |
| 08-enemigos.md | 17 | 4 | 13 | 5 | 0 | main | | |
| 09-ui-hud-y-textos.md | 23 | 4 | 15 | 12 | 2 | main | | |
| 10-flujo-menus-y-cinematicas.md | 25 | 5 | 17 | 12 | 3 | main | | |
| 11-tutorial.md | 17 | 4 | 14 | 3 | 2 | main | | |
| 12-nivel-4-1-rio-crecido.md | 19 | 5 | 16 | 3 | 0 | main | | |
| 13-campamento-y-progresion.md | 16 | 3 | 15 | 3 | 0 | main | | |
| **14 (total)** | **262** | **63** | **201** | **86** | **10** | | | |

(Un requisito «Ambas» cuenta en «automática en pasa» y también en «manuales pendientes».)

## Hallazgos de la revisión de cierre

- **Corregido: tope de los avisos.** En la vista desde arriba los avisos (`say`) no tenían el tope de 3,2 s
  del prototipo (`say()` L573). Ahora lo tienen (`StageWorld.SAY_MAX`), y lo prueban REQ-UI-010 y P-UI-01.
- **Corregido: el gancho `map().chs`** buscaba "chest" en lugar de "cofre" y siempre devolvía vacío.
- **Corregido durante la iteración 16: clics en la web.** La raíz de la escena se quedaba con el mouse y los
  clics no llegaban al juego.
- **Observación sobre la spec, sin cambio en el código:** el criterio de REQ-UI-010 pone de ejemplo
  «¡El río te arrastró!». En el prototipo ese texto es flotante, sobre Etsa (L2670), no un aviso. El port
  sigue al prototipo y la prueba comprueba el aviso con ese texto. Conviene corregir el ejemplo de la spec.
- **Observación sobre la spec, sin cambio en el código:** REQ-ENE-012 pide «son 3». `freeSpot()` puede fallar
  en sus 40 intentos, igual que en el prototipo, y entonces aparecen menos. La prueba exige 3 pedidos,
  ninguno a menos de 140 px, y 3 presentes en al menos 10 de 20 semillas.

## Qué queda para cerrar la entrega (hacerlo a mano)

1. Prueba jugable de punta a punta con una persona que no hizo el desarrollo, con `hoja-pruebas-manuales.md` (96 casos: 86 manuales y 10 que esperan un PEND) y la hoja de
   15-definicion-de-terminado.md: en escritorio, en la web y en un celular táctil real.
2. Probar la página de Pages en Edge y en incógnito: que no quede negra y que suene después de «Jugar».
3. Que Luis responda PEND-05 a PEND-11 (y el aviso de 3,4 s) y apruebe los desvíos D-01 a D-13.
4. Grabar el recorrido junto a la Page (checklist de fidelidad).
5. Firmar la tabla de arriba y la certificación de la entrega en 15-definicion-de-terminado.md.
6. Registrar el enlace de Pages en el formulario del concurso.
7. Completar los integrantes y la licencia en el README.

## Cierre del desarrollo (2026-12-06)

El equipo da por **terminado el desarrollo** de la fase 1. No quedan iteraciones, pruebas automáticas ni cambios
de código pendientes. El último build verificado es el commit `f4cf719`: CI en verde, 411 de 420 casos pasan y
9 se omiten por los Pendientes. La prueba funcional está en `prueba-funcional/informe.md`.

Este cierre **no** marca como cumplidas las condiciones que dependen de personas. DOD-01, 03, 04, 05, 07, 08, 09
y 10 siguen como dice la tabla de arriba y se cierran con los pasos de «Qué queda para cerrar la entrega».
Si al hacerlos aparece una falla o Luis responde un Pendiente, se reabre el desarrollo solo para ese cambio.
