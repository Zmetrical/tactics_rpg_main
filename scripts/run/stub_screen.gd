extends Control
## Placeholder screen: a Label and one button that moves the run to `next_state`.

@export var title_text := ""
@export var button_text := "Continue"
@export var next_state := ""
## Title only: starts a new run before leaving.
@export var starts_run := false
## Title only: a "Continue run" button when a saved exploration run exists (scripts/explore/run_save.gd).
@export var offers_continue := false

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
	if offers_continue and RunSave.has_save():
		var cont := Button.new()
		cont.text = "Continue run"
		cont.pressed.connect(func() -> void:
			if RunSave.load_run():
				RunFlow.go("explore"))
		_button.get_parent().add_child(cont)
		_button.get_parent().move_child(cont, _button.get_index())

func _on_pressed() -> void:
	if starts_run:
		RunState.new_run(randi())
	RunFlow.go(next_state)
