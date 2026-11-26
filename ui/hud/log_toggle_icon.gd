extends Control
## The log tab's open / close icon (owner, 2026-11-19: "an icon so it communicates it can collapse and expand"): a pixel
## chevron in a small frame, on the 2 px grid in ink. Up while the log is closed (it opens upward), down while it is open
## (it folds back down). Display only: the tab itself takes the click.

const Palette = preload("res://ui/theme/gbc_palette.gd")

const SIZE := Vector2(20, 18)
const LINE := 2.0

## true: the log is open, the chevron points down.
var open := false:
	set(value):
		open = value
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _draw() -> void:
	var box := Rect2(Vector2.ZERO, SIZE)
	draw_rect(box, Palette.INK)                 # the frame: a 2 px ink border
	draw_rect(box.grow(-LINE), Palette.PANEL)
	# The chevron: three 2 px steps a side, centred, its tip up (closed) or down (open).
	var cx := floorf(SIZE.x * 0.5)
	var mid := floorf(SIZE.y * 0.5)
	for i in 3:
		var dy := float(i) * LINE
		var y := (mid - LINE * 1.5 + dy) if not open else (mid + LINE * 0.5 - dy)
		draw_rect(Rect2(cx - LINE * (i + 1), y, LINE, LINE), Palette.INK)   # left arm
		draw_rect(Rect2(cx + LINE * i, y, LINE, LINE), Palette.INK)         # right arm
