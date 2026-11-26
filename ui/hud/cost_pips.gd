extends Control
## A row of square cost pips, in the Battery's look: a 2 px ink border around a filled block.
##   AP     one green box per Action Point, no number
##   a type a Battery pip of that Energy type, with its letter (Energy.COLORS, Energy.LETTERS)
##   ANY    a grey blank box: any Energy pays for it
##   NONE   a dashed empty box: this tier needs no Energy

const Palette = preload("res://ui/theme/gbc_palette.gd")
const Energy = preload("res://scripts/battle/energy.gd")

const AP := -2
const ANY := Energy.ANY
const NONE := -3

const PIP := 18
const GAP := 2
const BORDER := 2
const LETTER_SIZE := 12
const DASH := 3.0
const FLASH_TIME := 0.22

var _pips: Array = []
var _flash := 0.0

func _init(pips: Array = []) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pips = pips
	custom_minimum_size = _size_for(pips.size())

static func _size_for(count: int) -> Vector2:
	return Vector2(count * PIP + maxi(count - 1, 0) * GAP, PIP)

## The pips light up white and fade back.
## The face-off (owner, 2026-11-18): while the player decides, the cost about to be paid pulses softly; off stops it.
const PENDING_PERIOD := 0.9
var _pending: Tween = null

func set_pending(on: bool) -> void:
	if on == is_pending():
		return
	if _pending != null:
		_pending.kill()
		_pending = null
	if not on:
		_set_flash(0.0)
		return
	_pending = create_tween().set_loops()
	_pending.set_ignore_time_scale(true)
	_pending.tween_method(_set_flash, 0.0, 0.5, PENDING_PERIOD * 0.5).set_trans(Tween.TRANS_SINE)
	_pending.tween_method(_set_flash, 0.5, 0.0, PENDING_PERIOD * 0.5).set_trans(Tween.TRANS_SINE)

func is_pending() -> bool:
	return _pending != null and _pending.is_valid()

func flash() -> void:
	var t := create_tween()
	t.set_ignore_time_scale(true)
	t.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)

## Paid: every pip becomes an empty socket, with a flash.
func spend() -> void:
	for i in _pips.size():
		_pips[i] = NONE
	flash()

func _set_flash(amount: float) -> void:
	_flash = amount
	queue_redraw()

func _draw() -> void:
	for i in _pips.size():
		var rect := Rect2(float(i * (PIP + GAP)), 0.0, float(PIP), float(PIP))
		_draw_pip(rect, int(_pips[i]))
		if _flash > 0.0:
			draw_rect(rect, Color(Palette.PANEL, _flash))

func _draw_pip(rect: Rect2, pip: int) -> void:
	if pip == NONE:
		for edge in [[rect.position, rect.position + Vector2(rect.size.x, 0.0)],
				[rect.position + Vector2(rect.size.x, 0.0), rect.end],
				[rect.end, rect.position + Vector2(0.0, rect.size.y)],
				[rect.position + Vector2(0.0, rect.size.y), rect.position]]:
			draw_dashed_line(edge[0], edge[1], Palette.INK_LIGHT, float(BORDER), DASH)
		return
	draw_rect(rect, Palette.INK)
	draw_rect(rect.grow(-float(BORDER)), _face(pip))
	if pip >= 0:
		var font := get_theme_default_font()
		var baseline := rect.position + Vector2(0.0, (rect.size.y + font.get_ascent(LETTER_SIZE) - font.get_descent(LETTER_SIZE)) * 0.5)
		draw_string(font, baseline, Energy.LETTERS[pip], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, LETTER_SIZE, _letter(pip))

static func _face(pip: int) -> Color:
	if pip == AP:
		return Palette.HP_GREEN
	if pip >= 0:
		return Energy.COLORS[pip]
	return Palette.DISABLED_FILL

## Ink on the light faces (Technique, Divine), panel white on the dark ones (Combat, Arcane).
static func _letter(pip: int) -> Color:
	return Palette.INK if pip in [Energy.Type.TECHNIQUE, Energy.Type.DIVINE] else Palette.PANEL
