# Hoja de pruebas manuales (Fase D)

Generada por `tools/hoja_manual.py` desde `matriz-14-resultados.md`. La completa una persona
que no hizo el desarrollo (DOD-05). En cada plataforma anota P (pasa), N (no pasa) o — (no aplica).
Los marcados «Pendiente de decisión» se prueban cuando Luis responda su PEND.

Persona: ____________  Fecha: ____________  Build (commit): ____________

## REQ-ALC-001 · Secuencia de etapas en alcance

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la pantalla de título
  Cuando elijo "Jugar" y completo cada etapa sin saltar nada
  Entonces veo en orden: cinemática Pesadilla, tutorial, cinemática La verdad, nivel 4.1 y la pantalla "Campamento"
  Y al elegir "Continuar" en el campamento el juego intenta cargar la etapa "4.2 Baja: La cueva"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ALC-003 · Lo que viene de la leyenda

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que abro "Leyenda e invención" desde el título
  Cuando leo el bloque de la tradición shuar
  Entonces solo aparecen como leyenda: la muerte de los padres, la crianza por Iwia, que Iwia comía las aves que Etsa cazaba, que Yápankam contó la verdad, que Etsa revivió las aves soplando sus plumas y que venció a Iwia
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ALC-004 · Lo inventado para el juego

Estado en la matriz: Manual: pendiente

```gherkin
Dado que reviso todos los textos visibles de las etapas 1 a 4.1
  Cuando un texto describe la pesadilla, el amuleto, la ayuda de Yápankam, los enemigos o los dones de las aves
  Entonces ese texto no afirma que provenga de la leyenda shuar
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ALC-006 · Sin recursos de terceros

Estado en la matriz: Manual: pendiente

```gherkin
Dado el proyecto Godot entregado
  Cuando reviso la carpeta de recursos
  Entonces no hay imágenes, fuentes ni audios descargados de terceros; los sprites salen de las cadenas de píxeles de la Page y el sonido es sintetizado
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ALC-007 · Textos sobre cultura shuar con respeto

Estado en la matriz: Manual: pendiente

```gherkin
Dado que juego las etapas 1 a 4.1 completas
  Cuando reviso objetos, recompensas y pantallas
  Entonces no existe ningún objeto, trofeo ni recompensa llamado tzantza
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ALC-008 · Plataformas de la entrega

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado el build de release en escritorio, en web y en un celular táctil
  Cuando juego de "Jugar" hasta el campamento de la 4.1 en cada plataforma
  Entonces completo el recorrido sin errores y en el celular uso los controles táctiles de 03-controles.md
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-003 · Escalado con vecino más cercano

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que la ventana mide 1280 × 720
  Cuando muestro cualquier escena
  Entonces cada píxel interno se ve como un bloque de 4 × 4 píxeles sin bordes borrosos
  Y las bandas fuera del área del juego son negras (#000)
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-005 · Escala fraccional en pantallas ajustadas o táctiles

Estado en la matriz: Manual: pendiente

```gherkin
Dado un celular en horizontal
  Cuando el juego calcula la escala
  Entonces la imagen ocupa el máximo posible del área útil sin recortarse
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-006 · Márgenes laterales para controles táctiles

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado un celular de 800 × 360 px CSS en horizontal sin insets
  Cuando el juego se ajusta
  Entonces deja 112 px a la izquierda y 112 + 48 px a la derecha para los controles
  Y el área de juego se centra en el espacio restante
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-007 · Pantalla vertical en táctil

Estado en la matriz: Manual: pendiente

```gherkin
Dado un celular en vertical con el juego en el nivel 4.1
  Cuando pasan 5 segundos
  Entonces el tiempo de partida no avanza y veo "Gira tu celular" y "El juego se juega en horizontal"
  Cuando giro el celular a horizontal
  Entonces el juego continúa desde el mismo estado
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-011 · Fuente de píxeles propia

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado el texto "ETSA" del título (tamaño 30)
  Cuando lo dibujo
  Entonces cada píxel del glifo se ve como un bloque de 4 × 4 px internos con su sombra oscura
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-014 · Audio sintetizado

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que inicio el juego y pulso una tecla
  Cuando suena el disparo de un dardo
  Entonces es un tono triangular de 1400 Hz de 0,05 s que baja 700 Hz más un ruido de 0,05 s centrado en 3000 Hz
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-015 · Audio tras la primera interacción

Estado en la matriz: Manual: pendiente

```gherkin
Dado que el juego acaba de cargar
  Cuando pulso cualquier tecla
  Entonces la música del título empieza a sonar
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-016 · Silencio con M

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1 con sonido
  Cuando pulso M
  Entonces no se oye nada y aparece "Silencio (M)" bajo el reloj
  Cuando pulso M otra vez
  Entonces vuelve el sonido y desaparece el aviso
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-017 · Música por escena

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en la vista desde arriba de la 4.1 con 0 aves revividas
  Cuando escucho 4,8 s
  Entonces suena una nota triangular de 220 Hz cada 4 pasos y una nota seno en los pasos 6 y 14
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-018 · Pausa al perder el foco

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy jugando la 4.1
  Cuando cambio a otra ventana y vuelvo
  Entonces el juego está en "PAUSA" y Etsa no se mueve sola
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-019 · Sin menú contextual ni desplazamiento

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en la 4.1
  Cuando hago clic derecho o pulso Tab
  Entonces no aparece menú del sistema y el foco no sale del juego
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-023 · Copas de árboles encima de los personajes

Estado en la matriz: Manual: pendiente

```gherkin
Dado que Etsa camina bajo un árbol de la orilla
  Cuando está debajo de la copa
  Entonces la copa se vuelve translúcida y Etsa se ve con un contorno claro
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TEC-026 · Destello blanco y parpadeo de Etsa

Estado en la matriz: Manual: pendiente

```gherkin
Dado que una sombra toca a Etsa
  Cuando pasa el primer 0,1 s
  Entonces Etsa se ve blanca y luego parpadea durante 0,7 s
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-002 · Apuntar con el mouse

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1 con teclado y mouse
  Cuando muevo el mouse a la derecha de Etsa y disparo
  Entonces el dardo sale hacia el cursor
  Y veo una cruz pequeña clara en el cursor
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-003 · Vuelta de la puntería a la dirección de Etsa

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que moví el mouse una vez, ya no lo toco y no hay enemigos cerca
  Cuando pasa el tiempo de reposo del mouse (valor Pendiente) con Etsa quieta mirando a la derecha
  Entonces el siguiente disparo sale hacia la derecha
  Y al volver a mover el mouse, los disparos vuelven a ir hacia el cursor
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-004 · Puntería automática

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que juego en táctil y hay una sombra a 100 px a la izquierda
  Cuando toco Atacar
  Entonces el dardo sale hacia la sombra
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-017 · Activar el modo táctil

Estado en la matriz: Manual: pendiente

```gherkin
Dado un computador con mouse
  Cuando abro el juego
  Entonces no hay botones táctiles
  Dado un celular
  Cuando toco la pantalla
  Entonces aparecen el joystick y los botones
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-018 · Joystick flotante

Estado en la matriz: Manual: pendiente

```gherkin
Dado que juego en táctil
  Cuando toco la mitad izquierda y arrastro el dedo 10 % del radio
  Entonces Etsa no se mueve
  Cuando lo arrastro 100 % del radio
  Entonces Etsa camina a velocidad completa en esa dirección
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-019 · Botones táctiles de la vista desde arriba

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que juego la 4.1 en táctil con el amuleto
  Cuando miro los botones
  Entonces veo Pausa, Atacar, Tantar, Soplar Hablar, Arma, Paloma, Chontaduro y Recargar
  Y no veo Dash ni Saltar tutorial
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-021 · Aspecto de los botones táctiles

Estado en la matriz: Manual: pendiente

```gherkin
Dado que presiono "Atacar"
  Cuando miro el botón
  Entonces se pone rojo mientras lo mantengo
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-022 · Botón Saltar en diálogos y cinemáticas

Estado en la matriz: Manual: pendiente

```gherkin
Dado que veo la cinemática Pesadilla en un celular
  Cuando toco "Saltar"
  Entonces la cinemática termina y empieza el tutorial
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-023 · Toque normal como clic

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en el título en un celular
  Cuando toco "Jugar"
  Entonces empieza la cinemática Pesadilla
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CTL-024 · Resaltado del botón del que se habla

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en el paso 3 del tutorial en táctil
  Cuando miro los botones
  Entonces "Arma" tiene un aro amarillo pulsante y una flecha que lo señala
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-JUG-007 · Animación de Etsa

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que Etsa camina hacia abajo
  Cuando grabo 1 s
  Entonces se ven los cuadros 5, 6, 7, 8 repetidos 2 veces
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-JUG-008 · Dibujo del arma en mano

Estado en la matriz: Manual: pendiente

```gherkin
Dado que cambio al Nanki
  Cuando miro a Etsa
  Entonces la lanza con plumas roja y azul apunta hacia donde ataco
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-JUG-009 · Collar del amuleto

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en la 4.1 con el amuleto
  Cuando Etsa mira de frente
  Entonces se ve el cordón en V y el colgante dorado en el pecho
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-JUG-010 · Recibir daño

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que tengo 100 de vida en la 4.1
  Cuando una sombra me toca
  Entonces la vida baja a 90 y veo "-10" rojo sobre Etsa
  Y durante 0,7 s otro toque no me quita vida
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-JUG-017 · Sombra bajo Etsa

Estado en la matriz: Manual: pendiente

```gherkin
Dado que Etsa está en el mapa
  Cuando miro sus pies
  Entonces hay una sombra ovalada
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CMB-004 · Recarga manual en la 4.1

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1 con 2 de 8 dardos
  Cuando espero 5 s
  Entonces sigo con 2
  Cuando pulso C
  Entonces tengo 8 de 8 y los dardos del HUD destellan dorados
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CMB-007 · Aviso parpadeante sin dardos

Estado en la matriz: Manual: pendiente

```gherkin
Dado que ya recargué una vez en la 4.1
  Cuando vuelvo a quedarme sin dardos
  Entonces "C: recargar" aparece y desaparece cada 1/3 s
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CMB-012 · Efectos del golpe crítico

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que fuerzo un crítico en una prueba
  Cuando el dardo golpea
  Entonces veo "20!" amarillo y la pantalla tiembla levemente
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CMB-014 · Barra de vida del enemigo

Estado en la matriz: Manual: pendiente

```gherkin
Dado que golpeo a una sombra sin matarla
  Cuando la miro
  Entonces tiene una barra roja sobre la cabeza
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CMB-020 · Aspecto de los proyectiles

Estado en la matriz: Manual: pendiente

```gherkin
Dado que disparo un dardo
  Cuando lo miro en vuelo
  Entonces es una varilla clara con punta roja
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CMB-021 · Aspecto del Tantar levantado

Estado en la matriz: Manual: pendiente

```gherkin
Dado que mantengo F
  Cuando miro a Etsa
  Entonces veo el escudo con franjas rojas y negras
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-OBJ-004 · Aspecto del chontaduro

Estado en la matriz: Manual: pendiente

```gherkin
Dado un chontaduro en el suelo
  Cuando lo miro
  Entonces es un cuadradito rojo con una hojita verde
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-OBJ-007 · Contador de chontaduros en el HUD

Estado en la matriz: Manual: pendiente

```gherkin
Dado que cosecho una palmera
  Cuando miro abajo a la derecha
  Entonces leo "x2 (R)" durante 4 s
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-OBJ-008 · Pista de interacción

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy junto a la palanca de la 4.1
  Cuando miro sobre Etsa
  Entonces leo "E: mover la palanca"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-OBJ-010 · Cofre sellado

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que el ojo de piedra no está activado y estoy fuera del anillo de espinas, más cerca del cofre que la distancia del mensaje (valor Pendiente)
  Cuando intento abrir el cofre
  Entonces leo "Sellado por espinas de Iwia: dispara al ojo de piedra con la cerbatana" y el cofre sigue cerrado
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-OBJ-015 · Aspecto del ojo de piedra

Estado en la matriz: Manual: pendiente

```gherkin
Dado que me acerco a 80 px del ojo de piedra
  Cuando lo miro
  Entonces tiene un aro dorado que late
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-OBJ-018 · Signo de exclamación

Estado en la matriz: Manual: pendiente

```gherkin
Dado que veo la palanca sin usar
  Cuando la miro
  Entonces tiene un "!" amarillo encima que sube y baja
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-AVE-002 · Aspecto de la pluma

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy cerca de la pluma del guacamayo
  Cuando la miro
  Entonces es azul y amarilla, brilla y se mece
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-AVE-005 · Revivir un ave

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que termino de soplar la pluma del guacamayo
  Cuando revive
  Entonces un guacamayo sale volando, suena su canto y gano 20 EXP
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-AVE-009 · Canto de cada especie

Estado en la matriz: Manual: pendiente

```gherkin
Dado que revivo un mirlo
  Cuando suena su canto
  Entonces son 3 senos rápidos de 1600, 1900 y 1500 Hz
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-AVE-014 · Revelación de 12 s

Estado en la matriz: Manual: pendiente

```gherkin
Dado que llamé a Yápankam en la 4.1
  Cuando miro la pantalla los siguientes 12 s
  Entonces veo flechas amarillas a las plumas, una flecha cian al cofre y una naranja al ojo de piedra
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-AVE-018 · Pantalla "Mis aves"

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1 con el amuleto, 2 llamadas y sin especies
  Cuando abro "Mis aves"
  Entonces la primera fila dice "Yápankam, la paloma" y "Llamadas a Yápankam: 2 de 3"
  Y las otras 4 filas de la página 1 dicen "???"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ENE-004 · Murciélago: acercarse ondulando

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que un murciélago está a 150 px
  Cuando lo observo
  Entonces se acerca en zigzag
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ENE-007 · Monstruito: patrulla

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy lejos de una pluma
  Cuando miro sus monstruitos
  Entonces dan vueltas en forma de 8 alrededor de la pluma
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ENE-015 · Dibujo de la sombra y del monstruito

Estado en la matriz: Manual: pendiente

```gherkin
Dado que veo una sombra y un monstruito
  Cuando los comparo
  Entonces son iguales
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ENE-016 · Dibujo del murciélago y del espinero

Estado en la matriz: Manual: pendiente

```gherkin
Dado que veo un murciélago
  Cuando lo observo
  Entonces aletea a la altura de la cabeza de Etsa
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-ENE-017 · Sombra, destello y aturdido

Estado en la matriz: Manual: pendiente

```gherkin
Dado que Yápankam aturde a un espinero
  Cuando lo miro
  Entonces tiene 3 puntos amarillos girando encima
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-001 · Marco de los cuadros

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en la 4.1
  Cuando miro el botón "Menú"
  Entonces tiene el borde café, puntos rojos arriba y cruces amarillas en las esquinas
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-003 · Panel inferior: arma

Estado en la matriz: Manual: pendiente

```gherkin
Dado que tengo la cerbatana
  Cuando miro el panel inferior
  Entonces veo la cerbatana grande y el Nanki pequeño y tenue debajo
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-007 · Ranuras de habilidades

Estado en la matriz: Manual: pendiente

```gherkin
Dado que gasté la mitad de la resistencia del Tantar
  Cuando miro la ranura F
  Entonces está cubierta a la mitad por un velo oscuro
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-008 · Minimapa

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1 sin haber visto el cofre
  Cuando miro el minimapa
  Entonces veo las plumas amarillas y no veo el cofre
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-010 · Mensajes de aviso

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1
  Cuando aparece "¡El río te arrastró!"
  Entonces lo leo arriba al centro y desaparece en menos de 3,2 s
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-011 · Cartel grande de región

Estado en la matriz: Manual: pendiente

```gherkin
Dado que entro a la 4.1
  Cuando miro arriba
  Entonces veo "AMAZONÍA BAJA" 2,6 s y debajo el aviso de la etapa
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-012 · Flecha guía

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que la pluma del mirlo está fuera de pantalla a la derecha
  Cuando miro el borde derecho
  Entonces veo un triángulo claro apuntando hacia ella
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-013 · Textos flotantes

Estado en la matriz: Manual: pendiente

```gherkin
Dado que golpeo a una sombra
  Cuando aparece el número de daño
  Entonces sube y se desvanece en menos de 1 s
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-014 · Retratos

Estado en la matriz: Manual: pendiente

```gherkin
Dado que Etsa ya tiene el amuleto
  Cuando habla en un diálogo
  Entonces su retrato muestra el collar
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-015 · Capa de códice

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que cambio al Nanki por primera vez fuera del tutorial
  Cuando se abre el códice
  Entonces leo "Códice: Nanki (lanza)" y "Enter para continuar"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-016 · Pie del códice sin texto inventado

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que estoy en la 4.1
  Cuando se abre un códice clasificado como sin texto inventado (clasificación Pendiente)
  Entonces el pie dice "Basado en relatos de la tradición shuar."
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-019 · Pantalla de pausa

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la 4.1
  Cuando pauso
  Entonces veo la fila "C recargar" y "Etapa: 4.1 Baja: Río crecido · flechas y Enter"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-022 · Pantalla de derrota

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que mi vida llega a 0
  Cuando aparece la derrota
  Entonces leo "ETSA CAYÓ" y las dos instrucciones
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-UI-023 · Pie del códice con texto inventado

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que se abre un códice clasificado como con texto inventado (clasificación Pendiente)
  Cuando miro el pie
  Entonces el pie dice el texto nuevo (Pendiente) y no dice "Basado en relatos de la tradición shuar."
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-001 · Pantalla de título

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que abro un build de depuración
  Cuando aparece el título
  Entonces leo "ETSA", "y el demonio Iwia" y las 4 opciones con "▸ Jugar" resaltado
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-003 · Elegir sección (solo depuración)

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que estoy en el título de un build de depuración
  Cuando elijo "Elegir sección (para el equipo)"
  Entonces veo 13 etapas, de "1. Pesadilla (cinemática)" a "Final y créditos"
  Y las 9 etapas posteriores a la 4.1 (de "4.2 Baja: La cueva" a "Final y créditos") se ven en gris
  Cuando elijo una etapa en gris con Enter, Espacio o clic
  Entonces no empieza ninguna etapa y sigo en la lista
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-005 · Página de controles

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en el título con teclado
  Cuando elijo "Controles"
  Entonces veo la fila "C recargar (solo en 4.1)"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-009 · Inicio limpio de etapa

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que quedó una subida de nivel pendiente al completar la 4.1
  Cuando empieza la etapa siguiente
  Entonces la subida de nivel no se pierde: el juego me ofrece su elección de mejora (momento exacto Pendiente) y puedo elegir una mejora
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-010 · Líneas de las cinemáticas

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que empiezo con "Jugar"
  Cuando avanzo la Pesadilla
  Entonces leo las 16 líneas de la tabla en orden y luego "Pasaron muchos años..."
  Dado que llego a la última línea de La verdad ("Recibiste el amuleto de Yápankam.")
  Cuando la completo y avanzo
  Entonces empieza la 4.1 sin ningún cartel antes del cartel "AMAZONÍA BAJA" de entrada
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-014 · Carteles

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que aparece "Pasaron muchos años..."
  Cuando no toco nada
  Entonces se ve, se desvanece y a los 3,5 s empieza el tutorial
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-015 · Entrada de cada toma

Estado en la matriz: Manual: pendiente

```gherkin
Dado que paso a la toma siguiente
  Cuando miro los primeros 0,4 s
  Entonces la escena aparece desde negro
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-016 · Canto de Yápankam al hablar

Estado en la matriz: Manual: pendiente

```gherkin
Dado que llego a "Al fin llegaste, Etsa. Soy Yápankam."
  Cuando empieza a escribirse
  Entonces suena el canto de la paloma
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-017 · Caja de diálogo de cinemática

Estado en la matriz: Manual: pendiente

```gherkin
Dado que Iwia dice "Etsa, tengo hambre."
  Cuando miro la caja
  Entonces veo "Iwia" en rojo anaranjado y su retrato a la derecha
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-018 · Ayudas en cinemáticas

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que una línea de la Pesadilla se está escribiendo
  Cuando miro la pantalla
  Entonces veo "Tab: saltar" arriba y "Shift »  Retroceso ◂  Tab saltar" en la caja
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-019 · Etiquetas ANTES y AHORA

Estado en la matriz: Manual: pendiente

```gherkin
Dado que llego a la toma 1 de La verdad
  Cuando miro arriba a la izquierda
  Entonces leo "ANTES"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-020 · Escenario y personajes de las cinemáticas

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en la toma 3 de la Pesadilla
  Cuando espero 2 s
  Entonces Etsa avanzó unos 14 px caminando por la selva
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-021 · Animación del amuleto

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que llego a "Lleva este amuleto. Cuando de verdad me necesites, llámame y vendré."
  Cuando espero 2 s
  Entonces el amuleto vuela de la paloma a Etsa y destella en su pecho
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-024 · Collar de la paloma

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en la toma 0 de La verdad
  Cuando miro a la paloma
  Entonces lleva un collar dorado y celeste
  Y después de que el amuleto vuela a Etsa ya no lo lleva
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-FLU-025 · Título del build de release

Estado en la matriz: Pendiente de decisión

```gherkin
Dado el build de release
  Cuando aparece el título
  Entonces veo "Jugar", "Controles" y "Leyenda e invención"
  Y no existe "Elegir sección (para el equipo)", ni con el teclado ni con el mouse ni en táctil
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TUT-001 · Mapa del tutorial

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que empiezo el tutorial
  Cuando miro el mapa
  Entonces es un claro con un sendero recto hacia la derecha y Etsa a la izquierda
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TUT-003 · Panel del paso

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que estoy en el paso 2 con teclado
  Cuando miro arriba
  Entonces leo "Apunta con el ratón y dispara a la sombra: clic izquierdo o J." y "Paso 2/7  ·  Tab: saltar tutorial"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TUT-012 · Paloma guía

Estado en la matriz: Manual: pendiente

```gherkin
Dado que camino a la derecha en el paso 1
  Cuando miro a la paloma
  Entonces me sigue volando por delante
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TUT-016 · Paso 6: comer el chontaduro

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que estoy en el paso 6 con 70/100 y un chontaduro en el suelo
  Cuando solo lo recojo y no como
  Entonces el paso 6 sigue activo y mi vida sigue en 70/100
  Cuando, pasados los 6 s mínimos del paso, como un chontaduro con R
  Entonces recupero 30 de vida y quedo en 100/100, aparece "¡Bien hecho!" y 1,8 s después empieza el paso 7
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-TUT-017 · Paso 6: tiempo máximo sin comer

Estado en la matriz: Pendiente de decisión

```gherkin
Dado que estoy en el paso 6 con 70/100 y no como
  Cuando pasan 13 s
  Entonces el paso 6 se completa y la vida queda en el valor que defina Luis (Pendiente)
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-RIO-010 · Dibujo de troncos y canoas

Estado en la matriz: Manual: pendiente

```gherkin
Dado que miro el río
  Cuando pasan troncos y canoas
  Entonces se distinguen las canoas en punta de los troncos
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-RIO-017 · Ambiente del río

Estado en la matriz: Manual: pendiente

```gherkin
Dado que estoy en la 4.1
  Cuando la comparo con el tutorial
  Entonces se ve con un tinte azulado y reflejos que se mueven
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-RIO-019 · Agua en movimiento

Estado en la matriz: Manual: pendiente

```gherkin
Dado que miro el río
  Cuando pasa 1 s
  Entonces veo trazos claros que bajan con la corriente
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CAM-004 · Pantalla de mejora

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que subo a nivel 2
  Cuando aparece la elección
  Entonces leo "¡Nivel 2! Elige una mejora (1, 2, 3 o clic)"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CAM-008 · Melodía de agradecimiento

Estado en la matriz: Manual: pendiente

```gherkin
Dado que llego al campamento de la 4.1
  Cuando aparece
  Entonces suena una melodía corta y cantan el guacamayo y el mirlo
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |

## REQ-CAM-010 · Pantalla del campamento

Estado en la matriz: Automática: pasa · Manual: pendiente

```gherkin
Dado que llego al campamento de la 4.1
  Cuando lo miro
  Entonces veo la fogata, a Etsa con sus aves y "Gasta chontaduros en mejoras"
```

| Escritorio | Web | Celular táctil | Notas |
|---|---|---|---|
| | | | |
