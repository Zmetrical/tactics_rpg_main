extends SceneTree
## E7 sim (docs/exploration_mode.md 18): the rival race on exploration ticks, headless. The board graph comes from the explore world
## cache (run the exploration scene once per seed first), BoardAI.tick_mode on, BoardState.ticks_per_round = ROUNDS_TO_TICKS; the
## player stands at the hub (not racing). Reports per seed: first Sigil, castle gate, boss kill / race end tick, rivals out (why),
## band fights, AI time per tick. Reports only.
## Run: godot --headless -s res://scripts/tools/explore_tick_sim.gd        (SEEDS=1,2  TICKS=400)
const BoardGen = preload("res://scripts/run/board/board_generator.gd")
const BoardState = preload("res://scripts/run/board/board_state.gd")
const BoardAI = preload("res://scripts/run/board/board_ai.gd")
const World = preload("res://scripts/explore/explore_world.gd")
const Tune = preload("res://data/run/explore_tuning.gd")


func _initialize() -> void:
	var seeds: Array[int] = [1]
	if OS.get_environment("SEEDS") != "":
		seeds.clear()
		for s in OS.get_environment("SEEDS").split(","):
			seeds.append(int(s))
	var ticks := int(OS.get_environment("TICKS")) if OS.get_environment("TICKS").is_valid_int() else 400
	for sd in seeds:
		_run(sd, ticks)
	quit(0)


func _run(sd: int, ticks: int) -> void:
	var w = World.load_cache(sd)
	if w == null:
		print("sim seed %d: no world cache (open the exploration scene with SEED=%d once)" % [sd, sd])
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var g = BoardGen.generate(rng)
	w.restore_spaces(g)
	BoardAI.tick_mode = true
	var st := BoardState.new()
	st.ticks_per_round = Tune.ROUNDS_TO_TICKS
	st.setup(3, w.hub)
	BoardAI.spawn_rivals(g, st, sd)
	BoardAI._respawn_monsters(g, st, sd)
	var first_sigil := -1
	var gate := -1
	var worst := 0.0
	var total := 0.0
	var outs := PackedStringArray()
	var seen_out := {}
	var t := 0
	while t < ticks and st.race_over == "":
		t += 1
		st.round += 1
		var t0 := Time.get_ticks_usec()
		BoardAI.run_round(g, st, sd)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		worst = maxf(worst, ms)
		total += ms
		for a in st.actors:
			if a.kind != &"rival":
				continue
			if first_sigil < 0 and a.sigils() > 0:
				first_sigil = t
			if gate < 0 and a.space == g.room_space.get(g.castle_gate_id, -2):
				gate = t
			if a.out and not seen_out.has(a.id):
				seen_out[a.id] = true
				outs.append("%s t%d (%s)" % [a.name, t, a.out_reason])
	print("sim seed %d: %d ticks (clock %d), race %s, first Sigil t%d, gate t%d, outs: %s, AI %.1f ms avg / %.1f ms worst" % [sd, t, st.clock(),
			st.race_over if st.race_over != "" else "running", first_sigil, gate, ", ".join(outs) if not outs.is_empty() else "none",
			total / maxf(t, 1), worst])
