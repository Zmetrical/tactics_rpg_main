extends RefCounted
## A rival's tactical layer (rival spec v2 section 5): every concrete board choice, made at once (no await) from its BeliefMap, its brain's
## current target and its personality. Static. The board (board_ai.gd) asks; this answers.
const R = preload("res://data/run/rival_tuning.gd")
const T = preload("res://data/run/board_tuning.gd")
const Power = preload("res://scripts/run/rival/power.gd")
const Brain = preload("res://scripts/run/rival/rival_brain.gd")
const Belief = preload("res://scripts/run/rival/belief_map.gd")

## Danger-weighted cost to reach `brain.target` from every space it knows (computed once per turn, from the target outwards).
static func target_field(me, b, brain) -> Dictionary:
	if brain.target < 0:
		return {}
	var pw := Power.party_power(me.party)
	var pwin := func(kind: StringName, depth: int) -> float: return Power.p_win(pw, Power.enemy_power(depth, kind, b.abyss))
	var can_open := func(e: Dictionary) -> bool: return Brain.can_open_lock(me, e)
	return b.paths_from(brain.target, can_open, me.sigils(), pwin, me.personality.risk_aversion)["dist"]

## choose_pre_roll (5.2): flask when critical, or hurt with a blocking fight close; a dice item by distance to the target.
## Returns {flask: member index or -1, dice: StringName}.
static func pre_roll(me, b, brain, field: Dictionary) -> Dictionary:
	var out := {"flask": -1, "dice": &""}
	var band := Brain._hp_band(me)
	var blocker_near := false
	if band == 1:
		for sid: int in b.rooms_of(1, true) + b.rooms_of(5, true):
			var p: Vector2 = b.pos(sid)
			if b.pos(me.space) != Vector2.INF and p.distance_to(b.pos(me.space)) < 6.0 * 4.5:
				blocker_near = true
	if band == 0 or blocker_near:
		var worst := -1
		var worst_r := 2.0
		for i in me.party.size():
			var m = me.party[i]
			if m.current_hp > 0 and i < me.flask.size() and int(me.flask[i]) > 0:
				var r := float(m.current_hp) / float(m.max_hp())
				if r < worst_r:
					worst_r = r
					worst = i
		out["flask"] = worst
	var d := int(field.get(me.space, -1.0)) if field.has(me.space) else -1
	if d >= 10 and me.has_item(&"double_die"):
		out["dice"] = &"double_die"
	elif d >= 1 and d <= 3 and me.has_item(&"short_die"):
		out["dice"] = &"short_die"
	elif d >= 1 and d <= 6 and me.has_item(&"fixed_die"):
		out["dice"] = &"fixed_die"
	return out

## choose_fork (5.2): the next hop on the danger-weighted path to the target; options it knows nothing about score as unknown ground.
static func next_hop(me, b, brain, field: Dictionary, options: Array[int], rng: RandomNumberGenerator) -> int:
	if options.size() == 1:
		return options[0]
	var best: int = options[0]
	var best_c := INF
	var pw := Power.party_power(me.party)
	# Its own spur dead-ends at its lord (4.6): until it can take the lord, a road that leads closer to it is not taken.
	var lord_bad: bool = b.spur_lord_pos != Vector2.INF and Power.p_win(pw, Power.enemy_power(b.spur_lord_depth, &"miniboss", b.abyss)) < me.personality.fight_threshold
	var here: Vector2 = b.pos(me.space)
	for o in options:
		var c: float = float(field[o]) if field.has(o) else (50.0 + rng.randf() if b.knows(o) else 40.0 + rng.randf())
		# A known uncleared fight room it would not start (fight_threshold) stops it: avoid it while any other way exists.
		if b.is_room(o) and not bool(b.spaces[o]["cleared"]):
			var kind := Belief._fight_kind(b.ntype(o))
			if kind != &"" and Power.p_win(pw, Power.enemy_power(int(b.spaces[o]["depth"]), kind, b.abyss)) < me.personality.fight_threshold:
				c += 1000.0
		# A wandering band seen there lately: a forced fight.
		for id in b.sightings:
			var sg: Dictionary = b.sightings[id]
			if sg["kind"] == &"monster" and int(sg["space"]) == o and b.round - int(sg["round"]) <= 1:
				if Power.p_win(pw, Power.enemy_power(int(b.spaces[o]["depth"]) if b.spaces.has(o) else 4, &"wander", 0.0)) < me.personality.fight_threshold:
					c += 800.0
		if lord_bad and here != Vector2.INF and b.pos(o) != Vector2.INF and b.pos(o).distance_to(b.spur_lord_pos) < here.distance_to(b.spur_lord_pos) - 0.5 				and here.distance_to(b.spur_lord_pos) < 60.0:
			c += 500.0
		if c < best_c:
			best_c = c
			best = o
	return best

## choose_optional_stop (5.2) at a HUB / CAMPFIRE / SHOP it passes.
static func want_stop(me, b, brain, sid: int) -> bool:
	if sid == brain.target:
		return true
	if brain.goal == &"recover" and b.ntype(sid) in [Belief.HUB, 2]:
		return true
	return Brain.hp_ratio(me) < 0.5 and b.ntype(sid) in [Belief.HUB, 2]

## choose_check_unit (5.2): the living member with the best chance; ties: the most HP.
static func check_unit(me, stat: StringName, dc: int, chance_fn: Callable) -> Object:
	var best = null
	var best_c := -1.0
	for m in me.living():
		var c := float(chance_fn.call(m, stat, dc))
		if c > best_c or (c == best_c and best != null and m.current_hp > best.current_hp):
			best_c = c
			best = m
	return best

## choose_event_option (5.2): the highest expected value; `options` = the event's option records, `chance_fn(stat, dc) -> p` for the best unit.
static func event_option(me, options: Array, dc: int, chance_fn: Callable) -> int:
	var best := 0
	var best_v := -INF
	for k in options.size():
		var o: Dictionary = options[k]
		var v := 0.0
		if o.has("stat"):
			var p := float(chance_fn.call(o["stat"], dc + int(o.get("dc_bonus", 0))))
			v = p * _outcome_value(me, o["pass"]) - (1.0 - p) * -_outcome_value(me, o["fail"])
		else:
			v = _outcome_value(me, o["plain"])
		if v > best_v:
			best_v = v
			best = k
	return best

static func _outcome_value(me, out: Dictionary) -> float:
	var v = float(out.get("gold", 0)) * R.GOLD_UTILITY * me.personality.gold_value * 10.0
	v += float(out.get("heal", 0.0)) * 20.0 * (1.0 - Brain.hp_ratio(me) + 0.2)
	v -= float(out.get("hurt", 0.0)) * 25.0
	if out.has("item"):
		v += 6.0
	return v

## choose_open_lock (5.2): the free alternative first (a met stat / rank), a key only when it carries the matching one.
## Returns the requirement it uses, {} = it does not open it.
static func open_lock(me, reqs: Array) -> Dictionary:
	for req: Dictionary in reqs:
		if req.get("kind", &"") in [&"stat", &"rank"] and Brain.can_open_lock(me, {"reqs": [req]}):
			return req
	for req: Dictionary in reqs:
		if req.get("kind", &"") == &"item" and me.has_item(req["item"]):
			return req
	return {}

## Shortcut rivalry (7.4): open if own time saved x time_value - rivalry x others' gain > 0. `own_saved` and `others` (rounds others save,
## weighted by how close they were seen) come from the board side.
static func open_shortcut(me, own_saved: float, others: float) -> bool:
	return own_saved * me.personality.time_value - me.personality.rivalry * others > 0.0
