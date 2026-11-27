class_name TurnOrderBar
extends PanelContainer
## Top-left strip of chips: upcoming units in a fight, fed by battle_view with the forecast; the party while exploring, where a click selects.
## No game logic here.

signal member_picked(index: int)

const Unit = preload("res://scripts/battle/unit.gd")
const TurnChip = preload("res://ui/hud/turn_chip.gd")
const TurnForecast = preload("res://ui/hud/turn_forecast.gd")
const CHIP_SCENE: PackedScene = preload("res://ui/hud/turn_chip.tscn")
## The turn passing along the strip.
const LIFT := 40.0
const LIFT_TIME := 0.15
const SLIDE_LEAD := 0.08
const SLIDE_STAGGER := 0.03
const SLIDE_TIME := 0.2

@export var max_chips: int = 7

@onready var _chips: HBoxContainer = %Chips

var _last_sig: Array = []

## Exploring: the party, numbered as its keys, with an arrow on the selected member.
## Exploring: 3 and 4 are Dash and Jump, so the third and fourth member show no number (click them, or Tab).
func show_party(units: Array, selected: int) -> void:
	_last_sig = []
	for child in _chips.get_children():
		_chips.remove_child(child)
		child.queue_free()
	visible = not units.is_empty()
	for i in units.size():
		var chip := CHIP_SCENE.instantiate() as TurnChip
		_chips.add_child(chip)
		var key := "" if i == 2 or i == 3 else str(i + 1)
		chip.set_entry(units[i] as Unit, "\u25bc" + key if i == selected else key)
		chip.mouse_filter = Control.MOUSE_FILTER_STOP
		chip.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				member_picked.emit(i))

## entries come from TurnForecast.predict_timeline(): turns and charged-spell releases in the
## order they will happen. The first turn entry is the current unit (NOW); later turns are numbered
## 2, 3, ...; a release shows the spell name on its caster's chip, marked RELEASE.
func update_order(entries: Array[Dictionary]) -> void:
	# battle_view refreshes on nearly every event; the forecast is usually identical, so keep the chips.
	var sig: Array = []
	for i in mini(entries.size(), max_chips):
		var e := entries[i]
		sig.append([e["kind"], e["unit"], String(e["spell"]), (e["unit"] as Unit).hp])
	if sig == _last_sig and not _chips.get_child_count() == 0:
		return
	var moved_up := _moved_up(sig)
	var step := 0.0
	if moved_up and _chips.get_child_count() > 0:
		step = (_chips.get_child(0) as Control).size.x + float(_chips.get_theme_constant("separation"))
		_lift_away(_chips.get_child(0) as Control)
	_last_sig = sig
	for child in _chips.get_children():
		_chips.remove_child(child)
		child.queue_free()
	visible = not entries.is_empty()
	var turn_no := 0
	for i in mini(entries.size(), max_chips):
		var e := entries[i]
		var chip := CHIP_SCENE.instantiate() as TurnChip
		_chips.add_child(chip)
		if e["kind"] == TurnForecast.KIND_RELEASE:
			chip.set_release(e["unit"] as Unit, String(e["spell"]))
		else:
			turn_no += 1
			chip.set_entry(e["unit"] as Unit, "NOW" if turn_no == 1 else str(turn_no))
		if step > 0.0:
			_slide_in(chip, step, i)

## The turn passed: what was second is now first. Comparing kind, unit and spell, because a chip's HP changes all the time.
func _moved_up(sig: Array) -> bool:
	if _last_sig.size() < 2 or sig.is_empty():
		return false
	return (_last_sig[1] as Array).slice(0, 3) == (sig[0] as Array).slice(0, 3) and (_last_sig[0] as Array).slice(0, 3) != (sig[0] as Array).slice(0, 3)

## The chip whose turn ended leaves upward, out of the layout.
func _lift_away(chip: Control) -> void:
	var ghost := chip.duplicate() as Control
	add_child(ghost)
	ghost.top_level = true
	ghost.global_position = chip.global_position
	ghost.size = chip.size
	var t := ghost.create_tween().set_parallel(true)
	t.set_ignore_time_scale(true)
	t.tween_property(ghost, "position:y", chip.global_position.y - LIFT, LIFT_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(ghost, "modulate:a", 0.0, LIFT_TIME)
	t.chain().tween_callback(ghost.queue_free)

## A chip starts one place to the right and moves up to its own, one just after another.
func _slide_in(chip: Control, step: float, index: int) -> void:
	chip.offset_transform_enabled = true
	chip.offset_transform_position = Vector2(step, 0.0)
	var t := chip.create_tween()
	t.set_ignore_time_scale(true)
	t.tween_interval(SLIDE_LEAD + SLIDE_STAGGER * index)
	t.tween_property(chip, "offset_transform_position", Vector2.ZERO, SLIDE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
