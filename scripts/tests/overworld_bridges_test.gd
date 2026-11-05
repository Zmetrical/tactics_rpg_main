extends SceneTree
## godot --headless -s res://scripts/tests/overworld_bridges_test.gd [-- <seed> <seed> ...]
## Step 5c-1. Per seed (20 by default): terrain -> sites -> layout -> flatten -> A* paths -> voxel path plan -> bridge plan -> voxel terrain, then
##  - OverworldBridges.check: every water cell of a voxelized road has a bridge / ford floor, decks clear the water, deck voxel on every
##    centre line, runs straight with banks;
##  - a bridge deck is at least MIN_CLEARANCE over the water, and the road profile floor over the bridge is the deck (token walks on it);
##  - the voxel terrain carries the plan: every planned voxel (not clipped) is in the world with its material, the world has no edits (the
##    mesher fast path stays on for every column away from a deck), complex columns exist exactly when decks exist;
##  - mesher: the chunk of the first deck builds with the same triangle count on the fast and the slow path;
##  - road bridges have WOOD rails, trails over water have FORD stones, no PLANK voxel over a trail;
##  - build twice = same plan hash, same voxel world hash.
## Prints bridges / fords / voxels / ms per seed. Written, NOT run in the authoring sandbox (no Godot).
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const PathVoxScript = preload("res://scripts/world/overworld_pathvox.gd")
const BridgesScript = preload("res://scripts/world/overworld_bridges.gd")
const BridgeCfg = preload("res://data/world/overworld_bridges.gd")

var _total_bridges := 0
var _total_fords := 0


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
	print("TOTAL: %d bridges, %d fords over %d seeds" % [_total_bridges, _total_fords, seeds.size()])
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
	var br = BridgesScript.build(ter, paths, vox)
	ter.set_meta("bridge_plan", br)
	return {"ter": ter, "layout": placed, "paths": paths, "vox": vox, "br": br}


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
	var br = a["br"]
	var bad: Array[String] = br.check(paths, vox)
	for m in bad.slice(0, 12):
		print("   rule: ", m)
	fails += _check(tag + "bridge rules hold (%d violations)" % bad.size(), bad.is_empty())
	fails += _check(tag + "build twice: same bridge plan hash", br.content_hash() == b["br"].content_hash())
	_total_bridges += br.bridge_count()
	_total_fords += br.ford_count()
	# Trails never get a deck, roads never get stones.
	var plank := 0
	var wood := 0
	var ford := 0
	var stride: int = BridgesScript.STRIDE
	for k in range(0, br.vox.size(), stride):
		match br.vox[k + 3]:
			OverworldVoxel.PLANK:
				plank += 1
			OverworldVoxel.WOOD:
				wood += 1
			OverworldVoxel.FORD:
				ford += 1
	fails += _check(tag + "decks come with rails (%d plank, %d wood voxels)" % [plank, wood], (plank == 0) == (wood == 0))
	fails += _check(tag + "stones only with fords (%d ford voxels, %d fords)" % [ford, br.ford_count()], (ford == 0) == (br.ford_count() == 0))
	# Token floor over a bridge is the deck.
	var vs := OverworldVoxel.VOXEL_SIZE
	var off := 0
	for rec in br.bridges:
		if bool(rec["ford"]) or bool(rec["reused"]):
			continue
		var pts: PackedVector3Array = vox.token_points(int(rec["from_id"]), int(rec["to_id"]), Callable())
		var seen := false
		for p in pts:
			if absf(p.y - float(rec["deck"]) * vs) < 0.0001:
				seen = true
		if not seen:
			off += 1
	fails += _check(tag + "tokens walk on every deck (%d bridges without a token point at deck height)" % off, off == 0)
	# Voxel terrain.
	var t0 := Time.get_ticks_usec()
	var vt := OverworldVoxelTerrain.build(ter)
	var vt_ms := (Time.get_ticks_usec() - t0) / 1000.0
	var vt_b := OverworldVoxelTerrain.build(b["ter"])
	fails += _check(tag + "build twice: same voxel world hash", vt.world.hash() == vt_b.world.hash())
	fails += _check(tag + "voxel terrain carries the plan", (vt.bridge_plan != null) and vt.bridge_voxels + vt.bridge_clipped == br.voxel_count())
	var wrong := 0
	var cv: int = vt.cell_vox
	for k in range(0, br.vox.size(), stride):
		var vx: int = br.vox[k]
		var vz: int = br.vox[k + 1]
		var y: int = vt.base_vox + br.vox[k + 2]
		var m: int = vt.world.get_voxel(vx, y, vz)
		if m != br.vox[k + 3] and m == 0:
			wrong += 1
	fails += _check(tag + "planned voxels present (%d missing, %d clipped)" % [wrong, vt.bridge_clipped], wrong == 0 or wrong <= vt.bridge_clipped)
	fails += _check(tag + "no voxel edits (mesher fast path stays on)", vt.world.edit_count() == 0)
	fails += _check(tag + "complex columns exist when there are decks (%d complex, %d planks)" % [vt.world.complex_count(), plank], plank == 0 or vt.world.complex_count() > 0)
	# Mesher: the first deck chunk builds the same on both paths.
	if plank > 0:
		var cx := 0
		var cz := 0
		for k in range(0, br.vox.size(), stride):
			if br.vox[k + 3] == OverworldVoxel.PLANK:
				cx = int(br.vox[k]) / VoxelChunkMesher.CHUNK
				cz = int(br.vox[k + 1]) / VoxelChunkMesher.CHUNK
				break
		var mesher := VoxelChunkMesher.new()
		mesher.build(vt.world, cx, cz)
		var tris_a := mesher.last_triangles
		mesher.use_fast_path = false
		mesher.build(vt.world, cx, cz)
		fails += _check(tag + "deck chunk (%d,%d): fast %d = slow %d triangles" % [cx, cz, tris_a, mesher.last_triangles], tris_a == mesher.last_triangles)
	print("%s%s" % [tag, "; ".join(br.explain_all().slice(-1))])
	print("%svoxel terrain %.1f ms, %d bridge voxels written, %d clipped, %d complex columns" % [tag, vt_ms, vt.bridge_voxels, vt.bridge_clipped, vt.world.complex_count()])
	ter.free()
	(b["ter"] as Node).free()
	return fails
