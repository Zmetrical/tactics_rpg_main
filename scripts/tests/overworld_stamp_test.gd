extends SceneTree
## godot --headless -s res://scripts/tests/overworld_stamp_test.gd [-- <seed> <seed> ...]
## Step 6c2. Per seed (20 by default): terrain -> sites -> layout -> flatten -> A* paths -> voxel path plan -> stamp plan -> voxel terrain, then
##  - every node (START included) got a prefab and nothing failed; OverworldStamp.check: boxes inside footprints, door on the box edge, nothing on water;
##  - the prefab kind follows the site type (KIND_OF_TYPE / KINDS); the entrance faces the side of the door it was turned to;
##  - nodes of one kind get different prefabs while the kind has enough names;
##  - the voxel terrain holds every planned voxel at its y (nothing clipped) and every paint column (not on a ledge strip) has its top voxel painted;
##  - build twice = same stamp hash, same voxel world hash.
## Step 6c3 adds, per seed:
##  - 6-12 scenery ruins (StampCfg.SCATTER_MIN / MAX), every prefab of the scenery kind, none of them from another kind;
##  - each ruin stands on a mesa top (cell height = top of its mesa) or on RUINED_HILL ground, on flat dry land, floor on the ground (every column reaches it);
##  - each ruin keeps SCATTER_CLEAR cells away from every site footprint and path column, boxes do not touch, no ruin voxel clipped;
##  - the number of mesas that carry a ruin is printed (not a failure);
##  - decor: no old landmark (child "Landmarks" empty), no pine / tree / spire / micro prop inside a cell the plan touches;
##  - the ruin voxels are part of the stamp plan the voxel terrain wrote (the world check above already covers them), build twice = same ruins.
## Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const StampScript = preload("res://scripts/world/overworld_stamp.gd")
const StampCfg = preload("res://data/world/overworld_stamp.gd")
const PrefabCfg = preload("res://data/world/overworld_prefab.gd")
const DecorScript = preload("res://scripts/world/overworld_decor.gd")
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


## One full placement up to the stamp plan. The terrain node is in the dictionary.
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
	var stamp = StampScript.build(ter, sites, paths, vox, sd)
	ter.set_meta("stamp_plan", stamp)
	return {"ter": ter, "sites": sites, "paths": paths, "stamp": stamp, "placed": placed}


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
	var sites = a["sites"]
	var stamp = a["stamp"]
	fails += _check(tag + "every node has a prefab (%d of %d, %d failed)" % [stamp.entries.size(), sites.sites.size(), stamp.failed.size()],
			stamp.failed.is_empty() and stamp.entries.size() == sites.sites.size())
	var bad: Array[String] = stamp.check(ter)
	for m in bad.slice(0, 12):
		print("   rule: ", m)
	fails += _check(tag + "stamp rules hold (%d violations)" % bad.size(), bad.is_empty())
	# Kind follows the type, entrance follows the door.
	var kind_ok := true
	var turn_ok := true
	var per_kind := {}
	for id in stamp.entries:
		var e = stamp.entries[id]
		var kind: String = StampCfg.KIND_OF_TYPE[e.type_key]
		if not (PrefabCfg.KINDS[kind] as Array).has(e.prefab):
			kind_ok = false
		if e.door_side >= 0 and e.entrance != StampScript.PATH_TO_PREFAB[e.door_side]:
			turn_ok = false
		var list: Array = per_kind.get(kind, [])
		list.append(e.prefab)
		per_kind[kind] = list
	fails += _check(tag + "prefab kind follows the site type", kind_ok)
	fails += _check(tag + "entrance faces the side of its door", turn_ok)
	var varied := true
	for kind in per_kind:
		var names: Array = per_kind[kind]
		var pool: Array = PrefabCfg.KINDS[kind]
		var uniq := {}
		for n in names:
			uniq[n] = true
		if names.size() <= pool.size() and uniq.size() != names.size():
			varied = false
			print("   same prefab twice in kind ", kind, ": ", names)
	fails += _check(tag + "nodes of one kind get different prefabs", varied)
	# Voxel terrain.
	var t0 := Time.get_ticks_usec()
	var vt := OverworldVoxelTerrain.build(ter)
	var vt_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var vt_b := OverworldVoxelTerrain.build(b["ter"])
	fails += _check(tag + "build twice: same stamp hash", stamp.content_hash() == b["stamp"].content_hash())
	fails += _check(tag + "build twice: same voxel world hash", vt.world.hash() == vt_b.world.hash())
	var v: PackedInt32Array = stamp.vox
	var wrong := 0
	for i in range(0, v.size(), StampScript.STRIDE):
		if vt.world.get_voxel(v[i], vt.base_vox + v[i + 2], v[i + 1]) != v[i + 3]:
			wrong += 1
	fails += _check(tag + "planned voxels are in the world (%d voxels, %d wrong, %d clipped)" % [stamp.voxel_count(), wrong, vt.stamp_clipped],
			wrong == 0 and vt.stamp_clipped == 0 and stamp.voxel_count() > 0)
	var p: PackedInt32Array = stamp.paint
	var unpainted := 0
	var checked := 0
	for i in range(0, p.size(), StampScript.PAINT_STRIDE):
		if vt.has_ledge(p[i] / vt.cell_vox, p[i + 1] / vt.cell_vox):
			continue
		checked += 1
		if vt.world.surface_material_at(p[i], p[i + 1]) != p[i + 2]:
			unpainted += 1
	fails += _check(tag + "paint columns carry their material (%d checked, %d wrong)" % [checked, unpainted], unpainted == 0)
	fails += _ruin_checks(tag, ter, sites, stamp, a["placed"], sd)
	print("   %d prefabs, %d voxels, %d painted, stamp %.1f ms, voxel terrain %.1f ms, %d complex columns" % [
			stamp.entries.size(), stamp.voxel_count(), stamp.paint_count(), stamp.build_ms, vt_ms, vt.world.complex_count()])
	for line in stamp.explain_all():
		print("   ", line)
	ter.free()
	(b["ter"] as Node).free()
	return fails


## Step 6c3: the scenery ruins and the decor around them.
@warning_ignore("integer_division")
func _ruin_checks(tag: String, ter, sites, stamp, placed, sd: int) -> int:
	var fails := 0
	var cv: int = stamp.cell_vox
	var nx: int = ter.nx
	var n: int = stamp.ruin_count()
	fails += _check(tag + "ruin count %d in %d..%d (want %d, %d start cells, relax rung %d)" % [
			n, StampCfg.SCATTER_MIN, StampCfg.SCATTER_MAX, stamp.scatter_want, stamp.scatter_cells, stamp.scatter_level],
			n >= StampCfg.SCATTER_MIN and n <= StampCfg.SCATTER_MAX)
	# Per mesa top height.
	var mtop := {}
	for i in ter.mesa_ids.size():
		if ter.land[i] == 1 and ter.mesa_ids[i] != 0:
			mtop[ter.mesa_ids[i]] = maxi(int(mtop.get(ter.mesa_ids[i], -1)), ter.heights_vox[i])
	var scenery: Array = PrefabCfg.KINDS["scenery"]
	var kind_ok := true
	var ground_ok := true
	var region_ok := true
	var clear_ok := true
	var apart_ok := true
	var mesas_hit := {}
	for k in n:
		var e = stamp.ruins[k]
		if not scenery.has(e.prefab) or e.clipped > 0 or e.voxels == 0:
			kind_ok = false
		for cz in range(e.box.position.y / cv, (e.box.end.y - 1) / cv + 1):
			for cx in range(e.box.position.x / cv, (e.box.end.x - 1) / cv + 1):
				var c: int = cz * nx + cx
				if ter.land[c] == 0 or ter.water[c] == 1 or ter.heights_vox[c] != e.floor_y:
					ground_ok = false
				var m: int = ter.mesa_ids[c]
				var on_top: bool = m != 0 and ter.heights_vox[c] == int(mtop.get(m, -2))
				if not on_top and ter.region_kinds[c] != Style.REGION_RUINED_HILL:
					region_ok = false
				if on_top:
					mesas_hit[m] = true
		for id in sites.sites:
			var r: Rect2i = sites.sites[id].rect
			var rv := Rect2i((r.position.x - ter.x0) * cv, (r.position.y - ter.z0) * cv, r.size.x * cv, r.size.y * cv)
			if e.box.intersects(rv.grow(cv * StampCfg.SCATTER_CLEAR)):
				clear_ok = false
		for j in range(k):
			if e.box.intersects((stamp.ruins[j] as Object).box):
				apart_ok = false
	fails += _check(tag + "ruins are scenery prefabs, nothing clipped", kind_ok)
	fails += _check(tag + "ruins stand on flat dry ground, floor on the ground", ground_ok)
	fails += _check(tag + "ruins on mesa tops or RUINED_HILL", region_ok)
	fails += _check(tag + "ruins clear of the site footprints", clear_ok)
	fails += _check(tag + "ruin boxes do not touch", apart_ok)
	print("   ruins: %d, mesas with a ruin %d of %d" % [n, mesas_hit.size(), mtop.size()])
	# Decor: no old landmark, no prop on a stamped cell.
	var fn: Callable = DecorScript.height_fn_from_terrain(ter)
	var decor: Node3D = DecorScript.build(placed, fn, sd)
	var lm := decor.get_node_or_null("Landmarks")
	fails += _check(tag + "decor picks no old landmark", lm != null and lm.get_child_count() == 0)
	var cells: Dictionary = DecorScript._stamp_cells(stamp, ter.x0, ter.z0)
	var on_stamp := 0
	var props := 0
	var holders: Array[Node] = [decor, decor.get_node_or_null("MicroProps"), decor.get_node_or_null("Dressing")]   # step 7b: the dressing replaces the old props
	for holder in holders:
		if holder == null:
			continue
		for ch in holder.get_children():
			if ch is MultiMeshInstance3D:
				var mm: MultiMesh = (ch as MultiMeshInstance3D).multimesh
				for q in mm.instance_count:
					var o: Vector3 = mm.get_instance_transform(q).origin
					props += 1
					if cells.has(Vector2i(roundi(o.x), roundi(o.z))):
						on_stamp += 1
	fails += _check(tag + "no prop on a stamped cell (%d props, %d on stamps, %d stamped cells)" % [props, on_stamp, cells.size()], on_stamp == 0 and props > 0)
	decor.free()
	return fails
