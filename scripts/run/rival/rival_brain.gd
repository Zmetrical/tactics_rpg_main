extends RefCounted
## A rival's strategy (rival spec v2 section 4): goal selection (insistence x personality weight x race pressure, softmax over the top 3 at
## plan_temperature, +COMMIT_BONUS for the current goal) and GOAP planning, re-run only on a replan trigger (4.7). Reads only its
## BeliefMap and its own actor (party, gold, items). Output: `target` (the space the tactical layer heads for) and an intent line.
const R = preload("res://data/run/rival_tuning.gd")
const Power = preload("res://scripts/run/rival/power.gd")
const Planner = preload("res://scripts/run/rival/goap/goap_planner.gd")
const Goals = preload("res://scripts/run/rival/goap/goals.gd")
const Actions = preload("res://scripts/run/rival/goap/actions.gd")
const Belief = preload("res://scripts/run/rival/belief_map.gd")

var goal: StringName = &""
var plan: Array = []                # GoapAction
var ranking: Array = []             # [[goal, utility]] best first (debug overlay)
var target := -1                    # space id the tactical layer heads for
var intent := ""
var last_plan_round := -100
var last_hp_band := -1
var last_ms := 0.0                  # planning time of the last think() (sim report)
var plan_fail := false              # a step failed (blocked path, refused deal, lost check): replan next turn
var goal_counts := {}               # goal -> times chosen (sim report)
static var prof := {}               # ms per planning stage, summed (sim report)
static var replans := 0
static var think_ms: Array[float] = []   # every think() (sim p99)

static func _t(key: String, since: int) -> void:
	prof[key] = float(prof.get(key, 0.0)) + (Time.get_ticks_usec() - since) / 1000.0

## Replans when a trigger fired, then keeps `target` / `intent` current. `rng` = the rival's own.
func think(me, b, rng: RandomNumberGenerator) -> void:
	var t0 := Time.get_ticks_usec()
	var band := _hp_band(me)
	var reached: bool = target >= 0 and me.space == target
	var need: bool = b.dirty or band != last_hp_band or plan_fail or reached or plan.is_empty() or b.round - last_plan_round >= R.REPLAN_ROUNDS
	if need:
		_replan(me, b, rng)
		b.dirty = false
		plan_fail = false
		last_plan_round = b.round
		last_hp_band = band
	last_ms = (Time.get_ticks_usec() - t0) / 1000.0
	think_ms.append(last_ms)

func _replan(me, b, rng: RandomNumberGenerator) -> void:
	replans += 1
	var t0 := Time.get_ticks_usec()
	var ctx := context(me, b)
	_t("context", t0)
	t0 = Time.get_ticks_usec()
	var goals: Array = Goals.build(ctx)
	_t("goals", t0)
	var others_sigils := 0
	for id in b.sightings:
		others_sigils += maxi(int(b.sightings[id]["sigils"]), 0)
	for g in goals:
		var pressure := 0.0
		if g.name == &"get_sigil" or g.name == &"win_race":
			pressure = 0.15 * float(others_sigils) + b.abyss
		g.utility = g.insistence * me.personality.weight(g.name) * (1.0 + pressure)
		if g.name == goal:
			g.utility *= 1.0 + R.COMMIT_BONUS
		if not g.possible:
			g.utility = 0.0
	goals.sort_custom(func(x, y) -> bool: return x.utility > y.utility)
	ranking = goals.map(func(g) -> Array: return [g.name, g.utility])
	t0 = Time.get_ticks_usec()
	var actions: Array = Actions.build(ctx)
	_t("actions", t0)
	t0 = Time.get_ticks_usec()
	# Softmax over the top 3 (4.3), then plan; no plan -> the next goal; nothing -> explore.
	var order := _softmax_order(goals.slice(0, 3), me.personality.plan_temperature, rng)
	# Only the top 3 are planned; nothing works -> explore (4.5).
	plan = []
	for g in order:
		if g.utility <= 0.0:
			continue
		var res := Planner.plan(ctx["state"], g, actions)
		if not (res["plan"] as Array).is_empty():
			goal = g.name
			plan = res["plan"]
			break
		# Unknown targets go through the genre priors (4.6): explore towards where they should be.
		if g.name in [&"get_sigil", &"win_race", &"fight_elite"] and not (ctx["targets"]["frontier"] as Array).is_empty():
			goal = g.name
			plan = [_explore_step(ctx, g.name)]
			break
	_t("plan", t0)
	if plan.is_empty():
		goal = &"explore"
		var f: Array = ctx["targets"]["frontier"]
		plan = [_explore_step(ctx, &"explore")] if not f.is_empty() else []
	goal_counts[goal] = int(goal_counts.get(goal, 0)) + 1
	target = -1
	for a in plan:
		if a.target >= 0:
			target = a.target
			break
	intent = _intent(me, b)

## Builds the planning context: the symbolic start state (4.1), relevant targets per kind (nearest first, PLAN_TARGETS each), the path
## costs from where it stands, the win-chance function.
func context(me, b) -> Dictionary:
	var pw: float = Power.party_power(me.party)
	var pwin := func(kind: StringName, depth: int, power: float) -> float:
		return Power.p_win(power, Power.enemy_power(depth, kind, b.abyss))
	var pwin_now := func(kind: StringName, depth: int) -> float: return float(pwin.call(kind, depth, pw))
	var can_open := func(e: Dictionary) -> bool: return can_open_lock(me, e)
	var paths: Dictionary = b.paths_from(me.space, can_open, me.sigils(), pwin_now, me.personality.risk_aversion)
	var dist: Dictionary = paths["dist"]
	var steps: Dictionary = paths["steps"]
	var near := func(list: Array) -> Array:
		var l: Array = list.filter(func(sid: int) -> bool: return dist.has(sid))
		l.sort_custom(func(x: int, y: int) -> bool: return float(dist[x]) < float(dist[y]))
		return l.slice(0, R.PLAN_TARGETS)
	var t := {}
	t["safe"] = near.call(b.safe_rooms())
	t["shops"] = near.call(b.shops()).slice(0, 3)
	t["fights"] = near.call(b.rooms_of(0, true)).slice(0, 4)
	t["elites"] = near.call(b.rooms_of(1, true)).slice(0, 3)
	t["minibosses"] = near.call(b.rooms_of(5, true))
	t["boss"] = near.call(b.rooms_of(4, true))
	t["gate"] = near.call(b.rooms_of(7))
	var loot: Array = []
	for sid: int in b.spaces:
		var s: Dictionary = b.spaces[sid]
		if int(s["ntype"]) == Belief.ROAD and not bool(s["consumed"]) and int(s["stype"]) in [3, 4]:   # TREASURE, GOLD
			loot.append(sid)
	loot.append_array(b.caches.keys())
	t["loot"] = near.call(loot).slice(0, 3)
	var rivals: Array = []
	var info := {}
	for id in b.sightings:
		var sg: Dictionary = b.sightings[id]
		if sg["kind"] == &"monster" or b.round - int(sg["round"]) > 3 or b.public_outs.has(String(sg["name"])):
			continue
		var d: Dictionary = sg.duplicate()
		d["id"] = id
		info[int(sg["space"])] = d
		rivals.append(int(sg["space"]))
	t["rivals"] = near.call(rivals).slice(0, 2)
	t["rival_info"] = info
	var locks: Array = []
	for eid in b.edges:
		var e: Dictionary = b.edges[eid]
		if int(e["lock"]) >= 0 and can_open_lock(me, e):
			for sid in [int(e["a"]), int(e["b"])]:
				if dist.has(sid):
					locks.append(sid)
	t["locks"] = near.call(locks).slice(0, 2)
	t["frontier"] = _best_frontier(me, b, dist)
	var hp := hp_ratio(me)
	var state := {"at": me.space, "hp": _hp_band(me), "flask": _flask(me), "flask_max": me.flask.size(), "gold": me.gold, "power": pw,
			"sigils": me.sigils(), "party": me.living().size(), "cleared": [], "bought": 0, "recruited": 0, "looted": 0, "opened": 0,
			"explored": 0, "beaten": 0, "elites": 0, "boss_dead": false}
	return {"b": b, "me": me, "pers": me.personality, "here": me.space, "state": state, "power": pw, "hp_ratio": hp, "targets": t,
			"dist": dist, "steps": steps, "pwin": pwin, "prev": paths["prev"]}

## Frontier spaces worth exploring, best 2 (4.6 priors): east (the castle) counts, dead-end branches off the main road may hide a lord,
## never past its own spawn spur's lord; nearer is better.
func _best_frontier(me, b, dist: Dictionary) -> Array:
	var cands: Array = []
	var hub = b.pos_of_node(Belief.HUB)
	var gate := Vector2.INF
	for id in b.pinned:
		if int(b.pinned[id]["ntype"]) == 7:
			gate = b.pinned[id]["pos"]
	for sid: int in b.frontier():
		if not dist.has(sid):
			continue
		if b.spawn_spur.has(sid) and b.spawn_spur.find(sid) >= b.spawn_spur.size() - 1:
			continue
		# Toward its own spur's lord is a dead end it already knows about.
		if b.spur_lord_pos != Vector2.INF and b.pos(sid) != Vector2.INF and b.pos(sid).distance_to(b.spur_lord_pos) < b.pos(me.space).distance_to(b.spur_lord_pos) 				and b.pos(me.space).distance_to(b.spur_lord_pos) < 60.0:
			continue
		var score := float(dist[sid])
		var p: Vector2 = b.pos(sid)
		if gate != Vector2.INF and hub != Vector2.INF and me.sigils() >= 2:
			score += p.distance_to(gate) * 0.2
		cands.append([score, sid])
	cands.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var out: Array = []
	for c in cands.slice(0, 2):
		out.append(int(c[1]))
	return out

func _explore_step(ctx: Dictionary, why: StringName):
	var acts: Array = Actions.build(ctx)
	for a in acts:
		if a.name == &"explore_toward":
			a.label = "explore_toward (%s)" % why
			return a
	return acts[acts.size() - 1]

func _softmax_order(top: Array, temp: float, rng: RandomNumberGenerator) -> Array:
	if top.is_empty():
		return []
	var mx := 0.0
	for g in top:
		mx = maxf(mx, g.utility)
	var ws: Array[float] = []
	var total := 0.0
	for g in top:
		var w := exp((g.utility / maxf(mx, 0.001) - 1.0) / maxf(temp, 0.01)) if g.utility > 0.0 else 0.0
		ws.append(w)
		total += w
	var out: Array = []
	var pool := top.duplicate()
	while not pool.is_empty():
		var r := rng.randf() * maxf(total, 0.0001)
		var k := 0
		for i in pool.size():
			r -= ws[i]
			if r <= 0.0:
				k = i
				break
		out.append(pool[k])
		total -= ws[k]
		pool.remove_at(k)
		ws.remove_at(k)
	return out

## "Kael heads for the lord's hall." (12: intent lines), from the goal and the first plan step.
func _intent(me, b) -> String:
	if plan.is_empty():
		return "Wanders."
	var a = plan[0]
	var where := _place(b, a.target)
	match goal:
		&"recover":
			return "Looks for a fire to rest at."
		&"get_sigil":
			return "Hunts for a lord's Sigil%s." % ((" toward the " + where) if where != "" else "")
		&"win_race":
			return "Marches on the castle."
		&"hunt_rival":
			return "Stalks a rival."
		&"gear_up":
			return "Heads to shop%s." % ((" in the " + where) if where != "" else "")
		&"recruit":
			return "Looks for hands to hire."
		&"loot":
			return "Goes treasure hunting."
		&"fight_elite", &"power_up":
			return "Looks for a fight%s." % ((" at the " + where) if where != "" else "")
		&"open_route":
			return "Works on a locked door."
	return "Explores."

static func _place(b, sid: int) -> String:
	if sid < 0 or not b.spaces.has(sid):
		return ""
	match int(b.spaces[sid]["ntype"]):
		Belief.HUB: return "hub"
		0: return "battle camp"
		1: return "elite"
		2: return "campfire"
		3: return "village"
		4: return "throne"
		5: return "lord's hall"
		7: return "castle gate"
	return ""

# --- helpers shared with the controller ---------------------------------------------------------------------------------------

static func hp_ratio(me) -> float:
	var cur := 0
	var mx := 0
	for m in me.party:
		cur += maxi(m.current_hp, 0)
		mx += m.max_hp()
	return float(cur) / float(maxi(mx, 1))

static func _hp_band(me) -> int:
	var r := hp_ratio(me)
	return 0 if r < 0.3 else (1 if r < 0.7 else 2)

static func _flask(me) -> int:
	var n := 0
	for c in me.flask:
		n += int(c)
	return n

## Whether it can open a known lock now: a met stat / rank requirement, or the key in its bag (no rolls counted).
static func can_open_lock(me, e: Dictionary) -> bool:
	for req: Dictionary in e.get("reqs", []):
		match req.get("kind", &""):
			&"stat":
				for m in me.living():
					var bonus := int(m.stat_bonus.get(req["stat"], 0))
					var u = m.unit_data
					var base: int = {&"str": u.str_mod, &"dex": u.dex_mod, &"con": u.con_mod, &"int": u.int_mod, &"wis": u.wis_mod}.get(req["stat"], 0)
					if base + bonus >= int(req["value"]):
						return true
			&"rank":
				for m in me.living():
					var base: Dictionary = m.unit_data.discipline_ranks
					if int(base.get(req["discipline"], base.get(String(req["discipline"]), 0))) + int(m.rank_bonus.get(req["discipline"], 0)) >= int(req["value"]):
						return true
			&"item":
				if me.has_item(req["item"]):
					return true
	return false
