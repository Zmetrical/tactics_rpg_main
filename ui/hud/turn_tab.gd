extends PanelContainer
## A tab that drops from the top edge and types whose turn it is, then goes back. Display only: it never holds up input.

const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudStyle = preload("res://ui/hud/hud_style.gd")
const UiTheme = preload("res://ui/theme/tactics_theme.tres")

const DROP_TIME := 0.18
const HOLD := 0.75
const RISE_TIME := 0.14
const TYPE_CPS := 110.0
const TOP_GAP := 6.0
## Where it drops to: just under the turn order, centred at the top (owner, 2026-11-18). BattleUI sets it.
var top_y := TOP_GAP

var _label: Label
var _tween: Tween = null

func _init() -> void:
	theme = UiTheme
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", HudStyle.frame(14.0, 4.0))
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	add_child(_label)
	visible = false

## `text` in `color` drops in, types itself, holds, and goes. A new one cuts the last one off.
func announce(text: String, color: Color) -> void:
	if _tween != null:
		_tween.kill()
	_label.text = text
	_label.add_theme_color_override("font_color", color)
	_label.visible_ratio = 0.0
	visible = true
	reset_size()
	var hidden_y := -size.y - 4.0
	position = Vector2(roundf((get_viewport_rect().size.x - size.x) * 0.5), hidden_y)
	_tween = create_tween()
	_tween.set_ignore_time_scale(true)
	_tween.tween_property(self, "position:y", top_y, DROP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(_label, "visible_ratio", 1.0, float(text.length()) / TYPE_CPS)
	_tween.tween_interval(HOLD)
	_tween.tween_property(self, "position:y", hidden_y, RISE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_callback(hide)
