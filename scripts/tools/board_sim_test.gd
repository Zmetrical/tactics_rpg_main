extends "res://scripts/tools/board_world_test.gd"
## B9 (overworld-board-design-v5.md 17): headless pacing sim on the real board (same pipeline as board_world_test.gd), then SIM_RUNS races
## per seed: the three rivals plus a greedy bot with the player's starting party from the HUB, every battle auto-resolved (power.gd),
## wandering groups on. A race ends when someone kills the boss, or at MAX_ROUNDS.
## Run: SEEDS=1,2 SIM_RUNS=20 godot --headless -s res://scripts/tools/board_sim_test.gd
## Reports: rounds to the boss kill (median / p10 / p90), winners, how each actor went out, Sigils taken per spur, shortcuts / lift / skip /
## locks opened, spaces consumed, wandering fights. FAIL only when nothing ever runs (a race with no move) or a script error.
const BoardAI = preload("res://scripts/run/board/board_ai.gd")
const BoardState = preload("res://scripts/run/board/board_state.gd")
const Rules = preload("res://scripts/run/board/board_rules.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")

const MAX_ROUNDS := 120


func _after_spaces(g: BoardGraph, sd: int) -> void:
	var runs := int(OS.get_environment("SIM_RUNS")) if OS.get_environment("SIM_RUNS").is_valid_int() else 10
	var finish: Array[int] = []
	var wins := {}
	var outs := {}
	var sigil_rounds: Array[int] = []
	var opened := {"shortcut": 0, "lift": 0, "lock": 0}
	var consumed := 0
	var gate_rounds: Array[int] = []
	var total_ms := 0.0
	var goals_by := {}          # name -> {goal: count}
	var exits := {}             # name -> Array[int] rounds to leave the spawn spur
	var rounds_played := 0
	for run in runs:
		var st := BoardState.new()
		st.setup(3, -1)
		st.space = -1
		BoardAI.spawn_rivals(g, st, sd * 1000 + run)
		var bot = BoardAI.spawn_bot(g, st, "Bot", Color.BLUE, RunTuning.STARTING_PARTY, g.room_space[BoardGraph.HUB_ID], sd * 1000 + run)
		var first_gate := -1
		var first_sigil := -1
		while st.race_over == "" and st.round <= MAX_ROUNDS:
			var t0 := Time.get_ticks_usec()
			BoardAI.run_round(g, st, sd * 1000 + run)
			total_ms += (Time.get_ticks_usec() - t0) / 1000.0
			rounds_played += 1
			for a in st.actors:
				if a.kind == &"rival" and first_sigil < 0 and a.sigils() > 0:
					first_sigil = st.round
				if a.kind == &"rival" and first_gate < 0 and g.is_room_space(a.space) and g.space_node(a.space) == g.castle_gate_id:
					first_gate = st.round
			if st.live_actors(&"rival").is_empty():
				break
			st.round += 1
		if st.race_over != "":
			finish.append(st.round)
			var who := st.race_over.trim_prefix("Rival ").trim_suffix(" claimed the throne.")
			wins[who] = int(wins.get(who, 0)) + 1
		else:
			wins["nobody"] = int(wins.get("nobody", 0)) + 1
		if first_sigil > 0:
			sigil_rounds.append(first_sigil)
		if first_gate > 0:
			gate_rounds.append(first_gate)
		for a in st.actors:
			if a.kind == &"rival":
				var why: String = a.out_reason if a.out else "still racing"
				var key := why
				outs[key] = int(outs.get(key, 0)) + 1
		for k: int in st.opened_locks:
			if k <= Rules.PASSAGE_KEY:
				var e: BoardGraph.BoardEdge = g.edges[Rules.PASSAGE_KEY - k]
				opened["lift" if e.kind == BoardGraph.EdgeKind.LIFT else "shortcut"] += 1
			else:
				opened["lock"] += 1
		consumed += st.consumed_spaces.size()
		for a in st.actors:
			if a.kind != &"rival" or a.brain == null:
				continue
			if not goals_by.has(a.name):
				goals_by[a.name] = {}
				exits[a.name] = []
			for k in a.brain.goal_counts:
				goals_by[a.name][k] = int(goals_by[a.name].get(k, 0)) + int(a.brain.goal_counts[k])
			if a.spur_exit_round > 0:
				(exits[a.name] as Array).append(a.spur_exit_round)
	var pk := PackedStringArray()
	for k in BoardAI.prof:
		pk.append("%s %.0f" % [k, float(BoardAI.prof[k])])
	print("  AI ms by kind: %s" % ", ".join(pk))
	const BrainScript = preload("res://scripts/run/rival/rival_brain.gd")
	var bk := PackedStringArray()
	for k in BrainScript.prof:
		bk.append("%s %.0f" % [k, float(BrainScript.prof[k])])
	print("  planning ms: %s; %d replans" % [", ".join(bk), BrainScript.replans])
	var tm: Array = BrainScript.think_ms.duplicate()
	tm.sort()
	if not tm.is_empty():
		print("  think ms per rival turn: median %.2f, p99 %.2f (budget 5)" % [tm[tm.size() / 2], tm[mini(tm.size() - 1, tm.size() * 99 / 100)]])
	for n in goals_by:
		var gl := PackedStringArray()
		var tot := 0
		for k in goals_by[n]:
			tot += int(goals_by[n][k])
		var keys: Array = goals_by[n].keys()
		keys.sort_custom(func(x, y) -> bool: return int(goals_by[n][x]) > int(goals_by[n][y]))
		for k in keys.slice(0, 5):
			gl.append("%s %d%%" % [String(k), roundi(100.0 * float(goals_by[n][k]) / float(maxi(tot, 1)))])
		var ex: Array = exits[n]
		ex.sort()
		print("  %s goals: %s; leaves its spur in round %s" % [n, ", ".join(gl), str(ex[ex.size() / 2]) if not ex.is_empty() else "-"])
	if rounds_played == 0:
		_fail("seed %d: no round ran" % sd)
	print("  sim %d races: boss killed in %d (rounds %s), winners %s" % [runs, finish.size(), _spread(finish), str(wins)])
	print("  first Sigil round %s, first at the castle gate %s" % [_spread(sigil_rounds), _spread(gate_rounds)])
	print("  how rivals ended: %s" % str(outs))
	print("  opened per race: %s; spaces consumed per race %.1f; AI phase %.2f ms per round" % [str(opened), float(consumed) / float(maxi(runs, 1)),
			total_ms / float(maxi(rounds_played, 1))])


static func _spread(a: Array[int]) -> String:
	if a.is_empty():
		return "-"
	var s := a.duplicate()
	s.sort()
	return "median %d, p10 %d, p90 %d" % [s[s.size() / 2], s[s.size() / 10], s[mini(s.size() - 1, s.size() * 9 / 10)]]
