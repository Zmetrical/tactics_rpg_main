extends Control
## The Battery, top of the hotbar next to the AP bar, in the AP bar's look: one block per Energy the unit can hold, filling the bar, then the Borrow slot for a passed pip,
## set apart and marked +. A filled block shows its type's colour. Hovering a skill darkens the pips it would spend, as the AP bar does. Click your own pip to pass it.

signal pip_clicked(index: int)

const Palette = preload("res://ui/theme/gbc_palette.gd")
const Energy = preload("res://scripts/battle/energy.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const ApBar = preload("res://ui/hud/ap_bar.gd")

## What sets the Borrow slot apart, on top of the usual gap.
const BORROW_EXTRA_GAP := 8
## The Borrow slot's "+": reading text (docs/ui/hud_style_rules.md 1).
const PLUS_FONT := 16
## The line before the Borrow slot: full ink, so it reads as a separator (owner, 2026-11-17).
const BORROW_RULE_COLOR := Palette.INK
const FLASH_TIME := 0.45

var pips: Array = []            # own types, oldest first
var borrowed := -1              # the type in the Borrow slot, -1 = empty
var preview: Array = []         # slot indices a skill would spend; Tuning.BATTERY_SLOTS = the Borrow slot
var enabled := true
var _flash := 0.0
var _flash_count := 0
var _gain := 0.0
var _gain_count := 0

func _ready() -> void:
	custom_minimum_size.y = ApBar.HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_tooltip()

func set_values(p_pips: Array, p_borrowed: int) -> void:
	if p_pips == pips and p_borrowed == borrowed:
		return
	pips = p_pips
	borrowed = p_borrowed
	_refresh_tooltip()
	queue_redraw()

func set_enabled(on: bool) -> void:
	if on == enabled:
		return
	enabled = on
	queue_redraw()

func set_preview(indices: Array) -> void:
	if indices == preview:
		return
	preview = indices
	queue_redraw()

## `count` pips were just spent: the now-empty blocks after the last held pip flash dark and fade.
func flash_spent(count: int) -> void:
	_flash_count = count
	var t := create_tween()
	t.set_ignore_time_scale(true)
	t.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)

## `count` pips were just earned: the newest blocks light up white and fade to their colour.
func flash_gained(count: int) -> void:
	_gain_count = count
	var t := create_tween()
	t.set_ignore_time_scale(true)
	t.tween_method(_set_gain, 1.0, 0.0, FLASH_TIME)

func _set_gain(amount: float) -> void:
	_gain = amount
	queue_redraw()

func _set_flash(amount: float) -> void:
	_flash = amount
	queue_redraw()

func _refresh_tooltip() -> void:
	var lines := PackedStringArray(["Energy: %d of %d, and %s borrowed." % [pips.size(), Tuning.BATTERY_SLOTS, "1" if borrowed >= 0 else "none"]])
	var held := PackedStringArray()
	for type: int in pips:
		held.append(Energy.NAMES[type])
	if borrowed >= 0:
		held.append("%s (borrowed)" % Energy.NAMES[borrowed])
	if not held.is_empty():
		lines.append(", ".join(held))
	lines.append("Landing an attack makes 1, once a turn. Strong skills spend it.")
	lines.append("Click a pip to pass it to an ally. A borrowed pip can't be passed on.")
	lines.append("Fall with %d or more and it explodes." % Tuning.RUPTURE_MIN_PIPS)
	tooltip_text = "\n".join(lines)

## Whole-pixel sizes so every block is identical, and the last one ends at the bar's edge, as on the AP bar.
func _slot_rect(index: int) -> Rect2:
	var blocks := Tuning.BATTERY_SLOTS + 1
	var free := int(size.x) - ApBar.BLOCK_GAP * (blocks - 1) - BORROW_EXTRA_GAP
	var block_w := free / blocks
	var spare := free - block_w * blocks
	var x := index * (block_w + ApBar.BLOCK_GAP) + mini(index, spare)
	if index == Tuning.BATTERY_SLOTS:
		x = int(size.x) - block_w
	return Rect2(float(x), 0.0, float(block_w), size.y)

## The 2 px line in the gap before the Borrow slot.
func borrow_rule() -> Rect2:
	var last := _slot_rect(Tuning.BATTERY_SLOTS - 1)
	var borrow := _slot_rect(Tuning.BATTERY_SLOTS)
	var mid := roundf((last.end.x + borrow.position.x) * 0.5)
	return Rect2(mid - 1.0, 0.0, 2.0, size.y)

func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT or not enabled:
		return
	for i in pips.size():
		if _slot_rect(i).has_point(click.position):
			pip_clicked.emit(i)
			accept_event()
			return

func _draw() -> void:
	var font := get_theme_default_font()
	for i in Tuning.BATTERY_SLOTS + 1:
		var type: int = borrowed if i == Tuning.BATTERY_SLOTS else (int(pips[i]) if i < pips.size() else -1)
		var rect := _slot_rect(i)
		var face: Color = Palette.PANEL
		if type >= 0:
			face = Energy.COLORS[type]
			if preview.has(i):
				face = Palette.SPENT_PREVIEW
			if not enabled:
				face = Palette.DISABLED_FILL
		draw_rect(rect, Palette.INK if enabled else Palette.INK_LIGHT)
		draw_rect(rect.grow(-float(ApBar.BORDER)), face)
		if _flash > 0.0 and i >= pips.size() and i < mini(pips.size() + _flash_count, Tuning.BATTERY_SLOTS):
			draw_rect(rect.grow(-float(ApBar.BORDER)), Color(Palette.SPENT_PREVIEW, _flash))
		if _gain > 0.0 and i < pips.size() and i >= pips.size() - _gain_count:
			draw_rect(rect.grow(-float(ApBar.BORDER)), Color(Palette.PANEL, _gain))
		if i == Tuning.BATTERY_SLOTS:
			draw_string(font, rect.position + Vector2(0.0, 18.0), "+", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, PLUS_FONT, Palette.INK if enabled and type >= 0 else Palette.INK_LIGHT)
	draw_rect(borrow_rule(), BORROW_RULE_COLOR)   # the line that sets the Borrow slot apart (owner, 2026-11-17)
