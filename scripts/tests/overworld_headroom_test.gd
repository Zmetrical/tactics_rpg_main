extends SceneTree
## godot --headless -s res://scripts/tests/overworld_headroom_test.gd [-- <seed> <seed> ...]
## Step 5c-3, full 5c pipeline. Per seed (20 by default): terrain -> sites -> layout -> flatten -> A* paths -> voxel path plan -> bridges ->
## voxel terrain, then
##  - headroom: 2 air voxels above every path column and every deck centre (OverworldHeadroom.check);
##  - no unbridged water crossing: every water cell of every voxelized road has a bridge / ford floor (OverworldBridges.check) and no road voxel
##    or path column lies on a water column without a bridge;
##  - tokens traverse bridges: for every bridge / ford the token points of its road exist and none is steeper than a stair step over a bank
##    (|dy| <= BRIDGE_MAX_DH + clearance + stone rise voxels at the bridge ends, 1:1 elsewhere);
##  - decor: the sampler's path_cells cover every column of the plan (props keep out).
## Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const HeadroomScript = preload("res://scripts/world/overworld_headroom.gd")
const DecorScript = preload("res://scripts/world/overworld_decor.gd")
const BridgeCfg = preload("res://data/world/overworld_bridges.gd")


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


@warning_ignore("integer_division")
func _seed_checks(sd: int) -> int:
	var fails := 0
	var tag := "seed %d: " % sd
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var map = MapGen.generate(rng)
	var lay = Layout.build(map, sd)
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
	var br = BridgesScript.build(ter, paths, vox)
	ter.set_meta("bridge_plan", br)
	var vt := OverworldVoxelTerrain.build(ter)
	var head: Array[String] = HeadroomScript.check(vt.world, vt.base_vox, vox, br)
	for m in head.slice(0, 10):
		print("   rule: ", m)
	fails += _check(tag + "headroom holds (%d problems, %d tunnel columns, %d bridges)" % [head.size(), vt.path_tunnel, br.bridge_count()], head.is_empty())
	var bad: Array[String] = br.check(paths, vox)
	for m in bad.slice(0, 10):
		print("   rule: ", m)
	fails += _check(tag + "no unbridged water crossing (%d violations)" % bad.size(), bad.is_empty())
	# No path column on water.
	var sz: int = ter.nz * vt.cell_vox
	var wet := 0
	for k in range(0, vox.cols.size(), PathVoxScript.STRIDE):
		var ix: int = vox.cols[k] / vt.cell_vox
		var iz: int = vox.cols[k + 1] / vt.cell_vox
		if ter.water[iz * ter.nx + ix] == 1:
			wet += 1
	fails += _check(tag + "no road / trail column on water (%d)" % wet, wet == 0)
	# Tokens over bridges and fords.
	var vs := OverworldVoxel.VOXEL_SIZE
	var steep := 0
	var empty := 0
	var covered := 0
	for rec in br.bridges:
		var pts: PackedVector3Array = vox.token_points(int(rec["from_id"]), int(rec["to_id"]), Callable())
		if pts.size() < 2:
			empty += 1
			continue
		for c: Vector2i in rec["cells"]:
			var found := false
			var want := float(br.floor_at(c)) * vs
			for p in pts:
				if roundi(p.x) == c.x and roundi(p.z) == c.y and absf(p.y - want) < 0.0001:
					found = true
			if found:
				covered += 1
		var slack := float(BridgeCfg.MIN_CLEARANCE + BridgeCfg.STONE_RISE + 4) * vs
		for i in range(1, pts.size()):
			var flat := Vector2(pts[i].x - pts[i - 1].x, pts[i].z - pts[i - 1].z).length()
			if absf(pts[i].y - pts[i - 1].y) > maxf(flat, vs) + slack + 0.0001:
				steep += 1
	fails += _check(tag + "tokens traverse every bridge / ford (%d without points, %d steep, %d cells walked)" % [empty, steep, covered], empty == 0 and steep == 0)
	# Decor keeps props off the path columns.
	ter.set_meta("height_sampler", null)
	var cells: Dictionary = DecorScript._path_cells(vox, ter.x0, ter.z0)
	var missing := 0
	for k in range(0, vox.cols.size(), PathVoxScript.STRIDE):
		if not cells.has(Vector2i(vox.cols[k] / vt.cell_vox + ter.x0, vox.cols[k + 1] / vt.cell_vox + ter.z0)):
			missing += 1
	fails += _check(tag + "decor path cells cover every plan column (%d missing)" % missing, missing == 0)
	ter.free()
	return fails
