# Etsa y el demonio Iwia

Juego de acción y aventura 2D en pixel art, hecho en **Godot 4.7.2** con GDScript para el **PyWeekend 19 (ESPOL)**.
Esta entrega (fase 1) va del título al campamento posterior a la etapa **4.1 Baja: Río crecido**.

**Jugar en la web:** https://lisneirytorres.github.io/etsa-iwia/

## La leyenda y lo que se inventó

**De la tradición shuar:** Iwia mató a los padres de Etsa y lo crio como suyo; se comía a las aves que Etsa
cazaba. La paloma Yápankam le contó la verdad. Etsa revivió a las aves soplando sus plumas y venció a Iwia.

**Inventado para el juego:** la pesadilla, las regiones, el Jaguar, los enemigos, los monstruitos, la garza,
el espíritu, el Soplo del Sol, el amuleto, la ayuda de Yápankam y los dones de las aves. Las 10 aves son
especies reales (guiapuyo.com). Los textos sobre el Tantar, el Nanki, los dardos, la chonta y la tzantza son
del equipo.

(Es el mismo texto de la pantalla «Leyenda e invención» del juego.)

## Qué tiene esta entrega

1. **Pesadilla** (cinemática).
2. **Tutorial**: siete pasos guiados por la paloma blanca.
3. **La verdad** (cinemática): Yápankam entrega el amuleto.
4. **4.1 Baja: Río crecido**: troncos, puente y palanca, cofre sellado por espinas con su ojo de piedra,
   emboscada, dos plumas que revivir y las llamadas a Yápankam.
5. **Campamento**: aves rescatadas, mejoras con chontaduros y «Continuar ▸ 4.2 Baja: La cueva».

## Controles

| Acción | Teclado y mouse | Pantalla táctil |
|---|---|---|
| Moverse | WASD o flechas | Joystick abajo a la izquierda |
| Apuntar | Mouse | Automático (al enemigo cercano) |
| Atacar | Clic izquierdo o J | Atacar |
| Cambiar de arma (cerbatana / Nanki) | Q o rueda del mouse | Arma |
| Levantar el Tantar (a tiempo = parada) | Clic derecho, F o K | Tantar |
| Soplar una pluma (mantener), hablar, cosechar | E | Soplar / Hablar |
| Comer un chontaduro | R | Chontaduro |
| Recargar (solo en la 4.1) | C | Recargar |
| Llamar a Yápankam (3 llamadas, con el amuleto) | V | Paloma |
| Diálogo: avanzar / rápido / línea anterior / saltar | Enter, Espacio o clic / Shift / Retroceso / Tab | Tocar / Saltar |
| Pausa | P o Esc | Menú |
| Sonido | M | En la pausa |

En celular se juega en horizontal.

## Integrantes — Equipo Pluma viva

- TODO: nombre — rol
- TODO: nombre — rol

## Créditos y licencias

- Arte, sonido y música generados por código, 100 % originales (sin recursos de terceros).
- Motor: [Godot Engine](https://godotengine.org) 4.7.2 (licencia MIT).
- Pruebas: [GdUnit4](https://github.com/MikeSchulze/gdUnit4) (licencia MIT), solo en desarrollo; no va en los builds.
- Basado en la leyenda shuar «Etsa y el demonio Iwia».
- TODO: licencia del proyecto y créditos de ESPOL y del PyWeekend.

## Desarrollo

### Estructura

| Carpeta | Contenido |
|---|---|
| `src/core/` | Reloj de juego, azar con semilla, pausas de impacto, temblor y pools de partículas y textos |
| `src/data/` | Etapas, aves, mejoras, tienda, textos y ajustes (los datos se extraen del prototipo con `tools/extract_data.py`) |
| `src/gfx/` | Lienzo del prototipo sobre Godot (`Gfx`), fuente de píxeles y sprites |
| `src/input/` | Entrada: teclas, mouse, flancos y guarda de 0,25 s |
| `src/sim/` | Simulación sin nodos: Etsa, combate, enemigos, aves, río, emboscada, mecanismos, tutorial, cinemáticas, campamento y el mundo de la etapa |
| `src/flow/` | Flujo de escenas y capas (`GameFlow`) |
| `src/render/` | Vistas: menús, cinemáticas, vista desde arriba, HUD, capas y campamento |
| `src/ui/` | Controles táctiles |
| `src/audio/` | Sonido sintetizado y música |
| `src/scenes/` | Escena principal |
| `debug/` | Ganchos de prueba (`window.__etsa` en la web); solo en builds de depuración |
| `test/` | Pruebas GdUnit4: `unit/` y `e2e/` (bots de la 4.1, cinemáticas y corrida aleatoria larga) |
| `tools/` | Verificación local, extracción de datos, capturas y matriz de resultados |
| `docs/` | Exportación web de release que publica GitHub Pages |
| `recursos/` | Specs de la fase 1, plan, desvíos y cierre, y el prototipo de referencia |

### Verificar

Necesitas Godot 4.7.2 (variable `GODOT` con la ruta al `*_console.exe`) y `gdtoolkit` (`py -m pip install --user "gdtoolkit==4.*"`).

```powershell
powershell -ExecutionPolicy Bypass -File tools/check.ps1
```

`tools/check.ps1` revisa el formato (`gdformat`), el lint (`gdlint`), el análisis de cada script de Godot y corre todas
las pruebas. También corre como hook `commit-msg`; en los commits `test:` (pruebas en rojo) omite las pruebas.
La CI de GitHub hace lo mismo y además exporta los builds web de release y de depuración. Así comprueba que el
release no trae `debug/`, `tools/` ni pruebas, y que el de depuración sí trae los ganchos.

### Exportar

```powershell
& $env:GODOT --headless --path . --export-release "Web-Release" docs/index.html   # Pages
& $env:GODOT --headless --path . --export-debug "Web-Debug" build/web-debug/index.html
& $env:GODOT --headless --path . --export-release "Windows-Release" build/windows/etsa.exe
```

La versión web es de un solo hilo, así que no necesita SharedArrayBuffer ni cabeceras especiales.
El build de depuración agrega «Elegir sección» y los ganchos de prueba.

### Documentos del proyecto

- Specs de la fase 1: `recursos/specs-etsa/fase-1/`.
- Desvíos respecto del prototipo: `recursos/plan/desvios.md`.
- Matriz 14 con resultados: `recursos/plan/cierre/matriz-14-resultados.md`. Se regenera con
  `py -3.12 -I tools/matriz_resultados.py .` después de correr las pruebas.
- Cierre de la fase 1 y certificaciones: `recursos/plan/cierre/cierre-fase-d.md`.
