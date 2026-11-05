extends Control
## What exploring adds to the battle HUD, which stays on screen throughout (docs/ui/ui_game_readability.md, Layout): a small run panel, top right,
## and one line above the bar for whatever needs saying: a message first, else what the cell under the mouse is. Fights use the same line.
## The fade lives here too. Facts in through refresh() / say() / hint(). Never reads the run state itself.
const HudStyle = preload("res://ui/hud/hud_style.gd")

const MARGIN := 16
const LINE_ABOVE_BAR := 204   # pixels from the bottom of the screen: clear of the bar's tallest box
const LINE_MAX_WIDTH := 1000.0

var _info_panel: PanelContainer
var _info: Label
var _line_panel: PanelContainer
var _line: Label
var _fader: ColorRect
var _message := ""
var _hover := ""
var _msg_left := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_panel = _panel()
	_info_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_info_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_info_panel.offset_left = -MARGIN
	_info_panel.offset_right = -MARGIN
	_info_panel.offset_top = MARGIN
	_info = _label(_info_panel)
	var center := CenterContainer.new()   # a screen-wide row, so any width of text stays centred
	center.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	center.grow_vertical = Control.GROW_DIRECTION_BEGIN
	center.offset_top = -LINE_ABOVE_BAR
	center.offset_bottom = -LINE_ABOVE_BAR
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_line_panel = _panel()
	_line_panel.reparent(center, false)
	_line = _label(_line_panel)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line_panel.visible = false
	_fader = ColorRect.new()
	_fader.color = Color.BLACK
	_fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fader)


func _panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", HudStyle.frame())
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	return p


func _label(parent: Control) -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _process(delta: float) -> void:
	if _msg_left > 0.0:
		_msg_left -= delta
		if _msg_left <= 0.0:
			_message = ""
			_show_line()


## The run panel's text.
func refresh(info: String) -> void:
	_info.text = info


## Off during a fight, which has its own top row. The line above the bar stays: a fight uses it too.
func show_explore(on: bool) -> void:
	_info_panel.visible = on


func say(text: String, seconds := 2.5) -> void:
	_message = text
	_msg_left = seconds
	_show_line()


## What the cell under the mouse is. "" clears it.
func hint(text: String) -> void:
	_hover = text
	_show_line()


## A message that stays until something replaces it.
func busy(text: String) -> void:
	_message = text
	_msg_left = 0.0
	_show_line()


func _show_line() -> void:
	var text := _message if _message != "" else _hover
	_line_panel.visible = text != ""
	_line.text = text
	var wide := 0.0
	var font := _line.get_theme_font("font")
	for row in text.split("\n"):
		wide = maxf(wide, font.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, _line.get_theme_font_size("font_size")).x)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wide > LINE_MAX_WIDTH else TextServer.AUTOWRAP_OFF
	_line.custom_minimum_size.x = LINE_MAX_WIDTH if wide > LINE_MAX_WIDTH else 0.0


## Fade to black (to = 1) or in (to = 0). Awaitable.
func fade(to: float, time: float) -> void:
	var t := create_tween()
	t.tween_property(_fader, "color:a", to, time)
	await t.finished
