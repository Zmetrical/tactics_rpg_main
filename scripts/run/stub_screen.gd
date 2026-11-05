extends Control
## A Label and one button that moves the run to `next_state`; on the title, also Continue, Settings and Quit.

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
const PlaytestLog = preload("res://scripts/run/playtest_log.gd")
const GameSettings = preload("res://scripts/run/game_settings.gd")

var _confirm_new_run := false

@onready var _label: Label = $Center/Panel/Box/Label
@onready var _button: Button = $Center/Panel/Box/Button

func _ready() -> void:
	_label.text = title_text
	_button.text = button_text
	_button.pressed.connect(_on_pressed)
	if offers_continue:
		GameSettings.apply_saved()
		_add_unlock_choices()
		var settings := Button.new()
		settings.text = "Settings"
		settings.pressed.connect(Sound.toggle_panel)
		_button.get_parent().add_child(settings)
		var quit := Button.new()
		quit.text = "Quit"
		quit.pressed.connect(func() -> void: get_tree().quit())
		_button.get_parent().add_child(quit)
		_confirm_new_run = RunSave.has_save()
		if OS.get_environment("TITLE_SHOT") != "":
			# Debug: the title, saved, then quit.
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("TITLE_SHOT"))
			get_tree().quit()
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
	if _confirm_new_run:
		# A new run replaces the saved one: never on one stray click.
		_confirm_new_run = false
		_button.text = "New run: the saved run ends. Sure?"
		return
	if starts_run:
		RunState.new_run(randi())
		PlaytestLog.start_run(RunState.seed)
	RunFlow.go(next_state)
