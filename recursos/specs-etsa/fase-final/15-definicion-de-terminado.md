## Qué se especifica

- **Parte:** DOD · Definición de terminado global y certificación de la entrega del juego completo.
- **Alcance:** cuándo se considera terminado el juego completo (título, 13 etapas, campamentos y créditos), cómo se certifica cada parte, que el contenido sea modificable por datos y la prueba de punta a punta.
- **Fuera de alcance:** el código sin uso del prototipo (OBS-22) y los IDs retirados (ver 00-indice.md).
- **Fuente:** Page "Etsa y el demonio Iwia — Prototipo completo" (https://cursor.com/canvas/store-bb5670b0-0965-4378-904a-d452d30d2cf9/cd732605-a191-470a-80bf-3eaba4735714); FORMATO.md; archivos 01 a 14 (incluidos 12a a 12g).
- **Versión:** 2.1 · **Fecha:** 2026-12-11 · **Estado:** Borrador: prototipo publicado el 2026-12-11 (versión `edits51`, ≈ 5:00 PM, hora de Ecuador) y alcance ampliado por Luis a todo el juego.

## Requisitos

Este archivo no define comportamiento del juego. Define las condiciones de cierre (DOD-NN), cada una verificable con pasa o no pasa.

| ID | Condición | Cómo se verifica |
|---|---|---|
| DOD-01 | Los 392 requisitos de 01 a 13 y 12a a 12g tienen su criterio Gherkin ejecutado y en pasa. Un caso no probado cuenta como no pasa. | Matriz 14 con resultado por fila |
| DOD-02 | Las propiedades P de 01 a 13 y 12a a 12g se comprueban con pruebas automáticas que corren en cada build (incluida una corrida aleatoria larga de cada nivel y de la pelea con Iwia). | Reporte de pruebas del build |
| DOD-03 | Los 20 archivos de partes tienen la certificación firmada con build y fecha. | Tabla de certificación de esta parte |
| DOD-04 | El checklist de fidelidad de cada parte está completo comparando lado a lado con la Page (mismas pantallas, mapas, textos, colores, tiempos). | Capturas lado a lado adjuntas |
| DOD-05 | La prueba jugable manual de cada parte y la de punta a punta (abajo) pasaron con al menos 1 persona que no hizo el desarrollo. | Hoja de la prueba firmada |
| DOD-06 | Ningún texto, nombre ni diálogo difiere del prototipo (comparación automática de cadenas contra la Page). | Prueba de cadenas |
| DOD-07 | No hay desvíos de diseño sin acuerdo: toda diferencia con la Page está aprobada por Luis por escrito o figura en las decisiones de Luis de 00-indice.md. | Lista de desvíos aprobados |
| DOD-08 | No quedan Pendientes abiertos en 00-indice.md (PEND-01 a PEND-15 están todos cerrados) ni observaciones sin decidir, y todas las decisiones de Luis están reflejadas en las specs y en la Page publicada (`edits51`): ningún requisito tiene el estado "Pendiente de reflejar en el prototipo". | 00-indice.md actualizado |
| DOD-09 | El build corre en Godot 4.3 o superior con GDScript en escritorio, web y celular táctil (decisión de Luis 2026-12-06, PEND-04), y los requisitos táctiles se certifican en esta entrega en un celular táctil real. | Build ejecutable por plataforma y casos táctiles ejecutados |
| DOD-10 | Una partida completa desde "Jugar" hasta el final de los créditos y la vuelta al título se juega sin errores ni bloqueos, en cada una de las 3 plataformas. | Prueba de punta a punta por plataforma |
| DOD-11 | El build de release no contiene ganchos de prueba ni "Elegir sección"; el build de depuración contiene ambos (REQ-TEC-027 a REQ-TEC-034, REQ-TEC-040, REQ-FLU-003, REQ-FLU-025, REQ-ALC-009). | Prueba de humo sobre los dos builds |
| DOD-12 | El contenido del juego (personajes, diálogos y textos, escenas, niveles y mapas, obstáculos, objetos y armas) está en archivos de datos separados de la lógica (REQ-ALC-010, REQ-TEC-041 a REQ-TEC-046); con los archivos de datos originales el juego reproduce el prototipo más las decisiones de Luis (REQ-TEC-047); y la prueba de cambio de datos (REQ-TEC-048) pasó: se cambió un parámetro, un texto, una escena y un obstáculo en los datos y el juego los mostró sin que cambiara ningún script de lógica. | Reporte de REQ-TEC-048 con las sumas de verificación de los scripts de lógica antes y después, y los 4 cambios a la vista |

## Propiedades e invariantes

- **P-DOD-01 (seguridad):** ninguna parte se marca cerrada sin firma del desarrollador.
- **P-DOD-02 (causalidad):** la entrega se cierra solo después de cerrar las 20 partes y la matriz 14.
- **P-DOD-03 (acotación):** casos pasados ≤ casos totales en cada parte; el total es exactamente el de la matriz 14.

## Tabla de valores de ajuste

No aplica: los valores están en cada parte.

## Prueba jugable manual

Prueba de punta a punta (una persona; se hace completa en escritorio con teclado y mouse, en web y en celular táctil, porque los requisitos táctiles se certifican en esta entrega):

| Aspecto | Qué mirar | Pasa | No pasa |
|---|---|---|---|
| Ritmo | Tiempo total de "Jugar" a los créditos y de cada etapa (anotarlos) | Coherente con la meta de Luis: juego completo ≤ 15 min y tutorial ≈ 1,5 min | Se siente largo o con tramos muertos |
| Feel | Disparar, golpear, bloquear, soplar, hacer dash, saltar en la pelea final | Responde al instante y se siente igual que la Page | Se siente distinto a la Page |
| Dificultad | Derrotas por etapa (anotar intentos), sobre todo mini jefe, Nivel 6 e Iwia | La persona termina el juego sin ayuda externa | Abandona, o lo termina sin recibir daño |
| Legibilidad | Textos, HUD, códices, flechas, avisos de ataques | Se entiende qué hacer sin ayuda externa | La persona pregunta qué hacer |

Recorrido:
1. Título → "Jugar" → ver y avanzar la Pesadilla (probar Shift, Retroceso y al final dejar terminar el cartel).
2. Tutorial completo sin saltar; anotar el tiempo.
3. La verdad: ver el vuelo del amuleto y el collar de la paloma.
4. Nivel 1: recargar con C, caer al agua una vez, pasar la sala cerrada, revivir las 2 plumas, salir. Campamento: comprar una mejora.
5. Nivel 2: hablar con la garza (probar las 3 opciones en partidas distintas si se puede), abrir el cofre con F, cosechar con G, revivir al ermitaño y cruzar el agua con dash, pasar la emboscada de abajo.
6. Nivel 3: revivir al carpintero durante la gran emboscada de 2 oleadas.
7. Mini jefe: leer el diálogo, ver los 4 ataques, hacer que rompa un árbol, vencerlo, abrir la jaula con F y salir.
8. Reflexión con las aves; Nivel 5 (derrumbes, espinas del suelo, altar); Nivel 6 (4 subregiones, espineros que disparan sobre el muro).
9. Encuentro con Iwia; pelea completa: fase 1, paso a fase 2 con diálogo, furia, Soplo del Sol al menos una vez y una llamada a Yápankam; vencer a Iwia.
10. Final y créditos hasta volver al título.
11. En el build de depuración, entrar por "Elegir sección" a una etapa intermedia (p. ej. el mini jefe) y morir a propósito para probar "ETSA CAYÓ" y el reintento.
12. En el build de release, comprobar que el título solo tiene "Jugar", "Controles" y "Leyenda e invención".
13. Prueba de modificabilidad (REQ-TEC-048): en los datos, cambiar la vida máxima de Etsa, un texto de los créditos, una casilla del mapa del Nivel 2 y el daño de las espinas; abrir el juego, ver los 4 cambios, comprobar que ningún script de lógica cambió y restaurar los datos originales.

## Checklist de fidelidad al prototipo

- [ ] Recorrido completo grabado en video junto a la Page en las mismas acciones.
- [ ] Diferencias encontradas anotadas y aprobadas o corregidas.
- [ ] Separación leyenda / invento respetada en todos los textos (páginas, códices, cinemáticas, créditos).
- [ ] Cada diferencia con la Page figura en las decisiones de Luis de 00-indice.md.
- [ ] 00-indice.md muestra 0 Pendientes abiertos (PEND-01 a PEND-15 cerrados) y 0 observaciones sin decidir.
- [ ] La entrega se certificó con los archivos de datos originales, sin modificar, y la prueba de cambio de datos (REQ-TEC-048) quedó anotada.

## Trazabilidad

| Condición | Archivos | Verificación |
|---|---|---|
| DOD-01, DOD-02 | 01–13, 12a–12g, 14 | Automática + Manual |
| DOD-03 a DOD-05 | 01–13, 12a–12g | Manual |
| DOD-06 | 01, 06, 07, 09, 10, 11, 12, 12a–12g, 13 | Automática |
| DOD-07, DOD-08 | 00 | Manual |
| DOD-09, DOD-10 | 01, 02, 03, 10 | Manual |
| DOD-11 | 01, 02, 10 | Automática |
| DOD-12 | 01, 02 (todas las partes con datos) | Automática + Manual |

## Certificación del desarrollador

### Certificación por parte

| Archivo | Requisitos | Propiedades | Casos pasados | Build | Fecha | Firma |
|---|---|---|---|---|---|---|
| 01-alcance-y-vision.md | 10 | 5 | / 10 | | | |
| 02-presentacion-tecnica.md | 49 | 11 | / 49 | | | |
| 03-controles.md | 29 | 4 | / 29 | | | |
| 04-jugador.md | 21 | 7 | / 21 | | | |
| 05-combate-y-armas.md | 25 | 6 | / 25 | | | |
| 06-objetos-y-recursos.md | 16 | 5 | / 16 | | | |
| 07-aves-y-yapankam.md | 30 | 8 | / 30 | | | |
| 08-enemigos.md | 17 | 4 | / 17 | | | |
| 09-ui-hud-y-textos.md | 29 | 4 | / 29 | | | |
| 10-flujo-menus-y-cinematicas.md | 30 | 5 | / 30 | | | |
| 11-tutorial.md | 17 | 4 | / 17 | | | |
| 12-nivel-4-1-rio-crecido.md | 6 | 1 | / 6 | | | |
| 12a-reglas-comunes-de-niveles.md | 19 | 5 | / 19 | | | |
| 12b-nivel-2.md | 6 | 2 | / 6 | | | |
| 12c-nivel-3.md | 4 | 1 | / 4 | | | |
| 12d-mini-jefe-emboscado-de-corteza.md | 19 | 3 | / 19 | | | |
| 12e-nivel-5.md | 7 | 1 | / 7 | | | |
| 12f-nivel-6-meganivel.md | 7 | 3 | / 7 | | | |
| 12g-pelea-con-iwia.md | 35 | 5 | / 35 | | | |
| 13-campamento-y-progresion.md | 16 | 3 | / 16 | | | |
| 14-matriz-de-trazabilidad.md | 392 | — | / 392 | | | |

### Certificación de la entrega

| Campo | Valor |
|---|---|
| Desarrollador | |
| Build (commit / versión) | |
| Plataformas probadas (escritorio, web, celular táctil) | |
| Fecha | |
| DOD-01 a DOD-12 en pasa | / 12 |
| Pendientes abiertos aceptados por Luis | |
| Firma | |

