extends CanvasLayer
## Esc: the game stops and this comes up. Resume, settings, quit. Built in code, so a view only has to add it.
## The tree is paused while it shows; this node and the Sound panel keep running.

signal quit_to_title

const THEME := "res://ui/theme/tactics_theme.tres"
const LAYER_ON_TOP := 50
const WIDTH := 320.0


func _ready() -> void:
	layer = LAYER_ON_TOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.theme = load(THEME)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = WIDTH
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Paused"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var resume := _button(box, "Resume", close)
	_button(box, "Settings", func() -> void: Sound.toggle_panel())
	_button(box, "Quit to title", func() -> void:
		close()
		quit_to_title.emit())
	_button(box, "Quit game", func() -> void: get_tree().quit())
	get_tree().paused = true
	resume.grab_focus()


func _button(parent: Control, text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func close() -> void:
	get_tree().paused = false
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if Sound.panel_open():
			Sound.toggle_panel()
		else:
			close()
