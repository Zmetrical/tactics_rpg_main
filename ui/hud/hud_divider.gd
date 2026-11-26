extends Control
## The separator between HUD sections, flat ink only: a 2 px line. Vertical by default; `vertical = false` lies it down.
## The separators join into one grid (owner, 2026-11-18): a line reaches past its own box by `reach_start` / `reach_end`
## so it ends on the frame or the line it meets, a clean T, and has no diamond caps unless `caps` asks for them.
## Display only.

const Palette = preload("res://ui/theme/gbc_palette.gd")

const THICK := 8.0   # even: on the 2 px art grid, and Hotbar.DIVIDER_W
const LINE := 2.0
## Past each end by default: from a frame's content edge to its inner border line (a frame pads 8, its border is 6).
const REACH := 4.0

@export var vertical := true
## The old look: an ink diamond at each end. Off: the line meets what it touches.
@export var caps := false
@export var reach_start := REACH
@export var reach_end := REACH
## Width of a panel-coloured mask under the part that reaches out at the start (0 = none): it hides the stub of a frame
## wall the line continues, so the double wall above becomes this single line below, meeting on the rule, not a blob.
@export var mask_start := 0.0
## The box's thickness across the line. THICK by default; the hotbar's block dividers are the bare line (2), so the gap
## either side of the line is just the section gap.
@export var thick := THICK

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(thick, 0.0) if vertical else Vector2(0.0, thick)
	if vertical:
		size_flags_vertical = Control.SIZE_FILL
	else:
		size_flags_horizontal = Control.SIZE_FILL

## The line, in this node's own space: centred across it, running past both ends by the reach.
func line_rect() -> Rect2:
	if vertical:
		var cx := floorf(size.x * 0.5) - LINE * 0.5
		return Rect2(cx, -reach_start, LINE, size.y + reach_start + reach_end)
	var cy := floorf(size.y * 0.5) - LINE * 0.5
	return Rect2(-reach_start, cy, size.x + reach_start + reach_end, LINE)

func _draw() -> void:
	var r := line_rect()
	if mask_start > 0.0 and vertical:
		draw_rect(Rect2(r.get_center().x - mask_start * 0.5, -reach_start + LINE, mask_start, reach_start - LINE), Palette.PANEL)
	draw_rect(r, Palette.INK)
	if not caps:
		return
	var ends: Array[Vector2] = [Vector2(r.get_center().x, r.position.y), Vector2(r.get_center().x, r.end.y)] if vertical \
			else [Vector2(r.position.x, r.get_center().y), Vector2(r.end.x, r.get_center().y)]
	for c: Vector2 in ends:
		_diamond(c, 3.0, Palette.INK, Palette.PANEL)

func _diamond(center: Vector2, radius: float, outer: Color, core: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -radius), center + Vector2(radius, 0.0),
		center + Vector2(0.0, radius), center + Vector2(-radius, 0.0)]), outer)
	var inner := radius - 2.0
	if inner > 0.0:
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0.0, -inner), center + Vector2(inner, 0.0),
			center + Vector2(0.0, inner), center + Vector2(-inner, 0.0)]), core)
