extends Control
## The action point bar, top left of the hotbar. One block per AP. Filled = AP the unit has.
## Flat GBC look: ink-outlined pips, white when empty, green when filled. All pips are the same size.
## Display only. Hover shows a tooltip.

const Palette = preload("res://ui/theme/gbc_palette.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")

## About 30% taller than the movement bar.
const HEIGHT := 26.0
## Pixels between two whole AP blocks (the first few gaps may get 1 px extra so the row fills the bar).
const BLOCK_GAP := 4
## Border thickness of a pip.
const BORDER := 2
## The refill at the start of a turn: a beat, then one block at a time.
const REFILL_LEAD := 0.12
const REFILL_STEP := 0.09

var value := 0.0
var max_value := 0.0
## AP the hovered ability or tile would spend, or 0 for no preview. Drawn dark gray on the blocks it would empty.
var preview := 0.0
## False greys the whole bar out (hotbar locked). No preview is drawn while disabled.
var enabled := true
## What a walk costs this unit, for the tooltip.
var walk_text := ""

## One block of a refill just filled: `step` counts from 0. The HUD makes it a rising note.
signal refill_tick(step: int)

## How much the bar may show during a refill. INF = all of `value`.
var _ladder := INF
var _ladder_flash := 0.0
var _ladder_block := -1
var _ladder_tween: Tween = null

## A new turn: the bar drops back to `from`, then the blocks up to `value` fill one at a time.
func play_refill(from: float) -> void:
	if _ladder_tween != null:
		_ladder_tween.kill()
	var first := int(ceilf(from))
	var last := int(ceilf(value))
	if last <= first:
		_ladder = INF
		queue_redraw()
		return
	_ladder = float(first)
	queue_redraw()
	_ladder_tween = create_tween()
	_ladder_tween.set_ignore_time_scale(true)
	_ladder_tween.tween_interval(REFILL_LEAD)
	for block in range(first, last):
		var step := block - first
		_ladder_tween.tween_callback(func() -> void:
			_ladder = float(block + 1)
			_ladder_block = block
			refill_tick.emit(step))
		_ladder_tween.tween_method(_set_ladder_flash, 1.0, 0.0, REFILL_STEP)
	_ladder_tween.tween_callback(func() -> void: _ladder = INF)

func _set_ladder_flash(amount: float) -> void:
	_ladder_flash = amount
	queue_redraw()

func _ready() -> void:
	custom_minimum_size.y = HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_tooltip()

func set_values(p_value: float, p_max: float, p_walk := "") -> void:
	if is_equal_approx(p_value, value) and is_equal_approx(p_max, max_value) and p_walk == walk_text:
		return
	value = p_value
	max_value = p_max
	walk_text = p_walk
	_refresh_tooltip()
	queue_redraw()

func set_enabled(on: bool) -> void:
	if on == enabled:
		return
	enabled = on
	queue_redraw()

## cost <= 0 clears the preview.
func set_preview(cost: float) -> void:
	var c := clampf(cost, 0.0, value)
	if is_equal_approx(c, preview):
		return
	preview = c
	queue_redraw()

func _refresh_tooltip() -> void:
	tooltip_text = "Action points: %s of %s. +%s each turn, so %s can carry over.\nAttacks and spells cost 2. Dash, Jump and Disengage cost 1. Walking spends them too.\nA point you save can pay for an opportunity attack." % [_fmt(value), _fmt(max_value), _fmt(Tuning.AP_REGEN), _fmt(max_value - Tuning.AP_REGEN)]
	if walk_text != "":
		tooltip_text += "\nWalking: %s." % walk_text

func _fmt(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, floorf(v)) else "%.1f" % v

func _draw() -> void:
	var blocks := int(ceilf(max_value))
	if blocks <= 0:
		return
	var width := int(size.x)
	var height := int(size.y)
	# Whole-pixel sizes so every pip is identical.
	var block_w := (width - BLOCK_GAP * (blocks - 1)) / blocks
	var spare := width - block_w * blocks - BLOCK_GAP * (blocks - 1)
	var extra_each := spare / maxi(blocks - 1, 1)
	var extra_rest := spare - extra_each * maxi(blocks - 1, 1)
	var x := 0
	for b in blocks:
		var rect := Rect2(float(x), 0.0, float(block_w), float(height))
		var threshold := float(b) + 1.0 - 0.001
		var lit := minf(value, _ladder) >= threshold
		var kept := not enabled or value - preview >= threshold
		var face: Color = Palette.PANEL
		if lit:
			face = Palette.HP_GREEN if kept else Palette.SPENT_PREVIEW
			if not enabled:
				face = Palette.DISABLED_FILL
		draw_rect(rect, Palette.INK if enabled else Palette.INK_LIGHT)
		draw_rect(rect.grow(-float(BORDER)), face)
		if b == _ladder_block and _ladder_flash > 0.0:
			draw_rect(rect.grow(-float(BORDER)), Color(Palette.PANEL, _ladder_flash))
		x += block_w + BLOCK_GAP + extra_each + (1 if b < extra_rest else 0)
