<div align="center">

# Etsa y el demonio Iwia

**Acción y aventura 2D en pixel art, vista cenital, basada en una leyenda del pueblo shuar de la Amazonía ecuatoriana.**

[![CI](https://github.com/lisneirytorres/etsa-iwia/actions/workflows/ci.yml/badge.svg)](https://github.com/lisneirytorres/etsa-iwia/actions/workflows/ci.yml)
![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)
![GDScript tipado](https://img.shields.io/badge/GDScript-tipado%20estricto-355570)
![Pruebas](https://img.shields.io/badge/pruebas-667%20GdUnit4-2e7d32)
![Plataformas](https://img.shields.io/badge/plataformas-Web%20%7C%20Windows-555)

### [▶ Jugar en el navegador](https://lisneirytorres.github.io/etsa-iwia/)

Teclado y mouse, o pantalla táctil en horizontal. Sin instalación.

**Equipo Pluma viva** · PyWeekend 19 · ESPOL

</div>

| Título | Amazonía Baja · Nivel 1 |
|:---:|:---:|
| ![Pantalla de título](recursos/plan/cierre/fase-final/lado-a-lado/port-titulo.png) | ![Nivel 1](recursos/plan/cierre/fase-final/lado-a-lado/port-nivel1.png) |
| **Mini jefe: Emboscado de corteza** | **Pelea final con Iwia (vista lateral)** |
| ![Mini jefe](recursos/plan/cierre/fase-final/lado-a-lado/port-mini.png) | ![Iwia](recursos/plan/cierre/fase-final/lado-a-lado/port-iwia.png) |

---

## Contenido

- [Resumen](#resumen)
- [Diseño de juego](#diseño-de-juego)
- [Controles](#controles)
- [Arquitectura técnica](#arquitectura-técnica)
- [Calidad y verificación](#calidad-y-verificación)
- [Proceso de ingeniería](#proceso-de-ingeniería)
- [Compilar y ejecutar](#compilar-y-ejecutar)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Estado y limitaciones conocidas](#estado-y-limitaciones-conocidas)
- [Documentación](#documentación)
- [Equipo y créditos](#equipo-y-créditos)

---

## Resumen

| | |
|---|---|
| **Género** | Acción y aventura 2D con elementos de RPG ligero (experiencia, mejoras, dones) |
| **Perspectiva** | Cenital en los niveles; lateral en la pelea final |
| **Duración** | 13 etapas encadenadas, del título a los créditos |
| **Motor** | Godot 4.7.2, GDScript con tipado estricto, renderer Compatibility (WebGL 2) |
| **Resolución interna** | 320 × 180, escalada sin suavizado |
| **Plataformas** | Web (GitHub Pages, un solo hilo) y Windows |
| **Código** | ~21 000 líneas de GDScript en 113 scripts, 74 suites de pruebas |

**La historia.** Iwia mató a los padres de Etsa y lo crio como su hijo; se comía a las aves que el niño cazaba.
La paloma Yápankam le revela la verdad, y Etsa decide devolverle la vida a la selva soplando las plumas de las
aves para revivirlas y enfrentarse al demonio.

**Fidelidad cultural.** El juego separa de forma explícita lo que viene de la tradición shuar de lo que se
inventó para el juego, y lo muestra al jugador en la pantalla «Leyenda e invención»:

- *De la tradición:* Etsa, Iwia, la paloma Yápankam y la resurrección de las aves soplando sus plumas.
- *Inventado por el equipo:* la pesadilla, las regiones, el Jaguar, los enemigos, la garza, el espíritu, el Soplo
  del Sol, el amuleto y los dones de las aves. Los textos sobre el Tantar, el Nanki, los dardos, la chonta y la
  tzantza son del equipo.
- Las **10 aves son especies reales** de la Amazonía ecuatoriana (identificadas con guiapuyo.com), con su nombre
  común y científico en el códice.

---

## Diseño de juego

### Bucle principal

```text
 Explorar el nivel ─► Combatir grupos y emboscadas ─► Revivir aves (plumas) ─► Salida
        ▲                                                                       │
        └──── Campamento: aves rescatadas, dones, mejoras y tienda ◄────────────┘
```

Cada nivel combina **exploración** (encontrar las plumas, cofres y atajos), **combate** contra grupos de
enemigos y emboscadas que cierran la sala, y **rescate**: cada ave revivida otorga un don permanente. Entre
niveles, el campamento consolida la progresión.

### Mecánicas centrales

| Mecánica | Descripción | Decisión de diseño |
|---|---|---|
| **Dos armas** | Cerbatana (a distancia, munición limitada, recarga manual) y Nanki (cuerpo a cuerpo). | La gestión de dardos obliga a alternar distancia y cercanía en vez de quedarse en una sola. |
| **Tantar (parada)** | Escudo que, usado a tiempo, devuelve las espinas al enemigo. | Premia la lectura de patrones y el *timing* por encima del daño bruto. |
| **Dash** | Se desbloquea en el nivel 2 al rescatar al ermitaño; permite cruzar agua y saltar troncos bajos. | Desbloqueo con gating de nivel (estilo metroidvania ligero): el nivel siguiente se diseña alrededor de él. |
| **Racha de críticos** | Golpes consecutivos sin recibir daño aumentan la probabilidad de crítico. | Recompensa el juego limpio y da una meta de maestría. |
| **Revivir aves** | Mantener R sobre la pluma; el ave vuelve y otorga su don. | Convierte la narrativa (Etsa da vida) en la mecánica central de progresión. |
| **Llamada a Yápankam** | Tres llamadas de ayuda por partida, con el amuleto. | Recurso escaso de rescate para bajar la frustración sin trivializar el combate. |
| **Chontaduro** | Fruto que se cosecha en las palmeras y cura al comerlo. | Curación como decisión táctica (cosechar expone al jugador). |

### Progresión

- **Dones de las aves** (9 especies): escudo de plumas, −25 % de daño recibido, +20 % de velocidad, dash, mayor
  velocidad de ataque, un halcón que caza solo, frutos que curan, +25 % de daño, entre otros.
- **Mejoras al subir de nivel** (11 ramas con tope): vida, fuerza, crítico, dardos perforantes, veneno,
  sangrado, quemadura, carcaj, recarga del dash, daño de las aves y resistencia del Tantar. Permiten *builds*
  distintas (dardos con estados alterados frente a Nanki con sangrado).
- **Códices y «Mis aves»**: fichas de lugares, objetos y aves que aparecen durante el juego; cada una indica en su pie si viene de la tradición shuar («Basado en relatos de la tradición shuar») o si se creó para el juego.

### Estructura del juego

| # | Etapa | Propósito de diseño |
|---|---|---|
| 1 | Pesadilla (cinemática) | Gancho narrativo. |
| 2 | Tutorial | Siete pasos guiados por la paloma; enseña cada verbo de forma aislada. |
| 3 | La verdad (cinemática) | Giro narrativo; Etsa recibe el amuleto. |
| 4 | **Amazonía Baja · Nivel 1** | Río con puente, dos grupos de enemigos y la primera emboscada con espinas. |
| 5 | **Nivel 2** | El ermitaño da el dash; isla del cofre, garza con diálogo de opciones y emboscada. |
| 6 | **Nivel 3** | Gran emboscada en dos oleadas; troncos bajos que exigen el dash. |
| 7 | **Mini jefe: Emboscado de corteza** | Lengua, embestida que rompe árboles, abanico de espinas y camuflaje. |
| 8 | Reflexión con las aves (cinemática) | Transición a la Amazonía Alta. |
| 9 | **Amazonía Alta · Nivel 5** | Derrumbes que cierran el paso, espinas del suelo, guardianes y enemigos élite. |
| 10 | **Nivel 6** | Meganivel de cuatro subregiones: cada una despejada abre la siguiente. |
| 11 | Encuentro con Iwia (cinemática) | Preparación del clímax. |
| 12 | **Pelea con Iwia** | Cambio a vista lateral: dos fases, ondas, rocas, barridos, espíritus y el Soplo del Sol. |
| 13 | Final y créditos | Cierre narrativo. |

**Curva de dificultad.** Cada región introduce un tipo de obstáculo nuevo (agua → emboscadas → derrumbes →
subregiones) y nuevos enemigos (guardianes y élites en la Amazonía Alta) antes de combinarlos; el mini jefe y Iwia evalúan todo lo aprendido. El cambio
de perspectiva en el jefe final marca el clímax y renueva el lenguaje de control al final de la partida.

**Contenido editable.** Los seis niveles y el mini jefe son escenas de Godot (`assets/niveles/`) que se pintan
con TileMap; los grupos de enemigos, las emboscadas y los textos están en `data/*.json`. Diseñadores y artistas
pueden iterar sin tocar código: ver la [guía de edición](recursos/guia-edicion.md).

---

## Controles

| Acción | Teclado y mouse | Táctil |
|---|---|---|
| Moverse | WASD o flechas | Joystick (abajo a la izquierda) |
| Apuntar | Mouse (2 s sin moverlo: puntería automática) | Automático al enemigo más cercano |
| Atacar | Clic izquierdo o J | Atacar |
| Cambiar de arma (cerbatana / Nanki) | Q o rueda del mouse | Arma |
| Tantar (parada) | Clic derecho o K | Tantar |
| Dash | Espacio o Shift | Dash |
| Hablar · Abrir · Cosechar | E · F · G | Hablar · Abrir · Cosechar |
| Revivir un ave (mantener sobre la pluma) | R | Revivir |
| Comer chontaduro · Recargar dardos | Z · C | Chontaduro · Recargar |
| Llamar a Yápankam | V | Paloma |
| Pelea con Iwia: saltar / dash / Soplo del Sol | W, ↑ o Espacio / Shift / X | Salto / Dash / Soplo |
| Diálogo: avanzar / rápido / atrás / saltar / elegir | Enter, Espacio o clic / Shift / Retroceso / Tab / 1-3 | Tocar / Saltar |
| Pausa · Sonido | P o Esc · M | Menú · en la pausa |

Las teclas equivocadas muestran un consejo con la correcta (por ejemplo, intentar soplar con E sobre una pluma).

---

## Arquitectura técnica

El juego es un *port* fiel de un prototipo de referencia escrito en TypeScript/Canvas
(`recursos/prototipo/fuente/etsa_iwia.tsx`). La arquitectura es **híbrida**: la lógica que no necesita física
vive en una simulación pura y determinista, y los niveles de acción usan nodos de Godot.

```text
            ┌──────────────────────── src/scenes/game/game.gd ─────────────────────────┐
 Entrada ─► │ InputRouter ─► InputFrame ─► GameFlow (etapas y capas)                    │
 (teclado,  │                                   │                                       │
  mouse,    │            ┌──────────────────────┼──────────────────────┐                │
  táctil)   │            ▼                      ▼                      ▼                │
            │   Simulación pura (src/sim)   Niveles con nodos     Pelea lateral         │
            │   tutorial, cinemáticas,      (src/nodes: Nivel,    (src/nodes/lateral:   │
            │   campamento, progresión      CharacterBody2D,      pelea_iwia.tscn)      │
            │                               TileMapLayer)                               │
            │            └──────────────► GameEvents ─► Synth (audio) ◄─┘               │
            │                                                                           │
            │  Vistas (src/render) ─► Gfx ─► SubViewport 320×180 ─► escalado entero      │
            └───────────────────────────────────────────────────────────────────────────┘
```

| Capa | Carpeta | Responsabilidad |
|---|---|---|
| Núcleo | `src/core/` | Reloj con *hit-stop*, RNG con semilla, temblor de cámara, *pools* de partículas y textos flotantes. |
| Datos | `src/data/`, `data/*.json` | Etapas, aves, mejoras, tienda, textos y ajustes. Se **extraen automáticamente** del prototipo (`tools/extract_data.py`) y se validan con SHA-256 de la fuente: ningún valor se copia a mano. |
| Entrada | `src/input/` | Teclado, mouse y táctil unificados en un `InputFrame` inmutable por cuadro, con detección de flancos y guarda de 0,25 s entre pantallas. |
| Flujo | `src/flow/` | Máquina de estados `GameFlow`: título, cinemáticas, etapas, campamento y capas (pausa, diálogo, códice, subida de nivel, derrota). |
| Simulación | `src/sim/` | Lógica sin nodos: combate, progresión, tutorial, cinemáticas y campamento. Se prueba sin ventana. |
| Niveles | `src/nodes/` | `Nivel` genérico guiado por datos (grupos, emboscadas, oleadas, derrumbes, subregiones) sobre `CharacterBody2D` y `TileMapLayer`. |
| Pelea final | `src/nodes/lateral/` | Física de plataformas, patrones de Iwia en dos fases y el Soplo del Sol. |
| Dibujo | `src/gfx/`, `src/render/` | `Gfx` reproduce la API de lienzo del prototipo sobre Godot; las vistas dibujan mundo, HUD, menús y capas. Los sprites se leen de escenas editables. |
| Plataforma | `src/audio/`, `src/ui/` | Sonido y música **sintetizados en tiempo real** y controles táctiles. |

### Decisiones técnicas

| Decisión | Motivo |
|---|---|
| **Resolución interna 320 × 180** en un `SubViewport`, escalado entero en escritorio y fraccional en táctil, sin filtrado. | Pixel art nítido en cualquier pantalla 16:9 sin distorsionar la rejilla. |
| **Simulación determinista** con `GameRng` sembrable. | Pruebas reproducibles: los bots y las corridas aleatorias repiten exactamente la misma partida. |
| **Datos extraídos del prototipo** con verificación de hash. | Elimina errores de transcripción y hace detectable cualquier desvío de la referencia. |
| **Niveles como escenas `.tscn` + datos JSON.** | Separa el trabajo de diseño de niveles del de programación. |
| **Sprites en escenas `SpriteFrames`** que el render respeta (`offset`, `scale`, `modulate`, cuadros). | Los artistas redibujan PNG sin tocar código; la lógica de animación sigue siendo determinista. |
| **Audio sintetizado por código.** | Cero recursos de terceros y una exportación web muy liviana. |
| **Exportación web de un solo hilo.** | No requiere `SharedArrayBuffer` ni cabeceras COOP/COEP: funciona en GitHub Pages. |
| **Builds de depuración con ganchos** (`debug/`, `window.__etsa`) y release sin ellos. | Automatización de pruebas en navegador sin contaminar el build publicado (lo verifica la CI). |

---

## Calidad y verificación

### Resultados

| Métrica | Valor |
|---|---|
| Casos automáticos (GdUnit4) | **667, 0 fallos**; 109 omitidos de forma justificada (108 de la etapa 4.1 retirada y 1 pendiente) |
| Requisitos trazados (matriz de la fase final) | **392**: 328 con prueba automática que pasa (54 de ellos con verificación manual pendiente) y 64 solo manuales |
| Requisitos sin prueba o fallando | **0** |
| Casos manuales documentados | 118 en la fase final, con criterio Gherkin y casillas por plataforma |

### Estrategia de pruebas

| Nivel | Qué cubre |
|---|---|
| **Unitarias e integración** | Combate, enemigos, aves, río, mecanismos, tutorial, progresión, HUD, menús, diálogo y entrada. |
| **Fidelidad al prototipo** | Cada texto se compara con el código fuente de la referencia; sprites, fuente y mapas se comparan casilla a casilla contra datos *golden*. |
| **Basadas en propiedades** | Invariantes de la especificación (p. ej. la vida nunca supera su máximo; Etsa nunca sale del mapa; valores siempre finitos). |
| **Punta a punta** | Un bot recorre las 13 etapas del título a los créditos con el juego real (`test/e2e/test_fase_final_e2e.gd`). |
| **Robustez (*fuzzing*)** | Corridas de entradas aleatorias en cada nivel y en la pelea final, con el bucle real del motor, verificando invariantes. |
| **Trazabilidad** | Cada prueba cita los requisitos que cubre (`REQ-…`, `P-…`); `tools/matriz_resultados.py` genera la matriz. |

### Puerta de calidad

`tools/check.ps1` corre en local como hook `commit-msg` y en la CI; un commit con algún paso en rojo se rechaza:

1. `gdformat --check`: formato uniforme.
2. `gdlint`: reglas de estilo y complejidad (p. ej. máximo 20 métodos públicos por clase).
3. Godot `--import`: compilación de todos los scripts con tipado estricto.
4. GdUnit4: la suite completa en una ventana real, para cubrir también los eventos de entrada.

### Integración y entrega continuas

En cada *push* y *pull request*, [GitHub Actions](.github/workflows/ci.yml) ejecuta lint, análisis, la suite
completa (con reportes como artefacto), exporta `Web-Release` y `Web-Debug` y hace una **prueba de humo** que
garantiza que el release no incluye `debug/`, `tools/` ni pruebas y que el build de depuración sí trae los
ganchos. GitHub Pages publica `docs/` desde `main`.

---

## Proceso de ingeniería

### Cadena de producción (*software factory*)

| Etapa | Herramienta | Entregable |
|---|---|---|
| 1. Prototipo | Agente construido con Grok | Prototipo jugable de referencia (`recursos/prototipo/`). |
| 2. Especificación | Agente construido con Grok | Requisitos, propiedades, matriz de trazabilidad y definición de terminado (`recursos/specs-etsa/`). |
| 3. Casos de prueba | Agente construido con Grok | Casos funcionales derivados de los requisitos. |
| 4. Implementación con TDD | Claude Code | Port a Godot: pruebas en rojo primero, luego el código, con lint, CI y registro de desvíos. |
| 5. Revisión funcional | Claude en Chrome | Recorrido del build publicado en el navegador, con capturas (`recursos/plan/cierre/`). |

El equipo diseñó, dirigió y validó cada etapa: aprobó las especificaciones, decidió cada desvío respecto del
prototipo y cerró las preguntas abiertas.

### Prácticas

- **Especificación primero.** Cada comportamiento tiene un requisito con criterio de aceptación.
- **TDD estricto.** Cada iteración tiene un commit `test:` con las pruebas en rojo y uno `feat:` que las pone en verde.
- **Desvíos registrados.** Toda diferencia con el prototipo se documenta y aprueba en
  [`recursos/plan/desvios.md`](recursos/plan/desvios.md) (D-01 a D-26).
- **Sin valores inventados.** Las decisiones abiertas (`PEND-xx`) quedan como constantes `TODO(PEND-xx)` con el
  valor del prototipo y sus pruebas omitidas hasta cerrarse.
- **Commits convencionales** (`feat:`, `fix:`, `test:`, `docs:`, `build:`, `chore:`) en español.

---

## Compilar y ejecutar

### Requisitos

| Herramienta | Versión | Uso |
|---|---|---|
| [Godot Engine](https://godotengine.org/download/archive/) | 4.7.2 estable (estándar, no .NET) | Ejecutar y exportar. **Es lo único necesario para jugar.** |
| Plantillas de exportación | 4.7.2 | Solo para exportar |
| Python + [gdtoolkit](https://github.com/Scony/godot-gdscript-toolkit) | 3.12 / 4.5.0 (fijada) | Solo para desarrollar (formato, lint y herramientas) |

### Ejecutar

```powershell
git clone https://github.com/lisneirytorres/etsa-iwia.git
cd etsa-iwia
```

- **Con el editor:** abrir Godot 4.7.2 → **Importar** → `project.godot` → **F5**.
- **Desde la consola** (la primera vez hay que importar, porque `.godot/` no está versionado):

  ```powershell
  $env:GODOT = "C:\ruta\a\Godot_v4.7.2-stable_win64_console.exe"
  & $env:GODOT --headless --path . --import   # solo la primera vez
  & $env:GODOT --path .
  ```

  En Linux o macOS: `godot --headless --path . --import` y luego `godot --path .`.

En el build de depuración (desde el editor), el título agrega **«Elegir sección»** para saltar a cualquier etapa.

### Desarrollar y probar

```powershell
py -m pip install --user "gdtoolkit==4.5.0"
git config core.hooksPath .githooks                              # activa la puerta de calidad
powershell -ExecutionPolicy Bypass -File tools/check.ps1         # verificación completa

# Una sola suite:
& $env:GODOT --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://test/unit/test_combat_melee.gd --ignoreHeadlessMode -c
```

### Exportar

```powershell
& $env:GODOT --headless --path . --export-release "Web-Release"     docs/index.html            # GitHub Pages
& $env:GODOT --headless --path . --export-debug   "Web-Debug"       build/web-debug/index.html
& $env:GODOT --headless --path . --export-release "Windows-Release" build/windows/etsa.exe
```

Tras publicar, recargar sin caché (Ctrl+Shift+R): Pages guarda el `.pck` en caché unos 10 minutos.

---

## Estructura del repositorio

```text
etsa-iwia/
├── src/                 Código del juego (escena principal: src/scenes/main.tscn)
│   ├── core/  data/  input/  flow/  sim/     Núcleo, datos, entrada, flujo y simulación pura
│   ├── nodes/           Niveles con nodos de la fase final y pelea lateral (lateral/)
│   └── gfx/  render/  audio/  ui/            Dibujo, sonido sintetizado y táctil
├── assets/
│   ├── niveles/         Una escena por nivel, paletas de terreno y copas
│   ├── personajes/      Etsa, Yápankam, Iwia, enemigos y aves (escena + SpriteFrames + PNG)
│   ├── objetos/         Cofres, jaulas, palmeras, río…
│   └── escenario/       Elementos de las cinemáticas
├── data/                Datos editables del juego (JSON)
├── test/                unit/, e2e/ y support/ (dobles de prueba y bots)
├── tools/               check.ps1, extracción de datos, horneado de recursos, matriz de resultados
├── debug/               Ganchos de prueba (solo en builds de depuración)
├── docs/                Exportación web publicada en GitHub Pages
├── recursos/            Especificaciones, plan, desvíos, cierre, prototipo y bases del concurso
└── .github/workflows/   CI
```

---

## Estado y limitaciones conocidas

| Aspecto | Estado |
|---|---|
| Juego completo | Jugable de punta a punta en web y Windows; verificado por el recorrido automático de las 13 etapas. |
| Pruebas automáticas | En verde en cada commit y en la CI. |
| Pruebas manuales | 64 requisitos solo manuales y 54 con verificación manual pendiente, listados en la [hoja de pruebas](recursos/plan/cierre/fase-final/hoja-pruebas-manuales.md). |
| Dispositivo táctil real | Controles táctiles implementados y cubiertos por pruebas automáticas; falta probarlos en un celular. |
| Prueba con jugadores externos | Pendiente: la revisión funcional la hizo el propio equipo de desarrollo. |
| Licencia | Por definir. |

El detalle está en [`recursos/plan/cierre-fase-final.md`](recursos/plan/cierre-fase-final.md).

---

## Documentación

| Documento | Contenido |
|---|---|
| [Guía de edición](recursos/guia-edicion.md) | Cómo editar niveles, sprites y datos sin tocar código. |
| [`recursos/specs-etsa/`](recursos/specs-etsa/) | Especificaciones de la fase 1 y de la fase final: requisitos por área, glosario, propiedades, trazabilidad y definición de terminado. |
| [`recursos/plan/plan-fase-1.md`](recursos/plan/plan-fase-1.md) | Plan de trabajo por fases e iteraciones. |
| [`recursos/plan/cierre-fase-final.md`](recursos/plan/cierre-fase-final.md) | Cierre de la fase final: iteraciones, verificación y pendientes. |
| [`recursos/plan/cierre/fase-final/matriz-14-resultados.md`](recursos/plan/cierre/fase-final/matriz-14-resultados.md) | Resultado de cada requisito (se regenera con `py -3.12 -I tools/matriz_resultados.py .`). |
| [`recursos/plan/desvios.md`](recursos/plan/desvios.md) | Diferencias aprobadas con el prototipo. |
| [`recursos/Bases_para_el_PyWeekend_19na.pdf`](recursos/Bases_para_el_PyWeekend_19na.pdf) | Bases del concurso. |

---

## Equipo y créditos

**Equipo Pluma viva** · Escuela Superior Politécnica del Litoral (ESPOL)

| Integrante | Usuario de GitHub |
|---|---|
| Lisneiry Torres | [@lisneirytorres](https://github.com/lisneirytorres) |
| Marcelo Loor | [@M-Loor](https://github.com/M-Loor) |
| Cesar Lino | [@Conan942](https://github.com/Conan942) |
| Germain García | [@Germain2907](https://github.com/Germain2907) |

- **Arte, sonido y música:** 100 % originales, sin recursos de terceros. Los sprites se generaron por código a
  partir del prototipo y se guardaron como PNG editables; el sonido y la música se sintetizan en tiempo real.
- **Motor:** [Godot Engine](https://godotengine.org) 4.7.2 (MIT).
- **Pruebas:** [GdUnit4](https://github.com/MikeSchulze/gdUnit4) (MIT), solo en desarrollo.
- **Inspiración:** la leyenda shuar «Etsa y el demonio Iwia».
- **Aves:** especies reales de la Amazonía ecuatoriana, identificadas con guiapuyo.com.
- **Evento:** PyWeekend 19, ESPOL.
