extends Control
## The card that names an encounter as it starts (owner: Slay the Spire's title card): a band across the screen with what you are facing,
## then the fight's preparation. Plays by itself; a click or a key skips it. Frees itself.
const Pal = preload("res://ui/theme/gbc_palette.gd")

const BAND_HEIGHT := 230.0
const IN_TIME := 0.18
const HOLD_TIME := 1.5
const OUT_TIME := 0.15
const SLIDE := 90.0

var _skip := false


func play(tag: String, title: String, line: String) -> void:
	theme = load("res://ui/theme/tactics_theme.tres")   # added straight under the CanvasLayer, so nothing passes it down
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var band := ColorRect.new()
	band.color = Color(Pal.INK, 0.9)
	band.anchor_left = 0.0
	band.anchor_right = 1.0
	band.anchor_top = 0.5
	band.anchor_bottom = 0.5
	band.offset_left = 0.0
	band.offset_right = 0.0
	band.offset_top = -BAND_HEIGHT * 0.5
	band.offset_bottom = BAND_HEIGHT * 0.5
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(box)
	_line(box, tag, 26, Pal.ACCENT)
	_line(box, title, 64, Pal.PANEL)
	_line(box, line, 26, Pal.PANEL)
	modulate.a = 0.0
	band.position.x = -SLIDE
	var t := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, IN_TIME)
	t.tween_property(band, "position:x", 0.0, IN_TIME)
	Sound.play(&"ui_turn")
	var left := HOLD_TIME
	while left > 0.0 and not _skip:
		await get_tree().process_frame
		left -= get_process_delta_time()
	var out := create_tween()
	out.tween_property(self, "modulate:a", 0.0, OUT_TIME)
	await out.finished
	queue_free()


func _line(parent: Control, text: String, size: int, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)


func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		_skip = true
		get_viewport().set_input_as_handled()
