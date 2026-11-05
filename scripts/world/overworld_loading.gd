extends CanvasLayer
## Loading screen shown while run_map_view builds a new overworld on its build thread. Full-screen, above the map UI, eats the mouse.
## show_progress(snapshot of overworld_progress.gd) every frame; finish() fades it out and frees it. The bar eases towards the reported
## fraction, so a long stage still moves smoothly when its counter jumps.

const FrameBox = preload("res://ui/hud/frame_box.gd")
const Palette = preload("res://ui/theme/gbc_palette.gd")
const HudTheme: Theme = preload("res://ui/theme/tactics_theme.tres")

const LAYER := 100
const PANEL_W := 560.0
const BAR_H := 18.0
const BAR_EASE := 6.0        # per second, towards the reported fraction
const FADE_TIME := 0.35
const DOTS_PERIOD := 0.4     # seconds per "." of the title
const CREEP_RATE := 0.25     # per second: share of the gap to the next stage a stage without a counter fills on its own

var _root: Control
var _title: Label
var _stage: Label
var _detail: Label
var _time: Label
var _fill: ColorRect
var _bar_back: Control
var _shown := 0.0
var _target := 0.0
var _clock := 0.0
var _cap := -1.0
var _stage_key := ""
var _creep := 0.0
var _title_text := "CHARTING THE REALM"

func _init(seed_value: int = 0) -> void:
	layer = LAYER
	_root = Control.new()
	_root.theme = HudTheme
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Palette.BG   # same as the title screen's Bg (scenes/run/title.tscn)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_W, 0.0)
	var box := FrameBox.new()
	box.face = Palette.PANEL
	box.edge = Palette.INK
	box.edge_w = 2
	box.ring = true
	box.ring_color = Palette.INK
	for side in [SIDE_LEFT, SIDE_RIGHT]:
		box.set_content_margin(side, 24.0)
	for side in [SIDE_TOP, SIDE_BOTTOM]:
		box.set_content_margin(side, 18.0)
	panel.add_theme_stylebox_override("panel", box)
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	panel.add_child(col)
	_title = _label(col, _title_text, Palette.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_label(col, "SEED %d" % seed_value, Palette.INK_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	_stage = _label(col, "", Palette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	# Bar: ink frame, light inside, accent fill.
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(0.0, BAR_H)
	var fb := StyleBoxFlat.new()
	fb.bg_color = Palette.BG
	fb.border_color = Palette.INK
	fb.set_border_width_all(2)
	frame.add_theme_stylebox_override("panel", fb)
	col.add_child(frame)
	_bar_back = Control.new()
	_bar_back.custom_minimum_size = Vector2(0.0, BAR_H - 4.0)
	frame.add_child(_bar_back)
	_fill = ColorRect.new()
	_fill.color = Palette.ACCENT
	_fill.position = Vector2(2.0, 2.0)
	_bar_back.add_child(_fill)
	var row := HBoxContainer.new()
	col.add_child(row)
	_detail = _label(row, "", Palette.INK_LIGHT, HORIZONTAL_ALIGNMENT_LEFT)
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_time = _label(row, "", Palette.INK_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT)

func _label(parent: Control, text: String, color: Color, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

## `p` = overworld_progress.gd snapshot(): {stage, frac, detail}.
func show_progress(p: Dictionary) -> void:
	var frac := clampf(float(p["frac"]), 0.0, 1.0)
	if String(p["stage"]) != _stage_key:
		_stage_key = String(p["stage"])
		_creep = frac
	_cap = float(p.get("cap", -1.0))
	# A counter (detail) drives the bar itself; without one the bar creeps towards the next stage but never reaches it.
	_target = frac if _cap < 0.0 or String(p["detail"]) != "" else maxf(frac, _creep)
	_stage.text = String(p["stage"])
	_detail.text = String(p["detail"])

func _process(delta: float) -> void:
	_clock += delta
	if _cap > _creep:
		_creep += (_cap - _creep) * minf(1.0, delta * CREEP_RATE)
		if String(_detail.text) == "":
			_target = maxf(_target, _creep)
	_shown = minf(_target, lerpf(_shown, _target, minf(1.0, delta * BAR_EASE)) + delta * 0.002)
	var inner := _bar_back.size.x - 4.0
	_fill.size = Vector2(maxf(0.0, inner * _shown), maxf(0.0, _bar_back.size.y))
	_title.text = _title_text + ".".repeat(int(_clock / DOTS_PERIOD) % 4)
	_time.text = "%d%%  %.1f s" % [roundi(_shown * 100.0), _clock]

## Fades out and frees the screen.
func finish() -> void:
	show_progress({"stage": "Ready", "frac": 1.0, "detail": ""})
	_shown = 1.0
	var tw := create_tween()
	tw.tween_property(_root, "modulate:a", 0.0, FADE_TIME)
	tw.tween_callback(queue_free)
