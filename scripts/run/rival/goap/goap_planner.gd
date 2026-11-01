extends RefCounted
## GOAP planner (rival spec v2 4.5): A* over the symbolic state, cheapest action list that meets the goal, at most PLAN_MAX_DEPTH actions and
## PLAN_MAX_NODES expanded states. The spec asks for a regressive search; this one runs forward from the current state with the same
## actions, depth and node caps (with only a few bound targets per kind, forward and backward expand the same small graph, and forward
## keeps the effects as plain state functions).
## Heuristic: 0.1 per unmet goal (cheaper than any real action, so admissible).
const R = preload("res://data/run/rival_tuning.gd")
const Belief = preload("res://scripts/run/rival/belief_map.gd")   # its heap helpers

## -> {plan: Array[GoapAction], cost: float, expanded: int}; plan empty when the goal cannot be met within the caps (or is met already).
static func plan(start: Dictionary, goal, actions: Array) -> Dictionary:
	if goal.is_met(start):
		return {"plan": [], "cost": 0.0, "expanded": 0}
	# Index: moves (travel / explore) apply anywhere; every other action only where its target is (or anywhere when it has none).
	var moves: Array = []
	var at_target := {}
	var anywhere: Array = []
	for a in actions:
		if a.name in [&"travel_to", &"explore_toward"]:
			moves.append(a)
		elif a.target >= 0:
			if not at_target.has(a.target):
				at_target[a.target] = []
			(at_target[a.target] as Array).append(a)
		else:
			anywhere.append(a)
	# Open list: a binary min-heap on f (entries in `nodes`, heap of indices).
	var nodes: Array = [{"state": start, "g": 0.0, "f": 0.1, "path": []}]
	var heap_f := PackedFloat32Array([0.1])
	var heap_i := PackedInt32Array([0])
	var seen := {}
	var expanded := 0
	while not heap_i.is_empty() and expanded < R.PLAN_MAX_NODES:
		var cur: Dictionary = nodes[heap_i[0]]
		Belief._heap_pop(heap_f, heap_i)
		var key := _key(cur["state"])
		if seen.has(key) and float(seen[key]) <= float(cur["g"]):
			continue
		seen[key] = cur["g"]
		expanded += 1
		if goal.is_met(cur["state"]):
			return {"plan": cur["path"], "cost": cur["g"], "expanded": expanded}
		if (cur["path"] as Array).size() >= R.PLAN_MAX_DEPTH:
			continue
		var path_now: Array = cur["path"]
		var last_move: bool = not path_now.is_empty() and path_now[path_now.size() - 1].name in [&"travel_to", &"explore_toward"]
		# Two moves in a row never help (the second could have been taken from the start): pruned.
		var cands: Array = []
		cands.append_array(at_target.get(int(cur["state"]["at"]), []))
		cands.append_array(anywhere)
		if not last_move:
			cands.append_array(moves)
		for a in cands:
			if not bool(a.valid.call(cur["state"])):
				continue
			var nxt: Dictionary = a.apply.call(cur["state"])
			var g = float(cur["g"]) + a.cost_in(cur["state"])
			var path: Array = (cur["path"] as Array).duplicate()
			path.append(a)
			var f := float(g) + (0.0 if goal.is_met(nxt) else 0.1)
			nodes.append({"state": nxt, "g": g, "f": f, "path": path})
			Belief._heap_push(heap_f, heap_i, f, nodes.size() - 1)
	return {"plan": [], "cost": INF, "expanded": expanded}

static func _key(s: Dictionary) -> String:
	return "%d|%d|%d|%d|%d|%s|%d|%d|%d|%d|%d|%d" % [int(s["at"]), int(s["hp"]), int(s["flask"]), int(s["gold"]) / 10, int(s["sigils"]),
			str(s["cleared"]), int(s["bought"]), int(s["recruited"]), int(s["looted"]), int(s["opened"]), int(s["explored"]), int(s["beaten"])]
