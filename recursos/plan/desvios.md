# Desvíos del port respecto del prototipo (para aprobación de Luis, DOD-07)

Cada fila es una diferencia deliberada entre `etsa_iwia.tsx` (edits45) y el port a Godot.
Ninguna cambia valores de las specs; todas se pueden revertir si Luis no las aprueba.

| # | Iteración | Prototipo | Port | Motivo | Estado |
|---|---|---|---|---|---|
| D-01 | 1 | Partículas: `vx *= 0.92` y `vy = vy*0.92 + gr*dt` **por cuadro** (`update()` L3568). | Fricción `pow(0.92, dt*60)` por paso (`ParticlePool.step`). A 60 fps da el mismo resultado. | Que el frenado no dependa de los fps (pantallas de 120/144 Hz). | Pendiente de aprobación |
| D-02 | 1 | `parts` y `flos` son arreglos que se filtran cada cuadro (orden de nacimiento). | Arreglos preasignados con borrado por intercambio: el orden de dibujo entre partículas puede cambiar. | Sin asignaciones por cuadro (plan §2.1-7). Es cosmético. | Pendiente de aprobación |
| D-03 | 1 | `setTimeout` para eventos diferidos. | Temporizadores de tiempo de juego (se congelan con la pausa y el hit-stop). | Determinismo y pausa correcta. Se aplicará en las iteraciones 12 y 13. | Pendiente de aprobación |
| D-04 | 1 | `pools.gd` (un archivo, en el árbol del plan §2.2). | `particle_pool.gd` y `float_text_pool.gd` (una clase por archivo). | Regla de responsabilidad única; no afecta al juego. | Informativo |
| D-05 | 10 | `shortcut()` usa `solidT()`, que incluye las espinas (14) y el ojo de piedra (15): Yápankam podía abrir el anillo del cofre. | El camino de Yápankam salta las casillas 14 y 15. | Lo exige P-AVE-07 de la spec (y el plan, iteración 10). | Según spec |
| D-06 | 16 | `touchUI()` calcula el radio de Atacar con el ancho disponible: en un celular de 640 × 320 queda en 14 px. | El radio nunca baja de `TMIN / 2` = 22 px (`touch_layout.gd`). | Lo exige REQ-CTL-020 (objetivo táctil mínimo). | Según spec |
| D-07 | 16 | Modo de mezcla `"saturation"` del canvas (`sceneryFx` L1554). | Dos capas con `BackBufferCopy` y un shader de desaturación (`LayeredCanvas`). | Godot no tiene ese modo de mezcla; el resultado visual es equivalente. | Informativo |
| D-08 | 16 | Ondas cuadrada, sierra y triángulo de Web Audio (con filtrado de banda del navegador). | Ondas simples pre-renderizadas a `AudioStreamWAV`. | Godot no tiene osciladores en tiempo real; el timbre se reconoce, pero no es idéntico. | Informativo |
| D-09 | 16 | Iteración de presentación con verificación manual (plan: "Manual + capturas"). | Sin commit `test:` en rojo: las pruebas de dibujo (Gfx grabador) y el recorrido de la escena real entran junto con el código. | Las vistas no tienen requisitos de valores que fallen antes de existir; se verificó con capturas reales. | Informativo |
| D-10 | 17 | `window.__etsa` siempre activo, con `P` como objeto y los ganchos `iw()` y `sun()`. | `debug/debug_hooks.gd`, solo en depuración; en la web se publica como `window.__etsa` con los mismos nombres, `P` es una función y los valores llegan como JSON (Vector2 → `[x, y]`). Sin `iw()` ni `sun()`. | REQ-TEC-027 a 034 y REQ-ALC-009; Iwia y el Soplo del Sol están fuera de alcance. `go(i)` rechaza las etapas posteriores a la 4.1 (REQ-FLU-003). | Según spec |
| D-11 | 17 | El plan nombra `section_select.gd`. | "Elegir sección" vive en `GameFlow._update_select` (iteración 13) y en `MenuView.draw_select` (iteración 16), que ya ponen en gris las etapas posteriores a la 4.1. | Evitar duplicar la lógica; el release la desactiva con `GameFlow.release`. | Informativo |

Notas:
- Los vectores de `test/golden/rng_vectors.json` se calcularon con un port en Python de `sr()` con aritmética int32 de JavaScript, porque no hay Node en la máquina. El primer valor con semilla 1 (0.6270739405881613) coincide con el de mulberry32 conocido; la validación definitiva es la prueba de mapas de la iteración 6.
