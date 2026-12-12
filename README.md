# Etsa y el demonio Iwia

[![CI](https://github.com/lisneirytorres/etsa-iwia/actions/workflows/ci.yml/badge.svg)](https://github.com/lisneirytorres/etsa-iwia/actions/workflows/ci.yml)
![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)
![GDScript tipado](https://img.shields.io/badge/GDScript-tipado-355570)
![Pruebas: 467](https://img.shields.io/badge/pruebas-467%20GdUnit4-2e7d32)

**Etsa y el demonio Iwia** es un juego de acción y aventura 2D en pixel art, vista desde arriba, basado en una
leyenda shuar. Lo hizo el **Equipo Pluma viva** para el **PyWeekend 19 (ESPOL)** con **Godot 4.7.2** y GDScript.

### ▶ [Jugar en el navegador](https://lisneirytorres.github.io/etsa-iwia/)

Funciona con teclado y mouse, o con pantalla táctil (en horizontal). No hay que instalar nada.

| Título | Cinemática | Nivel 4.1: Río crecido |
|---|---|---|
| ![Pantalla de título](recursos/plan/cierre/prueba-funcional/00.jpg) | ![Cinemática La verdad](recursos/plan/cierre/prueba-funcional/10.jpg) | ![Nivel 4.1](recursos/plan/cierre/prueba-funcional/13.jpg) |

---

## Contenido

1. [Sobre el juego](#sobre-el-juego)
2. [Estado del proyecto](#estado-del-proyecto)
3. [Controles](#controles)
4. [Ejecutar desde el código](#ejecutar-desde-el-código)
5. [Editar niveles y sprites](#editar-niveles-y-sprites)
6. [Arquitectura](#arquitectura)
7. [Estructura del repositorio](#estructura-del-repositorio)
8. [Calidad y pruebas](#calidad-y-pruebas)
9. [Integración continua y publicación](#integración-continua-y-publicación)
10. [Cómo se desarrolló: software factory](#cómo-se-desarrolló-software-factory)
11. [Metodología de trabajo](#metodología-de-trabajo)
12. [Documentación](#documentación)
13. [Equipo](#equipo)
14. [Créditos y licencias](#créditos-y-licencias)

---

## Sobre el juego

### La leyenda y lo que inventamos

**De la tradición shuar:** Iwia mató a los padres de Etsa y lo crio como suyo; se comía a las aves que Etsa
cazaba. La paloma Yápankam le contó la verdad. Etsa revivió a las aves soplando sus plumas y venció a Iwia.

**Inventado para el juego:** la pesadilla, las regiones, el Jaguar, los enemigos, los monstruitos, la garza,
el espíritu, el Soplo del Sol, el amuleto, la ayuda de Yápankam y los dones de las aves. Las 10 aves son
especies reales (guiapuyo.com). Los textos sobre el Tantar, el Nanki, los dardos, la chonta y la tzantza son
del equipo.

Es el mismo texto de la pantalla «Leyenda e invención» del juego.

### Qué incluye esta entrega (fase final)

El juego completo, del título a los créditos, fiel al prototipo `edits51`:

| # | Etapa | Qué hay |
|---|---|---|
| 1 | **Pesadilla** | Cinemática de apertura. |
| 2 | **Tutorial** | Siete pasos guiados por la paloma blanca. |
| 3 | **La verdad** | Yápankam le cuenta la verdad a Etsa y le da el amuleto. |
| 4 | **Amazonía Baja · Nivel 1** | Río con puente, dos grupos de enemigos y una emboscada que cierra la sala con espinas. |
| 5 | **Nivel 2** | El ermitaño da el dash para cruzar el agua; isla del cofre, garza con diálogo y emboscada. |
| 6 | **Nivel 3** | La gran emboscada en dos oleadas y troncos bajos que se saltan con dash. |
| 7 | **Mini jefe** | El Emboscado de corteza (lengua, embestida que rompe árboles, abanico de espinas y camuflaje) y la jaula de las aves. |
| 8 | **Cinemática r1** | Rumbo a la Amazonía Alta. |
| 9 | **Amazonía Alta · Nivel 5** | Derrumbes: la tierra cae y cierra el paso; espinas del suelo, guardianes y enemigos élite. |
| 10 | **Nivel 6** | Meganivel de cuatro subregiones; cada una despejada abre la tierra hacia la siguiente. |
| 11 | **Antes de Iwia** | Cinemática. |
| 12 | **Pelea con Iwia** | Vista lateral: dos fases, ondas, rocas, barridos, espíritus y el Soplo del Sol. |
| 13 | **Final** | Cinemática y créditos. |

Después de cada nivel hay un campamento con las aves rescatadas y las mejoras. También hay códice, pausa,
sonido, pantalla completa, experiencia y subidas de nivel, racha de críticos y controles táctiles.

Cada nivel es una **escena editable** de Godot en `assets/niveles/` (`nivel_1.tscn` a `nivel_6.tscn` y
`nivel_4_mini_jefe.tscn`): el suelo se pinta con la pestaña TileMap y el inicio, la salida, las plumas y los
personajes se arrastran. Los grupos de enemigos, las emboscadas y la cantidad de enemigos de cada nivel
siguen en los **datos editables** de `data/*.json`. Todo se puede cambiar sin tocar el código.

---

## Estado del proyecto

| Aspecto | Estado |
|---|---|
| Fase final | Jugable de punta a punta. Un bot recorre las 13 etapas hasta los créditos con el juego real (`test/e2e/test_fase_final_e2e.gd`). |
| Pruebas automáticas | 638 casos, ninguno falla; 109 se omiten (108 son de la 4.1 antigua, retiradas, y 1 espera el pendiente C6). Corridas al azar en cada nivel y en la pelea. |
| Requisitos (matriz 14 de la fase final) | 392: 328 pasan su prueba automática (a 54 de ellos les falta además la manual) y 64 son solo manuales. Ninguno falla, ninguno queda sin prueba ni esperando una decisión. |
| Pendientes | Ver [`recursos/plan/cierre-fase-final.md`](recursos/plan/cierre-fase-final.md). |
| Plataformas | Web (GitHub Pages) y Windows. Falta probar en un celular táctil real. |

---

## Controles

| Acción | Teclado y mouse | Pantalla táctil |
|---|---|---|
| Moverse | WASD o flechas | Joystick abajo a la izquierda |
| Apuntar | Mouse (2 s sin moverlo: puntería automática) | Automático, al enemigo más cercano |
| Atacar | Clic izquierdo o J | Atacar |
| Cambiar de arma (cerbatana o Nanki) | Q o rueda del mouse | Arma |
| Tantar (a tiempo, devuelve las espinas) | Clic derecho o K | Tantar |
| Dash (desde el nivel 2, con el ermitaño) | Espacio o Shift | Dash |
| Hablar | E | Hablar |
| Abrir (cofre, jaula) | F | Abrir |
| Cosechar chontaduro | G | Cosechar |
| Revivir un ave (mantener sobre la pluma) | R | Revivir |
| Comer un chontaduro | Z | Chontaduro |
| Recargar dardos (niveles, mini jefe y pelea) | C | Recargar |
| Llamar a Yápankam (3 llamadas, con el amuleto) | V | Paloma |
| Pelea con Iwia: saltar / dash / Soplo del Sol | W, ↑ o Espacio / Shift / X | Salto / Dash / Soplo |
| Diálogo: avanzar / rápido / línea anterior / saltar / elegir | Enter, Espacio o clic / Shift / Retroceso / Tab / 1-3 | Tocar / Saltar |
| Pausa | P o Esc | Menú |
| Sonido | M | En la pausa |

---

## Ejecutar desde el código

### Requisitos

| Herramienta | Versión | Para qué |
|---|---|---|
| [Godot Engine](https://godotengine.org/download/archive/) | 4.7.2 estable (estándar, no .NET) | Abrir, correr y exportar el juego. **Es lo único necesario para jugar.** |
| Plantillas de exportación de Godot | 4.7.2 | Solo para exportar |
| Python | 3.12 | Solo para desarrollar: herramientas de verificación y documentación |
| [gdtoolkit](https://github.com/Scony/godot-gdscript-toolkit) | 4.x | Solo para desarrollar: formato (`gdformat`) y lint (`gdlint`) |

### Correr el juego

1. Clona el repositorio y entra en la carpeta:

   ```powershell
   git clone https://github.com/lisneirytorres/etsa-iwia.git
   cd etsa-iwia
   ```

2. **Opción A, con el editor:** abre Godot 4.7.2, elige **Importar**, selecciona `project.godot` y pulsa **F5**.
   El editor importa el proyecto solo la primera vez.

3. **Opción B, desde la consola:** la primera vez hay que importar el proyecto, porque la carpeta `.godot/` no
   está en el repositorio. Sin este paso aparecen errores como `Identifier "Gfx" not declared`.

   ```powershell
   $env:GODOT = "C:\ruta\a\Godot_v4.7.2-stable_win64_console.exe"
   & $env:GODOT --headless --path . --import   # solo la primera vez
   & $env:GODOT --path .
   ```

   En Linux o macOS es igual, usando el ejecutable de Godot de esa plataforma (`godot --headless --path . --import`
   y luego `godot --path .`).

### Preparar el entorno de desarrollo

Solo si vas a modificar el código:

```powershell
py -m pip install --user "gdtoolkit==4.*"
git config core.hooksPath .githooks   # activa el hook commit-msg que corre tools/check.ps1
```

Cuando se corre desde el editor (build de depuración), el título agrega **«Elegir sección»** para saltar a
cualquier parte. Además se cargan los ganchos de prueba de `debug/`. El build de release no trae ninguna de las
dos cosas.

---

## Editar niveles y sprites

Los niveles y todo lo que se ve en ellos se pueden cambiar a mano en Godot, sin tocar el código. Después de un
`git pull`, recarguen el proyecto en Godot (**Proyecto → Recargar proyecto actual**).

**En cualquier escena de sprites** se puede cambiar:

- **Los PNG**: se redibujan con cualquier editor de imágenes (Aseprite, Piskel, GIMP…), sin cambiar su tamaño
  si no hace falta.
- **El `.tres` (SpriteFrames)**: cuántos cuadros tiene cada animación y a qué velocidad van.
- **El nodo `Sprite` de la escena**: `offset` (dónde va el dibujo respecto al pie), `scale` y `modulate` (para
  teñir). El juego respeta estos cambios.

La **descripción del nodo raíz** de cada escena (panel Inspector) dice dónde va el pie y qué partes sigue
poniendo el juego por código.

| Qué | Dónde | Qué se edita |
|---|---|---|
| Niveles | `assets/niveles/nivel_1.tscn` … `nivel_6.tscn` y `nivel_4_mini_jefe.tscn` | El suelo se pinta con la pestaña **TileMap** del nodo `Terreno` (pasto, río, árboles, rocas, troncos…). Las marcas de inicio, salida, plumas, cofre, garza, altar, jaula y jefe se arrastran. El botón **Volver al mapa original** del nodo raíz deshace los cambios. |
| Dibujos del suelo | `assets/niveles/terreno/` y `assets/niveles/copas/` | Una paleta por región (Amazonía baja y alta) y las copas de los árboles. |
| Enemigos | `assets/personajes/enemigos/` | Sombra, murciélago, espinero, guardián y Emboscado de corteza. Cada estado es una animación (por ejemplo `quieto`, `carga` y `expuesto` del guardián; `corre`, `prepara`, `boca` y `lengua` del mini jefe). |
| Aves | `assets/personajes/aves/` | Cada especie tiene `alas_abajo` y `alas_arriba`; la paloma, además, las mismas con collar; la garza, `quieta`. Cada ave tiene su pluma en `<ave>_pluma.tscn`. La silueta negra del códice sale sola del sprite. |
| Objetos | `assets/objetos/` | Cofre (`cerrado`, `abierto`), palanca (`apagada`, `activada`), altar, jaula del perico (`cerrada`, `rota`), jaula del mini jefe (`cerrada`, `abierta`), palmera (`baja`/`alta`, con o sin `_fruto`), chontaduro, bloque del derrumbe, Nanki (`arriba`, `lateral`) y escudo. |
| Tronco y canoa del río | `assets/objetos/rio/` | Piezas que el juego apila según el largo. Tronco: `tronco_punta`, `tronco_cuerpo` (se repite) y `tronco_fin`. Canoa: `canoa_proa`, `canoa_cuerpo` (se repite), `canoa_banco` y `canoa_popa`. |
| Personajes | `assets/personajes/` | Etsa, Yápankam e Iwia. |
| Escenario de las cinemáticas | `assets/escenario/` | Cielo, astros, árboles, arbustos, casa, fuego, suelo, interior, guarida y haz de luz. |
| Datos | `data/*.json` | Textos, aves, enemigos por nivel, emboscadas y otros valores del juego. |

**Siguen en el código** (a propósito): los efectos (brillos, `!`, textos sobre los objetos, la salida,
partículas, proyectiles, aura de élite, camuflaje, lengua del mini jefe, destello blanco del golpe, temblor y
vaivén de los enemigos), el HUD (barras, iconos, minimapa) y los menús y el códice.

**Ojo con dos cosas:**

- Los colores de las aves en `data/aves.json` ya no las repintan: para cambiar un ave hay que editar su PNG.
- `tools/hornear_enemigos.gd`, `tools/hornear_aves_objetos.gd` y `tools/hornear_escenario.gd` vuelven a
  generar los PNG originales y **pisan los que se hayan redibujado**. Úsenlos solo para volver al original.

---

## Arquitectura

El juego es un port fiel del prototipo de referencia (`recursos/prototipo/fuente/etsa_iwia.tsx`). Separa la
**simulación**, que no usa nodos y es determinista con semilla, del **dibujo** y de la **plataforma**: entrada,
audio y táctil. Así casi toda la lógica se prueba sin abrir una ventana.

```text
             ┌──────────────────────── src/scenes/game/game.gd ────────────────────────┐
 Entrada  ─► │ InputRouter ─► InputFrame ─► GameFlow (escenas y capas) ─► StageWorld   │
 (teclado,   │                                   │                          (sim)       │
  mouse,     │                                   ▼                            │         │
  táctil)    │  Synth (audio) ◄── GameEvents ◄───┴────────────────────────────┘         │
             │                                   │                                      │
             │  Vistas (render/) ─► Gfx ─► SubViewport 320×180 ─► escalado en pixel art  │
             └──────────────────────────────────────────────────────────────────────────┘
```

| Capa | Carpeta | Responsabilidad |
|---|---|---|
| Núcleo | `src/core/` | Reloj con pausas de impacto, azar con semilla, temblor de cámara y pools de partículas y de textos flotantes. |
| Datos | `src/data/` | Etapas, aves, mejoras, tienda, textos y ajustes. Se extraen del prototipo con `tools/extract_data.py`, para que ningún texto ni valor se copie a mano. La excepción son los diálogos de las cinemáticas (`Texts.CINE`), que se pueden editar. |
| Entrada | `src/input/` | Teclas, mouse, flancos de pulsación y una guarda de 0,25 s entre pantallas. Cada cuadro produce un `InputFrame` inmutable. |
| Flujo | `src/flow/` | `GameFlow`: título, cinemáticas, etapas, campamento y capas (pausa, diálogo, códice, subida de nivel, derrota). |
| Simulación | `src/sim/` | Etsa, combate, proyectiles, enemigos, aves, río, emboscada, mecanismos, tutorial, cinemáticas, campamento y progresión. Todo sin nodos de Godot. |
| Dibujo | `src/gfx/`, `src/render/` | `Gfx` reproduce el lienzo del prototipo sobre Godot. Las vistas dibujan menús, cinemáticas, el mundo, el HUD, las capas y el campamento. |
| Plataforma | `src/audio/`, `src/ui/` | Sonido y música sintetizados por código, y controles táctiles. |

**Decisiones técnicas:**

- **Resolución interna de 320 × 180.** En escritorio se escala por un factor entero y en táctil por uno fraccional, siempre sin suavizado.
- **Personajes como escenas de Godot.** Etsa, la paloma e Iwia tienen cada uno su carpeta en `assets/personajes/` (`etsa/`, `paloma/`, `iwia/`), con su escena (`etsa.tscn`…), su `SpriteFrames` (`etsa.tres`…) y sus PNG. La escena tiene un nodo raíz en los pies y un hijo `Sprite` (`AnimatedSprite2D`). El juego dibuja a cada personaje según su `Sprite`: los cuadros (`sprite_frames`), `position`, `scale`, `offset` y `modulate` (tinte). Dónde está el personaje, el ritmo de sus animaciones y el orden de dibujo siguen en el código, así que la velocidad del `SpriteFrames` y mover el nodo raíz no cambian el juego. Los PNG se editan con cualquier editor de imágenes; los cuadros de cada animación se eligen en `etsa.tres`, `paloma.tres` e `iwia.tres`. Etsa debe tener 1, 4 y 4 cuadros, y la paloma 3 por animación; Iwia admite cualquier número. Los retratos y la Etsa a 2x de la primera cinemática usan los cuadros, pero no el resto del nodo. `assets/vista_previa_sprites.tscn` muestra a los personajes animados (F6) y el juego no la usa. La fuente, el sonido y la música se siguen generando por código a partir de los datos del prototipo.
- **Escenario de las cinemáticas como escenas de Godot.** El cielo, el sol y la luna, los árboles, los arbustos, las casas, el fuego, el suelo, el interior de la casa, la guarida y el haz de luz están en `assets/escenario/`, una carpeta por elemento con su escena, su `SpriteFrames` y sus PNG, igual que los personajes. Cada variante es una animación del `SpriteFrames` (por ejemplo, `dia_1` y `noche_1` en el árbol, o `normal` y `ruina` en la casa). Para cambiar un elemento basta con redibujar su PNG o cambiar los cuadros en su `.tres`. El nodo raíz marca el punto que el código pone en su lugar (la descripción del nodo en el editor lo explica), y `offset`, `scale`, `modulate` y la velocidad de la animación del `Sprite` sí se respetan. El fuego tiene 24 cuadros. Los efectos (brasas, plumas que caen, aves, humo, motas de luz y oscurecido) siguen en el código. `tools/hornear_escenario.gd` vuelve a generar los PNG originales, pero pisa los que se hayan redibujado.
- **Web de un solo hilo.** No necesita SharedArrayBuffer ni cabeceras especiales, así que funciona en GitHub Pages.
- **Determinismo.** `GameRng` acepta semilla. Las pruebas de punta a punta y los bots repiten exactamente la misma partida.

### Versión con nodos (`src/nodes/`)

Junto al juego hay una segunda versión de la etapa **4.1 Baja: Río crecido**, armada con nodos de Godot. Para
probarla se abre `src/nodes/nivel_prueba.tscn` y se pulsa F6. El juego actual no la usa.

En esta versión la simulación no va aparte: Etsa y los enemigos son `CharacterBody2D`, el mapa es un
`TileMapLayer` y los objetos son nodos de la escena. Lo demás se reutiliza de la arquitectura principal: `Gfx`
y las vistas (`TopView`, `HudView`, `OverlayView`) para dibujar, `Stages` y `Birds` para los datos, `GameRng`
para el azar, `Synth` para el sonido e `InputRouter` para la entrada.

Tiene lo mismo que el juego en esa etapa: sonido y música, HUD con minimapa, cartel de entrada, experiencia y
mejoras al subir de nivel, refuerzos, llamada a Yápankam, parada con el Tantar, pausa al golpear, códice, pausa
y derrota.

| Parte | Cómo está hecha |
|---|---|
| Etsa | `CharacterBody2D` con cerbatana, Nanki, Tantar, vida, soplar y comer. |
| Enemigos | `CharacterBody2D`: sombra, murciélago, espinero y lazo. |
| Río | Troncos y canoas como nodos. |
| Objetos | Plumas, salida, ojo de piedra, cofre, palanca, palmeras, chontaduros, emboscada y copas de los árboles. Sus escenas están en `assets/nivel/`. |

**Cómo se edita el mapa en el editor:**

- **Terreno.** El mapa es el `TileMapLayer` «Terreno», guardado en la escena. Se pinta en el nodo Terreno,
  pestaña TileMap, y da las colisiones. El recuadro amarillo es el borde del mapa.
- **Obstáculos.** Árboles, rocas, palmeras y espinas son hijos de «Obstaculos». Se arrastran y se pegan a la
  casilla; se eligen con un clic en el tronco o en la copa.
- **Objetos y enemigos.** Etsa, plumas, salida, ojo de piedra, cofre, palanca, emboscada (con su radio) y los
  enemigos del comienzo (nodo «Enemigos») están en la escena y se mueven ahí.
- **Río.** El cauce se pinta con la casilla «río». Los troncos y canoas son hijos de «Rio» y se arrastran por su
  columna; la velocidad, el alto y si es canoa se cambian en el Inspector.
- **Zonas.** Las zonas con nombre son hijas de «Zonas».
- **Generar mapa.** En el Inspector del nodo Terreno, el grupo «Generar mapa» tiene los botones «Generar mapa
  nuevo» (al azar o con la semilla elegida) y «Volver al mapa original». Los dos borran lo hecho a mano; se
  deshace con Escena > Revertir escena.

**Teclas:** flechas o WASD, J o clic para atacar, Q para cambiar de arma, F, K o clic derecho para el escudo, C
para recargar, E para soplar o usar, R para comer, V para llamar a Yápankam, P o Esc para pausar y M para
silenciar.

---

## Estructura del repositorio

| Ruta | Contenido |
|---|---|
| `src/` | Código del juego (ver [Arquitectura](#arquitectura)). La escena principal es `src/scenes/main.tscn`. |
| `assets/personajes/` | Una carpeta por personaje (Etsa, la paloma, Iwia) con su escena, su `SpriteFrames` y sus PNG a tamaño real. El juego dibuja a cada personaje según el nodo `Sprite` de su escena. |
| `assets/personajes/enemigos/` | Una carpeta por enemigo (sombra, murciélago, espinero, guardián y el Emboscado de corteza) con su escena, su `SpriteFrames` y sus PNG. Cada estado del enemigo es una animación (por ejemplo `quieto`, `carga` y `expuesto` del guardián); la descripción del nodo raíz lo explica. El juego usa los cuadros, su velocidad, `position`, `scale`, `offset` y `modulate` del `Sprite` (`src/render/enemigo_arte.gd`). Siguen en el código el aura de élite, la lengua del mini jefe, las barras, las marcas de estado, el temblor del guardián, el vaivén del murciélago, el camuflaje y el destello blanco. `tools/hornear_enemigos.gd` vuelve a generar los PNG originales (pisa los redibujados). |
| `assets/personajes/aves/` y `assets/objetos/` | Una carpeta por ave (con su pluma en `<ave>_pluma.tscn`) y por objeto de los niveles: cofre, palanca, altar, jaula del perico, jaula del mini jefe, palmera, chontaduro, bloque del derrumbe, Nanki y escudo de Etsa, y el tronco y la canoa del río (`rio/`, en piezas que el juego apila según el largo: punta, cuerpo que se repite y fin). Las aves tienen `alas_abajo` y `alas_arriba` (la paloma, también con collar); los objetos, una animación por estado (`cerrado`/`abierto`, `baja_fruto`...). La descripción del nodo raíz dice dónde va el pie. Una especie nueva de `data/aves.json` sin carpeta se ve como el perico. Siguen en el código los brillos, los `!`, los textos, la salida, el arco de progreso de la pluma, las siluetas (salen del sprite) y el aleteo. `tools/hornear_aves_objetos.gd` vuelve a generar los PNG originales (pisa los redibujados). |
| `assets/vista_previa_sprites.tscn` | Escena para ver a los personajes animados. El juego no la usa. |
| `src/nodes/` | Versión con nodos de Godot: el nivel genérico de la fase final (`nivel.gd`, `mapa_texto.gd`), Etsa, enemigos y objetos, la pelea lateral con Iwia (`lateral/`) y la 4.1 antigua de prueba (`nivel_prueba.tscn`). |
| `assets/nivel/` | Escenas de los objetos del nivel con nodos: tronco, pluma, salida, cofre o palanca (`npc.tscn`) y chontaduro. Los obstáculos: árbol, árbol sin choque, roca, palmera y espinas (`obstaculo.gd`). También `ojo.tscn`, `emboscada.tscn`, `tronco.tscn` y `zona_nombre.tscn`; el lugar de un enemigo al empezar es `assets/personajes/enemigo/inicio_enemigo.tscn`. También la paleta del Terreno (`terreno.tres` y `terreno_atlas.png`, una casilla por tipo) y las copas (`copa_0.png` a `copa_2.png`), que se rehacen con `src/nodes/herramientas/hornear_terreno.gd -- atlas`. |
| `assets/niveles/` | Una escena por nivel de la fase final (raíz `MapaNivel`). `Terreno` es el suelo que se ve: la columna de la paleta es el tipo de casilla (Inspector del nodo y `Terreno.NOMBRES`) y la fila es solo el dibujo; en los árboles la fila 0, 1 o 2 elige la copa. `Marcas` tiene un `MarcaNivel` por punto (inicio, salida, pluma con su número, cofre, garza, altar, jaula y jefe). Las paletas están en `terreno/` (`terreno_baja.png` y `terreno_alta.png`, 22 tipos × 6 variantes, con su TileSet) y las copas en `copas/`; se redibujan con cualquier editor de imágenes. El botón «Volver al mapa original» del nodo raíz rehace la escena desde el mapa de texto de `data/etapas.json`, y `tools/hornear_niveles.gd` rehace todo (pisa lo cambiado a mano). |
| `assets/escenario/` | Elementos del escenario de las cinemáticas (cielo, astros, árbol, arbusto, casa, fuego, suelo, interior, guarida y haz), cada uno con su escena, su `SpriteFrames` y sus PNG. El juego los dibuja con `src/render/scenery_art.gd`. |
| `debug/` | Ganchos de prueba: `window.__etsa` en la web y la API de `debug_hooks.gd`. Solo van en los builds de depuración. |
| `test/unit/` | Pruebas unitarias y de integración con GdUnit4. |
| `test/e2e/` | Pruebas de punta a punta: el recorrido de la fase final hasta los créditos y las pruebas retiradas de la 4.1. |
| `test/support/` | Dobles de prueba: un `Gfx` que graba lo que se dibuja y el bot de la 4.1. |
| `tools/` | Verificación local (`check.ps1`), extracción de datos, capturas, matriz de resultados y hoja de pruebas manuales. |
| `addons/gdUnit4/` | Framework de pruebas. Solo se usa en desarrollo y no va en los builds. |
| `docs/` | Exportación web de release que publica GitHub Pages. |
| `recursos/` | Specs de la fase 1, plan, desvíos, documentos de cierre, el prototipo de referencia y las bases del concurso. |
| `.github/workflows/ci.yml` | Integración continua. |

---

## Calidad y pruebas

### Verificación local

```powershell
powershell -ExecutionPolicy Bypass -File tools/check.ps1
```

| Paso | Herramienta | Qué revisa |
|---|---|---|
| 1 | `gdformat --check` | Formato uniforme de todo el GDScript. |
| 2 | `gdlint` | Reglas de estilo, por ejemplo nombres y como máximo 20 métodos públicos por clase. |
| 3 | Godot `--import` | Que todos los scripts compilen, con tipado estricto. |
| 4 | GdUnit4 | Todas las pruebas, en una ventana real para que también se prueben los eventos de entrada. |

`check.ps1` también corre como hook `commit-msg`, así que un commit con algún paso en rojo se rechaza. La única
excepción son los commits `test:`, que registran pruebas en rojo antes de implementar (TDD): en ellos se omiten
las pruebas.

### Qué se prueba

| Tipo | Ejemplos |
|---|---|
| Unitarias | Combate, enemigos, aves, río, mecanismos, tutorial, progresión, HUD, menús y entrada. |
| Fidelidad al prototipo | `test_data_strings.gd` compara cada texto del juego con el código fuente del prototipo, menos los diálogos de las cinemáticas, que se pueden editar. De esos diálogos, `test_cinematic.gd` revisa la estructura: cada línea tiene texto y un hablante válido, y en la tercera cinemática hay una sola línea marcada con `"amu": true` (la que entrega el amuleto). Los sprites, la fuente y el mapa se comparan con datos de referencia (golden) sacados del prototipo. |
| Propiedades | 59 de las 63 propiedades de la spec (invariantes, por ejemplo que la vida nunca supere su máximo). |
| Punta a punta | `test_game_scene.gd` recorre del título al campamento. Hay bots «decent» y «mediocre» que deben ganar la 4.1 en tiempos parecidos a los del prototipo. |
| Robustez | `test_long_random_run.gd`: 10 minutos de teclas al azar sin errores y sin romper invariantes. |
| Trazabilidad | Cada prueba cita los requisitos que cubre (`REQ-…`, `P-…`). `tools/matriz_resultados.py` arma la matriz de resultados. |

Para correr una sola suite:

```powershell
& $env:GODOT --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://test/unit/test_combat_melee.gd --ignoreHeadlessMode -c
```

### Pruebas manuales

[`recursos/plan/cierre/hoja-pruebas-manuales.md`](recursos/plan/cierre/hoja-pruebas-manuales.md) tiene los
96 casos que se comprueban a mano. Cada uno trae su criterio Gherkin y casillas para escritorio, web y celular.
La última prueba funcional del equipo de desarrollo está en
[`recursos/plan/cierre/prueba-funcional/informe.md`](recursos/plan/cierre/prueba-funcional/informe.md).

---

## Integración continua y publicación

En cada push a `main` y en cada pull request, la [CI de GitHub](.github/workflows/ci.yml) hace lo siguiente:

1. Revisa el formato y el lint.
2. Descarga Godot 4.7.2, importa el proyecto y analiza los scripts.
3. Corre todas las pruebas GdUnit4 y guarda los reportes como artefacto.
4. Exporta `Web-Release` y `Web-Debug`.
5. Hace una prueba de humo: el release no puede traer `debug/`, `tools/` ni pruebas, y el de depuración sí tiene que traer los ganchos.

### Exportar

```powershell
& $env:GODOT --headless --path . --export-release "Web-Release" docs/index.html          # GitHub Pages
& $env:GODOT --headless --path . --export-debug   "Web-Debug"   build/web-debug/index.html
& $env:GODOT --headless --path . --export-release "Windows-Release" build/windows/etsa.exe
```

GitHub Pages publica la carpeta `docs/` de `main`. Después de publicar, recarga sin caché (Ctrl+Shift+R): Pages
guarda el `.pck` en caché unos 10 minutos.

---

## Cómo se desarrolló: software factory

El proyecto se hizo como una **software factory**: una cadena de bots especializados en la que cada etapa
entrega su resultado a la siguiente.

| Etapa | Herramienta | Qué produjo |
|---|---|---|
| 1. Prototipo | Bot creado con **Grok** | El prototipo jugable de referencia (`recursos/prototipo/`). |
| 2. Especificaciones | Bot creado con **Grok** | Las specs de la fase 1, con requisitos, propiedades, matriz de trazabilidad y definición de terminado (`recursos/specs-etsa/fase-1/`). |
| 3. Pruebas funcionales | Bot creado con **Grok** | Los casos de prueba funcionales que verifican los requisitos. |
| 4. Desarrollo con TDD | **Claude Code** | El port a Godot 4.7.2: en cada iteración, primero las pruebas en rojo y después el código que las pone en verde, con lint, CI y registro de desvíos. |
| 5. Revisión funcional | **Claude en Chrome** | El juego publicado, jugado en el navegador para revisar los menús, las cinemáticas, el tutorial y la 4.1, con capturas (`recursos/plan/cierre/prueba-funcional/`). |

---

## Metodología de trabajo

- **Specs primero.** Cada comportamiento tiene un requisito con criterio de aceptación en `recursos/specs-etsa/fase-1/`.
- **TDD.** Cada iteración tiene un commit `test:` con las pruebas en rojo y otro `feat:` que las pone en verde.
- **Fidelidad.** La referencia es el prototipo. Cada diferencia se registra como desvío en [`recursos/plan/desvios.md`](recursos/plan/desvios.md) y la aprueba el responsable del diseño.
- **Decisiones abiertas.** Las preguntas sin respuesta (`PEND-xx`) quedan como constantes `TODO(PEND-xx)` en `src/data/tuning.gd`, con el valor del prototipo, y sus pruebas quedan omitidas. No se inventan valores.
- **Commits convencionales** (`feat:`, `fix:`, `test:`, `docs:`, `chore:`), en español.

---

## Documentación

| Documento | Para qué sirve |
|---|---|
| [`recursos/specs-etsa/fase-1/00-indice.md`](recursos/specs-etsa/fase-1/00-indice.md) | Índice de las specs, glosario y pendientes (PEND). |
| `recursos/specs-etsa/fase-1/01` a `13` | Requisitos por área: alcance, presentación técnica, controles, jugador, combate, objetos, aves, enemigos, UI, flujo, tutorial, nivel 4.1 y campamento. |
| [`14-matriz-de-trazabilidad.md`](recursos/specs-etsa/fase-1/14-matriz-de-trazabilidad.md) | Los 262 requisitos y 63 propiedades, con su forma de verificación. |
| [`15-definicion-de-terminado.md`](recursos/specs-etsa/fase-1/15-definicion-de-terminado.md) | Condiciones de cierre (DOD) y certificación. |
| [`recursos/plan/plan-fase-1.md`](recursos/plan/plan-fase-1.md) | Plan de trabajo por fases e iteraciones. |
| [`recursos/plan/desvios.md`](recursos/plan/desvios.md) | Diferencias con el prototipo (D-01 a D-26). |
| [`recursos/plan/cierre/cierre-fase-d.md`](recursos/plan/cierre/cierre-fase-d.md) | Estado de cada condición de cierre y qué falta. |
| [`recursos/plan/cierre/matriz-14-resultados.md`](recursos/plan/cierre/matriz-14-resultados.md) | Resultado de cada requisito. Se regenera con `py -3.12 -I tools/matriz_resultados.py .` después de las pruebas. |
| [`recursos/Bases_para_el_PyWeekend_19na.pdf`](recursos/Bases_para_el_PyWeekend_19na.pdf) | Bases del concurso. |

---

## Equipo

**Equipo Pluma viva** (ESPOL)

| Integrante |
|---|
| Lisneiry Torres |
| Marcelo Loor |
| Cesar Lino |
| Germain García |

---

## Créditos y licencias

- **Arte, sonido y música:** generados por código, 100 % originales y sin recursos de terceros.
- **Motor:** [Godot Engine](https://godotengine.org) 4.7.2, con licencia MIT.
- **Pruebas:** [GdUnit4](https://github.com/MikeSchulze/gdUnit4), con licencia MIT. Solo se usa en desarrollo y no va en los builds.
- **Inspiración:** la leyenda shuar «Etsa y el demonio Iwia».
- **Aves:** especies reales de la Amazonía ecuatoriana, identificadas con guiapuyo.com.
- **Evento:** PyWeekend 19, ESPOL.
- **Licencia del proyecto:** TODO. El equipo todavía no la ha definido.
