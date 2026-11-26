extends PanelContainer
## The battle log, opened (owner, 2026-11-19): a panel that grows up from the hotbar's one-line log tab, a fixed height so it
## never reaches the middle of the screen, scrollable, the lines grouped under one header per unit turn ("TURN 5 · YSOLDE").
## The mouse wheel snaps from one turn's header to the next, so a turn is read as a whole. A click on the tab opens and closes
## it (Hotbar.toggle_log). Display only.

const HudStyle = preload("res://ui/hud/hud_style.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")

## Fixed height: about a quarter of a 1080 screen, on the 2 px grid (owner: "set a height, don't touch the centre screen").
const HEIGHT := 264.0
const MAX_SECTIONS := 40   # older turns drop off the top

var _scroll: ScrollContainer
var _content: VBoxContainer
var _headers: Array[Label] = []
var _turn := 0
var _lines := 0
var _follow := true   # at the newest line: new lines keep it in view

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP   # the wheel scrolls the log, not the camera
	add_theme_stylebox_override("panel", HudStyle.tab(12.0, 10.0, 10.0))   # the tab's own frame, open at the bottom onto it
	custom_minimum_size.y = HEIGHT
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 2)
	_content.mouse_filter = Control.MOUSE_FILTER_PASS
	_content.gui_input.connect(_on_content_input)
	_scroll.add_child(_content)
	visible = false
	visibility_changed.connect(func() -> void:
		if visible:
			_follow = true   # opened: at the newest turn
			_keep_newest())

## A new unit's turn: its own section, under a header.
func begin_turn(unit_name: String) -> void:
	_turn += 1
	if _headers.size() >= MAX_SECTIONS:
		_drop_oldest()
	var head := Label.new()
	head.text = "TURN %d · %s" % [_turn, unit_name.to_upper()]
	head.add_theme_color_override("font_color", Palette.ACCENT)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not _headers.is_empty():
		var gap := Control.new()
		gap.custom_minimum_size.y = 8.0
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_content.add_child(gap)
	_content.add_child(head)
	var rule := HSeparator.new()
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(rule)
	_headers.append(head)
	_keep_newest()

## One log line, in the current turn's section. Its hover detail (after a tab) stays in the one-line tab.
func add_line(text: String) -> void:
	if _headers.is_empty():
		begin_turn("")
	var l := Label.new()
	l.text = text.get_slice("\t", 0).strip_edges()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(l)
	_lines += 1
	_keep_newest()

func section_count() -> int:
	return _headers.size()

func header_text(i: int) -> String:
	return _headers[i].text

func line_count() -> int:
	return _lines

func scroll_y() -> int:
	return _scroll.scroll_vertical

func max_scroll() -> int:
	return maxi(int(_content.size.y - _scroll.size.y), 0)

## Where section `i`'s header sits in the scroll.
func section_offset(i: int) -> int:
	return mini(int(_headers[i].position.y), max_scroll())

func scroll_to_section(i: int) -> void:
	_scroll.scroll_vertical = section_offset(clampi(i, 0, _headers.size() - 1))
	_follow = _scroll.scroll_vertical >= max_scroll()

## The wheel: to the next (dir > 0) or the previous turn's header.
func snap(dir: int) -> void:
	if _headers.is_empty():
		return
	var at := _scroll.scroll_vertical
	var target := at
	if dir > 0:
		target = max_scroll()
		for i in _headers.size():
			if section_offset(i) > at + 1:
				target = section_offset(i)
				break
	else:
		target = 0
		for i in range(_headers.size() - 1, -1, -1):
			if section_offset(i) < at - 1:
				target = section_offset(i)
				break
	_scroll.scroll_vertical = target
	_follow = target >= max_scroll()

func _on_content_input(event: InputEvent) -> void:
	var b := event as InputEventMouseButton
	if b == null or not b.pressed:
		return
	if b.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		snap(1)
		accept_event()
	elif b.button_index == MOUSE_BUTTON_WHEEL_UP:
		snap(-1)
		accept_event()

## New lines keep the newest in view while the player is reading the bottom; scrolled back, it stays put.
func _keep_newest() -> void:
	if not _follow or not is_inside_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = max_scroll()

func _drop_oldest() -> void:
	var first: Label = _headers.pop_front()
	var next: Control = _headers[0] if not _headers.is_empty() else null
	for c in _content.get_children():
		if c == next:
			break
		if c is Label and c != first:
			_lines -= 1
		_content.remove_child(c)   # the oldest turn's header, rule, lines and the gap above the next header
		c.queue_free()
