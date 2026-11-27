extends RefCounted
## What a location's open exits decide, for the exploration view and the scene preview alike: a room is authored with a lane at every possible
## exit, so only the road to exits really in use is painted, the rest grows over, and exit strips no link uses are closed by the region's frame.
const Grid = preload("res://scripts/battle/grid.gd")
const Stage3D = preload("res://scripts/battle/stage_3d.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const DIRS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]


## The road cells this location really uses: rooms are authored with a lane to every possible exit, most closed here. The shortest way
## from the plaza to each open exit, one tile wider where the road allows. Path squares use their whole road.
static func used_road(scene, is_room: bool) -> Array[Vector2i]:
	if scene.streets:
		return _without_closed(scene.road, scene.closed)
	var all := {}
	for c: Vector2i in scene.road:
		all[c] = true
	if not is_room or all.is_empty():
		return scene.road
	var centre := Vector2i(scene.map.width / 2, scene.map.height / 2)
	var start: Vector2i = scene.road[0]
	for c: Vector2i in scene.road:
		if Grid.distance(c, centre) < Grid.distance(start, centre):
			start = c
	var prev := {start: start}
	var q: Array[Vector2i] = [start]
	var head := 0
	while head < q.size():
		var c := q[head]
		head += 1
		for d in DIRS:
			if all.has(c + d) and not prev.has(c + d):
				prev[c + d] = c
				q.append(c + d)
	var used := {}
	for to in scene.exits:
		for s: Vector2i in scene.exits[to]:
			used[s] = true
		var strip: Array = scene.exits[to]
		var c: Vector2i = strip[strip.size() / 2]
		if not prev.has(c):   # cut off from the middle (a bridge between): its whole stretch of road is in use
			var part: Array[Vector2i] = [c]
			var i := 0
			while i < part.size():
				for d in DIRS:
					var n: Vector2i = part[i] + d
					if all.has(n) and not used.has(n):
						used[n] = true
						part.append(n)
				i += 1
		while prev.has(c) and prev[c] != c:
			used[c] = true
			c = prev[c]
		used[c] = true
	var out: Array[Vector2i] = []
	var wide := {}
	for c: Vector2i in used:
		wide[c] = true
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if all.has(c + d):
				wide[c + d] = true
	for c: Vector2i in wide:
		out.append(c)
	return out

## A village's streets, less the lanes that only led to a blocked exit: each is taken back from the strip to its first
## junction. shortcut: works for lanes one tile wide (the village rule); a wider lane to a blocked exit would stay.
static func _without_closed(road: Array, closed: Array) -> Array[Vector2i]:
	var left := {}
	for c: Vector2i in road:
		left[c] = true
	var todo: Array[Vector2i] = []
	for strip: Array in closed:
		for c: Vector2i in strip:
			todo.append(c)
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if not left.erase(c):
			continue
		for d in DIRS:
			if left.has(c + d) and DIRS.filter(func(e: Vector2i) -> bool: return left.has(c + d + e)).size() <= 1:
				todo.append(c + d)
	var out: Array[Vector2i] = []
	out.assign(left.keys())
	return out

const CLOSED_SPACING := 3


## Strips no link uses are closed with the region's tall frame props, so the rim reads unbroken. Returns the next free prop id.
static func close_exits(stage: Stage3D, grid, scene, region: StringName, next_id: int) -> int:
	var fams: Array = Regions.CLOSED.get(region, Regions.CLOSED[&"RIVER_VALLEY"])
	for strip: Array in scene.closed:
		var cells: Array[Vector2i] = []
		for c: Vector2i in strip:
			if grid.has_tile(c):
				cells.append(c)
		if cells.is_empty():
			continue
		var across: bool = cells.size() > 1 and cells[0].x == cells[1].x
		var spots: Array[Vector2i] = cells.duplicate()
		if region == &"CASTLE":
			spots = [cells[cells.size() / 2]]
		for i in spots.size():
			if i % CLOSED_SPACING != CLOSED_SPACING / 2 and spots.size() >= CLOSED_SPACING:
				continue   # the whole strip stays blocked below; a tree on every tile would pile the crowns into one mass
			var c: Vector2i = spots[i]
			var n := (load("res://scenes/explore/props/syn_%s.tscn" % fams[absi(hash([c.x, c.y])) % fams.size()]) as PackedScene).instantiate() as Node3D
			n.position = Stage3D.cell_to_world(c, grid.height_at(c))
			n.rotation.y = PI / 2.0 if across else float(absi(hash([c.y, c.x])) % 4) * PI / 2.0
			stage.active_room.dressing_root.add_child(n)
		grid.add_prop(next_id, cells, true, true, false)
		next_id += 1
	return next_id


## Unused lanes are not roads here: grass and flowers grow over them (nothing that blocks, the Grid is untouched).
static func grow_over_lanes(stage: Stage3D, grid, scene, region: StringName, used_cells: Array[Vector2i], open_cells: Dictionary, seed_value: int) -> void:
	var used := {}
	for c in used_cells:
		used[c] = true
	var props: Array = Regions.LOOK.get(region, Regions.LOOK[&"RIVER_VALLEY"])["lane_cover"]
	for c: Vector2i in scene.road:
		if used.has(c) or open_cells.has(c) or not grid.is_walkable(c):
			continue
		var h := absi(hash([seed_value, c.x, c.y]))
		if h % 100 >= 45:
			continue
		var n := (load("res://scenes/explore/props/syn_%s.tscn" % props[h % props.size()]) as PackedScene).instantiate() as Node3D
		# off the tile's centre, or an overgrown lane reads as one plant planted per tile
		var off := Vector3(float(h / 7 % 61) - 30.0, 0.0, float(h / 431 % 61) - 30.0) / 100.0
		n.position = Stage3D.cell_to_world(c, grid.height_at(c)) + off
		n.rotation.y = float(h % 4) * PI / 2.0
		stage.active_room.dressing_root.add_child(n)
