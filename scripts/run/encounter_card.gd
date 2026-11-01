extends Control
## The story card shown when the token reaches a room: a framed 1-bit panel (frame_box.gd, the HUD theme's font)
## with the room type as title, the text typed out, the outcome line and two buttons. Display only: it knows
## nothing about the run. run_map_view.gd calls show_card() and listens for press_on / turn_back.
## Typing runs at CHARS_PER_SECOND; any key press shows all the text at once (and every key press is eaten
## while the card is open, so Q / E / Space do not move the camera under it). The mouse (wheel, pan) still works.
## Dice board modes (overworld-board-design-v5.md 5.2, 6): show_choice() swaps the two buttons for one button per option (roll, dice
## items, flask, the party member who attempts a check, stop / keep going) and emits chosen(id); with the text shown, number keys 1-9
## pick the options in order. tumble() rolls a number in the outcome line (a die face flicker), then shows the result and emits
## tumble_done. Same frame, font and buttons as the story card.

signal press_on
signal turn_back
signal chosen(id: StringName)
signal tumble_done

const FrameBox = preload("res://ui/hud/frame_box.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")

const CHARS_PER_SECOND := 40.0
const MARGIN_X := 16.0
const MARGIN_Y := 12.0
const TEXT_WIDTH := 420.0
const BOTTOM_GAP := 24.0
const TUMBLE_TIME := 0.7        # seconds the die face flickers
const TUMBLE_STEP := 0.06       # seconds per face
const ROW_MAX := 3              # more options than this stack in a column (one per line) instead of one row

@onready var _panel: PanelContainer = $Panel
@onready var _title: Label = $Panel/Box/Title
@onready var _text: Label = $Panel/Box/Text
@onready var _outcome: Label = $Panel/Box/Outcome
@onready var _buttons: HBoxContainer = $Panel/Box/Buttons
@onready var _press: Button = $Panel/Box/Buttons/PressOn
@onready var _back: Button = $Panel/Box/Buttons/TurnBack

var _progress := 0.0
var _typing := false
var _options: Array[Button] = []
var _option_ids: Array[StringName] = []
var _tumble_left := 0.0
var _tumble_clock := 0.0
var _tumble_sides := 6
var _tumble_final := ""
var _list: VBoxContainer        # the column for long option lists

func _ready() -> void:
	var box := FrameBox.new()
	box.face = Palette.PANEL
	box.edge = Palette.INK
	box.edge_w = 2
	box.ring = true
	box.ring_color = Palette.INK
	box.set_content_margin(SIDE_LEFT, MARGIN_X)
	box.set_content_margin(SIDE_RIGHT, MARGIN_X)
	box.set_content_margin(SIDE_TOP, MARGIN_Y)
	box.set_content_margin(SIDE_BOTTOM, MARGIN_Y)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.offset_bottom = -BOTTOM_GAP
	_text.custom_minimum_size.x = TEXT_WIDTH
	# Keys belong to "show all" while the card is open, so the buttons are mouse-only (no focus, no Enter).
	_press.focus_mode = Control.FOCUS_NONE
	_back.focus_mode = Control.FOCUS_NONE
	_press.pressed.connect(func() -> void: press_on.emit())
	_back.pressed.connect(func() -> void: turn_back.emit())
	_list = VBoxContainer.new()
	_list.name = "OptionList"
	_list.add_theme_constant_override("separation", 6)
	_buttons.get_parent().add_child(_list)
	visible = false
	set_process(false)

## Opens the card. The full text is laid out at once (so the card never resizes) and revealed character by character.
func show_card(title: String, text: String, outcome: String) -> void:
	_clear_options()
	_press.visible = true
	_back.visible = true
	_open(title, text, outcome)

## Opens the card with one button per option instead of PRESS ON / TURN BACK. `options` = [{id: StringName, label: String,
## disabled: bool (optional)}]. A pick emits chosen(id); the card stays open (the caller hides it or opens the next card).
func show_choice(title: String, text: String, outcome: String, options: Array) -> void:
	_clear_options()
	_press.visible = false
	_back.visible = false
	var column := options.size() > ROW_MAX
	for k in options.size():
		var o: Dictionary = options[k]
		var b := Button.new()
		b.text = ("%d  %s" % [k + 1, String(o["label"])]) if column else String(o["label"])
		if column:
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = bool(o.get("disabled", false))
		var id: StringName = o["id"]
		b.pressed.connect(func() -> void: chosen.emit(id))
		(_list if column else _buttons).add_child(b)
		_options.append(b)
		_option_ids.append(id)
	_open(title, text, outcome)
	# Debug: BOARD_AUTOPLAY=1 in the environment picks the first enabled option (headless turn-flow runs).
	if OS.get_environment("BOARD_AUTOPLAY") == "1":
		for k in options.size():
			if not bool(options[k].get("disabled", false)):
				var pick: StringName = options[k]["id"]
				get_tree().create_timer(0.05).timeout.connect(func() -> void:
					if visible:
						chosen.emit(pick))
				break

## The outcome line flickers through random faces 1..sides for TUMBLE_TIME, then shows `final` and emits tumble_done.
## The option buttons are disabled meanwhile.
func tumble(sides: int, final: String) -> void:
	finish_typing()
	_tumble_sides = maxi(sides, 1)
	_tumble_final = final
	_tumble_left = TUMBLE_TIME
	_tumble_clock = 0.0
	for b in _options:
		b.disabled = true
	_outcome.modulate.a = 1.0
	set_process(true)

func is_typing() -> bool:
	return _typing

## Shows all the text and the outcome line now.
func finish_typing() -> void:
	_typing = false
	_text.visible_characters = -1
	_outcome.modulate.a = 1.0
	if _tumble_left <= 0.0:
		set_process(false)

func visible_text() -> String:
	return _text.text.substr(0, _text.get_total_character_count() if _text.visible_characters < 0 else _text.visible_characters)

func _open(title: String, text: String, outcome: String) -> void:
	_title.text = title.to_upper()
	_text.text = text
	_text.visible_characters = 0
	_outcome.text = outcome
	_outcome.modulate.a = 0.0
	_progress = 0.0
	_typing = true
	_tumble_left = 0.0
	visible = true
	set_process(true)

func _clear_options() -> void:
	for b in _options:
		b.get_parent().remove_child(b)
		b.queue_free()
	_options.clear()
	_option_ids.clear()

func _process(delta: float) -> void:
	if _tumble_left > 0.0:
		_tumble_left -= delta
		_tumble_clock -= delta
		if _tumble_left <= 0.0:
			_outcome.text = _tumble_final
			set_process(_typing)
			tumble_done.emit()
		elif _tumble_clock <= 0.0:
			_tumble_clock = TUMBLE_STEP
			_outcome.text = "[ %d ]" % randi_range(1, _tumble_sides)
		return
	if not _typing:
		set_process(false)
		return
	_progress += CHARS_PER_SECOND * delta
	_text.visible_characters = int(_progress)
	if _text.visible_characters >= _text.get_total_character_count():
		finish_typing()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if _typing:
			finish_typing()
		elif _tumble_left <= 0.0:
			var k := (event as InputEventKey).keycode - KEY_1
			if k >= 0 and k < _options.size() and not _options[k].disabled:
				chosen.emit(_option_ids[k])
		get_viewport().set_input_as_handled()
