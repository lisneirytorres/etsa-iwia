class_name Tuning
extends RefCounted
## Valores de ajuste copiados del prototipo y pendientes de Luis.
## Regla (plan §1.3 C8): no se inventan valores. Cada pendiente usa el comportamiento
## actual del prototipo ("hoy") y queda marcado con TODO(PEND-xx); sus pruebas van skipped.

## Escala pentatónica de la música y los avisos (PEN, L505).
const PEN: Array[float] = [220.0, 261.6, 293.7, 329.6, 392.0, 440.0, 523.3, 587.3]

## Tiempo mínimo y máximo de cada paso del tutorial (TUT_MIN / TUT_MAX, L1180).
const TUT_MIN: Array[float] = [6.0, 6.0, 6.5, 6.5, 6.0, 6.0, 7.0]
const TUT_MAX: Array[float] = [13.0, 14.0, 15.0, 14.0, 14.0, 13.0, 16.0]

## Tope de duración de los avisos (REQ-UI-010, P-UI-01).
const TOAST_MAX_SECONDS: float = 3.2

## TODO(PEND-AVE-006 / C6): la spec da 3,4 s al mensaje de especie nueva, pero el tope de
## los avisos es 3,2 s. Mientras Luis no decida, se aplica el tope.
const NEW_SPECIES_TOAST_SECONDS: float = TOAST_MAX_SECONDS

## Distancia a la que se revela el cofre (PEND-08 cerrado: el cofre sellado ya no existe).
const CHEST_REVEAL_PX: float = 48.0
