extends RefCounted
## How two rooms join in the seamless world (docs/decisions/2026-11-14-seamless-world.md). Pure maths on cells: which way an exit
## strip faces, the path corridor that forms beyond it, where the next room goes so its entrance meets the path, and the
## shift that puts the arriving room back at the origin.

const PATH_LENGTH := 6   # path cells between a room's exit and the next room's entrance
const FALL_AFTER := 2    # leader cells onto the path before the room behind falls away
const WAIT_SHORT := 1    # while the next room is not up, the path stops this many cells short of its end

static func _sorted(strip: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c: Vector2i in strip:
		out.append(c)
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	return out

## The outward step of an exit strip on the border of a room of `size` cells.
static func exit_direction(strip: Array, size: Vector2i) -> Vector2i:
	var all_x0 := true
	var all_x1 := true
	var all_y0 := true
	var all_y1 := true
	for c: Vector2i in strip:
		all_x0 = all_x0 and c.x == 0
		all_x1 = all_x1 and c.x == size.x - 1
		all_y0 = all_y0 and c.y == 0
		all_y1 = all_y1 and c.y == size.y - 1
	if all_x1:
		return Vector2i(1, 0)
	if all_x0:
		return Vector2i(-1, 0)
	if all_y1:
		return Vector2i(0, 1)
	if all_y0:
		return Vector2i(0, -1)
	push_warning("room_link: exit strip %s is not on one border of %s" % [str(strip), str(size)])
	return Vector2i(1, 0)

## The middle cell of a strip (sorted by x then y): the lower of the two middles on an even strip.
static func middle(strip: Array) -> Vector2i:
	var s := _sorted(strip)
	return s[(s.size() - 1) / 2]

## Path cells beyond a strip, `length` steps out, in walk order: 1 wide, or the middle pair of a strip 2+ wide.
static func corridor_cells(strip: Array, dir: Vector2i, length: int) -> Array[Vector2i]:
	var s := _sorted(strip)
	var lanes: Array[Vector2i] = [s[(s.size() - 1) / 2]]
	if s.size() >= 2:
		lanes.append(s[(s.size() - 1) / 2 + 1])
	var out: Array[Vector2i] = []
	for step in range(1, length + 1):
		for lane in lanes:
			out.append(lane + dir * step)
	return out

## Offset to add to the next room's cells so its entrance strip's middle cell sits one step past the path's end.
static func room_offset(path_end: Vector2i, dir: Vector2i, entrance: Array) -> Vector2i:
	return path_end + dir - middle(entrance)

## Cell shift that brings the arrived room back to the origin.
static func recentre_shift(offset: Vector2i) -> Vector2i:
	return -offset
