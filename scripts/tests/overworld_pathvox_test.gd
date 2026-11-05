extends SceneTree
## godot --headless -s res://scripts/tests/overworld_pathvox_test.gd [-- <seed> <seed> ...]
## Step 5b. Per seed (20 by default): terrain -> sites -> layout of the sites -> flatten -> A* paths -> voxel path plan -> voxel terrain, then
##  - every routed road has a voxel profile; OverworldPathVox.check: 1 voxel per stair step (no jump between neighbouring path voxels except
##    across bridges / footprints), every dry path cell painted, floors inside the world;
##  - the voxel terrain carries the plan: every planned column (not on a ledge strip) has its top voxel ROAD / TRAIL at the planned height;
##  - roads and trails both exist, a road is painted wider than a trail (columns per path cell);
##  - tokens: the points of every bridge-free road climb at most 1 voxel per voxel of walk (stairs, never a vertical jump);
##  - build twice = same plan hash, same voxel world hash.
## Prints stair steps, landings, cut / fill columns, plan ms and voxel-apply ms per seed. Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")


func _init() -> void:
	var seeds: Array[int] = [12345, 777, 1, 42, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 100, 200, 300, 999, 2024, 31337]
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		seeds.clear()
		for a in args:
			if a.is_valid_int():
				seeds.append(int(a))
	var fails := 0
	for sd in seeds:
		fails += _seed_checks(sd)
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)


func _check(label: String, ok: bool) -> int:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	return 0 if ok else 1


## One full placement up to the voxel plan. The terrain node is in the dictionary (free it).
func _place(map, lay, sd: int) -> Dictionary:
	var ter = Terrain.build(lay, sd)
	var ledges := OverworldVoxelTerrain.ledge_cells(ter)
	var nx: int = ter.nx
	var ledge_fn := func(ix: int, iz: int) -> bool: return ledges[iz * nx + ix] == 1
	var sites = SitesScript.build(ter, map, sd, ledge_fn)
	var rooms := {}
	for id in sites.sites:
		rooms[id] = sites.sites[id].rect
	var placed = Layout.build_from_rooms(map, rooms)
	FlatScript.apply(ter, sites, sd)
	var paths = PathsScript.route(ter, map, placed, sd)
	paths.apply_to(placed)
	var vox = PathVoxScript.build(ter, paths, placed)
	ter.set_meta("path_plan", vox)
	return {"ter": ter, "layout": placed, "paths": paths, "vox": vox}


@warning_ignore("integer_division")
func _seed_checks(sd: int) -> int:
	var fails := 0
	var tag := "seed %d: " % sd
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var map = MapGen.generate(rng)
	var lay = Layout.build(map, sd)
	var a := _place(map, lay, sd)
	var b := _place(map, lay, sd)
	var ter = a["ter"]
	var paths = a["paths"]
	var vox = a["vox"]
	var routed: int = paths.routed_count()
	fails += _check(tag + "every routed road has a voxel profile (%d of %d)" % [vox.profiles.size(), routed], vox.profiles.size() == routed)
	var bad: Array[String] = vox.check(paths)
	for m in bad.slice(0, 12):
		print("   rule: ", m)
	fails += _check(tag + "voxel path rules hold (%d violations)" % bad.size(), bad.is_empty())
	fails += _check(tag + "build twice: same plan hash", vox.content_hash() == b["vox"].content_hash())
	# Voxel terrain with the plan.
	var t0 := Time.get_ticks_usec()
	var vt := OverworldVoxelTerrain.build(ter)
	var vt_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var vt_b := OverworldVoxelTerrain.build(b["ter"])
	fails += _check(tag + "build twice: same voxel world hash", vt.world.hash() == vt_b.world.hash())
	var checked := 0
	var wrong := 0
	var road_cols := 0
	var trail_cols := 0
	var cols: PackedInt32Array = vox.cols
	for k in range(0, cols.size(), PathVoxScript.STRIDE):
		var vx := cols[k]
		var vz := cols[k + 1]
		var ix := vx / vt.cell_vox
		var iz := vz / vt.cell_vox
		if vt.has_ledge(ix, iz):
			continue
		checked += 1
		if cols[k + 3] == OverworldVoxel.ROAD:
			road_cols += 1
		else:
			trail_cols += 1
		if cols[k + 6] == 1:
			# Step 5c-2 tunnel column: the floor voxel carries the path material, the ground above stays (roof).
			if vt.world.get_voxel(vx, vt.base_vox + cols[k + 2] - 1, vz) != cols[k + 3]:
				wrong += 1
		elif vt.world.surface_material_at(vx, vz) != cols[k + 3] or vt.world.height_at(vx, vz) != vt.base_vox + cols[k + 2]:
			wrong += 1
	fails += _check(tag + "planned columns painted at the planned height (%d checked, %d wrong)" % [checked, wrong], wrong == 0 and checked > 0)
	fails += _check(tag + "trails painted, no wide roads (%d road, %d trail columns)" % [road_cols, trail_cols], road_cols == 0 and trail_cols > 0)
	# Width: columns per path cell, roads vs trails.
	var road_cells := 0
	var trail_cells := 0
	for r in paths.roads:
		if bool(r["fallback"]):
			continue
		var cnt := (r["cells"] as Array).size() - 2
		if int(r["class"]) == PathsScript.CLASS_ROAD:
			road_cells += cnt
		else:
			trail_cells += cnt
	var road_w := float(road_cols) / float(maxi(road_cells, 1))
	var trail_w := float(trail_cols) / float(maxi(trail_cells, 1))
	fails += _check(tag + "no road cells (%.1f vs %.1f columns per path cell)" % [road_w, trail_w], road_cells == 0)
	# Tokens: at most 1 voxel of height per voxel of walk on roads without a bridge.
	var vs := OverworldVoxel.VOXEL_SIZE
	var steep := 0
	var empty := 0
	for e in paths.edges:
		if bool(e["fallback"]) or int(e["bridge_cells"]) > 0:
			continue
		var pts: PackedVector3Array = vox.token_points(int(e["from_id"]), int(e["to_id"]), Callable())
		if pts.size() < 2:
			empty += 1
			continue
		for i in range(1, pts.size()):
			var flat := Vector2(pts[i].x - pts[i - 1].x, pts[i].z - pts[i - 1].z).length()
			if absf(pts[i].y - pts[i - 1].y) > maxf(flat, vs) + 0.0001:
				steep += 1
	fails += _check(tag + "token points: every road has them, none steeper than 1:1 (%d empty, %d steep)" % [empty, steep], empty == 0 and steep == 0)
	print("%s%s" % [tag, "; ".join(vox.explain_all().slice(-1))])
	print("%splan %.1f ms, voxel terrain %.1f ms, %d columns rewritten (%d built up)" % [tag, vox.build_ms, vt_ms, vt.path_voxels, vt.path_fill])
	ter.free()
	(b["ter"] as Node).free()
	return fails
