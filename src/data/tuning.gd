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

## TODO(PEND-05): gris de las etapas posteriores a la 4.1 en "Elegir sección" y si el
## cursor las salta. Hoy (prototipo) todas se pueden elegir; no hay valor de gris.
const PEND_05_LOCKED_STAGE_ALPHA: float = 1.0
const PEND_05_CURSOR_SKIPS_LOCKED: bool = false

## TODO(PEND-06): marco del título con 3 opciones en release. Hoy: marco (78, 76, 164 x 62)
## y opciones cada 13 px desde y = 82.
const PEND_06_TITLE_FRAME: Rect2i = Rect2i(78, 76, 164, 62)
const PEND_06_TITLE_OPTION_Y0: int = 82
const PEND_06_TITLE_OPTION_STEP: int = 13

## TODO(PEND-07): pie de los códices inventados. Hoy no hay pie aparte.
const PEND_07_INVENTED_CODEX_FOOTER: String = ""

## TODO(PEND-08): distancia del mensaje del cofre sellado. Hoy la revelación es a 48 px.
const PEND_08_CHEST_REVEAL_PX: float = 48.0

## TODO(PEND-09): reposo del mouse. Hoy el indicador vuelve solo mientras Etsa se mueve
## (sin temporizador): -1 = sin reposo.
const PEND_09_MOUSE_REST_SECONDS: float = -1.0

## TODO(PEND-10): texto nuevo del paso 6 del tutorial y vida al acabarse el tiempo.
## Hoy se usan TUT[5] / TUTT[5] tal cual.
const PEND_10_STEP6_USES_PROTOTYPE_TEXT: bool = true
## TODO(PEND-10): si el paso 6 llega a su máximo sin comer, hoy (prototipo) la vida se llena.
const PEND_10_TIMEOUT_FILLS_HP: bool = true

## TODO(PEND-11): cuándo se ofrece una subida pendiente al cambiar de etapa. Hoy: al
## empezar la siguiente etapa jugable.
const PEND_11_OFFER_ON_NEXT_PLAYABLE: bool = true
