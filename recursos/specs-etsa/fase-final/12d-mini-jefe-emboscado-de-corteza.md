## Qué se especifica

- **Parte:** MJF · Nivel 4 · Mini jefe: Emboscado de corteza
- **Alcance:** mapa, arena, creación, diálogo, comportamiento, dibujo y barra del Emboscado de corteza, victoria, jaula y salida.
- **Fuera de alcance:** reglas comunes (ver 12a); dones del halcón y la eufonia (ver 07); códice "corteza" y retrato (ver 09); campamento (ver 13).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `NL.mini` L216–L242, `LCF.mini` L104, `STAGES` L81, `initNew()` L1335–L1339, `breakTree()` L1843, `drawCorteza()` L1848, `updEnt()` L1907–L1935, `killE()` L1547, `updTop()` L1752, `updNew()` L1432–L1440, `drawNewG()` L1454–L1466, `hud()` L3737.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Mapa de texto (copiado literalmente de `NL.mini.map`, L218; 28 × 20 casillas de 16 px; fila 0 arriba, columna 0 a la izquierda)
```text
 0 ############################
 1 ############################
 2 ############################
 3 ###.....,..............,.###
 4 ###.,.E.............J....###
 5 ###......................###
 6 ###wwwwwwww......wwwwwwww###
 7 ###......................###
 8 ###......................###
 9 ###..........K...........###
10 ###...T.............T....###
11 ###..........T...........###
12 ###......................###
13 ###......T.......T.......###
14 ###......................###
15 ###..T.......S........T..###
16 ###......................###
17 ############################
18 ############################
19 ############################
```
La columna de números de la izquierda (índice de fila) no es parte del mapa.

### Datos de la etapa (copiados de `NL.mini` L239–L241, `LCF.mini` L104 y `initNew()` L1335–L1339)
| Dato | Valor |
|---|---|
| Nombre de etapa | Nivel 4 · Mini jefe: Emboscado de corteza |
| Tamaño | 28 × 20 casillas |
| Inicio (S) / salida (E) | (13, 15) / (6, 4) |
| Mini jefe (K) / jaula (J) | (13, 9) / (20, 4) |
| Árboles que se pueden romper (T) | (6, 10), (20, 10), (13, 11), (9, 13), (17, 13), (5, 15), (22, 15) |
| Arena | "Arena del mini jefe" x 3–24, y 7–16 · compuerta (11, 6)–(16, 6) · sin oleadas |
| Enemigos | el Emboscado de corteza (vida 1500) + max(0, cantidad_enemigos.nivel4 − 1) = 0 escoltas sombra |
| Aves de la etapa | halcón y eufonia (en la jaula; ver 07) |
| Oscuridad | 0,2 |

### Ataques del Emboscado de corteza (L1907–L1933)
| Ataque | Probabilidad | Aviso (fase 1 / fase 2) | Efecto |
|---|---|---|---|
| Lengua | 0,28 | línea de 120 px, 0,65 s / 0,5 s | lengua de hasta 120 px; daño 16 |
| Embestida | 0,27 | línea de 160 px, 0,75 s / 0,55 s | carrera a 250 px/s durante 0,5 s; daño por contacto 22 |
| Zarzas | 0,25 | círculo de radio 46 px, 0,8 s | 9 / 12 espinas en anillo a 85 px/s; daño 12; en fase 2, dos anillos |
| Camuflaje | 0,20 | "¡Se camufla!" | se vuelve casi invisible, se mueve a otro punto y embiste |

Fase 2 = vida menor que la mitad de la máxima. Origen: el Emboscado de corteza es invento del juego (códice "corteza", L374: "Invento del equipo: este mini jefe no sale en la leyenda de Etsa. Es un camaleón hecho de corteza y lianas, creado para el juego."). Por dentro usa el tipo "jaguar" (comentario L1907); en el juego no se nombra ni se dibuja como jaguar.

## Requisitos

### REQ-MJF-001 · Mapa del mini jefe
- **EARS:** Cuando empieza el mini jefe, el juego deberá construir el mapa de 28 × 20 casillas del mapa de texto de esta parte, con Etsa en (13, 15), el Emboscado de corteza en (13, 9), la jaula en (20, 4) y la salida en (6, 4).
- **Fuente:** `NL.mini.map` L218–L237, `genNew()` L1292, `initNew()` L1340 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el mini jefe
  Cuando leo el mapa del juego
  Entonces coincide carácter por carácter con el mapa de texto (p. ej. la pared de espinas "w" de la fila 6 con el hueco de x 11–16)
  ```
- **Verificación:** Automática.
- **Fidelidad:** mapa copiado literalmente arriba.

### REQ-MJF-002 · Arena cerrada desde el inicio
- **EARS:** Cuando empieza el mini jefe, el juego deberá cerrar con pared de espinas las casillas (11–16, 6) sin temblor ni sonido, y mantenerlas cerradas hasta que muera el Emboscado de corteza.
- **Fuente:** `initNew()` L1339, `closeAmb()` L1348, `updNew()` L1428–L1430 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que empieza el mini jefe
  Cuando camino hacia la jaula
  Entonces la fila 6 está cerrada por espinas y no puedo pasar hasta vencer al jefe
  ```
- **Verificación:** Automática.
- **Fidelidad:** al abrirse no da EXP, chontaduro ni aviso de emboscada (REQ-NIV-008 no aplica sus recompensas).

### REQ-MJF-003 · Creación del mini jefe
- **EARS:** Cuando empieza el mini jefe, el juego deberá crear al Emboscado de corteza en (13, 9) con 1500 de vida, velocidad 50 px/s, radio 13 px y 120 EXP, más max(0, cantidad_enemigos.nivel4 − 1) sombras de escolta en x 4–23, y 8–15 a 70 px o más de Etsa, y registrar en la consola "Emboscado de corteza (mini jefe): 1, arriba al centro de la arena".
- **Fuente:** `initNew()` L1335–L1338, `mkEnt()` L1271–L1279 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que cantidad_enemigos.nivel4 = 1
  Cuando empieza el mini jefe
  Entonces solo está el Emboscado de corteza, con la barra llena
  ```
- **Verificación:** Automática.
- **Fidelidad:** con el valor publicado no hay escoltas.

### REQ-MJF-004 · Diálogo de entrada
- **EARS:** Cuando empieza el mini jefe, el juego deberá abrir el códice "corteza" si no se vio y el diálogo: J "Crrrc... Huelo a plumas. Tú eres el cachorro de Iwia.", J "Soy corteza y sombra. Nadie cruza a la Amazonía Alta.", E "Suelta a esas aves. Voy a devolverle el canto a la selva.", N "Escóndete tras los árboles: si te embiste y choca con uno, lo rompe y queda aturdido."; y al terminarlo mostrar "¡Vence al Emboscado de corteza!" 2,5 s.
- **Fuente:** `loadLevel()` L1505–L1507; Decisión de Luis 2026-12-11, OBS-21 y PEND-14 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que entro al mini jefe
  Cuando paso las 4 líneas del diálogo
  Entonces leo "¡Vence al Emboscado de corteza!"
  Dado que habla J en ese diálogo
  Cuando miro su retrato
  Entonces veo la cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojo amarillo brillante (#ffd21a), y no el felino anterior
  ```
- **Verificación:** Automática + Manual (retrato).
- **Fidelidad:** textos literales; sin cartel grande, aviso de entrada ni consejo. La Page ya lo refleja (verificado): `portrait()` usa `portraitCorteza()` para J (L3797) y deja de dibujar el felino anterior; ver REQ-UI-014 para el diseño aprobado por Luis el 2026-12-11 (OBS-21, PEND-14, cerrado): cabeza de camaleón hecha de corteza oscura con lianas/musgo verde y ojos amarillos brillantes (#ffd21a), que la Page dibuja de perfil con un ojo visible.

### REQ-MJF-005 · Acecho
- **EARS:** Mientras el Emboscado de corteza acecha y no está aturdido, el juego deberá moverlo rodeando a Etsa a su velocidad (sentido según el signo de sen(0,7·t)) y acercándolo o alejándolo para quedar a 80 px (componente radial (distancia − 80)·1,2 px/s).
- **Fuente:** `updEnt()` L1909–L1911 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe acecha y estoy quieto
  Cuando pasan 2 s
  Entonces el jefe da vueltas a mi alrededor a unos 80 px
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-MJF-006 · Elección de ataque
- **EARS:** Mientras el Emboscado de corteza acecha, cuando su espera llega a 0, el juego deberá elegir al azar lengua (r < 0,28), embestida (r < 0,55), zarzas (r < 0,8) o camuflaje (resto), apuntando a Etsa.
- **Fuente:** `updEnt()` L1912–L1917 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado 10 000 elecciones simuladas
  Cuando cuento los ataques
  Entonces salen lengua ≈ 28 %, embestida ≈ 27 %, zarzas ≈ 25 % y camuflaje ≈ 20 % (± 1,5 %)
  ```
- **Verificación:** Automática.
- **Fidelidad:** espera inicial al azar 0,5–2 s.

### REQ-MJF-007 · Lengua
- **EARS:** Cuando el Emboscado de corteza elige la lengua, el juego deberá mostrar un aviso en línea de 120 px durante 0,65 s (0,5 s en fase 2) con un tono de 320 Hz y luego sacar la lengua (#e85a8a, punta #ff8ab0) desde 14 px delante de él: crece hasta 120 px en 0,15 s, se detiene al tocar algo sólido, se recoge entre 0,2 y 0,35 s, y si toca a Etsa la daña con 16 y muestra "¡Lengua!" en #ff8ab0.
- **Fuente:** `updEnt()` L1913, L1920–L1925, `drawCorteza()` L1873 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe me apunta la lengua a 100 px
  Cuando no me muevo
  Entonces pierdo 16 de vida y leo "¡Lengua!"
  ```
- **Verificación:** Automática.
- **Fidelidad:** tras la lengua pasa a recuperación.

### REQ-MJF-008 · Embestida
- **EARS:** Cuando el Emboscado de corteza elige la embestida, el juego deberá mostrar un aviso en línea de 160 px durante 0,75 s (0,55 s en fase 2) con un ruido de 300 Hz y luego lanzarlo a 250 px/s 0,5 s con daño por contacto 22; si choca con algo sólido, detenerlo aturdido 1 s, fijar temblor 6, mostrar "¡Aturdido!" en #ffd21a y romper los árboles delante de él (REQ-MJF-009).
- **Fuente:** `updEnt()` L1915, L1926–L1927, L1935 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que me escondo detrás de un árbol T
  Cuando el jefe me embiste y choca con el árbol
  Entonces leo "¡Aturdido!" y "¡Rompió un árbol!" y el jefe se queda quieto
  ```
- **Verificación:** Automática.
- **Fidelidad:** tras chocar, su recuperación dura 0,6 s más.

### REQ-MJF-009 · Romper árboles
- **EARS:** Cuando el Emboscado de corteza choca en una embestida, el juego deberá convertir en pasto los árboles del cuadro de 3 × 3 casillas alrededor del punto 14 px delante de él (solo con 2 < x < 25 y 6 < y < 17), lanzar 18 partículas de corteza y hoja por árbol, sonar un ruido de 500 Hz y mostrar "¡Rompió un árbol!" en #e0b048.
- **Fuente:** `breakTree()` L1843–L1847 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe choca contra el árbol (13, 11)
  Cuando se rompe
  Entonces esa casilla pasa a pasto y ya no da cobertura
  ```
- **Verificación:** Automática.
- **Fidelidad:** solo rompe árboles dentro de la arena, nunca el borde.

### REQ-MJF-010 · Zarzas
- **EARS:** Cuando el Emboscado de corteza elige las zarzas, el juego deberá mostrar un círculo de aviso de radio 46 px durante 0,8 s con un tono de 200 Hz y luego disparar 9 espinas (12 en fase 2) repartidas en círculo a 85 px/s, con daño 12 y 2,4 s de vida, fijando temblor 4; en fase 2 disparar un segundo anillo 0,35 s después.
- **Fuente:** `updEnt()` L1916, L1928 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe está en fase 2
  Cuando lanza zarzas
  Entonces salen 2 anillos de 12 espinas separados por 0,35 s
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-MJF-011 · Camuflaje
- **EARS:** Cuando el Emboscado de corteza elige el camuflaje, el juego deberá mostrar "¡Se camufla!" en #c8e8a0, dibujarlo con opacidad 0,22 + 0,08·sen(12·t), moverlo a 150 px/s hacia un punto libre de x 4–23, y 8–15 a 100 px o más de Etsa y, al llegar (< 8 px) o tras 1,7 s, preparar una embestida con aviso de 0,55 s.
- **Fuente:** `updEnt()` L1917–L1919, `drawEnt()` L3226 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe se camufla
  Cuando llega a su nuevo punto
  Entonces vuelve a verse y prepara una embestida hacia mí
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** —

### REQ-MJF-012 · Recuperación
- **EARS:** Mientras el Emboscado de corteza está en recuperación, cuando pasan 0,6 s, el juego deberá volverlo al acecho con una espera de 1,4–2 s (0,9–1,3 s en fase 2).
- **Fuente:** `updEnt()` L1929 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe terminó un ataque en fase 1
  Cuando vuelve a acechar
  Entonces su siguiente ataque llega entre 2 y 2,6 s después del final del anterior
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-MJF-013 · Dibujo del Emboscado de corteza
- **EARS:** Mientras el Emboscado de corteza está vivo, el juego deberá dibujarlo como en `drawCorteza()`: cola en espiral, cuerpo de corteza #6a4424 con borde #24140a, púas en el lomo, musgo y lianas #4a8a30/#7ac04a, cabeza con cresta, ojo #ffd21a (#fff6a0 al preparar un ataque), boca con dientes que se abre en lengua y zarzas, y patas que se mueven más rápido al embestir o camuflarse; mirando hacia Etsa o hacia donde ataca.
- **Fuente:** `drawCorteza()` L1848–L1874 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado el mini jefe
  Cuando comparo lado a lado con la Page
  Entonces el Emboscado de corteza se ve igual en reposo, al preparar un ataque y al embestir
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** no lleva barra de vida pequeña sobre la cabeza (usa la barra de jefe).

### REQ-MJF-014 · Barra del mini jefe
- **EARS:** Mientras el Emboscado de corteza está vivo, el juego deberá dibujar un marco en (60, 2) de 200 × 14 px con una barra de 192 × 4 px en (64, 9) de fondo #200606 y relleno #a01818 proporcional a su vida, y "EMBOSCADO DE CORTEZA" en #ffd27a centrado en x 160, y 1.
- **Fuente:** `hud()` L3737–L3738 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe tiene 750 de 1500
  Cuando miro arriba
  Entonces la barra roja llega a la mitad bajo "EMBOSCADO DE CORTEZA"
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** —

### REQ-MJF-015 · Victoria sobre el mini jefe
- **EARS:** Cuando muere el Emboscado de corteza, el juego deberá matar a los demás enemigos, fijar temblor 10, sumar 3 chontaduros (mostrando el contador 4 s), abrir la arena y mostrar "¡Venciste al Emboscado de corteza! Ve a la jaula y ábrela con F" (táctil: "¡Venciste al Emboscado de corteza! Ve a la jaula y toca Abrir").
- **Fuente:** `killE()` L1547, `updNew()` L1428–L1430 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe tiene 1 de vida
  Cuando le doy el golpe final
  Entonces leo "¡Venciste al Emboscado de corteza! Ve a la jaula y ábrela con F" y tengo 3 chontaduros más
  ```
- **Verificación:** Automática.
- **Fidelidad:** duración pedida 3,4 s, acotada a 3,2 s (decisión de Luis 2026-12-11, OBS-25).

### REQ-MJF-016 · Sin aviso de jaula cerrada
- **EARS:** Mientras el Emboscado de corteza vive, cuando el jugador pulsa F (o toca Abrir) a menos de 40 px de la jaula, el juego no deberá mostrar ningún aviso ni pista de jaula cerrada (los textos "La jaula está cerrada: primero vence al Emboscado de corteza" y "Jaula cerrada: vence al jefe" no existen).
- **Fuente:** `updTop()` L1752, `drawTop()` L3618; Decisión de Luis 2026-12-11, OBS-27 · **Prioridad:** Baja · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe vive y estoy junto a la jaula
  Cuando pulso F
  Entonces no aparece ningún aviso y la jaula sigue cerrada
  Y sobre Etsa no aparece ninguna pista de jaula
  Dado el paquete exportado del juego
  Cuando busco los textos "La jaula está cerrada" y "Jaula cerrada: vence al jefe"
  Entonces no existen en ningún texto del juego
  ```
- **Verificación:** Automática (con el gancho de depuración que coloca a Etsa junto a la jaula).
- **Fidelidad:** la Page ya lo refleja (verificado): en `updTop()` con F junto a la jaula solo se actúa si el jefe murió (`if (bossDead) cageG.req = true;` L1752), sin aviso, y la pista sobre Etsa "F: abrir la jaula" solo aparece con el jefe muerto (`drawTop()` L3618; la pista "Jaula cerrada: vence al jefe" que tenía la Page antes ya no existe). Decisión de Luis 2026-12-11 (OBS-27) para el aviso; la quita de la pista la hizo Juegos · Leyendas en la misma versión y es coherente con la decisión (la pista tampoco se podía ver con el jefe vivo, porque la arena cerrada no deja llegar a la jaula).

### REQ-MJF-017 · Abrir la jaula
- **EARS:** Mientras el Emboscado de corteza está muerto y la jaula cerrada, cuando el jugador pulsa F (o toca Abrir) a menos de 40 px de la jaula, el juego deberá abrirla, abrir la salida, hacer volar 2,4 s a perico, perico, mirlo, guacamayo, vencejo, perico y carpintero y 2,6 s al halcón y la eufonia, sonar el canto del halcón, lanzar 20 partículas #ffd21a y, 1,6 s después, si sigue en la vista desde arriba, mostrar "¡La jaula se abrió! Solo el halcón y la eufonia te darán sus dones; las demás aves vuelven a la selva".
- **Fuente:** `updTop()` L1752, `updNew()` L1432–L1440 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que vencí al jefe
  Cuando abro la jaula con F
  Entonces salen volando las aves y 1,6 s después leo "¡La jaula se abrió! Solo el halcón y la eufonia te darán sus dones; las demás aves vuelven a la selva"
  ```
- **Verificación:** Automática.
- **Fidelidad:** texto literal; duración pedida 4,2 s acotada a 3,2 s (decisión de Luis 2026-12-11, OBS-25). El halcón y la eufonia se dan al terminar la etapa (ver 07).

### REQ-MJF-018 · Dibujo de la jaula
- **EARS:** Mientras hay jaula, el juego deberá dibujar su base #3a2614, techo #6a4424/#5a3a1e y 7 barrotes #a07a44; cerrada: 6 aves dentro (perico, halcón, guacamayo, eufonia, mirlo, perico) en 2 filas de 3 y "Jaula" en #ffd27a 38 px arriba; abierta: el último barrote oscuro (#5a3a1e) y la puerta abierta a la derecha.
- **Fuente:** `drawNewG()` L1454–L1466 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que la jaula está cerrada
  Cuando la miro
  Entonces veo 6 aves dentro y "Jaula" encima; al abrirla se ve la puerta abierta y vacía
  ```
- **Verificación:** Manual (comparación lado a lado con la Page).
- **Fidelidad:** —

### REQ-MJF-019 · Salida del mini jefe
- **EARS:** Mientras la jaula está abierta, cuando Etsa llega a menos de 14 px de (6, 4), el juego deberá terminar la etapa según REQ-NIV-017; mientras la jaula está cerrada, no dibuja ni activa esa salida.
- **Fuente:** `updTop()` L1832, `drawTop()` L3564; Decisión de Luis 2026-12-11, OBS-27 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el jefe murió y la jaula sigue cerrada
  Cuando miro el lugar de la salida
  Entonces no veo óvalo, aro ni "Salida"
  Dado que abrí la jaula
  Cuando llego a la salida
  Entonces voy al campamento
  ```
- **Verificación:** Automática + Manual (dibujo).
- **Fidelidad:** la Page ya lo refleja (verificado): la salida se dibuja y se activa solo con `exitOpen` (`drawTop()` L3564, `updTop()` L1832), y `exitOpen` se pone al abrir la jaula (L1435). Decisión de Luis 2026-12-11 (OBS-27): la salida se dibuja recién cuando se abre la jaula (ver REQ-NIV-017). Esta etapa no tiene cartel superior de plumas.

## Propiedades e invariantes

- **P-MJF-01 (causalidad):** la arena solo se abre después de que muere el Emboscado de corteza.
- **P-MJF-02 (seguridad):** el Emboscado de corteza nunca rompe casillas del borde del mapa ni la pared de espinas.
- **P-MJF-03 (causalidad):** la salida del mini jefe solo funciona después de abrir la jaula, y la jaula solo se abre con el jefe muerto.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Tamaño del mapa | 28 × 20 | casillas | L218–L237 | Vigente |
| Inicio / jefe / jaula / salida | (13, 15) / (13, 9) / (20, 4) / (6, 4) | casilla | mapa | Vigente |
| Vida del jefe | 1500 | puntos | L1336 | Vigente |
| Daño contacto / embestida / lengua / zarza | 14 / 22 / 16 / 12 | puntos | L1908, L1927, L1923, L1928 | Vigente |
| Probabilidades de ataque | 0,28 / 0,27 / 0,25 / 0,20 | — | L1914–L1917 | Vigente |
| Avisos fase 1 / fase 2 | lengua 0,65 / 0,5; embestida 0,75 / 0,55; zarzas 0,8 | s | L1914–L1916 | Vigente |
| Lengua | 120 px; sale 0,15 s; se recoge 0,2–0,35 s | — | L1922 | Vigente |
| Embestida | 250 px/s; 0,5 s; aturdido 1 s | — | L1927, L1935 | Vigente |
| Zarzas | 9 / 12 espinas; 85 px/s; vida 2,4 s; 2.º anillo a 0,35 s en fase 2 | — | L1928 | Vigente |
| Camuflaje | 150 px/s; ≤ 1,7 s; opacidad 0,22 ± 0,08 | — | L1919, L3226 | Vigente |
| Espera entre ataques | 1,4–2 / 0,9–1,3 (fase 2); recuperación 0,6 | s | L1929 | Vigente |
| Distancia de acecho | 80 | px | L1911 | Vigente |
| Radio de la jaula | 40 | px | L1740 | Vigente |
| Recompensa | 3 chontaduros | — | L1547 | Vigente |
| Barra | marco (60, 2) 200 × 14; barra (64, 9) 192 × 4; #200606 / #a01818 | px | L3738 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Lectura | Avisos de cada ataque | Se distingue qué ataque viene | Los ataques llegan sin aviso |
| Estrategia | Árboles T | Esconderse detrás para aturdirlo se siente como un truco ganado | No se nota la mecánica |
| Dificultad | Fase 2 | Se siente más intensa pero justa | Imposible de esquivar |
| Recompensa | Jaula | Abrirla se siente como un rescate | Pasa desapercibido |

## Checklist de fidelidad al prototipo

- [ ] Mismo mapa con los 7 árboles T.
- [ ] Mismas probabilidades, avisos y daños.
- [ ] Mismo diálogo y textos literales.
- [ ] Misma barra y misma jaula.
- [ ] Mismas aves volando al abrir la jaula.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-MJF-001 | `NL.mini.map` L218–L237, `genNew()` L1292, `initNew()` L1340 | Gherkin REQ-MJF-001 | — | Automática |
| REQ-MJF-002 | `initNew()` L1339, `closeAmb()` L1348, `updNew()` L1428–L1430 | Gherkin REQ-MJF-002 | P-MJF-01 | Automática |
| REQ-MJF-003 | `initNew()` L1335–L1338, `mkEnt()` L1271–L1279 | Gherkin REQ-MJF-003 | — | Automática |
| REQ-MJF-004 | `loadLevel()` L1505–L1507; Decisión de Luis 2026-12-11, OBS-21 y PEND-14 | Gherkin REQ-MJF-004 | — | Ambas |
| REQ-MJF-005 | `updEnt()` L1909–L1911 | Gherkin REQ-MJF-005 | — | Automática |
| REQ-MJF-006 | `updEnt()` L1912–L1917 | Gherkin REQ-MJF-006 | — | Automática |
| REQ-MJF-007 | `updEnt()` L1913, L1920–L1925, `drawCorteza()` L1873 | Gherkin REQ-MJF-007 | — | Automática |
| REQ-MJF-008 | `updEnt()` L1915, L1926–L1927, L1935 | Gherkin REQ-MJF-008 | P-MJF-02 | Automática |
| REQ-MJF-009 | `breakTree()` L1843–L1847 | Gherkin REQ-MJF-009 | P-MJF-02 | Automática |
| REQ-MJF-010 | `updEnt()` L1916, L1928 | Gherkin REQ-MJF-010 | — | Automática |
| REQ-MJF-011 | `updEnt()` L1917–L1919, `drawEnt()` L3226 | Gherkin REQ-MJF-011 | — | Ambas |
| REQ-MJF-012 | `updEnt()` L1929 | Gherkin REQ-MJF-012 | — | Automática |
| REQ-MJF-013 | `drawCorteza()` L1848–L1874 | Gherkin REQ-MJF-013 | — | Manual |
| REQ-MJF-014 | `hud()` L3737–L3738 | Gherkin REQ-MJF-014 | — | Ambas |
| REQ-MJF-015 | `killE()` L1547, `updNew()` L1428–L1430 | Gherkin REQ-MJF-015 | P-MJF-01 | Automática |
| REQ-MJF-016 | `updTop()` L1752, `drawTop()` L3618; Decisión de Luis 2026-12-11, OBS-27 | Gherkin REQ-MJF-016 | — | Automática |
| REQ-MJF-017 | `updTop()` L1752, `updNew()` L1432–L1440 | Gherkin REQ-MJF-017 | P-MJF-03 | Automática |
| REQ-MJF-018 | `drawNewG()` L1454–L1466 | Gherkin REQ-MJF-018 | — | Manual |
| REQ-MJF-019 | `updTop()` L1832, `drawTop()` L3564; Decisión de Luis 2026-12-11, OBS-27 | Gherkin REQ-MJF-019 | P-MJF-03 | Ambas |

## Certificación del desarrollador

Definición de terminado de la parte MJF: los 19 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 3 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 19 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
