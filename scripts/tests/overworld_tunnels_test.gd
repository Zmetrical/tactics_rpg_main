extends SceneTree
## godot --headless -s res://scripts/tests/overworld_tunnels_test.gd [-- <seed> <seed> ...]
## Step 5c-2. Per seed (20 by default): terrain -> sites -> layout -> flatten -> A* paths -> voxel path plan -> voxel terrain, then
##  - OverworldPathVox.check holds (includes: a tunnel column has >= TUNNEL_HEAD + TUNNEL_ROOF voxels of ground over its floor);
##  - tunnel columns exist only on roads that have a KIND_LONG step;
##  - every tunnel column in the voxel world: floor voxel = path material, TUNNEL_HEAD AIR voxels above it, ground (roof) above that up to the
##    old column top, the column is complex;
##  - the mesher builds the chunk of the first tunnel column with the same triangle count on the fast and the slow path;
##  - build twice = same plan hash, same voxel world hash.
## Prints the LONG step count, tunnel columns and roof thickness per seed. Seeds without a LONG step pass with 0 tunnel columns (see TOTAL).
## Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const PathCfg = preload("res://data/world/overworld_paths.gd")

var _total_long := 0
var _total_tunnel := 0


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
	print("TOTAL: %d LONG steps, %d tunnel columns over %d seeds" % [_total_long, _total_tunnel, seeds.size()])
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)


func _check(label: String, ok: bool) -> int:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	return 0 if ok else 1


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
	return {"ter": ter, "paths": paths, "vox": vox}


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
	var long_steps := 0
	var long_roads := {}
	for ri in paths.roads.size():
		var road: Dictionary = paths.roads[ri]
		if bool(road["fallback"]):
			continue
		var kinds: PackedByteArray = road["kinds"]
		for i in kinds.size():
			if kinds[i] == PathsScript.KIND_LONG:
				long_steps += 1
				long_roads[ri] = true
	var bad: Array[String] = vox.check(paths)
	for m in bad.slice(0, 12):
		print("   rule: ", m)
	fails += _check(tag + "path rules hold incl. tunnel cover (%d violations)" % bad.size(), bad.is_empty())
	fails += _check(tag + "build twice: same plan hash", vox.content_hash() == b["vox"].content_hash())
	var tun: int = vox.tunnel_count()
	_total_long += long_steps
	_total_tunnel += tun
	var stray := 0
	var cols: PackedInt32Array = vox.cols
	for k in range(0, cols.size(), PathVoxScript.STRIDE):
		if cols[k + 6] == 1 and not long_roads.has(cols[k + 5]):
			stray += 1
	fails += _check(tag + "tunnel columns only on roads with a LONG step (%d stray)" % stray, stray == 0)
	var vt := OverworldVoxelTerrain.build(ter)
	var vt_b := OverworldVoxelTerrain.build(b["ter"])
	fails += _check(tag + "build twice: same voxel world hash", vt.world.hash() == vt_b.world.hash())
	var wrong := 0
	var checked := 0
	var roof_min := 1 << 20
	var first := Vector2i(-1, -1)
	var head: int = PathCfg.TUNNEL_HEAD
	for k in range(0, cols.size(), PathVoxScript.STRIDE):
		if cols[k + 6] != 1:
			continue
		var vx := cols[k]
		var vz := cols[k + 1]
		if vt.has_ledge(vx / vt.cell_vox, vz / vt.cell_vox):
			continue
		var floor_y: int = vt.base_vox + cols[k + 2]
		var top_y: int = vt.base_vox + cols[k + 4]
		checked += 1
		if first.x < 0:
			first = Vector2i(vx, vz)
		var ok := vt.world.get_voxel(vx, floor_y - 1, vz) == cols[k + 3]
		for y in range(floor_y, floor_y + head):
			ok = ok and vt.world.get_voxel(vx, y, vz) == VoxelWorld.AIR
		for y in range(floor_y + head, top_y):
			ok = ok and vt.world.get_voxel(vx, y, vz) != VoxelWorld.AIR
		ok = ok and vt.world.near_complex(vx, vz)
		roof_min = mini(roof_min, top_y - floor_y - head)
		if not ok:
			wrong += 1
	fails += _check(tag + "tunnel columns carved (%d checked, %d wrong)" % [checked, wrong], wrong == 0)
	if first.x >= 0:
		var cx := first.x / VoxelChunkMesher.CHUNK
		var cz := first.y / VoxelChunkMesher.CHUNK
		var mesher := VoxelChunkMesher.new()
		mesher.build(vt.world, cx, cz)
		var tris_a := mesher.last_triangles
		mesher.use_fast_path = false
		mesher.build(vt.world, cx, cz)
		fails += _check(tag + "tunnel chunk (%d,%d): fast %d = slow %d triangles" % [cx, cz, tris_a, mesher.last_triangles], tris_a == mesher.last_triangles)
	print("%s%d LONG steps, %d tunnel columns (%d written), thinnest roof %s voxels" % [tag, long_steps, tun, vt.path_tunnel, str(roof_min) if checked > 0 else "-"])
	ter.free()
	(b["ter"] as Node).free()
	return fails
