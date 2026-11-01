extends RefCounted
## The rival action set (rival spec v2 4.4), bound to the brain's relevant targets. Static. Costs in expected rounds + risk.
## Travel from where the plan currently is: exact (danger-weighted path cost / EXPECTED_ROLL) from the rival's own space, else the straight
## map distance between the two places (an estimate; the tactical layer finds the real path).
const GoapAction = preload("res://scripts/run/rival/goap/goap_action.gd")
const Power = preload("res://scripts/run/rival/power.gd")
const R = preload("res://data/run/rival_tuning.gd")

const SPACE_LEN := 4.5   # world units between spaces (fog cfg SEG_SPACING)

static func build(ctx: Dictionary) -> Array:
	var out: Array = []
	var t: Dictionary = ctx["targets"]
	var b = ctx["b"]
	var pers = ctx["pers"]
	var here: int = ctx["here"]
	var dist: Dictionary = ctx["dist"]
	var travel := func(from: int, to: int) -> float:
		if from == here:
			return float(dist.get(to, 999.0)) / R.EXPECTED_ROLL
		var pa: Vector2 = b.pos(from)
		var pb: Vector2 = b.pos(to)
		if pa == Vector2.INF or pb == Vector2.INF:
			return 30.0
		return (absf(pa.x - pb.x) + absf(pa.y - pb.y)) / SPACE_LEN * 1.3 / R.EXPECTED_ROLL
	var pwin: Callable = ctx["pwin"]
	var hp_factor := [0.35, 0.7, 1.0]
	var all_targets := {}
	for k in ["safe", "shops", "fights", "minibosses", "elites", "boss", "gate", "loot", "rivals", "locks"]:
		for sid: int in t[k]:
			all_targets[sid] = true
	# travel_to
	for sid: int in all_targets:
		if not dist.has(sid):
			continue   # it knows no way there
		var a := GoapAction.new()
		a.name = &"travel_to"
		a.target = sid
		a.label = "travel_to %d" % sid
		a.valid = func(s: Dictionary) -> bool: return int(s["at"]) != sid
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["at"] = sid
			return n
		a.cost_fn = func(s: Dictionary) -> float: return travel.call(int(s["at"]), sid)
		out.append(a)
	# explore_toward (frontier)
	for sid: int in t["frontier"]:
		var a := GoapAction.new()
		a.name = &"explore_toward"
		a.target = sid
		a.label = "explore_toward %d" % sid
		a.valid = func(s: Dictionary) -> bool: return int(s["explored"]) == 0
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["at"] = sid
			n["explored"] = 1
			# Optimistic (4.6): exploring may turn up a lord; the plan can then fight it.
			n["found_lord"] = true
			return n
		a.cost_fn = func(s: Dictionary) -> float: return travel.call(int(s["at"]), sid) + R.EXPLORE_PENALTY
		out.append(a)
	# rest
	for sid: int in t["safe"]:
		var a := GoapAction.new()
		a.name = &"rest"
		a.target = sid
		a.label = "rest %d" % sid
		a.cost = 0.5
		a.valid = func(s: Dictionary) -> bool: return int(s["at"]) == sid and (int(s["hp"]) < 2 or int(s["flask"]) < int(s["flask_max"]))
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["hp"] = 2
			n["flask"] = n["flask_max"]
			return n
		out.append(a)
	# fight_room (battle rooms, elites, lords, the boss)
	var kinds := {}
	for sid: int in t["fights"]:
		kinds[sid] = &"battle"
	for sid: int in t["elites"]:
		kinds[sid] = &"elite"
	for sid: int in t["minibosses"]:
		kinds[sid] = &"miniboss"
	for sid: int in t["boss"]:
		kinds[sid] = &"boss"
	for sid: int in kinds:
		var kind: StringName = kinds[sid]
		var depth := int(b.spaces[sid]["depth"]) if b.spaces.has(sid) else 9
		var a := GoapAction.new()
		a.name = &"fight_room"
		a.target = sid
		a.label = "fight_room %s %d" % [kind, sid]
		# Only fights it would start (fight_threshold, 3): plans grow power first instead of gambling the run.
		a.valid = func(s: Dictionary) -> bool:
			if int(s["at"]) != sid or (s["cleared"] as Array).has(sid) or (kind == &"boss" and int(s["sigils"]) < 2):
				return false
			return float(pwin.call(kind, depth, float(s["power"]) * hp_factor[int(s["hp"])])) >= pers.fight_threshold
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			var c: Array = (n["cleared"] as Array).duplicate()
			c.append(sid)
			c.sort()
			n["cleared"] = c
			n["hp"] = maxi(int(n["hp"]) - 1, 0)
			n["power"] = float(n["power"]) * (1.0 + R.POWER_UP_GROWTH)
			n["gold"] = int(n["gold"]) + 20
			if kind == &"miniboss":
				n["sigils"] = int(n["sigils"]) + 1
			if kind == &"elite":
				n["elites"] = int(n["elites"]) + 1
			if kind == &"boss":
				n["boss_dead"] = true
			return n
		a.cost_fn = func(s: Dictionary) -> float:
			var p := float(pwin.call(kind, depth, float(s["power"]) * hp_factor[int(s["hp"])]))
			return 1.0 + (1.0 - p) * R.LOSS_WEIGHT * pers.risk_aversion
		out.append(a)
	# buy / recruit
	for sid: int in t["shops"]:
		var a := GoapAction.new()
		a.name = &"buy"
		a.target = sid
		a.label = "buy %d" % sid
		a.cost = 0.3
		a.valid = func(s: Dictionary) -> bool: return int(s["at"]) == sid and int(s["gold"]) >= R.GEAR_PRICE_EST and int(s["bought"]) == 0
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["gold"] = int(n["gold"]) - R.GEAR_PRICE_EST
			n["power"] = float(n["power"]) * 1.08
			n["bought"] = 1
			return n
		out.append(a)
		var r := GoapAction.new()
		r.name = &"recruit"
		r.target = sid
		r.label = "recruit %d" % sid
		r.cost = 0.3
		r.valid = func(s: Dictionary) -> bool: return int(s["at"]) == sid and int(s["gold"]) >= 55 and int(s["party"]) < 5 and int(s["recruited"]) == 0
		r.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["gold"] = int(n["gold"]) - 55
			n["party"] = int(n["party"]) + 1
			n["power"] = float(n["power"]) * 1.35
			n["recruited"] = 1
			return n
		out.append(r)
	# claim loot (an exact landing is not certain: costed a little)
	for sid: int in t["loot"]:
		var a := GoapAction.new()
		a.name = &"claim"
		a.target = sid
		a.label = "claim %d" % sid
		a.cost = 0.5
		a.valid = func(s: Dictionary) -> bool: return int(s["at"]) == sid and int(s["looted"]) == 0
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["looted"] = 1
			n["gold"] = int(n["gold"]) + 15
			return n
		out.append(a)
	# fight_rival
	for sid: int in t["rivals"]:
		var sg: Dictionary = t["rival_info"][sid]
		var a := GoapAction.new()
		a.name = &"fight_rival"
		a.target = sid
		a.label = "fight_rival %s" % sg["name"]
		a.valid = func(s: Dictionary) -> bool: return int(s["at"]) == sid and int(s["beaten"]) == 0
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["beaten"] = 1
			n["gold"] = int(n["gold"]) + maxi(int(sg["gold"]), 0)
			n["sigils"] = int(n["sigils"]) + maxi(int(sg["sigils"]), 0)
			n["hp"] = maxi(int(n["hp"]) - 1, 0)
			return n
		a.cost_fn = func(s: Dictionary) -> float:
			var p := Power.p_win(float(s["power"]) * hp_factor[int(s["hp"])], maxf(float(sg["power"]), 1.0)) if float(sg["power"]) > 0.0 else 0.5
			return 1.0 + (1.0 - p) * R.LOSS_WEIGHT * pers.risk_aversion
		out.append(a)
	# open_lock (requirement met, standing at it)
	for sid: int in t["locks"]:
		var a := GoapAction.new()
		a.name = &"open_lock"
		a.target = sid
		a.label = "open_lock %d" % sid
		a.cost = 0.1
		a.valid = func(s: Dictionary) -> bool: return int(s["at"]) == sid and int(s["opened"]) == 0
		a.apply = func(s: Dictionary) -> Dictionary:
			var n := s.duplicate()
			n["opened"] = 1
			return n
		out.append(a)
	# use_flask
	var f := GoapAction.new()
	f.name = &"use_flask"
	f.label = "use_flask"
	f.cost = 0.1
	f.valid = func(s: Dictionary) -> bool: return int(s["flask"]) > 0 and int(s["hp"]) < 2
	f.apply = func(s: Dictionary) -> Dictionary:
		var n := s.duplicate()
		n["hp"] = int(n["hp"]) + 1
		n["flask"] = int(n["flask"]) - 1
		return n
	out.append(f)
	return out
