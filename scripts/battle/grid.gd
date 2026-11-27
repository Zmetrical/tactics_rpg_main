extends RefCounted

const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## Two floors: a deck over the ground tile (x, z) is the cell (x + UPPER_X, z), so `cell + direction` stays on its floor.
## base() gives the tile on the map; anything comparing or drawing cells of both floors goes through it.
const UPPER_X := 1000
const HEADROOM := 3      # levels a deck needs over the ground under it for that ground to be walked
const LADDER_EXTRA := 1  # movement a ladder step costs on top

var heights: Dictionary = {}  # Vector2i -> int
var walls: Dictionary = {}    # Vector2i -> true
var ladders: Dictionary = {}  # Vector2i -> Array of the cells a ladder reaches from it
var bare: Dictionary = {}     # cells whose block is not drawn: a structure's model stands there
var surface: Dictionary = {}  # cell -> "grass" / "dry" / "stone" where it differs from the region's ground (ground paint)
## Prop layers (see grid_prop.gd). Each maps cell -> prop id, so one prop can be removed later.
var blocked: Dictionary = {}       # nobody can stand on or walk through it
var solid: Dictionary = {}         # stops projectiles (line of effect)
var untargetable: Dictionary = {}  # cannot be aimed at

func set_tile(cell: Vector2i, height: int, wall: bool = false) -> void:
	heights[cell] = height
	if wall:
		walls[cell] = true

func has_tile(cell: Vector2i) -> bool:
	return heights.has(cell)

func height_at(cell: Vector2i) -> int:
	return int(heights.get(cell, 0))

static func is_upper(cell: Vector2i) -> bool:
	return cell.x >= UPPER_X / 2   # half way: a deck cell's neighbour off the map's left edge is still upper

static func base(cell: Vector2i) -> Vector2i:
	return Vector2i(cell.x - UPPER_X, cell.y) if is_upper(cell) else cell

static func upper(cell: Vector2i) -> Vector2i:
	return cell if is_upper(cell) else Vector2i(cell.x + UPPER_X, cell.y)

## A deck over the ground tile `cell`.
func set_deck(cell: Vector2i, height: int) -> void:
	heights[upper(cell)] = height

func add_ladder(a: Vector2i, b: Vector2i) -> void:
	for pair: Array in [[a, b], [b, a]]:
		if not ladders.has(pair[0]):
			ladders[pair[0]] = []
		(ladders[pair[0]] as Array).append(pair[1])

func is_walkable(cell: Vector2i) -> bool:
	if not heights.has(cell) or walls.has(cell) or blocked.has(cell):
		return false
	var over := upper(cell)
	return over == cell or not heights.has(over) or int(heights[over]) - int(heights[cell]) >= HEADROOM

## Where one step from `cell` can go for `jump`: either floor of each neighbouring tile within the height, then ladders.
## Entries are [cell, extra movement].
func steps_from(cell: Vector2i, jump: int) -> Array:
	var out: Array = []
	for dir: Vector2i in DIRS:
		var ground := base(cell) + dir
		for nxt: Vector2i in [ground, upper(ground)]:
			if is_walkable(nxt) and absi(height_at(nxt) - height_at(cell)) <= jump:
				out.append([nxt, 0])
	for nxt: Vector2i in ladders.get(cell, []):
		if is_walkable(nxt):
			out.append([nxt, LADDER_EXTRA])
	return out

## Open for projectiles: bolts, arcs and drawn paths travel through these (spell_geometry.is_open).
func is_open(cell: Vector2i) -> bool:
	return heights.has(cell) and not walls.has(cell) and not solid.has(cell)

## A tile the range / area highlights should paint. Props that block walking still count.
func is_aim_tile(cell: Vector2i) -> bool:
	return heights.has(cell) and not walls.has(cell) and not untargetable.has(cell)

## May a tile / charged / area spell be centred here? (Walls stay aimable, as before.)
func can_aim_at(cell: Vector2i) -> bool:
	return heights.has(cell) and not untargetable.has(cell)

func add_prop(id: int, cells: Array, blocks_move: bool, blocks_shots: bool, targetable: bool) -> void:
	for c: Vector2i in cells:
		if blocks_move:
			blocked[c] = id
		if blocks_shots:
			solid[c] = id
		if not targetable:
			untargetable[c] = id

func remove_prop(id: int) -> void:
	for layer: Dictionary in [blocked, solid, untargetable]:
		for c: Vector2i in layer.keys():
			if layer[c] == id:
				layer.erase(c)

## Where a shove from `from` along `dir` ends: the same floor of the next tile, else the other floor when it is no higher
## (off a deck's edge), else `from` (nothing to go to).
func landing(from: Vector2i, dir: Vector2i) -> Vector2i:
	var same := from + dir
	if has_tile(same):
		return same
	var other := base(same) if is_upper(same) else upper(same)
	return other if has_tile(other) and height_at(other) <= height_at(from) else from

## `a` minus `b` as tiles on the map, whatever floor either is on: use this, never `a - b`, between two cells.
static func offset(a: Vector2i, b: Vector2i) -> Vector2i:
	return base(a) - base(b)

static func distance(a: Vector2i, b: Vector2i) -> int:
	var d := base(a) - base(b)
	var flat := absi(d.x) + absi(d.y)
	return 1 if flat == 0 and a != b else flat   # one over the other is a tile apart, not on top of itself

## Every tile costs 1, plus `costs` (cell -> extra, slow surfaces). A step needs |height diff| <= jump.
## `blocked` holds cells occupied by units. Returns {"dist": cell->cost, "prev": cell->cell}.
func reach(start: Vector2i, move_pool: int, jump: int, blocked: Dictionary, costs: Dictionary = {}) -> Dictionary:
	var dist: Dictionary = {start: 0}
	var prev: Dictionary = {}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var cur: Vector2i = queue[head]
		head += 1
		var d: int = dist[cur]
		if d >= move_pool:
			continue
		for step: Array in steps_from(cur, jump):
			var nxt: Vector2i = step[0]
			if blocked.has(nxt):
				continue
			var cost: int = d + 1 + int(step[1]) + int(costs.get(nxt, 0))
			if cost > move_pool or (dist.has(nxt) and int(dist[nxt]) <= cost):
				continue
			dist[nxt] = cost
			prev[nxt] = cur
			queue.append(nxt)
	return {"dist": dist, "prev": prev}

func path_to(prev: Dictionary, start: Vector2i, goal: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var cur: Vector2i = goal
	while cur != start:
		path.push_front(cur)
		cur = prev[cur]
	return path
