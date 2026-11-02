extends Control
## Placeholder screen: a Label and one button that moves the run to `next_state`.

@export var title_text := ""
@export var button_text := "Continue"
@export var next_state := ""
## Title only: starts a new run before leaving.
@export var starts_run := false
## Title only: a "Continue run" button when a saved exploration run exists (scripts/explore/run_save.gd).
@export var offers_continue := false

const Item = preload("res://scripts/inventory/item.gd")
const Profile = preload("res://scripts/run/profile.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")

@onready var _label: Label = $Center/Panel/Box/Label
@onready var _button: Button = $Center/Panel/Box/Button

func _ready() -> void:
	_label.text = title_text
	_button.text = button_text
	_button.pressed.connect(_on_pressed)
	if offers_continue:
		var sound := Button.new()
		sound.text = "Sound (F10)"
		sound.pressed.connect(Sound.toggle_panel)
		_button.get_parent().add_child(sound)
		_add_unlock_choices()
	if offers_continue and RunSave.has_save():
		var cont := Button.new()
		cont.text = "Continue run"
		cont.pressed.connect(func() -> void:
			if RunSave.load_run():
				RunFlow.go("explore"))
		_button.get_parent().add_child(cont)
		_button.get_parent().move_child(cont, _button.get_index())

## What earlier runs opened: a starting item and a harder road. Hidden until unlocked.
func _add_unlock_choices() -> void:
	RunState.next_difficulty = 0
	RunState.next_start_item = ""
	if Profile.has_unlock(&"starting_gear"):
		var gear := Button.new()
		var pick := [0]
		var show_gear := func() -> void:
			var path: String = Profile.START_GEAR[pick[0]]
			gear.text = "Start with: %s" % ("nothing" if path == "" else (load(path) as Item).display_name)
			RunState.next_start_item = path
		show_gear.call()
		gear.pressed.connect(func() -> void:
			pick[0] = (pick[0] + 1) % Profile.START_GEAR.size()
			show_gear.call())
		_button.get_parent().add_child(gear)
	if Profile.has_unlock(&"hard"):
		var hard := Button.new()
		hard.text = "Road: normal"
		hard.pressed.connect(func() -> void:
			RunState.next_difficulty = 1 - RunState.next_difficulty
			hard.text = "Road: hard" if RunState.next_difficulty == 1 else "Road: normal")
		_button.get_parent().add_child(hard)

func _on_pressed() -> void:
	if starts_run:
		RunState.new_run(randi())
	RunFlow.go(next_state)
