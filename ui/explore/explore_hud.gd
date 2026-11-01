extends Control
## Exploration HUD (docs/exploration_mode.md 7, 14.3): top strip (tick, gold, flask, where you are), compass strip (the scene's exits
## with the neighbour's name when visited, lock mark), party row (select a member; split members marked), a message line and the
## fade. Facts in through refresh() / say(); intent out through signals. Never reads the run state itself.
const Pal = preload("res://ui/theme/gbc_palette.gd")

signal member_picked(index: int)

const SIDE_ARROWS := {0: "N", 1: "E", 2: "S", 3: "W"}

var _strip: Label
var _compass: Label
var _party: HBoxContainer
var _message: Label
var _fader: ColorRect
var _msg_left := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := VBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_top = 12
	top.offset_right = -16
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	_strip = _label(top, 22)
	_compass = _label(top, 18)
	_party = HBoxContainer.new()
	_party.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_party.offset_left = 16
	_party.offset_top = -64
	_party.offset_bottom = -16
	_party.add_theme_constant_override("separation", 8)
	add_child(_party)
	_message = _label(self, 20)
	_message.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_message.offset_top = -110
	_message.offset_left = -400
	_message.offset_right = 400
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fader = ColorRect.new()
	_fader.color = Color.BLACK
	_fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fader)


func _label(parent: Control, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Pal.PANEL)
	l.add_theme_color_override("font_outline_color", Pal.INK)
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _process(delta: float) -> void:
	if _msg_left > 0.0:
		_msg_left -= delta
		if _msg_left <= 0.0:
			_message.text = ""


## `top` = the strip text; `exits` = [{dir, slot, name, locked}]; `party` = [{name, hp, max_hp, selected, split, leader}].
func refresh(top: String, exits: Array, party: Array) -> void:
	_strip.text = top
	var parts := PackedStringArray()
	for x: Dictionary in exits:
		parts.append("%s%s %s%s" % [SIDE_ARROWS[int(x["dir"])], "" if int(x["slot"]) == 0 else str(int(x["slot"])), x["name"], "  [locked]" if x["locked"] else ""])
	_compass.text = "Exits:  " + "   |   ".join(parts)
	for c in _party.get_children():
		c.queue_free()
	for i in party.size():
		var p: Dictionary = party[i]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.text = "%d %s%s%s  %d/%d" % [i + 1, "*" if p["leader"] else "", p["name"], " (split)" if p["split"] else "", p["hp"], p["max_hp"]]
		b.modulate = Color.WHITE if p["selected"] else Color(1, 1, 1, 0.65)
		b.pressed.connect(func() -> void: member_picked.emit(i))
		_party.add_child(b)


## Off while a fight runs (the battle HUD takes over); the fade stays.
func show_explore(on: bool) -> void:
	for c: Control in [_strip, _compass, _party, _message]:
		c.visible = on


func say(text: String, seconds := 2.5) -> void:
	_message.text = text
	_msg_left = seconds


func busy(text: String) -> void:
	_message.text = text
	_msg_left = 0.0


## Fade to black (to = 1) or in (to = 0). Awaitable.
func fade(to: float, time: float) -> void:
	var t := create_tween()
	t.tween_property(_fader, "color:a", to, time)
	await t.finished
