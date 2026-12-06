class_name StageIntro
extends RefCounted
## Entrada a una etapa (loadLevel L1025-L1028): cartel grande, aviso y consejo diferido
## (3,3 s con temporizador de juego, desvío D-03).

const BIG_CARD_SECONDS: float = 2.6
const TIP_DELAY: float = 3.3
const BIG_CARDS: Dictionary = {"b1": "AMAZONÍA BAJA", "a1": "AMAZONÍA ALTA"}

var _ev: GameEvents
var _stage: String = ""
var _tip_t: float = -1.0


func _init(ev: GameEvents) -> void:
	_ev = ev


func begin(stage_id: String, touch: bool) -> void:
	_stage = stage_id
	var st: Dictionary = LevelLayout.stage_info(stage_id)
	var lc: Dictionary = Stages.LCF[stage_id]
	var card: String = BIG_CARDS.get(stage_id, "")
	if not card.is_empty():
		_ev.emit_event("big_card", [card, BIG_CARD_SECONDS])
	var re := RegEx.create_from_string("^[0-9.]+ ")
	var name: String = re.sub(st["n"] as String, "")
	var msg: String = "%s — sopla %d plumas" % [name, lc["n"]]
	if stage_id == "b1":
		msg += TextVariant.pick(" · C: recargar", " · Recargar", touch)
	_ev.say(msg, Tuning.TOAST_MAX_SECONDS)
	_tip_t = TIP_DELAY if Stages.LV.has(stage_id) else -1.0


func step(dt: float, overlay_open: bool, current_stage: String, touch: bool) -> void:
	if _tip_t < 0:
		return
	_tip_t -= dt
	if _tip_t >= 0:
		return
	if current_stage == _stage and not overlay_open:
		var lv: Dictionary = Stages.LV[_stage]
		_ev.say(
			TextVariant.pick(lv["tk"] as String, lv["tt"] as String, touch),
			Tuning.TOAST_MAX_SECONDS
		)
