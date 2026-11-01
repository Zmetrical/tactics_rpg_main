extends RefCounted
## Gets a run ready for exploration (docs/exploration_mode.md 5.1, 15): the ExploreWorld (user:// cache, else the 25 s pipeline),
## the board graph (RunState.map; spaces restored from the cache), the BoardState (RunState.board: hub space, flask, rivals and
## bands spawned) and the ExploreState (RunState.explore, standing in the HUB). Static; the view awaits ensure().
const BoardGen = preload("res://scripts/run/board/board_generator.gd")
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const BoardState = preload("res://scripts/run/board/board_state.gd")
const BoardAI = preload("res://scripts/run/board/board_ai.gd")
const Pipeline = preload("res://scripts/explore/explore_pipeline.gd")
const World = preload("res://scripts/explore/explore_world.gd")
const ExploreState = preload("res://scripts/explore/explore_state.gd")
const Tune = preload("res://data/run/explore_tuning.gd")
const RunSave = preload("res://scripts/explore/run_save.gd")


static func ready_now() -> bool:
	return RunState.get("explore_world") != null and RunState.get("explore") != null and RunState.map != null


## Builds whatever is missing. `on_slow` is called (and two frames awaited) before the pipeline runs, so the view can show a notice.
static func ensure(tree: SceneTree, on_slow: Callable) -> bool:
	if ready_now():
		BoardAI.tick_mode = true
		RunState.board.ticks_per_round = Tune.ROUNDS_TO_TICKS
		RunSave.restore_actors(RunState.map, RunState.board)   # a loaded save whose world the prebuild made
		return true
	var seed: int = RunState.seed
	var t0 := Time.get_ticks_msec()
	var w = RunState.explore_world
	var g = RunState.map if w != null else null   # the prebuild (run_map_view) made both from the island it keeps for M
	if w == null:
		w = World.load_cache(seed)
	if w != null and g == null:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		g = BoardGen.generate(rng)
		if not w.restore_spaces(g):
			w = null
	if w == null:
		if on_slow.is_valid():
			on_slow.call()
		await tree.process_frame
		await tree.process_frame
		var pipe: Dictionary = Pipeline.run(seed)
		if not pipe["ok"]:
			if pipe.get("terrain") is Node:
				(pipe["terrain"] as Node).free()
			push_error("explore: world pipeline failed for seed %d: %s" % [seed, pipe["why"]])
			return false
		g = pipe["graph"]
		w = World.build(pipe, seed)
		(pipe["terrain"] as Node).free()
		var broken := 0
		for line: String in w.problems:
			print(line)
			if not line.begins_with("explore: fallback"):
				broken += 1
		if broken > 0:
			push_warning("explore: %d world problem(s); not cached" % broken)
		else:
			var err: Error = w.save_cache()
			if err != OK:
				push_warning("explore: world cache not written (%s)" % error_string(err))
	RunState.map = g
	RunState.explore_world = w
	BoardAI.tick_mode = true
	if RunState.board != null:
		RunSave.restore_actors(g, RunState.board)   # a loaded save: the rivals get their brains back
	if RunState.board == null:
		var st := BoardState.new()
		st.setup(RunState.party.size(), w.hub)
		BoardAI.spawn_rivals(g, st, seed)
		BoardAI._respawn_monsters(g, st, seed)
		RunState.board = st
	RunState.board.ticks_per_round = Tune.ROUNDS_TO_TICKS   # also when the prebuild's map scene made the board
	if RunState.explore == null:
		var ex := ExploreState.new()
		ex.setup(w.hub, RunState.party.size())
		ex.enter(w.hub, -1)
		RunState.explore = ex
		_reveal(w, RunState.board, w.hub)
	print("explore: world ready for seed %d in %d ms (%d locations)" % [seed, Time.get_ticks_msec() - t0, w.locations.size()])
	return true


## Fog bookkeeping (14.1): the location and one location ahead along each of its exits.
static func _reveal(w, board, loc_id: int) -> void:
	board.revealed_spaces[loc_id] = true
	var l = w.location(loc_id)
	if l == null:
		return
	for x in l.exits:
		board.revealed_spaces[x.to] = true


## Moves the run to `to` from `from`: one tick (D7), board space, visit, fog. The caller reloads the exploration scene.
static func travel(from: int, to: int) -> void:
	var board = RunState.board
	board.round += 1
	board.space = to
	RunState.explore.enter(to, from)
	_reveal(RunState.explore_world, board, to)
	world_tick()


## The world moves (13.1): rivals, then wandering bands, one location each; respawns. Lines go to the log and RunState.board.summary.
static func world_tick() -> void:
	var board = RunState.board
	if board.race_over != "":
		return
	var t0 := Time.get_ticks_usec()
	var moves: Array = BoardAI.run_round(RunState.map, board, RunState.seed)
	var lines := PackedStringArray()
	for s: Dictionary in board.summary:
		lines.append(String(s["text"]))
	print("explore: tick %d world (%d moves, %.1f ms): %s" % [board.round, moves.size(), (Time.get_ticks_usec() - t0) / 1000.0, " | ".join(lines)])
	var err := RunSave.save()
	if err != OK:
		push_warning("explore: autosave failed (%s)" % error_string(err))
