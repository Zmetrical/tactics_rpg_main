extends SceneTree
## godot --headless -s res://scripts/tests/overworld_dressing_test.gd [-- <seed> <seed> ...]
## Step 7b. Per seed (20 by default): terrain -> sites -> layout -> flatten -> A* paths -> voxel path plan -> bridges -> stamp plan -> decor, then
##  - the decor carries a "Dressing" node with its plan and none of the old pine / tree / spire / micro prop nodes;
##  - every prop stands on dry land inside its own cell, at exactly heights_vox * VOXEL_SIZE (props on ground height);
##  - exclusions, recomputed here from the terrain and the plans (not read back from the dressing): no prop within PATH_RING of a path column
##    (stairs included), BRIDGE_RING of a bridge / ford, FOOT_RING of a site footprint, STAMP_RING of a stamped column, none on a steep cell
##    (a land neighbour STEEP_VOX or more voxels higher, or a retaining wall), none on a lip cell unless the species is in LIP_SPECIES;
##  - tree cover of DEEP_FOREST and RIVER_VALLEY (when the group has TEST_MIN_CELLS dry cells) lies in LOWLAND_MIN .. LOWLAND_MAX, mesa tops stay
##    at or under MESA_MAX; the cover of every group is printed;
##  - all three tree species are used on the island, and no tree has the species AND scale tier of its west or north neighbour;
##  - draw calls (MultiMeshInstance3D count) = species x chunks of the plan, instance counts printed;
##  - build twice = same dressing hash.
## Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const DecorScript = preload("res://scripts/world/overworld_decor.gd")
const Cfg = preload("res://data/world/overworld_dressing.gd")
const Dressing = preload("res://scripts/world/overworld_dressing.gd")
const Style = preload("res://data/world/overworld_style.gd")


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


## One full placement up to the stamp plan, like run_map_view. The terrain node and the plans are in the dictionary.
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
	var bplan = BridgesScript.build(ter, paths, vox)
	ter.set_meta("bridge_plan", bplan)
	var stamp = StampScript.build(ter, sites, paths, vox, sd)
	ter.set_meta("stamp_plan", stamp)
	return {"ter": ter, "placed": placed, "vox": vox, "bplan": bplan, "stamp": stamp}


## Scale tier (index into Cfg.SCALE_TIERS) nearest to a tree's scale.
func _tier(scale: float) -> int:
	var best := 0
	for k in Cfg.SCALE_TIERS.size():
		if absf(scale - Cfg.SCALE_TIERS[k]) < absf(scale - Cfg.SCALE_TIERS[best]):
			best = k
	return best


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
	var placed = a["placed"]
	var fn: Callable = DecorScript.height_fn_from_terrain(ter)
	var decor: Node3D = DecorScript.build(placed, fn, sd)
	var dress := decor.get_node_or_null("Dressing")
	fails += _check(tag + "decor has a Dressing node with its plan", dress != null and dress.has_meta("dressing_plan"))
	if dress == null or not dress.has_meta("dressing_plan"):
		decor.free()
		return fails
	var plan = dress.get_meta("dressing_plan")
	var old_nodes := 0
	for nm in ["Pines", "Trees", "Spires", "MicroProps"]:
		if decor.get_node_or_null(nm) != null:
			old_nodes += 1
	fails += _check(tag + "no old pine / tree / spire / micro prop nodes (%d found)" % old_nodes, old_nodes == 0)
	for line in plan.explain():
		print("   ", line)

	# Independent exclusion sets.
	var x0: int = ter.x0
	var z0: int = ter.z0
	var nx: int = ter.nx
	var nz: int = ter.nz
	var path_cells: Dictionary = DecorScript._path_cells(a["vox"], x0, z0)
	var bridge_cells: Dictionary = (a["bplan"] as RefCounted).call("cells_of", false)
	bridge_cells.merge((a["bplan"] as RefCounted).call("cells_of", true))
	var foot_cells: Dictionary = DecorScript._foot_cells(a["stamp"], x0, z0)
	for id in placed.rooms:
		var fp: Rect2i = placed.rooms[id]
		for x in range(fp.position.x, fp.end.x):
			for z in range(fp.position.y, fp.end.y):
				foot_cells[Vector2i(x, z)] = true
	var stamp_cells: Dictionary = DecorScript._stamp_cells(a["stamp"], x0, z0)

	# Every instance of every MultiMesh.
	var bad_land := 0
	var bad_cell := 0
	var bad_height := 0
	var bad_path := 0
	var bad_bridge := 0
	var bad_foot := 0
	var bad_stamp := 0
	var bad_steep := 0
	var bad_lip := 0
	var total := 0
	var tree_scale := {}   # Vector2i -> [species, scale]
	var draws := 0
	for ch in dress.get_children():
		if not (ch is MultiMeshInstance3D):
			continue
		draws += 1
		var sp: String = String(ch.name).get_slice("_", 0)
		var mm: MultiMesh = (ch as MultiMeshInstance3D).multimesh
		for q in mm.instance_count:
			var o: Vector3 = mm.get_instance_transform(q).origin
			var cell := Vector2i(roundi(o.x), roundi(o.z))
			total += 1
			var ix := cell.x - x0
			var iz := cell.y - z0
			if ix < 0 or iz < 0 or ix >= nx or iz >= nz or not ter.is_land(cell) or ter.is_water(cell):
				bad_land += 1
				continue
			var i := iz * nx + ix
			if absf(o.x - float(cell.x)) > 0.5 or absf(o.z - float(cell.y)) > 0.5:
				bad_cell += 1
			if absf(o.y - float(ter.heights_vox[i]) * OverworldVoxel.VOXEL_SIZE) > 0.001:
				bad_height += 1
			if DecorScript._near(path_cells, cell, Cfg.PATH_RING):
				bad_path += 1
			if DecorScript._near(bridge_cells, cell, Cfg.BRIDGE_RING):
				bad_bridge += 1
			if DecorScript._near(foot_cells, cell, Cfg.FOOT_RING):
				bad_foot += 1
			if DecorScript._near(stamp_cells, cell, Cfg.STAMP_RING):
				bad_stamp += 1
			var h: int = ter.heights_vox[i]
			var up := 0
			var down := 0
			for d in Dressing.D4:
				var jx := ix + d.x
				var jz := iz + d.y
				if jx < 0 or jz < 0 or jx >= nx or jz >= nz or not ter.is_land(Vector2i(x0 + jx, z0 + jz)):
					continue
				var dh: int = ter.heights_vox[jz * nx + jx] - h
				up = maxi(up, dh)
				down = maxi(down, -dh)
			if up >= Cfg.STEEP_VOX or (ter.flat_wall.size() == nx * nz and ter.flat_wall[i] == 1):
				bad_steep += 1
			elif down >= Cfg.STEEP_VOX and not Cfg.LIP_SPECIES.has(sp):
				bad_lip += 1
			if Cfg.TREE_SPECIES.has(sp):
				tree_scale[cell] = [sp, _tier(mm.get_instance_transform(q).basis.get_scale().y)]
	fails += _check(tag + "props on dry land (%d props, %d off)" % [total, bad_land], total > 0 and bad_land == 0)
	fails += _check(tag + "props inside their cell (%d off)" % bad_cell, bad_cell == 0)
	fails += _check(tag + "props on ground height (%d off)" % bad_height, bad_height == 0)
	fails += _check(tag + "nothing within %d of a path column, stairs included (%d)" % [Cfg.PATH_RING, bad_path], bad_path == 0)
	fails += _check(tag + "nothing within %d of a bridge or ford (%d)" % [Cfg.BRIDGE_RING, bad_bridge], bad_bridge == 0)
	fails += _check(tag + "nothing within %d of a footprint (%d)" % [Cfg.FOOT_RING, bad_foot], bad_foot == 0)
	fails += _check(tag + "nothing within %d of a stamped column (%d)" % [Cfg.STAMP_RING, bad_stamp], bad_stamp == 0)
	fails += _check(tag + "nothing on a steep face (%d), only lip species on lips (%d)" % [bad_steep, bad_lip], bad_steep == 0 and bad_lip == 0)

	# Cover per group.
	var cover_ok := true
	for g in plan.stats:
		var s: Dictionary = plan.stats[g]
		print("   cover %s: %.2f (%d trees, %d dry, %d free)" % [Cfg.GROUP_NAMES[g], s["cover"], s["trees"], s["dry"], s["free"]])
		if int(s["dry"]) < Cfg.TEST_MIN_CELLS:
			continue
		if Cfg.LOWLAND_GROUPS.has(g) and (float(s["cover"]) < Cfg.LOWLAND_MIN or float(s["cover"]) > Cfg.LOWLAND_MAX):
			cover_ok = false
			print("   lowland cover out of range in ", Cfg.GROUP_NAMES[g])
		if g == Cfg.GROUP_MESA and float(s["cover"]) > Cfg.MESA_MAX:
			cover_ok = false
			print("   mesa top cover too high")
	fails += _check(tag + "lowland tree cover %.2f .. %.2f, mesa tops <= %.2f" % [Cfg.LOWLAND_MIN, Cfg.LOWLAND_MAX, Cfg.MESA_MAX], cover_ok)

	# Variety.
	var used := {}
	for t in tree_scale.values():
		used[t[0]] = true
	fails += _check(tag + "all %d tree species in use (%d)" % [Cfg.TREE_SPECIES.size(), used.size()], used.size() == Cfg.TREE_SPECIES.size())
	var twins := 0
	for cell in tree_scale:
		for off in [Vector2i(-1, 0), Vector2i(0, -1)]:
			var o2: Vector2i = cell + off
			if tree_scale.has(o2) and tree_scale[o2][0] == tree_scale[cell][0] and tree_scale[o2][1] == tree_scale[cell][1]:
				twins += 1
	fails += _check(tag + "no tree twin of its west / north neighbour (%d)" % twins, twins == 0)

	# Draw calls and determinism.
	fails += _check(tag + "draw calls = species x chunks (%d nodes, plan %d), %d instances" % [draws, plan.draw_calls(), total], draws == plan.draw_calls() and total == plan.total())
	var fn_b: Callable = DecorScript.height_fn_from_terrain(b["ter"])
	var decor_b: Node3D = DecorScript.build(b["placed"], fn_b, sd)
	var dress_b := decor_b.get_node_or_null("Dressing")
	var same_hash: bool = dress_b != null and dress_b.get_meta("dressing_plan").content_hash() == plan.content_hash()
	fails += _check(tag + "build twice: same dressing hash", same_hash)
	decor.free()
	decor_b.free()
	return fails
