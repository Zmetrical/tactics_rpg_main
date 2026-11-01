extends SceneTree
## E0 audit probe (docs/exploration_mode.md section 18): runs the board world pipeline headless (same order as
## board_world_test.gd, no checks) and reports what the exploration locations would look like: exit direction collisions,
## exits per room side, regions under the spaces, stair / bridge modifiers, stage timings. Reports only, never FAILs.
## Run: godot --headless -s res://scripts/tools/explore_e0_probe.gd        (seed 1; SEEDS=1,2,3 for more)
const BoardGen = preload("res://scripts/run/board/board_generator.gd")
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const BoardSpaces = preload("res://scripts/run/board/board_spaces.gd")
const LayoutScript = preload("res://scripts/run/overworld_layout.gd")
const TerrainScript = preload("res://scripts/run/overworld_terrain.gd")
const SitesScript = preload("res://scripts/run/overworld_sites.gd")
const FlattenScript = preload("res://scripts/run/overworld_flatten.gd")
const CastleScript = preload("res://scripts/run/overworld_castle.gd")
const PathsScript = preload("res://scripts/run/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/run/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/run/overworld_bridges.gd")
const StampScript = preload("res://scripts/run/overworld_stamp.gd")
const WallScript = preload("res://scripts/run/overworld_castle_wall.gd")
const DecorScript = preload("res://scripts/run/overworld_decor.gd")
const Segs = preload("res://scripts/run/overworld_road_segments.gd")
const Style = preload("res://scripts/run/overworld_style.gd")
const DebugConfig = preload("res://data/run/overworld_debug_config.gd")

const DIRS := ["N", "E", "S", "W"]
const MOD_RADIUS := 2   # road cells around a space checked for stair / bridge


func _initialize() -> void:
	var seeds: Array[int] = [1]
	if OS.get_environment("SEEDS") != "":
		seeds.clear()
		for s in OS.get_environment("SEEDS").split(","):
			seeds.append(int(s))
	for s in seeds:
		_run_seed(s)
	quit(0)


## Compass side of the vector a -> b (N = -Z, E = +X, S = +Z, W = -X).
static func _dir(a: Vector3, b: Vector3) -> int:
	var d := Vector2(b.x - a.x, b.z - a.z)
	if absf(d.x) >= absf(d.y):
		return 1 if d.x >= 0.0 else 3
	return 2 if d.y >= 0.0 else 0


func _run_seed(sd: int) -> void:
	var times := {}
	var t0 := Time.get_ticks_msec()
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var g: BoardGraph = BoardGen.generate(rng)
	var layout = LayoutScript.build(g, sd)
	var t = TerrainScript.build(layout, sd)
	times["graph+terrain"] = Time.get_ticks_msec() - t0
	var t1 := Time.get_ticks_msec()
	var ledges := OverworldVoxelTerrain.ledge_cells(t)
	var tnx: int = t.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * tnx + ix] == 1
	var sites = SitesScript.build(t, g, sd, ledge_fn, CastleScript.castle_elite_ids(g))
	FlattenScript.apply(t, sites, sd)
	var castle = CastleScript.shape(t, sites, sd, -1.0, CastleScript.plan_elites(g, sites))
	if not castle.ok:
		castle = null
	else:
		castle.place_sites(sites)
	var late: Array = sites.deferred.keys()
	if not late.is_empty():
		sites.pick_late(late)
		CastleScript.level_late_sites(t, sites, late)
	if castle != null and DebugConfig.CASTLE_OUTER_WALL:
		castle.wall = WallScript.plan(castle, sites)
		if castle.wall.ok:
			castle.wall.write_meta(t)
	times["sites+castle"] = Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	var rooms := {}
	for id in sites.sites:
		rooms[id] = (sites.sites[id] as Object).rect
	var placed = LayoutScript.build_from_rooms(g, rooms)
	var routed = PathsScript.route(t, g, placed, sd)
	routed.apply_to(placed)
	times["paths"] = Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	var vox = PathVoxScript.build(t, routed, placed)
	var _bplan = BridgesScript.build(t, routed, vox)
	var _stamp = StampScript.build(t, sites, routed, vox, sd, {}, castle)
	times["pathvox+bridges+stamp"] = Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	var by_key := {}
	var cell_kind := {}   # world cell -> highest road kind on it (flat < stair < bridge)
	for road in routed.roads:
		by_key[Vector2i(int(road["from_id"]), int(road["to_id"]))] = road
		var cells: Array = road["cells"]
		var kinds: PackedByteArray = road["kinds"]
		for i in cells.size():
			var k := int(kinds[i]) if i < kinds.size() else 0
			cell_kind[cells[i]] = maxi(int(cell_kind.get(cells[i], 0)), k)
	var ground := DecorScript.height_fn_from_terrain(t)
	var y_of := func(key: Vector2i, i: int) -> float: return Segs.surface_y(vox, key, i, by_key[key]["cells"], ground)
	var segs = Segs.build(routed.roads, rooms, y_of, Segs.castle_forced(castle, t.x0, t.z0))
	BoardSpaces.build(g, segs, sd, func(id: int) -> Vector3: return Vector3((rooms[id] as Rect2i).get_center().x, 0.0, (rooms[id] as Rect2i).get_center().y), func(key: Vector2i, c: Vector2i) -> float: return y_of.call(key, maxi((by_key[key]["cells"] as Array).find(c), 0)))
	times["segments+spaces"] = Time.get_ticks_msec() - t1

	# Locations.
	var n_path := 0
	var n_room := 0
	var path_collide := 0       # path spaces with 2+ links snapping to one side
	var path_over4 := 0         # path spaces with more than 4 links
	var path_shapes := {}       # exit count -> spaces
	var room_side_over2 := 0    # rooms with 3+ links on one side
	var room_over8 := 0
	var room_max := 0
	var regions := {}           # region key -> spaces
	var mods := {"stair": 0, "bridge": 0}
	var zero_len := 0           # links whose two spaces share a position (no direction)
	for s: BoardGraph.BoardSpace in g.spaces:
		if s.dropped:
			continue
		var nbs: Array[int] = g.neighbours(s.id)
		var per_side := [0, 0, 0, 0]
		for nb in nbs:
			var p: Vector3 = g.spaces[nb].pos
			if Vector2(p.x, p.z).distance_to(Vector2(s.pos.x, s.pos.z)) < 0.01:
				zero_len += 1
			per_side[_dir(s.pos, p)] += 1
		var cell := Vector2i(roundi(s.pos.x), roundi(s.pos.z))
		var rk := 255
		var ix: int = cell.x - t.x0
		var iz: int = cell.y - t.z0
		if ix >= 0 and iz >= 0 and ix < t.nx and iz < t.nz and t.region_kinds.size() == t.nx * t.nz:
			rk = t.region_kinds[iz * t.nx + ix]
		var rname: String = Style.REGION_KEY_NAMES[rk] if rk < Style.REGION_KEY_NAMES.size() else "NONE"
		regions[rname] = int(regions.get(rname, 0)) + 1
		if g.is_room_space(s.id):
			n_room += 1
			room_max = maxi(room_max, nbs.size())
			if nbs.size() > 8:
				room_over8 += 1
			if per_side.max() > 2:
				room_side_over2 += 1
			continue
		n_path += 1
		path_shapes[nbs.size()] = int(path_shapes.get(nbs.size(), 0)) + 1
		if nbs.size() > 4:
			path_over4 += 1
		if per_side.max() > 1:
			path_collide += 1
		var best := 0
		for dz in range(-MOD_RADIUS, MOD_RADIUS + 1):
			for dx in range(-MOD_RADIUS, MOD_RADIUS + 1):
				best = maxi(best, int(cell_kind.get(cell + Vector2i(dx, dz), 0)))
		if best == PathsScript.KIND_STAIR or best == PathsScript.KIND_LONG:
			mods["stair"] += 1
		elif best == PathsScript.KIND_BRIDGE:
			mods["bridge"] += 1

	print("[E0] seed %d: %d rooms, %d path spaces, terrain %d x %d" % [sd, n_room, n_path, t.nx, t.nz])
	print("[E0]   timings ms: %s, total %d" % [str(times), Time.get_ticks_msec() - t0])
	print("[E0]   path exits (count -> spaces): %s; >4 exits %d; side collisions %d (%.0f%%)" % [str(path_shapes), path_over4, path_collide, 100.0 * path_collide / maxf(n_path, 1)])
	print("[E0]   rooms: max exits %d, >8 exits %d, a side with 3+ exits %d" % [room_max, room_over8, room_side_over2])
	print("[E0]   zero-length links %d" % zero_len)
	print("[E0]   regions (spaces): %s" % str(regions))
	print("[E0]   modifiers (path spaces within %d cells): %s" % [MOD_RADIUS, str(mods)])
	(t as Node).free()
