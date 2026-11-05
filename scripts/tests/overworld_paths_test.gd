extends SceneTree
## godot --headless -s res://scripts/tests/overworld_paths_test.gd [-- <seed> <seed> ...]
## Step 5a. Per seed (20 by default): terrain -> sites -> layout of the sites -> flatten -> A* paths, then
##  - every RunMap edge (+ START -> each layer-0 node) has exactly one road, routed by A* (no fallback corridor, none failed);
##  - OverworldPaths.check: door to door, one orthogonal step at a time (no diagonals), inside land, never inside a foreign footprint,
##    water only under straight bridges <= the relaxed span with banks within BRIDGE_MAX_DH, rise <= MAX_STAIR_RISE except kind LONG,
##    class = TRAIL for every edge (wide roads removed);
##  - the boss (mesa top) edge and every edge of a node on a mesa are listed with their stairs / long rises;
##  - the layout after apply_to: roads = the routed roads, every road id pair present, doors per room, bounds cover every path cell;
##  - build twice = same paths hash, same layout hash.
## Prints A* ms per edge (slowest) and totals per seed. Long rises (kind LONG) are counted, not failed: step 5c turns them into tunnels.
const Layout = preload("res://scripts/world/overworld_layout.gd")
const Terrain = preload("res://scripts/world/overworld_terrain.gd")
const MapGen = preload("res://scripts/world/map_generator.gd")
const SitesScript = preload("res://scripts/world/overworld_sites.gd")
const FlatScript = preload("res://scripts/world/overworld_flatten.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const Debug = preload("res://scripts/world/debug/overworld_debug.gd")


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


## One full placement: terrain, sites, layout of the sites, flatten, paths. The terrain node is in the dictionary (free it).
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
	var flat = FlatScript.apply(ter, sites, sd)
	var paths = PathsScript.route(ter, map, placed, sd)
	paths.apply_to(placed)
	return {"ter": ter, "sites": sites, "flat": flat, "layout": placed, "paths": paths}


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
	var placed = a["layout"]
	var paths = a["paths"]
	var edge_count := 0
	for n in map.nodes:
		edge_count += n.next_ids.size()
	edge_count += map.layers[0].size()
	fails += _check(tag + "every node + START has a site", sites.sites.size() == map.nodes.size() + 1 and sites.failed.is_empty())
	# One road per edge, all by A*.
	fails += _check(tag + "one road per edge (%d of %d)" % [paths.roads.size(), edge_count], paths.roads.size() == edge_count)
	fails += _check(tag + "all edges routed by A* (%d of %d, %d failed)" % [paths.routed_count(), edge_count, paths.failed.size()],
			paths.routed_count() == edge_count and paths.failed.is_empty())
	var seen := {}
	for r in paths.roads:
		seen[Vector2i(r["from_id"], r["to_id"])] = true
	var all_edges := true
	for n in map.nodes:
		for nid in n.next_ids:
			all_edges = all_edges and seen.has(Vector2i(n.id, nid))
	for id in map.layers[0]:
		all_edges = all_edges and seen.has(Vector2i(-1, id))
	fails += _check(tag + "every RunMap edge has its road", all_edges)
	# Rules.
	var bad: Array[String] = paths.check(ter, map)
	for m in bad.slice(0, 12):
		print("   rule: ", m)
	fails += _check(tag + "path rules hold (%d violations)" % bad.size(), bad.is_empty())
	# Layout after apply_to.
	fails += _check(tag + "layout.roads = routed roads", placed.roads.size() == paths.roads.size() and placed.failed.is_empty())
	var doors_ok := true
	for id in sites.sites:
		doors_ok = doors_ok and placed.doors.has(id) and not (placed.doors[id] as Array).is_empty()
	fails += _check(tag + "doors per room", doors_ok)
	var bounds_ok := true
	for r in placed.roads:
		for p: Vector2 in r["points"]:
			bounds_ok = bounds_ok and placed.bounds.grow(0.001).has_point(p)
	fails += _check(tag + "layout bounds cover every path cell", bounds_ok)
	# Determinism.
	fails += _check(tag + "build twice: same paths hash", paths.content_hash() == b["paths"].content_hash())
	fails += _check(tag + "build twice: same layout hash", Debug.hash_layout(placed) == Debug.hash_layout(b["layout"]))
	# Report: timing, classes, hard edges.
	var roads_n := 0
	var trails_n := 0
	var stairs := 0
	var bridges := 0
	var longs := 0
	var slow_ms := 0.0
	var slow_edge := ""
	var total_ms := 0.0
	for e in paths.edges:
		if int(e["class"]) == PathsScript.CLASS_ROAD:
			roads_n += 1
		else:
			trails_n += 1
		stairs += int(e["stairs"])
		bridges += int(e["bridges"])
		longs += int(e["long_cells"])
		total_ms += float(e["ms"])
		if float(e["ms"]) > slow_ms:
			slow_ms = float(e["ms"])
			slow_edge = "%d -> %d (pass %d, %s, %d expanded)" % [e["from_id"], e["to_id"], e["pass"], e["box"], e["expanded"]]
	print("%s%d roads, %d trails, %d stair cells, %d bridges, %d long-rise cells, A* %.1f ms total, slowest %.1f ms %s" % [
			tag, roads_n, trails_n, stairs, bridges, longs, total_ms, slow_ms, slow_edge])
	for e in paths.edges:
		var id_a: int = e["from_id"]
		var id_b: int = e["to_id"]
		var on_mesa := false
		for id in [id_a, id_b]:
			if id >= 0 or id == -1:
				on_mesa = on_mesa or bool(a["flat"].traits(id).get("on_mesa", false))
		if on_mesa or int(e["long_cells"]) > 0 or int(e["pass"]) > 0:
			print("   %sedge %d -> %d %s%s: len %d, stairs %d, bridges %d, long %d, pass %d" % [tag, id_a, id_b, PathsScript.CLASS_NAMES[int(e["class"])],
					" (mesa end)" if on_mesa else "", e["len"], e["stairs"], e["bridges"], e["long_cells"], e["pass"]])
	ter.free()
	(b["ter"] as Node).free()
	return fails
