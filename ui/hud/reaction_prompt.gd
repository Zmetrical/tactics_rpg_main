class_name ReactionPrompt
extends Control
## Modal asking whether to take an opportunity attack: the full-screen root stops the mouse, so the map cannot be clicked
## while a decision is pending. For a stack reaction it moves to the top and lets the map through, because the player picks a unit there.

signal answered(take_it: bool)
## The unit picked to react, or null for Pass.
signal picked(unit: Unit)
## The mouse is on a unit's button: show that unit.
signal pointed(unit: Unit)

const Unit = preload("res://scripts/battle/unit.gd")
const PICK_BOTTOM := 0.34   # how far down the screen the prompt's area reaches while the map stays clickable

@onready var _message: Label = %Message
@onready var _yes: Button = %Yes
@onready var _no: Button = %No
@onready var _center: CenterContainer = $Center

var _picking := false
var _unit_buttons: Array[Button] = []

func _ready() -> void:
	_yes.pressed.connect(_answer.bind(true))
	_no.pressed.connect(_answer.bind(false))

func open(reactor: Unit, mover: Unit) -> void:
	_reset()
	_message.text = "%s may make an opportunity attack on %s." % [reactor.unit_name, mover.unit_name]
	visible = true

## Yes on a unit pays the activation, then it can walk and use an instant. End Turn backs out, if it hasn't walked or cast.
func open_pick(candidates: Array, victim: Unit, stacks: int, defending: bool, physical: bool, cost: float) -> void:
	_reset()
	_picking = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center.anchor_bottom = PICK_BOTTOM
	var stack_name := "Armor Shred" if physical else "Fracture"
	var wanted := "a defensive instant" if defending else "a %s instant" % ("physical" if physical else "magical")
	_message.text = "%s is at %d %s. Pick one unit to react: %d AP, then %s." % [victim.unit_name, stacks, stack_name, int(cost), wanted]
	_yes.visible = false
	_no.text = "Pass"
	var row := _no.get_parent()
	for u: Unit in candidates:
		var button := Button.new()
		button.text = u.unit_name
		button.focus_mode = Control.FOCUS_NONE
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void: picked.emit(u))
		button.mouse_entered.connect(func() -> void: pointed.emit(u))
		row.add_child(button)
		row.move_child(button, _no.get_index())
		_unit_buttons.append(button)
	visible = true

## The opportunity attack's question is asked on the decision panel (owner, 2026-11-18): this prompt stays open, keeping the
## map unclickable and owning the answer, but its own box hides.
func set_box_visible(on: bool) -> void:
	_center.visible = on

func answer(take_it: bool) -> void:
	_answer(take_it)

func close() -> void:
	visible = false
	_reset()

func _reset() -> void:
	_picking = false
	_center.visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_center.anchor_bottom = 1.0
	_yes.visible = true
	_no.text = "No"
	for button in _unit_buttons:
		button.queue_free()
	_unit_buttons.clear()

func _answer(take_it: bool) -> void:
	if _picking:
		picked.emit(null)
		return
	visible = false
	answered.emit(take_it)
