extends "res://scripts/tools/board_world_test.gd"
## godot --headless -s res://scripts/tools/rival_fairness_test.gd  (rival spec v2 13.2; SEEDS=1 by default). Expect FAILS 0.
## 1. Nothing under scripts/run/rival/ mentions board_state.gd, board_graph.gd, BoardGraph or BoardState (the brain reads only its BeliefMap).
## 2. On the real board (board_world_test.gd pipeline), 40 rounds of the AI phase: every target a rival's brain picks is a space its own
##    beliefs know (explore targets are known frontier spaces), and every space in a belief was within VISION of that rival at some point.
const BoardAI = preload("res://scripts/run/board/board_ai.gd")
const BoardState = preload("res://scripts/run/board/board_state.gd")
const R = preload("res://data/run/rival_tuning.gd")
const ROOT := "res://scripts/run/rival"
const BAD: Array[String] = ["board_state.gd", "board_graph.gd", "BoardGraph", "BoardState"]


func _initialize() -> void:
	var files := _files(ROOT)
	for f in files:
		var text := FileAccess.get_file_as_string(f)
		for bad in BAD:
			if text.contains(bad):
				_fail("%s mentions %s" % [f, bad])
	print("rival scripts checked for board imports: %d files" % files.size())
	super._initialize()


func _after_spaces(g: BoardGraph, sd: int) -> void:
	var st := BoardState.new()
	st.setup(3, -1)
	BoardAI.spawn_rivals(g, st, sd)
	var seen := {}   # actor id -> {space: true} everything within VISION of it, ever
	var targets := 0
	for r in 40:
		for a in st.live_actors(&"rival"):
			_mark_seen(g, seen, a.id, a.space)
		for mv: Dictionary in BoardAI.run_round(g, st, sd):
			for sid: int in mv["path"]:
				_mark_seen(g, seen, int(mv["id"]), sid)
		for a in st.actors:
			if a.kind != &"rival":
				continue
			var t: int = a.brain.target
			if t >= 0:
				targets += 1
				if not a.belief.spaces.has(t):
					_fail("round %d: %s targets space %d it does not know" % [st.round, a.name, t])
			for sid: int in a.belief.spaces:
				if not (seen[a.id] as Dictionary).has(sid) and not _tipped(a, sid):
					var sp = g.spaces[sid]
					_fail("round %d: %s believes in space %d it never saw (node %d, edge %d %s, dropped %s, room %s)" % [st.round, a.name, sid, sp.node,
							sp.edge, BoardGraph.EDGE_NAMES[g.edges[sp.edge].kind] if sp.edge >= 0 else "-", str(sp.dropped), str(g.is_room_space(sid))])
					break
		st.round += 1
	print("  fairness: %d brain targets checked over 40 rounds" % targets)


func _tipped(a, sid: int) -> bool:
	for eid in a.belief.edges:
		var e: Dictionary = a.belief.edges[eid]
		if int(e["a"]) == sid or int(e["b"]) == sid:
			return true
	return false


func _mark_seen(g: BoardGraph, seen: Dictionary, id: int, at: int) -> void:
	if not seen.has(id):
		seen[id] = {}
	var mine: Dictionary = seen[id]
	var visit := {at: true}
	var frontier: Array[int] = [at]
	mine[at] = true
	for k in R.VISION:
		var nxt: Array[int] = []
		for c in frontier:
			for n in g.neighbours(c):
				if not visit.has(n):
					visit[n] = true
					mine[n] = true
					nxt.append(n)
		frontier = nxt


func _files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir + "/" + d))
	return out
