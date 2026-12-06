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

Notas:
- Los vectores de `test/golden/rng_vectors.json` se calcularon con un port en Python de `sr()` con aritmética int32 de JavaScript, porque no hay Node en la máquina. El primer valor con semilla 1 (0.6270739405881613) coincide con el de mulberry32 conocido; la validación definitiva es la prueba de mapas de la iteración 6.
