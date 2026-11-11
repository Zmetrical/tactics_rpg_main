extends SceneTree
## godot --headless --path . -s res://scripts/tests/skill_tier_test.gd  Expect FAILS 0.
## The foundations under the Vanguard backlog (docs/decisions/combat/2026-11-11-skill-tiers-and-tiered-statuses.md):
## tiered statuses, tiers on skills, stack tables, skills that need stacks, and the AI's tier choice.
const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WeaponVariants = preload("res://scripts/battle/weapon_variants.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


func _init() -> void:
	_test_status_families()
	_test_slow()
	_test_vulnerable()
	_test_skill_tiers()
	_test_stack_tables()
	_test_needs_stacks()
	_test_ai_tiers()
	_test_chain_drag()
	_test_explosive_breach()
	_test_shockwave_slam()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


func _unit(file: String, side: int, cell := Vector2i.ZERO) -> Unit:
	return Unit.new(load("res://data/units/%s.tres" % file), side, cell)


func _battle(units: Array) -> Battle:
	var g := Grid.new()
	for x in 6:
		for y in 6:
			g.set_tile(Vector2i(x, y), 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	return Battle.new(g, units, rng)


func _test_status_families() -> void:
	var u := _unit("orc", Unit.Side.ENEMY)
	_check("Slow I lands", u.add_status(&"slow_1", 2) and u.has_status(&"slow_1"))
	u.statuses[&"slow_1"] = 1
	_check("Slow I again does nothing", not u.add_status(&"slow_1", 2))
	_check("and gives no fresh turns", int(u.statuses[&"slow_1"]) == 1)
	_check("Slow II replaces Slow I", u.add_status(&"movement_cripple", 2) and u.has_status(&"movement_cripple") and not u.has_status(&"slow_1"))
	_check("Slow I on Slow II does nothing", not u.add_status(&"slow_1", 2) and u.status_in(&"slow") == &"movement_cripple")
	_check("a status of another family stays apart", u.add_status(&"vulnerable_1", 2) and u.has_status(&"movement_cripple"))
	_check("names carry the tier", Tuning.status_name(&"slow_3") == "Slow III" and Tuning.status_name(&"vulnerable_2") == "Vulnerable II")
	_check("tiers read from any id", Tuning.status_tier_any(&"stun") == 3 and Tuning.status_tier_any(&"movement_cripple") == 2 and Tuning.status_tier_any(&"vulnerable_1") == 1)
	var boss := _unit("orc", Unit.Side.ENEMY)
	boss.stun_resist = true
	boss.add_status(&"slow_3", 2)
	_check("a boss gets Slow II for Slow III", boss.status_in(&"slow") == &"movement_cripple")
	boss.add_status(&"vulnerable_3", 2)
	_check("a boss gets Vulnerable II for Vulnerable III", boss.status_in(&"vulnerable") == &"vulnerable_2")
	var still := _unit("orc", Unit.Side.ENEMY)
	still.statuses[Tuning.STATUS_STILL] = 2
	_check("Still turns a tiered status away", not still.add_status(&"vulnerable_2", 2))


func _test_slow() -> void:
	var u := _unit("fighter", Unit.Side.PLAYER)
	var free := u.tiles_per_ap()
	u.add_status(&"slow_1", 2)
	_check("Slow I walks 1 tile less per AP", is_equal_approx(u.tiles_per_ap(), maxf(free - Tuning.SLOW1_TILES, minf(free, 1.0))))
	u.statuses.clear()
	u.add_status(&"slow_3", 2)
	_check("Slow III can't walk", u.tiles_per_ap() == 0.0 and u.walk_budget() == 0)
	_check("Slow III: a walk of 0 tiles costs nothing", u.ap_for_tiles(0) == 0.0)
	var pounce := SkillCatalog.by_id(&"pounce")
	u.ap = 8.0
	for _i in 3:
		u.add_energy()
	_check("Slow III blocks a leap", not u.can_use(pounce))
	u.statuses.clear()
	_check("the leap is back once it ends", u.can_use(pounce))


func _test_vulnerable() -> void:
	var user := _unit("fighter", Unit.Side.PLAYER)
	var target := _unit("orc", Unit.Side.ENEMY, Vector2i(1, 0))
	var b := _battle([user, target])
	var a := SkillCatalog.by_id(&"lunge")
	var plain := WeaponVariants.damage(b, user, target, a, 20)
	var rows := [[&"vulnerable_1", 0.10], [&"vulnerable_2", 0.20], [&"vulnerable_3", 0.30]]
	for row: Array in rows:
		target.statuses.clear()
		target.add_status(row[0], 2)
		var hit := WeaponVariants.damage(b, user, target, a, 20)
		_check("%s adds %d%%" % [Tuning.status_name(row[0]), roundi(float(row[1]) * 100.0)], hit == roundi(plain * (1.0 + float(row[1]))) or hit == roundi(20 * minf(float(plain) / 20.0 + float(row[1]), 1.0 + Tuning.BONUS_PERCENT_MAX)))
	_check("never past the damage-percent ceiling", WeaponVariants.damage(b, user, target, a, 20) <= roundi(20 * (1.0 + Tuning.BONUS_PERCENT_MAX)) + Tuning.BONUS_FLAT_MAX * 2)


func _tiered() -> SkillDef:
	var s := SkillDef.new()
	s.skill_id = &"test_drag"
	s.display_name = "Test Drag"
	s.energy_cost = 1
	s.cooldown_turns = 2
	s.ap_cost = 1.0
	s.max_tier = 3
	s.tier_values = {"range_tiles": [3, 4, 5], "pull_tiles": [1, 2, 3]}
	s.range_tiles = 3
	s.pull_tiles = 1
	return s


func _test_skill_tiers() -> void:
	var s := _tiered()
	_check("Base is the skill itself", s.at_tier(1) == s)
	var t2 = s.at_tier(2)
	_check("Tier 2 raises its numbers", t2.range_tiles == 4 and t2.pull_tiles == 2 and t2.tier == 2 and t2.tier_source == s)
	var t3 = t2.at_tier(3)
	_check("a copy's at_tier works from the source", t3.range_tiles == 5 and t3.tier_source == s)
	_check("the source is untouched", s.range_tiles == 3 and s.tier == 1)
	_check("Energy rises 1 per tier", t2.energy_cost_for_tier(2) == 2 and t3.energy_cost_for_tier(3) == 3)
	_check("the tier is read off the copy", Battle.skill_tier(t3) == 3 and Battle.skill_tier(s) == 1)
	var u := _unit("fighter", Unit.Side.PLAYER)
	u.ap = 8.0
	for _i in 3:
		u.add_energy()
	u.spend(t2, 2)
	_check("a tiered use pays its tier's Energy", u.energy_held() == 1)
	_check("the cooldown lands on the source", u.on_cooldown(s) and u.on_cooldown(t3))
	var lunge := SkillCatalog.by_id(&"lunge")
	_check("untiered catalog skills stay Base only", lunge.max_tier == 1 and lunge.at_tier(3) == lunge)


func _test_stack_tables() -> void:
	var b_open := SkillCatalog.by_id(&"break_open")
	var skull := SkillCatalog.by_id(&"skullsplitter")
	_check("Break Open has its own table", b_open.consumes_stacks and b_open.stack_table.size() == 3)
	var cases := [
		[b_open, 0, &""], [b_open, 2, &"vulnerable_1"], [b_open, 4, &"movement_cripple"], [b_open, 5, &"stun"],
		[skull, 1, &"vulnerable_1"], [skull, 3, &"vulnerable_2"], [skull, 6, &"vulnerable_3"],
	]
	for c: Array in cases:
		var user := _unit("fighter", Unit.Side.PLAYER)
		var target := _unit("orc", Unit.Side.ENEMY, Vector2i(1, 0))
		var b := _battle([user, target])
		target.armor_shred_stacks = c[1]
		var row := {}
		var tier := b._consume_stacks(c[0], target, {"hit": true}, row, user)
		var label := "%s with %d stacks" % [(c[0] as SkillDef).display_name, c[1]]
		if c[2] == &"":
			_check(label + " lands nothing", tier == 0 and target.statuses.is_empty())
		else:
			_check(label + " lands " + Tuning.status_name(c[2]), target.has_status(c[2]) and tier == Tuning.status_tier_any(c[2]))
		_check(label + " spends every stack", target.armor_shred_stacks == 0)
	var u := _unit("fighter", Unit.Side.PLAYER)
	var t := _unit("orc", Unit.Side.ENEMY, Vector2i(1, 0))
	var b2 := _battle([u, t])
	t.armor_shred_stacks = 4
	b2._consume_stacks(b_open, t, {"hit": false}, {}, u)
	_check("a miss spends nothing", t.armor_shred_stacks == 4 and t.statuses.is_empty())
	var ally := _unit("fighter", Unit.Side.PLAYER, Vector2i(2, 0))
	ally.armor_shred_stacks = 4
	b2._consume_stacks(b_open, ally, {"hit": true}, {}, u)
	_check("an ally keeps its stacks and gets no status", ally.armor_shred_stacks == 4 and ally.statuses.is_empty())
	t.armor_shred_stacks = 1
	t.add_status(&"vulnerable_2", 2)
	b2._consume_stacks(skull, t, {"hit": true}, {}, u)
	_check("a lower tier than it has does nothing, but the stacks are spent", t.has_status(&"vulnerable_2") and t.armor_shred_stacks == 0)
	_check("the shared cascade still serves other consumers", SkillCatalog.by_id(&"rending_quake").stack_table.is_empty() and SkillCatalog.by_id(&"rending_quake").consumes_stacks)


func _test_needs_stacks() -> void:
	var s := _tiered()
	s.needs_stacks = 3
	var user := _unit("fighter", Unit.Side.PLAYER)
	var target := _unit("orc", Unit.Side.ENEMY, Vector2i(1, 0))
	var b := _battle([user, target])
	target.armor_shred_stacks = 2
	_check("2 stacks: can't be aimed", not Battle.has_needed_stacks(s, target) and b.victims_at(user, s, target.cell).is_empty())
	target.armor_shred_stacks = 3
	_check("3 stacks: can be aimed", Battle.has_needed_stacks(s, target))
	_check("an empty tile can't be aimed", not Battle.has_needed_stacks(s, null))
	b._consume_stacks(s, target, {"hit": true}, {}, user)
	_check("kept unless the skill spends them", target.armor_shred_stacks == 3)
	s.spends_needed_stacks = true
	target.armor_shred_stacks = 4
	b._consume_stacks(s, target, {"hit": true}, {}, user)
	_check("a skill that spends them takes exactly its need", target.armor_shred_stacks == 1)
	target.armor_shred_stacks = 4
	b._consume_stacks(s, target, {"hit": false}, {}, user)
	_check("a miss spends none", target.armor_shred_stacks == 4)


func _test_ai_tiers() -> void:
	var s := _tiered()
	var u := _unit("orc", Unit.Side.ENEMY)
	u.ap = 8.0
	_check("no Energy: Base only", AiBrain._tiers_to_try(u, s).size() == 1)
	for _i in 2:
		u.add_energy()
	var tries := AiBrain._tiers_to_try(u, s)
	_check("2 Energy: Base and Tier 2, lowest first", tries.size() == 2 and tries[0] == s and Battle.skill_tier(tries[1]) == 2)
	var target := _unit("orc", Unit.Side.PLAYER, Vector2i(1, 0))
	target.armor_shred_stacks = 5
	_check("the AI reads a stack table's tier", AiBrain._payoff_tier(SkillCatalog.by_id(&"skullsplitter"), target) == 3)
	target.armor_shred_stacks = 0
	_check("and nothing with no stacks", AiBrain._payoff_tier(SkillCatalog.by_id(&"skullsplitter"), target) == 0)


func _test_chain_drag() -> void:
	var drag := SkillCatalog.by_id(&"chain_drag")
	_check("Chain Drag is tiered by range", drag.max_tier == 3 and drag.range_tiles == 3 and (drag.at_tier(3) as Ability).range_tiles == 5)
	var landed := false
	for i in 40:
		var user := _unit("fighter", Unit.Side.PLAYER, Vector2i(0, 0))
		var target := _unit("orc", Unit.Side.ENEMY, Vector2i(4, 0))
		var b := _battle([user, target])
		b.rng.seed = i
		target.armor_shred_stacks = 2
		var t2 = drag.at_tier(2)
		_check("2 stacks: Chain Drag can't be aimed", b.victims_at(user, t2, target.cell).is_empty()) if i == 0 else null
		target.armor_shred_stacks = 4
		var hp := target.hp
		b._resolve(user, t2, b.victims_at(user, t2, target.cell), target.cell, "", {}, 2)
		if target.cell != Vector2i(4, 0):
			landed = true
			_check("a hit pulls it to the tile next to you", target.cell == Vector2i(1, 0))
			_check("spends 3 stacks", target.armor_shred_stacks == 1)
			_check("deals no damage", target.hp == hp)
			break
		_check("a miss keeps the stacks", target.armor_shred_stacks == 4)
	_check("Chain Drag landed once in 40", landed)


func _test_explosive_breach() -> void:
	var breach := SkillCatalog.by_id(&"explosive_breach")
	var t3 = breach.at_tier(3)
	_check("Explosive Breach is tiered by push", breach.push_tiles == 1 and t3.push_tiles == 3)
	var pushed := false
	for i in 60:
		var user := _unit("fighter", Unit.Side.PLAYER, Vector2i(2, 2))
		var east := _unit("goblin", Unit.Side.ENEMY, Vector2i(3, 2))
		var ally := _unit("fighter", Unit.Side.PLAYER, Vector2i(2, 1))
		var far := _unit("orc", Unit.Side.ENEMY, Vector2i(5, 5))
		var b := _battle([user, east, ally, far])
		b.rng.seed = i
		var victims := b.victims_at(user, t3, user.cell)
		if i == 0:
			_check("hits the units next to you, not you or the far one", victims.has(east) and victims.has(ally) and not victims.has(user) and not victims.has(far))
		var hp := east.hp
		b._resolve(user, t3, victims, user.cell, "", {}, 3)
		_check("the ally stays put", ally.cell == Vector2i(2, 1))
		if east.cell != Vector2i(3, 2):
			pushed = true
			_check("a failed save pushes it away, stopping at the edge with no bump", east.cell == Vector2i(5, 2) and east.hp == hp)
			break
	_check("a save failed once in 60", pushed)


func _test_shockwave_slam() -> void:
	var slam := SkillCatalog.by_id(&"shockwave_slam")
	_check("Shockwave Slam's dice rise by tier", slam.damage_dice == "2d6" and (slam.at_tier(2) as Ability).damage_dice == "2d8" and (slam.at_tier(3) as Ability).damage_dice == "2d10")
	_check("it no longer puts Restrained on by itself", slam.apply_status == &"")
	var user := _unit("fighter", Unit.Side.PLAYER)
	var cases := [[2, &"restrained"], [4, &"movement_cripple"], [5, &"movement_cripple"]]
	for c: Array in cases:
		var target := _unit("orc", Unit.Side.ENEMY, Vector2i(1, 0))
		var b := _battle([user, target])
		target.armor_shred_stacks = c[0]
		b._consume_stacks(slam, target, {"success": false}, {}, user)
		_check("%d stacks: %s, never tier 3" % [c[0], Tuning.status_name(c[1])], target.has_status(c[1]) and target.armor_shred_stacks == 0)
