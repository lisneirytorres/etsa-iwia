## Qué se especifica

- **Parte:** ENE · Enemigos
- **Alcance:** tipos de enemigo de la vista desde arriba (sombra, murciélago, espinero y guardián), estadísticas, modificadores de la Amazonía Alta y élites, comportamiento, daño por contacto, muerte y dibujo.
- **Fuera de alcance:** comportamiento del Emboscado de corteza (ver 12d); reparto y aparición de enemigos por nivel (ver 12a y cada nivel); Iwia (ver 12g); el daño recibido por los enemigos (ver 05); el monstruito "lazo", que ya no aparece (IDs retirados: REQ-ENE-007, 008, 009, 012 y 013).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714): `mkEnt()` L1271–L1279, `killE()` L1539–L1548, `updEnt()` L1877–L1938, `drawEnt()` L3218–L3231, `LZ` L108–L109.
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.
- **Convención:** "L####" es el número de línea del código de la Page tal como lo devuelve ReadCanvas el 2026-12-11. Verificación "Automática" = prueba automatizada en Godot (unitaria o de integración); "Manual" = una persona jugando o mirando la pantalla.

### Enemigos de todas las etapas
Todos los enemigos son invento del juego (L3893: "Inventado: pesadilla, regiones, mini jefe, enemigos, …"). Tipos activos: sombra, murciélago, espinero, guardián y el Emboscado de corteza (mini jefe, tipo interno "jaguar"; su comportamiento está en 12d). El tipo "lazo" (monstruito de pluma) sigue en el código pero ya no aparece en ningún nivel (`LZ` vacío, L108–L109). En la Amazonía Alta (Niveles 5 y 6, `reg = 1`) los enemigos tienen más vida, velocidad y daño y pueden salir élite. Dónde y cuántos aparecen se especifica en 12a (reparto de `cantidad_enemigos`) y en el archivo de cada nivel.

## Requisitos

### REQ-ENE-001 · Estadísticas base
- **EARS:** Cuando el juego crea un enemigo, deberá darle la vida, la velocidad, el radio y la EXP de la tabla de valores según su tipo (sombra, murciélago, espinero, guardián o Emboscado de corteza).
- **Fuente:** `mkEnt()` L1271–L1278, `killE()` L1542 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que aparece una sombra en el Nivel 1
  Cuando consulto su estado
  Entonces tiene 26 de vida, velocidad 30 px/s y radio 6
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-ENE-002 · Enemigos debilitados en el tutorial
- **EARS:** Mientras la etapa es el tutorial, cuando el juego crea un enemigo, deberá multiplicar su vida por 0,45 y su velocidad por 0,5.
- **Fuente:** `mkEnt()` L1276–L1278 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que el tutorial crea una sombra normal
  Cuando consulto su estado
  Entonces tiene 11,7 de vida y velocidad 15 px/s
  ```
- **Verificación:** Automática.
- **Fidelidad:** las sombras de práctica del tutorial fijan además vida 4 y velocidad 0 (ver 11).

### REQ-ENE-003 · Sombra
- **EARS:** Mientras una sombra no está aturdida y Etsa está a menos de 220 px, el juego deberá moverla en línea recta hacia Etsa a su velocidad.
- **Fuente:** `updEnt()` L1884 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una sombra está a 200 px de Etsa
  Cuando pasa 1 s
  Entonces se acercó 30 px hacia Etsa
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-ENE-004 · Murciélago: acercarse ondulando
- **EARS:** Mientras un murciélago está en reposo, no aturdido y Etsa está a menos de 200 px, el juego deberá moverlo hacia Etsa a su velocidad más una oscilación lateral de sin(t·4)·40 px/s.
- **Fuente:** `updEnt()` L1889 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que un murciélago está a 150 px
  Cuando lo observo
  Entonces se acerca en zigzag
  ```
- **Verificación:** Automática + Manual.
- **Fidelidad:** —

### REQ-ENE-005 · Murciélago: picada
- **EARS:** Mientras un murciélago en reposo está a menos de 90 px de Etsa y su enfriamiento llegó a 0, el juego deberá detenerlo 0,45 s con el cuerpo en #5a1a2a, luego lanzarlo 0,35 s a 150 px/s en la dirección fijada al empezar, y después darle un enfriamiento aleatorio entre 1,6 y 2,6 s.
- **Fuente:** `updEnt()` L1887–L1889, `drawEnt()` L3223 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que un murciélago está a 80 px y listo
  Cuando pasan 0,45 s
  Entonces se pone rojizo y se lanza en línea recta hacia donde estaba Etsa
  ```
- **Verificación:** Automática.
- **Fidelidad:** aviso rojizo antes de la picada.

### REQ-ENE-006 · Espinero: disparo
- **EARS:** Mientras un espinero no está aturdido, está a menos de 150 px de Etsa y su enfriamiento llegó a 0, el juego deberá cargar 0,6 s (ojos parpadeando #ffd21a/#ff4a2a), disparar 1 espina hacia Etsa (apuntando 10 px sobre sus pies) a 90 px/s con daño 10 y vida 2,2 s, sonar un tono cuadrado de 500 Hz y darle un enfriamiento aleatorio entre 2 y 2,8 s (1,4 s en el tutorial).
- **Fuente:** `updEnt()` L1890–L1892, `drawEnt()` L3224 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy a 120 px de un espinero en el Nivel 2
  Cuando sus ojos parpadean
  Entonces 0,6 s después sale 1 espina hacia mí
  ```
- **Verificación:** Automática.
- **Fidelidad:** el espinero no se mueve ni retrocede al ser golpeado. En la Amazonía Alta dispara 3 (REQ-ENE-021) y en el Nivel 6 solo dispara según REQ-MEG-006.

### REQ-ENE-010 · Movimiento por el mapa
- **EARS:** Mientras un enemigo se mueve, el juego deberá dejar volar a los murciélagos sobre cualquier casilla (limitados a 20 px del borde del mapa) y hacer que los demás choquen con casillas sólidas y no entren al agua, con radio min(6, radio·0,7).
- **Fuente:** `updEnt()` L1934–L1935, `moveE()` L1024, `fallTile()` L1023 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una sombra me persigue y yo cruzo el agua del Nivel 2 con dash
  Cuando llega a la orilla
  Entonces se queda en la orilla y un murciélago sí cruza
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-ENE-011 · Daño por contacto
- **EARS:** Mientras un enemigo que no es espinero está a menos de radio + 6 px de Etsa, no está aturdido y su espera de golpe llegó a 0, el juego deberá intentar dañar a Etsa con el daño de contacto de su tipo (sombra 10; murciélago 8; guardián 12, o 20 mientras carga; Emboscado de corteza 14, o 22 mientras embiste), × 1,3 en la Amazonía Alta, y fijar la espera de golpe en 0,9 s si el daño entró o en 0,4 s si no.
- **Fuente:** `updEnt()` L1881–L1937 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que una sombra me toca
  Cuando no bloqueo
  Entonces pierdo 10 de vida y la sombra no vuelve a dañarme antes de 0,9 s
  Dado que estoy en el Nivel 5
  Cuando una sombra me toca
  Entonces pierdo 13 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-ENE-014 · Muerte de un enemigo
- **EARS:** Cuando la vida de un enemigo llega a 0, el juego deberá marcarlo muerto, sumar 1 a las bajas, dar su EXP, lanzar 14 partículas #1a1024 y 6 #8a5ad0 y sonar un ruido de 400 Hz de 0,2 s.
- **Fuente:** `killE()` L1539–L1545 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que golpeo a un murciélago con 16 de vida con un daño de 22
  Cuando muere
  Entonces desaparece en humo morado y gano 5 EXP
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-ENE-015 · Dibujo de la sombra
- **EARS:** El juego deberá dibujar la sombra con cuerpo #1a1024 de 10 × 9 y 12 × 6 px, 3 flecos #2a1a3a que se mueven y 2 ojos #ff3a2a de 2 × 2 px.
- **Fuente:** `drawEnt()` L3222 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo una sombra
  Cuando la miro
  Entonces es negra con flecos y dos ojos rojos
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page.

### REQ-ENE-016 · Dibujo del murciélago y del espinero
- **EARS:** El juego deberá dibujar el murciélago como cuerpo #221428 de 5 × 4 px con alas que aletean, ojos #ff4a2a y vuelo 14 px sobre el suelo; y el espinero como arbusto #2a3a1e de 12 × 9 px con púas #9a7aa0 y ojos #5a1a3a.
- **Fuente:** `drawEnt()` L3223–L3224 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo un murciélago
  Cuando lo observo
  Entonces aletea a la altura de la cabeza de Etsa
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-ENE-017 · Sombra, destello y aturdido
- **EARS:** El juego deberá dibujar bajo cada enemigo una sombra rgba(0,0,0,0.3), dibujarlo en blanco durante 0,08 s tras recibir un golpe y, mientras está aturdido, dibujar 3 puntos #ffd21a girando sobre él.
- **Fuente:** `drawEnt()` L3220–L3230, `hitE()` L1527 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que Yápankam aturde a un espinero
  Cuando lo miro
  Entonces tiene 3 puntos amarillos girando encima
  ```
- **Verificación:** Manual.
- **Fidelidad:** —

### REQ-ENE-018 · Guardián: perseguir y cargar
- **EARS:** Mientras un guardián no está aturdido ni cargando, el juego deberá moverlo hacia Etsa a su velocidad si está a menos de 170 px; y cuando está a menos de 80 px con espera 0, avisar 0,8 s (temblor del cuerpo, ojo #ff3a1a y línea de aviso de 80 px hacia Etsa), cargar 0,45 s a 170 px/s en esa dirección con daño de contacto 20, quedar 0,9 s recuperándose y fijar la espera en 3 s.
- **Fuente:** `updEnt()` L1894–L1899 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que estoy a 70 px de un guardián del Nivel 5
  Cuando termina el aviso de 0,8 s
  Entonces carga hacia donde yo estaba a 170 px/s
  ```
- **Verificación:** Automática.
- **Fidelidad:** sonido sordo al empezar la carga. Si choca contra un muro durante la carga, pasa a recuperarse en ese momento.

### REQ-ENE-019 · Guardián: punto débil
- **EARS:** Mientras un guardián se recupera tras cargar, el juego deberá dibujar un "!" #ffd21a 30 px sobre él, el ojo en #ffd21a, y multiplicar por 1,5 el daño que recibe.
- **Fuente:** `hitE()` L1526, `drawEnt()` L3225 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que un guardián acaba de cargar
  Cuando le disparo un dardo mientras muestra "!"
  Entonces pierde 1,5 veces el daño normal
  ```
- **Verificación:** Automática.
- **Fidelidad:** retroceso del guardián al ser golpeado × 0,4.

### REQ-ENE-020 · Dibujo del guardián
- **EARS:** El juego deberá dibujar el guardián como un bloque de piedra #3a3836 de 16 × 18 px con brazos de 3 × 8 px, musgo #3a6a40 y un ojo #a02010 (rojo vivo al avisar o cargar, amarillo al recuperarse), y su barra de vida 24 px sobre sus pies.
- **Fuente:** `drawEnt()` L3225–L3227 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que veo un guardián
  Cuando lo miro
  Entonces es un bloque gris con musgo verde y un ojo rojo
  ```
- **Verificación:** Manual.
- **Fidelidad:** idéntico a la Page.

### REQ-ENE-021 · Enemigos de la Amazonía Alta
- **EARS:** Mientras la etapa es de la Amazonía Alta (Niveles 5 y 6), cuando el juego crea un enemigo que no es el Emboscado de corteza, deberá multiplicar su vida por 1,45 × 1,2, su velocidad por 1,15, y hacer que los espineros disparen 3 espinas separadas 0,3 rad con daño 13.
- **Fuente:** `mkEnt()` L1275–L1278, `updEnt()` L1891 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado que aparece una sombra en el Nivel 5
  Cuando consulto su estado
  Entonces tiene 45,24 de vida (26 × 1,45 × 1,2) y velocidad 34,5 px/s
  Y si es élite, 72,38 de vida
  ```
- **Verificación:** Automática.
- **Fidelidad:** —

### REQ-ENE-022 · Enemigos élite
- **EARS:** Mientras la etapa es el Nivel 5 o el Nivel 6, cuando el juego crea un enemigo que no es el Emboscado de corteza, deberá hacerlo élite con probabilidad 0,2 (Nivel 5) o 0,3 (Nivel 6); un élite tiene × 1,6 de vida, da × 1,6 de EXP (redondeado) y se dibuja con un halo rgba(170,80,255,0.35).
- **Fuente:** `mkEnt()` L1275, `killE()` L1543, `drawEnt()` L3221 · **Prioridad:** Alta · **Estado:** Vigente
- **Criterio de aceptación:**
  ```gherkin
  Dado 1000 enemigos creados en el Nivel 6 en una prueba automática
  Cuando cuento los élite
  Entonces son entre 250 y 350
  ```
- **Verificación:** Automática (estadística) + Manual (halo).
- **Fidelidad:** —

## Propiedades e invariantes

- **P-ENE-01 (acotación):** la vida de un enemigo nunca supera su vida máxima.
- **P-ENE-02 (acotación):** en ningún nivel aparecen enemigos de forma periódica: el total de un nivel es el de cantidad_enemigos (12a), más las escoltas del mini jefe y las sombras del altar.
- **P-ENE-03 (seguridad):** un enemigo aturdido no hace daño por contacto.
- **P-ENE-04 (acotación):** la vida de un élite es 1,6 veces la de su tipo en la misma etapa.

## Tabla de valores de ajuste

| Parámetro | Valor exacto | Unidad | Fuente | Estado |
|---|---|---|---|---|
| Vida sombra / murciélago / espinero / guardián / corteza | 26 / 16 / 34 / 90 / 1500 (base 520, fijada a 1500 en el mini jefe) | puntos | L1272, L1336 | Vigente |
| Velocidad sombra / murciélago / espinero / guardián / corteza | 30 / 42 / 0 / 22 / 50 | px/s | L1273 | Vigente |
| Radio sombra / murciélago / espinero / guardián / corteza | 6 / 5 / 6 / 8 / 13 | px | L1274 | Vigente |
| EXP sombra / murciélago / espinero / guardián / corteza | 6 / 5 / 9 / 16 / 120 | EXP | L1542 | Vigente |
| Enfriamiento inicial | aleatorio 0,5–2 | s | L1278 | Vigente |
| Multiplicador tutorial | vida ×0,45; velocidad ×0,5 | — | L1276–L1278 | Vigente |
| Multiplicador Amazonía Alta | vida ×1,45 ×1,2; velocidad ×1,15; contacto ×1,3; espina 13 (×3) | — | L1276–L1278, L1891, L1937 | Vigente |
| Élite | Nivel 5: 0,2; Nivel 6: 0,3; vida y EXP ×1,6 | — | L1275, L1543 | Vigente |
| Persecución sombra | < 220 | px | L1884 | Vigente |
| Murciélago: alcance de acercamiento / picada | 200 / 90 | px | L1889 | Vigente |
| Murciélago: carga / picada / velocidad / enfriamiento | 0,45 s / 0,35 s / 150 px/s / 1,6–2,6 s | — | L1887–L1888 | Vigente |
| Espinero: alcance / carga | 150 px / 0,6 s | — | L1891–L1892 | Vigente |
| Espina: velocidad / daño / vida | 90 px/s / 10 / 2,2 s | — | L1891 | Vigente |
| Espinero: enfriamiento | 2–2,8 s (tutorial 1,4 s) | s | L1891 | Vigente |
| Guardián: persecución / carga | < 170 px; aviso 0,8 s a < 80 px; carga 0,45 s a 170 px/s; recupera 0,9 s; espera 3 s | — | L1894–L1899 | Vigente |
| Guardián: daño | contacto 12; carga 20; recibe ×1,5 al recuperarse | — | L1895–L1896, L1526 | Vigente |
| Daño por contacto | sombra 10; murciélago 8 | puntos | L1881–L1901 | Vigente |
| Espera tras golpe | 0,9 s si dañó, 0,4 s si no | s | L1937 | Vigente |
| Probabilidad de chontaduro | guardián 0,6; resto 0,2 | — | L1546 | Vigente |
| Retroceso: frenado | ×0,002 por segundo | — | L1936 | Vigente |

## Prueba jugable manual

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Feel | Pelear con 2–3 enemigos | Se puede leer cada ataque antes de que llegue | Daño que no se ve venir |
| Ritmo | Recorrer un nivel | Hay respiros entre grupos de enemigos | Enemigos sin parar |
| Dificultad | Guardián en el Nivel 5 | Se esquiva la carga y se castiga el "!" | La carga no se puede evitar |
| Legibilidad | Picada del murciélago y disparo del espinero | El aviso (color, ojos) se nota | El aviso pasa desapercibido |

## Checklist de fidelidad al prototipo

- [ ] Mismas estadísticas por tipo y por región.
- [ ] Mismos comportamientos y tiempos (picada, disparo, carga del guardián).
- [ ] Sin aparición periódica de enemigos.
- [ ] Mismos dibujos y colores, halo de élite incluido.

## Trazabilidad

| REQ | Elemento del prototipo | Criterio | Propiedad | Verificación |
|---|---|---|---|---|
| REQ-ENE-001 | `mkEnt()` L1271–L1278, `killE()` L1542 | Gherkin REQ-ENE-001 | P-ENE-01 | Automática |
| REQ-ENE-002 | `mkEnt()` L1276–L1278 | Gherkin REQ-ENE-002 | — | Automática |
| REQ-ENE-003 | `updEnt()` L1884 | Gherkin REQ-ENE-003 | — | Automática |
| REQ-ENE-004 | `updEnt()` L1889 | Gherkin REQ-ENE-004 | — | Ambas |
| REQ-ENE-005 | `updEnt()` L1887–L1889, `drawEnt()` L3223 | Gherkin REQ-ENE-005 | — | Automática |
| REQ-ENE-006 | `updEnt()` L1890–L1892, `drawEnt()` L3224 | Gherkin REQ-ENE-006 | — | Automática |
| REQ-ENE-010 | `updEnt()` L1934–L1935, `moveE()` L1024, `fallTile()` L1023 | Gherkin REQ-ENE-010 | — | Automática |
| REQ-ENE-011 | `updEnt()` L1881–L1937 | Gherkin REQ-ENE-011 | P-ENE-03 | Automática |
| REQ-ENE-014 | `killE()` L1539–L1545 | Gherkin REQ-ENE-014 | — | Automática |
| REQ-ENE-015 | `drawEnt()` L3222 | Gherkin REQ-ENE-015 | — | Manual |
| REQ-ENE-016 | `drawEnt()` L3223–L3224 | Gherkin REQ-ENE-016 | — | Manual |
| REQ-ENE-017 | `drawEnt()` L3220–L3230, `hitE()` L1527 | Gherkin REQ-ENE-017 | — | Manual |
| REQ-ENE-018 | `updEnt()` L1894–L1899 | Gherkin REQ-ENE-018 | — | Automática |
| REQ-ENE-019 | `hitE()` L1526, `drawEnt()` L3225 | Gherkin REQ-ENE-019 | — | Automática |
| REQ-ENE-020 | `drawEnt()` L3225–L3227 | Gherkin REQ-ENE-020 | — | Manual |
| REQ-ENE-021 | `mkEnt()` L1275–L1278, `updEnt()` L1891 | Gherkin REQ-ENE-021 | — | Automática |
| REQ-ENE-022 | `mkEnt()` L1275, `killE()` L1543, `drawEnt()` L3221 | Gherkin REQ-ENE-022 | — | Ambas |

## Certificación del desarrollador

Definición de terminado de la parte ENE: los 17 requisitos tienen su criterio ejecutado y en "pasa" (un caso no probado no cuenta como pasa), las 4 propiedades se cumplen en las pruebas automáticas, el checklist de fidelidad está completo comparando lado a lado con la Page, y la prueba jugable manual pasó. 

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Fecha | |
| Casos pasados / total | / 17 |
| Pendientes abiertos que afectan esta parte | |
| Firma | |
