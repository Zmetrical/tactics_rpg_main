extends SceneTree
## Castle on a layered mountain (prompt pack v4, section 0): headless checks on the real pipeline (sites -> flatten -> castle -> paths -> pathvox ->
## bridges -> stamp), same order as run_map_view._place_sites.
## Run: godot --headless -s res://scripts/tests/overworld_castle_test.gd        (seeds 1..5)
##      SEEDS=1,2,3 SCALES=0.7,1.0,1.6 godot --headless -s res://scripts/tests/overworld_castle_test.gd
## SCALES re-runs every seed with that SPACING_SCALE (passed to OverworldCastle.shape, the cfg is not changed).
## FAIL = hard rule (expect FAILS 0). NATURAL = section 0 validator line (castle.check()), listed per seed and counted.
const MapGenerator = preload("res://scripts/world/map_generator.gd")
const LayoutScript = preload("res://scripts/world/overworld_layout.gd")
const TerrainScript = preload("res://scripts/world/overworld_terrain.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlattenScript = preload("res://scripts/world/overworld_flatten.gd")
const CastleScript = preload("res://scripts/world/overworld_castle.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const CastleCfg = preload("res://data/world/overworld_castle_cfg.gd")
const PathCfg = preload("res://data/world/overworld_paths.gd")
const SitesCfg = preload("res://data/world/overworld_sites.gd")
const DebugConfig = preload("res://data/world/overworld_debug_config.gd")
const WallScript = preload("res://scripts/world/overworld_castle_wall.gd")
var fails := 0
var natural := 0
func _initialize() -> void:
	var seeds: Array[int] = [1, 2, 3, 4, 5]
	if OS.get_environment("SEEDS") != "":
		seeds.clear()
		for s in OS.get_environment("SEEDS").split(","):
			seeds.append(int(s))
	var scales: Array[float] = [CastleCfg.SPACING_SCALE]
	if OS.get_environment("SCALES") != "":
		scales.clear()
		for s in OS.get_environment("SCALES").split(","):
			scales.append(float(s))
	for sc in scales:
		for s in seeds:
			_run_seed(s, sc)
	# C2 / C3 "castle off": the pipeline without the castle (castle elites picked as ordinary sites) still builds and is deterministic. The
	# old castle-off = pre-castle hash contract ended with the RunMap castle layers (section 0b).
	var off_a := _build(seeds[0], false, scales[0])
	var off_b := _build(seeds[0], false, scales[0])
	var ha: String = off_a["stamp"].content_hash()
	if ha != off_b["stamp"].content_hash() or (off_a["t"].heights_vox as PackedInt32Array) != (off_b["t"].heights_vox as PackedInt32Array):
		_fail("castle off seed %d:" % seeds[0], "two builds differ")
	if not off_a["routed"].failed.is_empty():
		_fail("castle off seed %d:" % seeds[0], "edges with no road: %s" % [off_a["routed"].failed])
	print("castle off seed %d: stamp hash %s, %d roads" % [seeds[0], ha.substr(0, 12), off_a["routed"].roads.size()])
	(off_a["t"] as Node).free()
	(off_b["t"] as Node).free()
	print("castle test: %d seeds x %d scales, NATURAL %d, FAILS %d" % [seeds.size(), scales.size(), natural, fails])
	quit(1 if fails > 0 else 0)
func _fail(tag: String, msg: String) -> void:
	fails += 1
	print("FAIL %s %s" % [tag, msg])
func _build(p_seed: int, with_castle: bool, sc: float) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = p_seed
	var map = MapGenerator.generate(rng)
	var layout = LayoutScript.build(map, p_seed)
	var t = TerrainScript.build(layout, p_seed)
	var ledges := OverworldVoxelTerrain.ledge_cells(t)
	var tnx: int = t.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * tnx + ix] == 1
	# Same order as run_map_view._place_sites (section 0b: castle elites deferred, placed on the wards, the rest picked late).
	var defer: Array = CastleScript.castle_elite_ids(map) if with_castle else []
	var sites = SitesScript.build(t, map, p_seed, ledge_fn, defer)
	FlattenScript.apply(t, sites, p_seed)
	var before: PackedInt32Array = t.heights_vox.duplicate()
	var castle = null
	if with_castle:
		castle = CastleScript.shape(t, sites, p_seed, sc, CastleScript.plan_elites(map, sites))
		if not castle.ok:
			castle = null
		else:
			castle.place_sites(sites)
	var late: Array = sites.deferred.keys()
	if not late.is_empty():
		sites.pick_late(late)
		CastleScript.level_late_sites(t, sites, late)
		# Their footprints are levelled outside the castle zone on purpose: left out of the outside-the-zone check.
		for id in late:
			if sites.sites.has(id):
				var r: Rect2i = (sites.sites[id] as Object).rect
				for z in range(r.position.y, r.end.y):
					for x in range(r.position.x, r.end.x):
						before[(z - t.z0) * t.nx + (x - t.x0)] = t.heights_vox[(z - t.z0) * t.nx + (x - t.x0)]
	# C9 v4.1 outer wall, planned before the paths (WALL=0 in the environment = the toggle off).
	if castle != null and DebugConfig.CASTLE_OUTER_WALL and OS.get_environment("WALL") != "0":
		castle.wall = WallScript.plan(castle, sites)
		if castle.wall.ok:
			castle.wall.write_meta(t)
	var rooms := {}
	for id in sites.sites:
		rooms[id] = (sites.sites[id] as Object).rect
	var placed = LayoutScript.build_from_rooms(map, rooms)
	var routed = PathsScript.route(t, map, placed, p_seed)
	routed.apply_to(placed)
	var vox = PathVoxScript.build(t, routed, placed)
	var bplan = BridgesScript.build(t, routed, vox)
	var stamp = StampScript.build(t, sites, routed, vox, p_seed, {}, castle)
	return {"t": t, "before": before, "castle": castle, "routed": routed, "vox": vox, "stamp": stamp, "bplan": bplan, "map": map, "sites": sites,
			"late": late}
func late_ids(a: Dictionary) -> Array:
	return a.get("late", [])
func _run_seed(p_seed: int, sc: float) -> void:
	var tag := "seed %d scale %.1f:" % [p_seed, sc]
	var a := _build(p_seed, true, sc)
	var t = a["t"]
	var castle = a["castle"]
	if castle == null:
		print("%s no castle (fallback to the fortress prefab)" % tag)
		t.free()
		return
	var nx: int = t.nx
	var nz: int = t.nz
	var h: PackedInt32Array = t.heights_vox
	var before: PackedInt32Array = a["before"]
	# Terrain outside the zone identical.
	var outside := 0
	for i in nx * nz:
		if castle.zone[i] == 0 and h[i] != before[i]:
			outside += 1
	if outside > 0:
		_fail(tag, "%d cells outside the zone changed" % outside)
	# Layers: order, gaps, ward heights distinct, ward cells flat.
	var lr: Array[int] = castle.layer_rel
	for k in 3:
		if lr[k] - lr[k + 1] < CastleCfg.LAYER_MIN_GAP_H:
			_fail(tag, "L%d - L%d = %d < %d" % [k, k + 1, lr[k] - lr[k + 1], CastleCfg.LAYER_MIN_GAP_H])
	# Section 0b: wards of one layer share its floor; floors of different layers differ.
	var floors := {}
	for w in castle.all_wards():
		if floors.has(w.floor_y) and int(floors[w.floor_y]) != w.layer:
			_fail(tag, "wards of layers %d and %d at floor %d" % [floors[w.floor_y], w.layer, w.floor_y])
		floors[w.floor_y] = w.layer
		for c: Vector2i in w.cells:
			if h[c.y * nx + c.x] != w.floor_y:
				_fail(tag, "ward L%d cell %s height %d != floor %d" % [w.layer, c, h[c.y * nx + c.x], w.floor_y])
				break
	# Spines: every step within the stair rise, at least one spine.
	if castle.spines.is_empty():
		_fail(tag, "no stair spine")
	for s: Array in castle.spines:
		for k in range(1, s.size()):
			var d := absi(h[(s[k] as Vector2i).y * nx + (s[k] as Vector2i).x] - h[(s[k - 1] as Vector2i).y * nx + (s[k - 1] as Vector2i).x])
			if d > PathCfg.MAX_STAIR_RISE:
				_fail(tag, "spine step %s rises %d > %d" % [s[k], d, PathCfg.MAX_STAIR_RISE])
				break
	# Paths into the boss: none left on the fallback corridor.
	for road in a["routed"].roads:
		if (int(road["to_id"]) == castle.boss_id or int(road["from_id"]) == castle.boss_id) and bool(road["fallback"]):
			_fail(tag, "road %d -> %d to the boss fell back to the corridor" % [road["from_id"], road["to_id"]])
	# Stamp rules (castle voxels in range, dry land; boss entry box / floor).
	var stamp = a["stamp"]
	for line in stamp.check(t):
		_fail(tag, "stamp: " + line)
	if not stamp.has_entry(castle.boss_id) or stamp.entry(castle.boss_id).prefab != "castle":
		_fail(tag, "boss has no castle entry")
	# Section 0b: every castle elite has a site; hosted ones a castle entry on their ward floor; none on the corridor fallback.
	var map = a["map"]
	var elites: Array = CastleScript.castle_elite_ids(map)
	var hosted := 0
	for id in elites:
		if not (a["sites"].sites as Dictionary).has(id):
			_fail(tag, "castle elite %d has no site" % id)
			continue
		var w = castle.ward_of(id)
		if w == null:
			continue
		hosted += 1
		if not stamp.has_entry(id) or stamp.entry(id).prefab != "castle" or stamp.entry(id).floor_y != w.floor_y:
			_fail(tag, "castle elite %d has no castle entry on its ward floor" % id)
		var r: Rect2i = w.site
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if h[z * nx + x] != w.floor_y:
					_fail(tag, "elite %d footprint cell (%d, %d) off the ward floor" % [id, x, z])
	for road in a["routed"].roads:
		if bool(road["fallback"]) and (elites.has(int(road["to_id"])) or elites.has(int(road["from_id"]))):
			_fail(tag, "road %d -> %d to a castle elite fell back to the corridor" % [road["from_id"], road["to_id"]])
	print("%s castle elites %d, hosted %d, ward stairs %d" % [tag, elites.size(), hosted, castle.ward_stairs.size()])
	# CORE output meta per hosted node: stand point, pick rect, zone rect, a stair reaching it.
	for id in [castle.boss_id] + elites:
		var meta: Dictionary = castle.site_meta(id, stamp)
		if meta.is_empty():
			continue
		if not (meta["stand"] as Vector3).is_finite() or (meta["pick_rect"] as Rect2i).size.x <= 0 or (meta["zone_rect"] as Rect2i).size.x <= 0:
			_fail(tag, "site meta of %d incomplete: %s" % [id, meta])
		if (meta["stairs"] as Array).is_empty() and id == castle.boss_id:
			_fail(tag, "summit meta has no stair")
	if OS.get_environment("EXPLAIN") != "":
		for line in castle.explain_all():
			print("  ", line)
	# No castle voxel in a path's way: on a path column only arches, ARCH_CLEAR or more over the path floor, never over a tunnel.
	var cv: int = castle.cell_vox
	var szv := nz * cv
	var pc: PackedInt32Array = a["vox"].cols
	var on_path := 0
	var arches := 0
	for k in range(0, pc.size(), PathVoxScript.STRIDE):
		var key := pc[k] * szv + pc[k + 1]
		if key < stamp.castle_cols.size() and stamp.castle_cols[key] == 1:
			var col: Dictionary = stamp._cols.get(key, {})
			var low := 1 << 20
			for y: int in col:
				low = mini(low, y)
			if pc[k + 6] == 1 or low < pc[k + 2] + CastleCfg.ARCH_CLEAR:
				on_path += 1
			else:
				arches += 1
	if on_path > 0:
		_fail(tag, "%d castle columns in a path's way" % on_path)
	# C9 v4.1 outer wall: the "Done when" rules are FAILs (bonfires outside, own opening and own route per Layer 1 elite, no wall in the zone);
	# coverage, break share, compactness and tower heights are NATURAL lines.
	if castle.wall != null:
		print("%s %s" % [tag, castle.wall.explain()])
		for line in castle.wall_check(a["routed"]):
			if line.contains("bonfire") or line.contains("openings") or line.contains("crosses the wall") or line.contains("massif zone") or line.contains("none ("):
				_fail(tag, line)
			else:
				natural += 1
				print("NATURAL %s %s" % [tag, line])
	# C4: every ward reachable from the summit and the foot by stairs, ledge walks or wall-walks.
	var cut: Array[int] = castle.unreachable_wards()
	if not cut.is_empty():
		_fail(tag, "wards not linked to the summit / foot: %s" % [cut])
	# C3: no spikes on the shaped massif.
	var sp: Array[Vector2i] = castle.spikes()
	if not sp.is_empty():
		_fail(tag, "%d spike cells, first %s" % [sp.size(), sp.slice(0, 6)])
	# C2: paths still connect every RunMap edge (no edge without a road), no other site within MIN_GAP of the massif zone.
	var routed = a["routed"]
	if not routed.failed.is_empty():
		_fail(tag, "edges with no road: %s" % [routed.failed])
	var fallbacks := 0
	for road in routed.roads:
		if bool(road["fallback"]):
			fallbacks += 1
	var gap: int = SitesCfg.MIN_GAP
	for id in (a["sites"].sites as Dictionary).keys():
		if castle.hosts(int(id)) or int(id) in late_ids(a):
			continue
		var r: Rect2i = (a["sites"].sites[id] as Object).rect
		var g := Rect2i(r.position - Vector2i(castle.x0, castle.z0), r.size).grow(gap)
		var hit := 0
		for z in range(maxi(g.position.y, 0), mini(g.end.y, nz)):
			for x in range(maxi(g.position.x, 0), mini(g.end.x, nx)):
				if castle.massif[z * nx + x] == 1:
					hit += 1
		if hit > 0:
			_fail(tag, "site %d within MIN_GAP of the massif (%d cells)" % [id, hit])
	print("%s faces %d, roads %d (fallback %d)" % [tag, castle.face_segments().size(), routed.roads.size(), fallbacks])
	# CORE: every castle voxel reaches the ground (carried eaves / lintels / decks / crowns included).
	var fl: Array[Vector3i] = castle.floating_voxels(stamp)
	if castle.floating_count > 0:
		var p0: Vector3i = fl[0]
		var cell := Vector2i(p0.x / cv, p0.z / cv)
		var mat: int = (stamp._cols.get(p0.x * szv + p0.z, {}) as Dictionary).get(p0.y, -1)
		var spine: bool = castle.spine_mask[cell.y * nx + cell.x] == 1
		_fail(tag, "%d floating castle voxels, first %s (material %d, cell %s height %d, orig %d, stair cell %s)" % [castle.floating_count,
				fl.slice(0, 6), mat, cell, h[cell.y * nx + cell.x], castle.orig[cell.y * nx + cell.x], spine])
	# Section 0 validator.
	var lines: Array[String] = castle.check()
	natural += lines.size()
	for line in lines:
		print("NATURAL %s %s" % [tag, line])
	print("%s %s" % [tag, castle.metrics_text()])
	print("%s wards %d, structures %s, castle voxels %d, zone %d cells" % [tag, castle.wards.size(), _counts(castle), castle.castle_voxels, castle.zone_cells])
	# Determinism.
	var b := _build(p_seed, true, sc)
	if b["castle"] == null or b["castle"].content_hash() != castle.content_hash() or b["stamp"].content_hash() != stamp.content_hash():
		_fail(tag, "second build differs")
	(b["t"] as Node).free()
	t.free()
func _counts(castle: RefCounted) -> String:
	var parts: Array[String] = []
	for w in castle.all_wards():
		parts.append("L%d:%d" % [w.layer, w.structures.size()])
	return " ".join(parts)
