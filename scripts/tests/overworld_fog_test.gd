extends "res://scripts/tests/overworld_castle_test.gd"
## Fog + roads F7 validator: headless checks of the road segment points and the fog mask on the real pipeline (the castle test's _build, same
## order as run_map_view._place_sites).
## Run: godot --headless -s res://scripts/tests/overworld_fog_test.gd        (seeds 1..20, SPACING_SCALE 0.7 / 1.0 / 1.6)
##      SEEDS=1,2 SCALES=1.0 godot --headless -s res://scripts/tests/overworld_fog_test.gd
## FAIL = hard rule (expect FAILS 0): roads / voxels / hashes identical before and after the segments + fog, points deterministic, ordered
## source -> target with the ends next to the footprints, a point at every turn / stair top + bottom / bridge end / forced cell, no gap over
## SEG_SPACING x 1.5, point y = path surface, a node revealed (mask 255 at its centre) once its road's points are, save -> load gives the same
## ids and mask. NATURAL = a SPACE-to-SPACE gap outside SEG_SPACING +- 40% (short runs between fixed points), counted.
const Segs = preload("res://scripts/world/overworld_road_segments.gd")
const FogScript = preload("res://scripts/world/overworld_fog.gd")
const FogCfg = preload("res://data/world/overworld_fog_cfg.gd")
const DecorScript = preload("res://scripts/world/overworld_decor.gd")
const LayoutStart = preload("res://scripts/world/overworld_layout.gd")


func _initialize() -> void:
	var seeds: Array[int] = []
	for s in range(1, 21):
		seeds.append(s)
	if OS.get_environment("SEEDS") != "":
		seeds.clear()
		for s in OS.get_environment("SEEDS").split(","):
			seeds.append(int(s))
	var scales: Array[float] = [0.7, 1.0, 1.6]
	if OS.get_environment("SCALES") != "":
		scales.clear()
		for s in OS.get_environment("SCALES").split(","):
			scales.append(float(s))
	for sc in scales:
		for s in seeds:
			_fog_seed(s, sc)
	print("fog test: %d seeds x %d scales, NATURAL %d, FAILS %d" % [seeds.size(), scales.size(), natural, fails])
	quit(1 if fails > 0 else 0)


func _fog_seed(p_seed: int, sc: float) -> void:
	var tag := "seed %d scale %.1f:" % [p_seed, sc]
	var a := _build(p_seed, true, sc)
	var t: Node = a["t"]
	var routed = a["routed"]
	var vox = a["vox"]
	var stamp = a["stamp"]
	var bplan = a["bplan"]
	var hashes := [routed.content_hash(), vox.content_hash(), bplan.content_hash(), stamp.content_hash(), (t.get("heights_vox") as PackedInt32Array).duplicate()]
	var rooms := {}
	for id in a["sites"].sites:
		rooms[id] = (a["sites"].sites[id] as Object).rect
	var by_key := {}
	for road in routed.roads:
		by_key[Vector2i(int(road["from_id"]), int(road["to_id"]))] = road
	var ground := DecorScript.height_fn_from_terrain(t)
	var y_of := func(key: Vector2i, i: int) -> float: return Segs.surface_y(vox, key, i, by_key[key]["cells"], ground)
	var forced := Segs.castle_forced(a["castle"], t.get("x0"), t.get("z0"))
	var segs = Segs.build(routed.roads, rooms, y_of, forced)
	var again = Segs.build(routed.roads, rooms, y_of, forced)
	if segs.content_hash() != again.content_hash():
		_fail(tag, "two segment builds differ")
	for line in segs.check(rooms):
		_fail(tag, line)
	# Forced points: stair bottom / top, bridge ends, forced cells on the (trimmed) path.
	for key: Vector2i in segs.edge_cells:
		var cells: Array[Vector2i] = segs.edge_cells[key]
		var on := {}
		for c in cells:
			on[c] = true
		var full: Array[Vector2i] = by_key[key]["cells"]
		var kinds: PackedByteArray = by_key[key]["kinds"]
		var need := {}
		for i in range(1, full.size()):
			var k := kinds[i]
			var stair := k == PathsScript.KIND_STAIR or k == PathsScript.KIND_LONG
			if not stair and k != PathsScript.KIND_BRIDGE:
				continue
			var prev_same := i > 1 and kinds[i - 1] == k
			var next_same := i + 1 < full.size() and kinds[i + 1] == k
			if not prev_same:
				need[full[i - 1] if stair else full[i]] = "%s start" % PathsScript.KIND_NAMES[k]
			if not next_same:
				need[full[i]] = "%s end" % PathsScript.KIND_NAMES[k]
		for c: Vector2i in forced:
			need[c] = "gate / opening"
		for c: Vector2i in need:
			if on.has(c) and segs.point_at(c) < 0:
				_fail(tag, "segments %d -> %d: %s at %s without a point" % [key.x, key.y, need[c], c])
		# Spacing between two SPACE points: NATURAL outside +-40%.
		var ids: PackedInt32Array = segs.edge_points[key]
		for k in range(ids.size() - 1):
			if segs.point_kind[ids[k]] == Segs.SPACE and segs.point_kind[ids[k + 1]] == Segs.SPACE:
				var d := Vector2(segs.point_cell[ids[k]]).distance_to(Vector2(segs.point_cell[ids[k + 1]]))
				if absf(d - FogCfg.SEG_SPACING) > FogCfg.SEG_SPACING * 0.4:
					natural += 1
	# Point y = the path surface (top solid voxel) of its column, never under the floor at the cell centre. A shared cell's column belongs to
	# the first road through it (pathvox), which is also the edge that made the point: only that edge is compared.
	var seen := {}
	for key: Vector2i in segs.edge_points:
		if not vox.has_road(key.x, key.y):
			continue
		var full: Array[Vector2i] = by_key[key]["cells"]
		var at := {}
		for i in full.size():
			if not at.has(full[i]):
				at[full[i]] = i
		for id in (segs.edge_points[key] as PackedInt32Array):
			var i: int = at.get(segs.point_cell[id], -1)
			if i < 0 or seen.has(id):
				continue
			seen[id] = true
			var floor_y := float(vox.cell_height(key.x, key.y, i)) * OverworldVoxel.VOXEL_SIZE
			if segs.point_y[id] < floor_y - 0.001 or segs.point_y[id] > floor_y + OverworldVoxel.VOXEL_SIZE * 2.0 + 0.001:
				_fail(tag, "point %d y %.2f, path floor %.2f" % [id, segs.point_y[id], floor_y])
	# Fog: every road out of START unfolds, its target is revealed; save (ids) -> load (restore) gives the same mask.
	var node_xz := {}
	for id in rooms:
		var r: Rect2i = rooms[id]
		node_xz[id] = Vector2(r.position) + Vector2(r.size) * 0.5 - Vector2(0.5, 0.5)
	var pts := {}
	var nodes := {LayoutStart.START_ID: true}
	var fog = FogScript.new()
	fog.setup(t, segs, null, node_xz, pts, nodes, 10.0)
	fog.restore()
	for key: Vector2i in segs.edge_points:
		if key.x != LayoutStart.START_ID:
			continue
		fog.unfold([key])
		fog.skip()
		if not nodes.has(key.y) or fog.clear_at(node_xz[key.y]) < 1.0:
			_fail(tag, "road %d -> %d revealed, node %d not (mask %.2f)" % [key.x, key.y, key.y, fog.clear_at(node_xz[key.y])])
	var fog2 = FogScript.new()
	var pts2: Dictionary = str_to_var(var_to_str(pts))
	var nodes2: Dictionary = str_to_var(var_to_str(nodes))
	fog2.setup(t, segs, null, node_xz, pts2, nodes2, 10.0)
	fog2.restore()
	if _sorted(pts2) != _sorted(pts) or _sorted(nodes2) != _sorted(nodes) or fog2._data != fog._data:
		var diff := 0
		for i in fog._data.size():
			if fog._data[i] != fog2._data[i]:
				diff += 1
		_fail(tag, "save -> load: ids or nodes differ, or %d mask pixels" % diff)
	fog.free()
	fog2.free()
	var after := [routed.content_hash(), vox.content_hash(), bplan.content_hash(), stamp.content_hash(), t.get("heights_vox")]
	if after != hashes:
		_fail(tag, "roads / voxels / hashes changed by the segments or the fog")
	print("%s %s; %d revealed from START" % [tag, segs.explain_all()[0], pts.size()])
	t.free()


static func _sorted(d: Dictionary) -> Array:
	var k := d.keys()
	k.sort()
	return k
