extends Control
## One flat HUD bar: caption | bar | "n/max". Hard pixel track, flat fill, no gradient, no outline.
## Solid when `segments` is 0, otherwise that many equal blocks. A same-unit change slides to the
## new value over `anim_seconds`; set_values(..., snap = true) jumps (used when the unit changes).

const Palette = preload("res://ui/theme/gbc_palette.gd")

const FONT := 16
const BAR_H := 16.0
## Fixed-width pixel font: 12 px per glyph at size 16.
const CAPTION_W := 7.0 * 12.0 + 8.0   # BARRIER is the longest caption
const NUMS_W := 7.0 * 12.0 + 4.0
const SEG_GAP := 2.0
const PLATE_PAD := 6.0
## Stack pips: a 2 px ink border around a 4 px fill.
const PIP_H := 8.0
const PIP_GAP := 2.0
const PIP_FLASH_TIME := 0.2
## A loss: how long the white chip holds, then how long it takes to drain, whatever its size.
const CHIP_HOLD := 0.25
const CHIP_DRAIN := 0.4
## The number counts to its new value in this long, however far it has to go.
const ROLL_TIME := 0.3

@export var caption := "HP"
@export var fill_color: Color = Palette.INK
@export var segments := 0
## The caption sits on an ink plate, as a handheld's HP label does, and the bar starts at its edge. The plate stands as tall as the bar and its pips, so it labels both.
@export var plate := false
@export var bar_height := BAR_H
## Room kept for the numbers at the bar's right end.
@export var numbers_width := NUMS_W
## The numbers sit at the right end of the pip row, centred on it, and the bar keeps its full length.
@export var numbers_on_pips := false
## Space between the bar and its pips.
@export var pip_gap := PIP_GAP
@export var anim_seconds := 0.25

var mirrored := false
## This much of the bar's end is out of sight, under whatever stands there (the profile's portrait). The fill is measured over what can be
## seen, so a bar never looks full before it is.
var tuck_hidden := 0.0
## The bar's end runs this far past the control's edge, so no corner of it shows beside what covers it.
var tuck_reach := 0.0
## The bar, pips and numbers stop this far short of the right edge.
var end_trim := 0.0

## The colour of the stack pips under the bar.
var pip_color: Color = Palette.INK

var _stacks := 0
var _pip_total := 0
var _pip_flash := 0.0
var _flash_from := 0
var _flash_to := 0
var _flash_tween: Tween = null

## Show the numbers on this label instead, and give the bar the room. Set from code.
var number_label: Label = null
## Shown in place of "value/max" when set: the Armor and Barrier bars show their points, "14".
var numbers_text := ""
## The numbers sit inside the bar, centred on the fill (the Armor and Barrier bars, which are always full).
@export var numbers_inside := false

var _target := 0
var _max := 0
var _shown := 0.0
## The white chip behind the fill: the value before a loss, draining down to _shown. Equal to _shown when there is none.
var _chip := 0.0
var _chip_wait := 0.0
var _chip_speed := 0.0
var _roll := 0.0
var _roll_speed := 0.0
## Points an attack would take off this bar, drawn dark gray at the end of the fill. 0 = no preview. With a range (the
## face-off, owner 2026-11-18) this is the most it takes; _preview_sure the least: the sure part dark, the rest a lighter shade.
var _preview := 0
var _preview_sure := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0.0, bar_height + pip_gap + PIP_H if numbers_on_pips or numbers_inside else maxf(bar_height, BAR_H) + 4.0)
	set_process(false)

func set_values(value: int, max_value: int, snap: bool) -> void:
	_target = value
	_max = max_value
	if snap or anim_seconds <= 0.0:
		_shown = float(value)
		_chip = _shown
		_roll = _shown
		set_process(false)
		queue_redraw()
		return
	_roll_speed = maxf(absf(float(value) - _roll), 1.0) / ROLL_TIME
	if float(value) < _shown:
		# A loss lands at once. What was lost stays as a white chip, then drains away after it.
		_chip = maxf(_chip, _shown)
		_shown = float(value)
		_chip_wait = CHIP_HOLD
		_chip_speed = (_chip - _shown) / CHIP_DRAIN
		set_process(true)
	else:
		set_process(true)
	queue_redraw()

## Counts real seconds: the chip keeps its timing through hit-stop and slow motion.
func _process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01)
	_shown = move_toward(_shown, float(_target), maxf(float(_max) * real / maxf(anim_seconds, 0.01), 0.001))
	if _chip_wait > 0.0:
		_chip_wait -= real
	else:
		_chip = move_toward(_chip, _shown, _chip_speed * real)
	_roll = move_toward(_roll, float(_target), _roll_speed * real)
	if is_equal_approx(_shown, float(_target)) and _chip <= _shown and _roll == float(_target):
		_shown = float(_target)
		_chip = _shown
		set_process(false)
	queue_redraw()

## amount <= 0 clears the preview.
func set_preview(amount: int) -> void:
	set_preview_range(amount, amount)

## A hit's range: `sure` (the least it takes) dark at the end of the fill, the rest up to `most` a lighter shade before it.
func set_preview_range(sure: int, most: int) -> void:
	most = maxi(most, 0)
	sure = clampi(sure, 0, most)
	if most == _preview and sure == _preview_sure:
		return
	_preview = most
	_preview_sure = sure
	queue_redraw()

## The bar's shares with a range on it, from the plate out: [kept, sure, maybe] (the sure part is the very end, the maybe part
## between it and what is kept). A range past what is left stops at empty.
static func ghost_split(shown: float, max_value: int, sure: int, most: int) -> Array:
	if max_value <= 0:
		return [0.0, 0.0, 0.0]
	var m := minf(float(most), shown)
	var s := minf(float(sure), m)
	return [(shown - m) / float(max_value), s / float(max_value), (m - s) / float(max_value)]

## The maybe part of a hit's range: a plain lighter shade (Palette.GHOST_MAYBE), no stripes (owner, 2026-11-19).
func _maybe(r: Rect2) -> void:
	draw_rect(r, Palette.GHOST_MAYBE)

## The stacks wearing this pool down, as pips under the bar. react = the same unit's number changed: a gain lights the new pips,
## and stacks being spent flash the whole strip.
func set_stacks(stacks: int, total: int, react := false) -> void:
	var gained := stacks > _stacks
	var spent := stacks < _stacks
	var was := _stacks
	_stacks = stacks
	_pip_total = total
	queue_redraw()
	if not react or not is_inside_tree() or not (gained or spent):
		return
	_flash_from = was if gained else 0
	_flash_to = stacks if gained else total
	if _flash_tween != null:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.set_ignore_time_scale(true)
	_flash_tween.tween_method(_set_pip_flash, 1.0, 0.0, PIP_FLASH_TIME)

func _set_pip_flash(amount: float) -> void:
	_pip_flash = amount
	queue_redraw()

func stacks_shown() -> int:
	return _stacks

## With the profile on a unit's right, the plate sits at the right end and the bar and pips grow leftward. The words stay readable.
func set_mirrored(on: bool) -> void:
	if on != mirrored:
		mirrored = on
		queue_redraw()

func _flip(rect: Rect2) -> Rect2:
	return Rect2(size.x - rect.end.x, rect.position.y, rect.size.x, rect.size.y) if mirrored else rect

## One pip per stack, side by side the full width of the bar.
func _draw_pips(rect: Rect2) -> void:
	if _pip_total <= 0:
		return
	var w := floorf((rect.size.x - PIP_GAP * float(_pip_total - 1)) / float(_pip_total))
	var y := rect.end.y + pip_gap
	for i in _pip_total:
		var pip := Rect2(rect.position.x + float(i) * (w + PIP_GAP), y, w, PIP_H)
		if i == _pip_total - 1:
			pip.size.x = rect.end.x - pip.position.x
		draw_rect(_flip(pip), Palette.INK)
		draw_rect(_flip(pip.grow(-2.0)), pip_color if i < _stacks else Palette.BG)
		if _pip_flash > 0.0 and i >= _flash_from and i < _flash_to:
			draw_rect(_flip(pip.grow(-2.0)), Color(Palette.PANEL, _pip_flash))

func shown_value() -> float:
	return _shown

func chip_value() -> float:
	return _chip

## The number on the bar, rolling to the real value.
func rolled_value() -> float:
	return _roll

## How long a fill is at this share, counted from its plate.
func fill_length(track: float, share: float) -> float:
	if share >= 1.0:
		return track
	var seen := maxf(track - tuck_hidden, 2.0)
	return maxf(2.0, floorf(seen * share / 2.0) * 2.0)

## A stretch of the fill, `from` along it and `length` long. A fill grows out from its plate.
func fill_rect(track: Rect2, from: float, length: float) -> Rect2:
	return _flip(Rect2(track.position.x + from, track.position.y, length, track.size.y))

func _draw() -> void:
	var font := get_theme_default_font()
	var live := _max > 0
	var ink := Palette.INK if live else Palette.INK_LIGHT
	var strip := PIP_H + pip_gap if _pip_total > 0 else 0.0
	var y := floorf((size.y - bar_height - strip) * 0.5)
	var baseline := floorf((size.y + font.get_ascent(FONT) - font.get_descent(FONT)) * 0.5)
	var left := 0.0
	if plate:
		left = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT).x + PLATE_PAD * 2.0
		draw_rect(_flip(Rect2(0.0, y, left, bar_height + strip)), Palette.INK)
		draw_string(font, Vector2(size.x - left + PLATE_PAD if mirrored else PLATE_PAD, baseline), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT, Palette.HP_YELLOW)
	elif caption != "":
		left = CAPTION_W
		draw_string(font, Vector2(0.0, baseline), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT, ink)
	var numbers := numbers_text if numbers_text != "" else "%d/%d" % [roundi(_roll), _max]
	var numbers_w := 0.0
	var pips_cut := 0.0
	if number_label != null:
		number_label.text = numbers
	elif numbers_inside:
		pass   # drawn on the fill, below
	elif numbers_on_pips and _pip_total > 0:
		pips_cut = numbers_width
		var pip_middle := y + bar_height + pip_gap + PIP_H * 0.5
		var on_pips := floorf(pip_middle + (font.get_ascent(FONT) - font.get_descent(FONT)) * 0.5)
		draw_string(font, Vector2(end_trim if mirrored else size.x - end_trim - numbers_width, on_pips), numbers, HORIZONTAL_ALIGNMENT_LEFT if mirrored else HORIZONTAL_ALIGNMENT_RIGHT, numbers_width, FONT, ink)
	else:
		numbers_w = numbers_width
		draw_string(font, Vector2(size.x - numbers_width, baseline), numbers, HORIZONTAL_ALIGNMENT_RIGHT, numbers_width, FONT, ink)
	var rect := Rect2(left, y, maxf(size.x - left - numbers_w - end_trim, 8.0), bar_height)
	_draw_pips(Rect2(rect.position, Vector2(maxf(rect.size.x - pips_cut, 8.0), rect.size.y)))
	rect.size.x += tuck_reach
	draw_rect(_flip(rect), ink)
	var inner := rect.grow(-2.0)
	draw_rect(_flip(inner), Palette.BG)
	if live:
		_draw_fill(inner)
	if numbers_inside:
		# Centred on the part of the bar that shows (not the end tucked under the portrait).
		var seen := Rect2(inner.position, Vector2(maxf(inner.size.x - tuck_reach, 8.0), inner.size.y))
		var mid := floorf(seen.get_center().y + (font.get_ascent(FONT) - font.get_descent(FONT)) * 0.5)
		draw_string(font, Vector2(_flip(seen).position.x, mid), numbers, HORIZONTAL_ALIGNMENT_CENTER, seen.size.x, FONT, Palette.PANEL)

func _draw_fill(inner: Rect2) -> void:
	var ratio := clampf(_shown / float(_max), 0.0, 1.0)
	var kept_ratio := clampf((_shown - float(_preview)) / float(_max), 0.0, 1.0)
	var chip_ratio := clampf(_chip / float(_max), 0.0, 1.0)
	if segments <= 0:
		if chip_ratio > ratio:
			draw_rect(fill_rect(inner, 0.0, fill_length(inner.size.x, chip_ratio)), Palette.PANEL)
		if ratio > 0.0:
			var w := fill_length(inner.size.x, ratio)
			var kept_w := 0.0 if kept_ratio <= 0.0 else minf(w, fill_length(inner.size.x, kept_ratio))
			if _preview <= 0:
				kept_w = w
			if kept_w > 0.0:
				draw_rect(fill_rect(inner, 0.0, kept_w), fill_color)
			var split := ghost_split(_shown, _max, _preview_sure, _preview)
			var maybe_end := kept_w if float(split[2]) <= 0.0 else minf(w, fill_length(inner.size.x, float(split[0]) + float(split[2])))
			if _preview > 0 and maybe_end > kept_w:
				_maybe(fill_rect(inner, kept_w, maybe_end - kept_w))
			if w > maybe_end:
				draw_rect(fill_rect(inner, maybe_end, w - maybe_end), Palette.SPENT_PREVIEW)
		return
	var seg_w := floorf((inner.size.x - SEG_GAP * float(segments - 1)) / float(segments))
	var total := seg_w * float(segments) + SEG_GAP * float(segments - 1)
	var x0 := inner.position.x + floorf((inner.size.x - total) * 0.5)
	var lit := ceili(ratio * float(segments) - 0.001)
	var kept := lit if _preview <= 0 else ceili(kept_ratio * float(segments) - 0.001)
	var split := ghost_split(_shown, _max, _preview_sure, _preview)
	var maybe_to := kept if _preview <= 0 else ceili((float(split[0]) + float(split[2])) * float(segments) - 0.001)
	for i in maxi(lit, ceili(chip_ratio * float(segments) - 0.001)):
		var face: Color = Palette.PANEL
		var r := _flip(Rect2(x0 + float(i) * (seg_w + SEG_GAP), inner.position.y, seg_w, inner.size.y))
		if i < lit and i >= kept and i < maybe_to:
			_maybe(r)   # the maybe part of a range
			continue
		if i < lit:
			face = fill_color if i < kept else Palette.SPENT_PREVIEW
		draw_rect(r, face)
