# Etsa y el demonio Iwia

Juego de acción y aventura 2D en pixel art, hecho en **Godot 4.7.2** con GDScript para el **PyWeekend 19 (ESPOL)**.

## Leyenda
Basado en la leyenda shuar "Etsa y el demonio Iwia". Etsa, criado por el demonio Iwia, descubre por la paloma
Yápankam que Iwia mató a sus padres y se come a las aves. Desde entonces empieza a revivirlas soplando sus plumas.

> TODO: completar con el texto de "Leyenda e invención" y aclarar qué partes se inventaron para el juego.

## Jugar
- Web (GitHub Pages): https://lisneirytorres.github.io/etsa-iwia/
- Windows: archivo .zip en la release `v1.0-pyweekend` (por publicar).

## Integrantes — Equipo Pluma viva
- TODO: nombre — rol
- TODO: nombre — rol

## Controles
| Acción | Teclado y mouse |
|---|---|
| Moverse | WASD o flechas |
| Apuntar | Mouse |
| Atacar | Clic izquierdo o J |
| Cambiar de arma | Q o rueda del mouse |
| Levantar el Tantar | Clic derecho, F o K |
| Interactuar o soplar una pluma | E |
| Comer un chontaduro | R |
| Recargar (solo en la 4.1) | C |
| Llamar a Yápankam | V |
| Pausa | P o Esc |
| Sonido | M |

## Créditos y licencias
- Arte, sonido y música generados por código, 100 % originales (sin recursos de terceros).
- Motor: [Godot Engine](https://godotengine.org) (licencia MIT).
- TODO: licencia del proyecto y créditos completos (ESPOL, PyWeekend y la leyenda shuar).

## Desarrollo
- Proyecto Godot en la raíz del repositorio. La exportación web (sin hilos) se publica en `docs/`.
- Exportar: `godot --headless --path . --export-release "Web-Release" docs/index.html`
