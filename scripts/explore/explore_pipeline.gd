extends RefCounted
## The overworld data pipeline without the view (docs/explore_e0_audit.md 1), for the exploration world: board graph -> layout ->
## terrain -> sites -> flatten -> castle (+ wall) -> layout of the sites -> A* paths -> pathvox -> bridges -> stamp -> road segments
## -> board spaces. Same order as scripts/tools/board_world_test.gd (and run_map_view._place_sites). No voxel meshing, no nodes kept
## except the terrain node (the caller frees it). ~25 s per seed (paths dominate): build once per run, cache the ExploreWorld.
## Returns {ok, why, graph, terrain, castle, roads (by node pair key Vector2i(from, to)), segs, ms (stage -> ms)}.
const BoardGen = preload("res://scripts/run/board/board_generator.gd")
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
const DebugConfig = preload("res://data/run/overworld_debug_config.gd")


static func run(seed: int) -> Dictionary:
	var ms := {}
	var t0 := Time.get_ticks_msec()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var g = BoardGen.generate(rng)
	var layout = LayoutScript.build(g, seed)
	var t = TerrainScript.build(layout, seed)
	ms["terrain"] = Time.get_ticks_msec() - t0
	var t1 := Time.get_ticks_msec()
	var ledges := OverworldVoxelTerrain.ledge_cells(t)
	var tnx: int = t.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * tnx + ix] == 1
	var sites = SitesScript.build(t, g, seed, ledge_fn, CastleScript.castle_elite_ids(g))
	FlattenScript.apply(t, sites, seed)
	var castle = CastleScript.shape(t, sites, seed, -1.0, CastleScript.plan_elites(g, sites))
	if not castle.ok:
		castle = null
	else:
		castle.place_sites(sites)
	var late: Array = sites.deferred.keys()
	if not late.is_empty():
		sites.pick_late(late)
		CastleScript.level_late_sites(t, sites, late)
	if sites.sites.size() != g.nodes.size() + 1:
		return {"ok": false, "why": "%d of %d nodes placed" % [sites.sites.size(), g.nodes.size() + 1], "terrain": t}
	if castle != null and DebugConfig.CASTLE_OUTER_WALL:
		castle.wall = WallScript.plan(castle, sites)
		if castle.wall.ok:
			castle.wall.write_meta(t)
	ms["sites"] = Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	var rooms := {}
	for id in sites.sites:
		rooms[id] = (sites.sites[id] as Object).rect
	var placed = LayoutScript.build_from_rooms(g, rooms)
	var routed = PathsScript.route(t, g, placed, seed)
	routed.apply_to(placed)
	ms["paths"] = Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	var vox = PathVoxScript.build(t, routed, placed)
	var _bplan = BridgesScript.build(t, routed, vox)
	var stamp = StampScript.build(t, sites, routed, vox, seed, {}, castle)
	ms["stamp"] = Time.get_ticks_msec() - t1
	t1 = Time.get_ticks_msec()
	var by_key := {}
	for road in routed.roads:
		by_key[Vector2i(int(road["from_id"]), int(road["to_id"]))] = road
	var ground := DecorScript.height_fn_from_terrain(t)
	var y_of := func(key: Vector2i, i: int) -> float: return Segs.surface_y(vox, key, i, by_key[key]["cells"], ground)
	var segs = Segs.build(routed.roads, rooms, y_of, Segs.castle_forced(castle, t.x0, t.z0))
	var room_pos := func(id: int) -> Vector3:
		if stamp != null and stamp.has_entry(id):
			return stamp.stand_point(id)
		var c: Vector2i = (rooms[id] as Rect2i).get_center()
		return Vector3(c.x, 0.0, c.y)
	var cell_y := func(key: Vector2i, c: Vector2i) -> float: return y_of.call(key, maxi((by_key[key]["cells"] as Array).find(c), 0))
	var problems: Array[String] = BoardSpaces.build(g, segs, seed, room_pos, cell_y)
	ms["spaces"] = Time.get_ticks_msec() - t1
	ms["total"] = Time.get_ticks_msec() - t0
	return {"ok": true, "why": "; ".join(problems), "graph": g, "terrain": t, "castle": castle, "roads": by_key, "segs": segs,
			"gates": Segs.castle_forced(castle, t.x0, t.z0), "ms": ms}
