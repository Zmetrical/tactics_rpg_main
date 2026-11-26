extends PanelContainer
## What is on the hovered tile, as a small HUD tip beside the mouse (owner, 2026-11-19: "the oil label for 4 ticks ... remove
## that, make it a tooltip on hover, for every tile effect"): the surface and how long it lasts, a Tremor about to land
## there, a walk's warning. Replaces the floating words on the tiles. Display only; empty text hides it.

const HudStyle = preload("res://ui/hud/hud_style.gd")
const THEME := preload("res://ui/theme/tactics_theme.tres")

const OFFSET := Vector2(20, 20)   # clear of the pointer
const MARGIN := 8.0

var _label: Label

func _ready() -> void:
	theme = THEME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", HudStyle.frame(HudStyle.MARGIN_X, 6.0))
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	visible = false
	set_process(false)

func show_text(text: String) -> void:
	_label.text = text.to_upper()
	visible = text != ""
	set_process(visible)
	if visible:
		reset_size()
		_follow()

func text() -> String:
	return _label.text if visible else ""

func _process(_delta: float) -> void:
	_follow()

func _follow() -> void:
	var vp := get_viewport_rect().size
	var p := get_viewport().get_mouse_position() + OFFSET
	p.x = clampf(p.x, MARGIN, vp.x - size.x - MARGIN)
	p.y = clampf(p.y, MARGIN, vp.y - size.y - MARGIN)
	position = p.round()
