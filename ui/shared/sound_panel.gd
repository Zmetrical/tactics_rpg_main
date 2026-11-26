extends CanvasLayer
## Settings: the volume sliders, the window and the camera lens, owned by the Sound autoload so they open on every screen (F10, or the title's and pause menu's
## Settings button).

const GameSettings = preload("res://scripts/run/game_settings.gd")
const THEME := "res://ui/theme/tactics_theme.tres"
const LAYER := 100
const STEP := 0.05
const SLIDER_WIDTH := 320.0
## Slider name -> Sound.set_volume key.
const SLIDERS := {"Master": "master", "Music": "music", "SFX": "sfx", "UI": "ui", "Ambience": "ambience"}

## `sound` is the Sound autoload, passed in so this script compiles under -s tests.
func setup(sound: Node) -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS   # opens from the pause menu
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.theme = load(THEME)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new()
	title.text = "Settings"
	title.theme_type_variation = &"TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	for slider_name: String in SLIDERS:
		var key: String = SLIDERS[slider_name]
		var label := Label.new()
		label.text = slider_name
		box.add_child(label)
		var slider := HSlider.new()
		slider.name = slider_name
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = STEP
		slider.custom_minimum_size.x = SLIDER_WIDTH
		slider.value = sound.get_volume(key)
		slider.value_changed.connect(func(v: float) -> void: sound.set_volume(key, v))
		box.add_child(slider)
	var window := Button.new()
	window.text = GameSettings.window_label()
	window.pressed.connect(func() -> void:
		GameSettings.toggle_fullscreen()
		window.text = GameSettings.window_label())
	box.add_child(window)
	var lens := Button.new()
	lens.text = GameSettings.camera_label()
	lens.pressed.connect(func() -> void:
		GameSettings.toggle_camera()
		lens.text = GameSettings.camera_label())
	box.add_child(lens)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(hide)
	box.add_child(close)
