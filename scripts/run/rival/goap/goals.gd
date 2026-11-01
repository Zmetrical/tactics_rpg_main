extends RefCounted
## The eleven rival goals (rival spec v2 4.2): insistence from the BeliefView + the desired-state test on the symbolic state. Static.
## `ctx` (built by rival_brain.gd): {b (BeliefMap), me (actor), pers (Personality), here, state (start), power, hp_ratio, targets, pwin}.
const GoapGoal = preload("res://scripts/run/rival/goap/goap_goal.gd")
const Power = preload("res://scripts/run/rival/power.gd")
const R = preload("res://data/run/rival_tuning.gd")

const NAMES: Array[StringName] = [&"recover", &"power_up", &"gear_up", &"recruit", &"loot", &"fight_elite", &"open_route", &"explore",
		&"get_sigil", &"hunt_rival", &"win_race"]

static func build(ctx: Dictionary) -> Array:
	var out: Array = []
	var s0: Dictionary = ctx["state"]
	var t: Dictionary = ctx["targets"]
	var b = ctx["b"]
	var me = ctx["me"]
	var pers = ctx["pers"]
	var others_sigils := 0
	for id in b.sightings:
		others_sigils += maxi(int(b.sightings[id]["sigils"]), 0)
	# recover
	var g := _goal(&"recover", 120.0 * (1.0 - float(ctx["hp_ratio"])) + (30.0 if int(s0["flask"]) == 0 else 0.0),
			func(s: Dictionary) -> bool: return int(s["hp"]) >= 2)
	g.possible = not (t["safe"] as Array).is_empty() or int(s0["flask"]) > 0
	out.append(g)
	# power_up: the next blocker (a known uncleared elite / lord / the boss) at fight_threshold
	var target_power := _target_power(ctx)
	var power: float = ctx["power"]
	var gap := maxf(0.0, (target_power - power) / maxf(target_power, 1.0))
	g = _goal(&"power_up", 60.0 * gap, func(s: Dictionary) -> bool: return float(s["power"]) >= target_power)
	g.possible = gap > 0.0 and (not (t["fights"] as Array).is_empty() or not (t["shops"] as Array).is_empty())
	out.append(g)
	# gear_up
	g = _goal(&"gear_up", 40.0 if (not (t["shops"] as Array).is_empty() and int(s0["gold"]) >= R.GEAR_PRICE_EST) else 0.0,
			func(s: Dictionary) -> bool: return int(s["bought"]) > 0)
	out.append(g)
	# recruit
	var price := 55
	g = _goal(&"recruit", 45.0 if (int(s0["party"]) < 5 and int(s0["gold"]) >= price and not (t["shops"] as Array).is_empty()) else 0.0,
			func(s: Dictionary) -> bool: return int(s["recruited"]) > 0)
	out.append(g)
	# loot
	var lv := 0.0
	for sid: int in t["loot"]:
		lv += 15.0 / maxf(float(ctx["steps"].get(sid, 30)), 1.0) * 6.0
	g = _goal(&"loot", minf(lv, 50.0), func(s: Dictionary) -> bool: return int(s["looted"]) > 0)
	g.possible = not (t["loot"] as Array).is_empty()
	out.append(g)
	# fight_elite
	var elite_ok := false
	for sid: int in t["elites"]:
		if float(ctx["pwin"].call(&"elite", int(b.spaces[sid]["depth"]), power)) >= pers.fight_threshold:
			elite_ok = true
	g = _goal(&"fight_elite", 35.0 if elite_ok else 0.0, func(s: Dictionary) -> bool: return int(s["elites"]) > 0)
	g.possible = elite_ok
	out.append(g)
	# open_route
	g = _goal(&"open_route", 3.0 * 8.0 if not (t["locks"] as Array).is_empty() else 0.0, func(s: Dictionary) -> bool: return int(s["opened"]) > 0)
	g.possible = not (t["locks"] as Array).is_empty()
	out.append(g)
	# explore: worth more early and while no lord / castle is known
	var fv := maxf(0.2, 1.0 - float(b.round) / 40.0)
	if (t["minibosses"] as Array).is_empty():
		fv += 0.5
	g = _goal(&"explore", 30.0 * fv, func(s: Dictionary) -> bool: return int(s["explored"]) > 0)
	g.possible = not (t["frontier"] as Array).is_empty()
	out.append(g)
	# get_sigil
	var start_sigils := int(s0["sigils"])
	g = _goal(&"get_sigil", (55.0 + 15.0 * float(others_sigils)) if start_sigils < 2 else 10.0,
			func(s: Dictionary) -> bool: return int(s["sigils"]) > start_sigils)
	g.possible = not (t["minibosses"] as Array).is_empty() or not (t["frontier"] as Array).is_empty()
	out.append(g)
	# hunt_rival
	var best_hunt := 0.0
	for sid: int in t["rivals"]:
		var sg: Dictionary = t["rival_info"][sid]
		var p := Power.p_win(power, maxf(float(sg["power"]), 1.0)) if float(sg["power"]) > 0.0 else 0.5
		var lootv = float(maxi(int(sg["gold"]), 0)) * R.GOLD_UTILITY * pers.gold_value + R.SIGIL_UTILITY * float(maxi(int(sg["sigils"]), 0))
		var v = p * (20.0 + lootv) * (2.0 if int(sg["sigils"]) > 0 else 1.0)
		if int(sg.get("id", -1)) == 0 and me.grudge:
			v *= 1.5
		best_hunt = maxf(best_hunt, v)
	g = _goal(&"hunt_rival", minf(best_hunt, 80.0), func(s: Dictionary) -> bool: return int(s["beaten"]) > 0)
	g.possible = not (t["rivals"] as Array).is_empty()
	out.append(g)
	# win_race
	var castle_known: bool = not (t["boss"] as Array).is_empty() or not (t["gate"] as Array).is_empty()
	var boss_p := float(ctx["pwin"].call(&"boss", 9, power))
	g = _goal(&"win_race", (100.0 * boss_p) if start_sigils >= 2 and castle_known else 0.0, func(s: Dictionary) -> bool: return bool(s["boss_dead"]))
	g.possible = start_sigils >= 2 and castle_known
	out.append(g)
	return out

static func _goal(name: StringName, insistence: float, sat: Callable) -> GoapGoal:
	var g := GoapGoal.new()
	g.name = name
	g.insistence = insistence
	g.satisfied = sat
	return g

## Power needed to beat the nearest known blocker at the personality's fight_threshold: p = thr <=> r = (thr / (1 - thr))^(1 / K).
static func _target_power(ctx: Dictionary) -> float:
	var b = ctx["b"]
	var pers = ctx["pers"]
	var t: Dictionary = ctx["targets"]
	var best := INF
	var kinds := {&"elites": &"elite", &"minibosses": &"miniboss"}
	for k: StringName in kinds:
		for sid: int in t[k]:
			var e := Power.enemy_power(int(b.spaces[sid]["depth"]), kinds[k], b.abyss)
			var need := e * pow(pers.fight_threshold / (1.0 - pers.fight_threshold), 1.0 / R.AUTO_K)
			best = minf(best, need)
	return 0.0 if best == INF else best
