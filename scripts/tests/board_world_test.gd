extends SceneTree
## B2 / B3 (overworld-board-design-v5.md 19): the dice board on the real overworld pipeline, same order as run_map_view._place_sites
## (terrain sized by the layered map of the seed -> sites by uv anchor -> flatten -> castle -> wall -> layout of the sites -> A* paths ->
## pathvox -> bridges -> stamp), then road segments -> board spaces (board_spaces.gd).
## Run: godot --headless -s res://scripts/tests/board_world_test.gd        (seed 1; SEEDS=1,2,3 for more)
## FAIL: a node with no site, an edge with no road / no segment points, a space rule broken (fixed points / passages BLANK, adjacent AMBUSH,
## TRAP next to a room). Reported: land size, site crossings, trunk / spur space counts vs TRUNK_SPACES_* / SPUR_SPACES_*, space types.
const BoardGen = preload("res://scripts/board/board_generator.gd")
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const BoardSpaces = preload("res://scripts/board/board_spaces.gd")
const LayoutScript = preload("res://scripts/world/overworld_layout.gd")
const TerrainScript = preload("res://scripts/world/overworld_terrain.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlattenScript = preload("res://scripts/world/overworld_flatten.gd")
const CastleScript = preload("res://scripts/world/overworld_castle.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const WallScript = preload("res://scripts/world/overworld_castle_wall.gd")
const DecorScript = preload("res://scripts/world/overworld_decor.gd")
const Segs = preload("res://scripts/world/overworld_road_segments.gd")
const DebugConfig = preload("res://data/world/overworld_debug_config.gd")
const T = preload("res://data/run/board_tuning.gd")

var fails := 0


func _initialize() -> void:
	var seeds: Array[int] = [1]
	if OS.get_environment("SEEDS") != "":
		seeds.clear()
		for s in OS.get_environment("SEEDS").split(","):
			seeds.append(int(s))
	for s in seeds:
		_run_seed(s)
	print("board world test: %d seeds, FAILS %d" % [seeds.size(), fails])
	quit(1 if fails > 0 else 0)


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func _run_seed(sd: int) -> void:
	var t0 := Time.get_ticks_msec()
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var g: BoardGraph = BoardGen.generate(rng)
	var layout = LayoutScript.build(g, sd)
	var t = TerrainScript.build(layout, sd)
	print("seed %d: %d rooms, terrain %d x %d cells" % [sd, g.nodes.size(), t.nx, t.nz])
	var ledges := OverworldVoxelTerrain.ledge_cells(t)
	var tnx: int = t.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * tnx + ix] == 1
	var defer: Array = CastleScript.castle_elite_ids(g)
	var sites = SitesScript.build(t, g, sd, ledge_fn, defer)
	for f in sites.failed:
		_fail("seed %d: node %d (%s) no site: %s" % [sd, f["id"], f["type"], f["why"]])
	print("  sites %.0f ms, %d crossings left, %d re-picks" % [sites.build_ms, sites.crossings.size(), sites.repicks.size()])
	FlattenScript.apply(t, sites, sd)
	var castle = CastleScript.shape(t, sites, sd, -1.0, CastleScript.plan_elites(g, sites))
	if not castle.ok:
		print("  castle: %s (fortress kept)" % castle.why)
		castle = null
	else:
		castle.place_sites(sites)
	var late: Array = sites.deferred.keys()
	if not late.is_empty():
		sites.pick_late(late)
		CastleScript.level_late_sites(t, sites, late)
	if sites.sites.size() != g.nodes.size() + 1:
		_fail("seed %d: %d of %d nodes placed" % [sd, sites.sites.size(), g.nodes.size() + 1])
		(t as Node).free()
		return
	if castle != null and DebugConfig.CASTLE_OUTER_WALL:
		castle.wall = WallScript.plan(castle, sites)
		if castle.wall.ok:
			castle.wall.write_meta(t)
	if OS.get_environment("SPURS") != "":
		for sp in 3:
			var line := PackedStringArray()
			for id: int in [g.spur_forks[sp]] + (g.spur_rooms[sp] as Array):
				var st = sites.sites[id]
				line.append("%d uv(%.2f,%.2f) c(%d,%d)%s" % [id, g.nodes[id].uv.x, g.nodes[id].uv.y, st.centre.x, st.centre.y, st.relax])
			print("  spur %d: %s" % [sp, " | ".join(line)])
	var rooms := {}
	for id in sites.sites:
		rooms[id] = (sites.sites[id] as Object).rect
	var placed = LayoutScript.build_from_rooms(g, rooms)
	# The old corridor router gives up on some board edges; the A* paths route them (run_map_view keeps the layout). Reported only.
	if not placed.failed.is_empty():
		print("  %d old-router corridor(s) failed, left to A*: %s" % [placed.failed.size(), str(placed.failed)])
	var routed = PathsScript.route(t, g, placed, sd)
	routed.apply_to(placed)
	print("  paths %.0f ms, %d roads" % [routed.build_ms, routed.roads.size()])
	var vox = PathVoxScript.build(t, routed, placed)
	var _bplan = BridgesScript.build(t, routed, vox)
	var _stamp = StampScript.build(t, sites, routed, vox, sd, {}, castle)
	var by_key := {}
	for road in routed.roads:
		by_key[Vector2i(int(road["from_id"]), int(road["to_id"]))] = road
	var ground := DecorScript.height_fn_from_terrain(t)
	var y_of := func(key: Vector2i, i: int) -> float: return Segs.surface_y(vox, key, i, by_key[key]["cells"], ground)
	var segs = Segs.build(routed.roads, rooms, y_of, Segs.castle_forced(castle, t.x0, t.z0))
	for line in BoardSpaces.build(g, segs, sd, func(id: int) -> Vector3: return Vector3((rooms[id] as Rect2i).get_center().x, 0.0, (rooms[id] as Rect2i).get_center().y), func(key: Vector2i, c: Vector2i) -> float: return y_of.call(key, maxi((by_key[key]["cells"] as Array).find(c), 0))):
		_fail("seed %d: %s" % [sd, line])
	# Space rules (4.1).
	var counts := PackedInt32Array()
	counts.resize(T.SPACE_NAMES.size())
	for s in g.spaces:
		if g.is_room_space(s.id):
			continue
		counts[s.type] += 1
		if s.type != BoardGraph.SpaceType.BLANK and (s.fixed or not g.edges[s.edge].is_road()):
			_fail("seed %d: fixed / passage space %d typed %s" % [sd, s.id, T.SPACE_NAMES[s.type]])
		for nb in g.neighbours(s.id):
			if s.type == BoardGraph.SpaceType.AMBUSH and not g.is_room_space(nb) and g.spaces[nb].type == BoardGraph.SpaceType.AMBUSH:
				_fail("seed %d: adjacent AMBUSH %d / %d" % [sd, s.id, nb])
			if s.type == BoardGraph.SpaceType.TRAP and g.is_room_space(nb):
				_fail("seed %d: TRAP %d next to a room" % [sd, s.id])
	# Unplanned junctions: a road space shared by two edges with no room in common (roads crossing) joins routes the board never linked.
	var edges_of := {}
	for e in g.edges:
		for sid in e.spaces:
			if not edges_of.has(sid):
				edges_of[sid] = []
			(edges_of[sid] as Array).append(e)
	var crossings := 0
	for sid in edges_of:
		var list: Array = edges_of[sid]
		for i in list.size():
			for j in range(i + 1, list.size()):
				var x: BoardGraph.BoardEdge = list[i]
				var y: BoardGraph.BoardEdge = list[j]
				if x.a != y.a and x.a != y.b and x.b != y.a and x.b != y.b:
					crossings += 1
					print("  crossing at space %d: edges %d-%d and %d-%d" % [sid, x.a, x.b, y.a, y.b])
	if crossings > 0:
		_fail("seed %d: %d road crossings (unplanned junctions)" % [sd, crossings])
	var short := PackedInt32Array()
	for key: Vector2i in segs.edge_cells:
		if key.x >= 0 and g.nodes[key.x].area_kind == &"castle" or key.y >= 0 and g.nodes[key.y].area_kind == &"castle":
			continue
		short.append((segs.edge_cells[key] as Array).size() * 100000 + (key.x + 1) * 300 + key.y + 1)
	short.sort()
	var sl := PackedStringArray()
	for v in short.slice(0, 6):
		var k := v % 100000
		var a := k / 300 - 1
		var b := k % 300 - 1
		sl.append("%d (%d %s -> %d %s)" % [v / 100000, a, "hub" if a < 0 else String(g.nodes[a].area_kind), b, String(g.nodes[b].area_kind)])
	print("  shortest roads (cells between doors): %s" % ", ".join(sl))
	var ll := PackedStringArray()
	for v in short.slice(maxi(short.size() - 4, 0)):
		var k := v % 100000
		var ra: Rect2i = rooms[k / 300 - 1]
		var rb: Rect2i = rooms[k % 300 - 1]
		var dd := ra.get_center() - rb.get_center()
		ll.append("%d (%d %s -> %d %s, straight %d)" % [v / 100000, k / 300 - 1, String(g.nodes[k / 300 - 1].area_kind) if k / 300 - 1 >= 0 else "hub",
				k % 300 - 1, String(g.nodes[k % 300 - 1].area_kind), absi(dd.x) + absi(dd.y)])
	print("  longest roads: %s" % ", ".join(ll))
	# Room density west to east: rooms per fifth of the land width (site centres).
	var fifths := PackedInt32Array([0, 0, 0, 0, 0])
	var x_lo := INF
	var x_hi := -INF
	for id in sites.sites:
		x_lo = minf(x_lo, (sites.sites[id] as Object).centre.x)
		x_hi = maxf(x_hi, (sites.sites[id] as Object).centre.x)
	for id in sites.sites:
		var f := clampi(int(((sites.sites[id] as Object).centre.x - x_lo) / maxf(x_hi - x_lo, 1.0) * 5.0), 0, 4)
		fifths[f] += 1
	print("  rooms per fifth, west to east: %s" % str(fifths))
	var kinds := {}
	for s in g.spaces:
		if s.point >= 0:
			var kn: String = Segs.KIND_NAMES[segs.point_kind[s.point]]
			kinds[kn] = int(kinds.get(kn, 0)) + 1
	print("  road spaces by point kind: %s" % str(kinds))
	if OS.get_environment("SPURS") != "":
		for sp in 3:
			var chain: Array = [g.spur_forks[sp]] + (g.spur_rooms[sp] as Array)
			var line := PackedStringArray()
			for k in range(chain.size() - 1):
				var e: BoardGraph.BoardEdge = g.edge_between(chain[k], chain[k + 1])
				var key := Vector2i(mini(e.a, e.b), maxi(e.a, e.b))
				var cells: int = (by_key[key]["cells"] as Array).size() if by_key.has(key) else -1
				var kn := PackedStringArray()
				if segs.edge_points.has(key):
					for pid in (segs.edge_points[key] as PackedInt32Array):
						kn.append(Segs.KIND_NAMES[segs.point_kind[pid]].substr(0, 2))
				var sk := PackedStringArray()
				for sid in e.spaces:
					sk.append("%d:%d" % [sid, g.spaces[sid].point])
				line.append("e%d k%d %d cells %d sp [%s] {%s}" % [e.id, e.kind, cells, e.spaces.size(), "".join(kn), ",".join(sk)])
			print("  spur %d roads: %s" % [sp, " | ".join(line)])
	var typed := PackedStringArray()
	for k in counts.size():
		typed.append("%s %d" % [T.SPACE_NAMES[k], counts[k]])
	# Pacing (3.7): shortest HUB -> CASTLE_GATE over free roads, each spur fork -> MINIBOSS.
	var free := func(e) -> bool: return e.kind == BoardGraph.EdgeKind.ROAD and e.lock_id < 0
	var trunk := BoardSpaces.space_distance(g, BoardGraph.HUB_ID, g.castle_gate_id, free)
	var spurs := PackedStringArray()
	for s in 3:
		var rooms_s: Array = g.spur_rooms[s]
		spurs.append(str(BoardSpaces.space_distance(g, g.spur_forks[s], rooms_s[rooms_s.size() - 1], free)))
	print("  %d spaces (%s); trunk %d (want %d-%d), spurs %s (want %d-%d); %.1f s" % [g.space_count(), ", ".join(typed), trunk,
			T.TRUNK_SPACES_MIN, T.TRUNK_SPACES_MAX, " / ".join(spurs), T.SPUR_SPACES_MIN, T.SPUR_SPACES_MAX, (Time.get_ticks_msec() - t0) / 1000.0])
	if trunk < 0:
		_fail("seed %d: no space path HUB -> CASTLE_GATE" % sd)
	_after_spaces(g, sd)
	(t as Node).free()


## Hook for tools built on this pipeline (board_sim_test.gd): the board with its spaces is ready.
func _after_spaces(_g: BoardGraph, _sd: int) -> void:
	pass
