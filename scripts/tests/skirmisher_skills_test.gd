extends SceneTree
## godot --headless --path . -s res://scripts/tests/skirmisher_skills_test.gd  Expect FAILS 0.
## The Skirmisher's skills of 2026-11-11 (docs/backlog/skirmisher_skills.md): Stride, Spread, free walking, tempo with
## its 10-tick limit, Winded and Elusive. Pure logic, never touches the run save.
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_catalog()
	_test_walking()
	_test_strikes()
	_test_stride()
	_test_spread_and_tempo()
	_test_payoffs()
	_test_scatter()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, 0, 0, 0, 0]
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 400
	u.ap = 4.0
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 9:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

func _skirmisher(id: StringName, cell := Vector2i(1, 1), weapon := "dagger") -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/%s.tres" % weapon), Equipment.Slot.PRIMARY)
	u.discipline_ranks = {&"rogue": 2}
	u.skill_slots = 12
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1, d20 := 20) -> bool:
	Rules.forced_d20 = d20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"skirmisher":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Skirmisher has its 15", count == 15)
	for id: StringName in [&"skirmish_cut", &"sidearm_shot", &"opening_slash"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)

func _test_walking() -> void:
	var u := _skirmisher(&"tumble")
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	var before := u.walk_budget()
	_check("tumble: on yourself", _use(b, u, &"tumble", u.cell, 2))
	u.ap = 4.0
	_check("tumble: 3 free tiles at Tier 2", u.walk_budget() == before + 3 and u.free_walk)
	var f := _skirmisher(&"flowing_cut")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b2 := _arena([f, e])
	_check("flowing cut: strikes", _use(b2, f, &"flowing_cut", e.cell))
	_check("flowing cut: then walks free", f.stride >= 2.0 and f.free_walk)

func _test_strikes() -> void:
	var u := _skirmisher(&"nick")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, e])
	var stacks := e.armor_shred_stacks
	_check("nick: 1 AP", is_equal_approx(SkillCatalog.by_id(&"nick").ap_cost, 1.0))
	_use(b, u, &"nick", e.cell, 1, 15)
	_check("nick: a hit adds 1 Armor Shred at least", e.armor_shred_stacks >= stacks + 1)
	var p := _skirmisher(&"pinwheel", Vector2i(3, 3))
	var a := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var c := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 3))
	var b2 := _arena([p, a, c, ally])
	_check("pinwheel: every enemy next to you, not the ally", b2.victims_at(p, SkillCatalog.by_id(&"pinwheel"), p.cell).size() == 2)
	var r := _skirmisher(&"ricochet_shot", Vector2i(1, 1), "shortbow")
	var t := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var b3 := _arena([r, t, near])
	var hp := near.hp + near.physical_armor
	_use(b3, r, &"ricochet_shot", t.cell)
	_check("ricochet shot: the nearest other enemy takes a share", near.hp + near.physical_armor < hp)

func _test_stride() -> void:
	var u := _skirmisher(&"running_shot")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, e])
	var shot := SkillCatalog.by_id(&"running_shot")
	_check("running shot: no Stride, no Advantage", Rules.get_roll_mode(u, e, shot, b.units) != Rules.Mode.ADV)
	u.item_state[&"stride"] = 3
	_check("running shot: Stride 3, Advantage", Rules.get_roll_mode(u, e, shot, b.units) == Rules.Mode.ADV)
	u.item_state[&"stride"] = 1
	_check("running shot: Tier 3 needs only 1", Rules.get_roll_mode(u, e, shot.at_tier(3), b.units) == Rules.Mode.ADV)
	var m := _skirmisher(&"moving_target")
	var b2 := _arena([m, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	_check("moving target: refused with no Stride", not _use(b2, m, &"moving_target", m.cell))
	m.item_state[&"stride"] = 3
	_check("moving target: Elusive with Stride 3", _use(b2, m, &"moving_target", m.cell) and m.has_status(&"elusive"))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	foe.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	_check("elusive: attacks on it have Disadvantage", Rules.get_roll_mode(foe, m, foe.weapon_for(null).ability, [m, foe]) == Rules.Mode.DIS)

func _test_spread_and_tempo() -> void:
	var u := _skirmisher(&"change_of_prey")
	u.learn(SkillCatalog.by_id(&"keep_the_beat"))
	var a := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var c := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var b := _arena([u, a, c])
	Rules.forced_d20 = 15
	u.ap = 4.0
	b.use_ability(u, SkillCatalog.by_id(&"change_of_prey"), a.cell)
	Rules.forced_d20 = 0
	_check("change of prey: 1 AP back on a new enemy", is_equal_approx(u.ap, 4.0 - 2.0 + 1.0) and u.spread_count() == 1)
	_check("keep the beat: refused with a Spread of 1", not _use(b, u, &"keep_the_beat", u.cell))
	u.item_state[&"spread"].append(c)
	u.spd = 10
	u.ct = 0
	_check("keep the beat: with a Spread of 2", _use(b, u, &"keep_the_beat", u.cell, 3))
	_check("keep the beat: 10 ticks sooner", u.ct == 100)
	b._keep_beat(u)   # the turn it was used in ends
	_check("keep the beat: its own turn adds nothing more", u.ct == 100)
	u.item_state.erase(&"ticks_gained")   # its next turn begins: the limit resets
	u.ct = 0
	b._keep_beat(u)   # that turn ends
	_check("keep the beat Tier 3: the turn after comes 10 ticks sooner too", u.ct == 100 and u.item_state.has(&"beat_left"))
	u.item_state.erase(&"ticks_gained")
	u.ct = 0
	b._keep_beat(u)
	_check("keep the beat Tier 3: and the one after that, then done", u.ct == 100 and not u.item_state.has(&"beat_left"))
	var cue := _skirmisher(&"call_the_cue")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b2 := _arena([cue, ally, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	ally.spd = 10
	ally.ct = 20
	_check("call the cue: an ally", _use(b2, cue, &"call_the_cue", ally.cell))
	_check("call the cue: its turn 10 ticks sooner", ally.ct == 120)
	cue.cooldowns.clear()
	_use(b2, cue, &"call_the_cue", ally.cell)
	_check("call the cue: no more this round", ally.ct == 120)
	_check("call the cue: tiers reach farther", (SkillCatalog.by_id(&"call_the_cue").at_tier(3) as SkillDef).range_tiles == 8)

func _test_payoffs() -> void:
	var u := _skirmisher(&"knock_the_wind_out")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, e])
	e.armor_shred_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"knock_the_wind_out"), e, {"hit": true}, {}, u)
	_check("knock the wind out: Winded II at 3", e.status_in(&"winded") == &"winded_2")
	e.ap = 2.0
	e.ct = 100
	b._begin_turn(e)
	_check("winded II: its turn starts with 2 AP less", e.ap < 2.0 + Tuning.AP_REGEN - 1.5)
	var h := _skirmisher(&"harry", Vector2i(3, 3))
	var x := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var y := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	x.armor_shred_stacks = 2
	y.armor_shred_stacks = 5
	var b2 := _arena([h, x, y])
	_check("harry: around you", _use(b2, h, &"harry", h.cell))
	_check("harry: Slow I at 2, Slow II at 5, never III", x.status_in(&"slow") == &"slow_1" and y.status_in(&"slow") == &"movement_cripple")

func _test_scatter() -> void:
	var u := _skirmisher(&"scatter_kick", Vector2i(2, 2))
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b := _arena([u, e])
	_check("scatter kick: hits", _use(b, u, &"scatter_kick", e.cell))
	_check("scatter kick: the enemy is pushed and you step in", e.cell == Vector2i(4, 2) and u.cell == Vector2i(3, 2))
