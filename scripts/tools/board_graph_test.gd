extends SceneTree
## godot --headless -s res://scripts/tools/board_graph_test.gd [-- <seed> <seed> ...]
## B1 (overworld-board-design-v5.md 3.7 / 17), data only, no terrain: per seed (20 by default)
##  - BoardGenerator.validate() is empty (free path, reachability, archetype pairs, spurs, minibosses, shortcut sides, locks, adapter);
##  - determinism: the same seed builds the same graph hash;
##  - the RunMap adapter: every road edge is in exactly one next_ids (or HUB -> layers[0]), castle elite layers as map_generator builds them.
## Prints one summary line per seed (rooms, edges by kind, locks, areas). Expect FAILS 0.
const BoardGen = preload("res://scripts/run/board/board_generator.gd")
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")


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


func _build(sd: int) -> BoardGraph:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	return BoardGen.generate(rng)


func _hash(g: BoardGraph) -> int:
	var flat: Array = []
	for n in g.nodes:
		flat.append([n.id, n.type, n.uv, n.board_depth, n.layer, n.col, n.next_ids, n.biome, n.site_key])
	for e in g.edges:
		flat.append([e.a, e.b, e.kind, e.open_side, e.lock_id])
	flat.append(var_to_str(g.locks))
	return hash(var_to_str(flat))


func _seed_checks(sd: int) -> int:
	var fails := 0
	var g := _build(sd)
	var errs: Array[String] = BoardGen.validate(g)
	for line in errs:
		print("FAIL seed %d: %s" % [sd, line])
	fails += errs.size()
	if _hash(g) != _hash(_build(sd)):
		print("FAIL seed %d: not deterministic" % sd)
		fails += 1
	# Adapter: road edges vs next_ids / layers[0].
	var want := {}
	for e in g.edges:
		if e.is_road():
			want[Vector2i(mini(e.a, e.b), maxi(e.a, e.b))] = true
	var have := {}
	for n in g.nodes:
		for t in n.next_ids:
			have[Vector2i(n.id, t)] = true
	for t in g.layers[0]:
		have[Vector2i(BoardGraph.HUB_ID, t)] = true
	if want.size() != have.size():
		print("FAIL seed %d: adapter %d road edges vs %d next_ids" % [sd, want.size(), have.size()])
		fails += 1
	for l in range(RunTuning.LAYERS, RunTuning.BOSS_LAYER):
		if (g.layers[l] as Array).size() != RunTuning.CASTLE_ELITES[l - RunTuning.LAYERS]:
			print("FAIL seed %d: castle layer %d has %d elites" % [sd, l, (g.layers[l] as Array).size()])
			fails += 1
	var kinds := PackedInt32Array()
	kinds.resize(BoardGraph.EDGE_NAMES.size())
	for e in g.edges:
		kinds[e.kind] += 1
	var by := PackedStringArray()
	for k in kinds.size():
		by.append("%s %d" % [BoardGraph.EDGE_NAMES[k], kinds[k]])
	var area_kinds := PackedStringArray()
	for a in g.areas:
		area_kinds.append(String(a["kind"]))
	print("seed %d: %d rooms, %s, %d locks, areas %s" % [sd, g.nodes.size(), ", ".join(by), g.locks.size(), " ".join(area_kinds)])
	return fails
