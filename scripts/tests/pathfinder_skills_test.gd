extends SceneTree
## godot --headless --path . -s res://scripts/tests/pathfinder_skills_test.gd  Expect FAILS 0.
## The Pathfinder's skills of 2026-11-11 (docs/backlog/pathfinder_skills.md): Trail, Closing In, Tether, Trail Runner,
## Long Eye, Drive Back, Interdict Shot, Disengage Volley, Hound, Intercept and Spooked. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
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
	_test_trail()
	_test_closing_in()
	_test_tether()
	_test_long_eye()
	_test_drive_and_volley()
	_test_hound()
	_test_intercept()
	_test_spooked()
	_test_additions()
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
	u.move_range = 4
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 12:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

func _pathfinder(id: StringName, cell := Vector2i(1, 1), weapon := "shortbow") -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/%s.tres" % weapon), Equipment.Slot.PRIMARY)
	u.discipline_ranks = {&"ranger": 2}
	u.skill_slots = 12
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1, d20 := 15) -> bool:
	Rules.forced_d20 = d20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)
	Rules.forced_d20 = 0
	return ok

func _walk(b: Battle, u: Unit, cell: Vector2i) -> void:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	b.move_unit(u, cell)

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"pathfinder" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Pathfinder has its 16", count == 16)
	for id: StringName in [&"snare_shot", &"briar_trap", &"oil_flask"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Thorn Volley, the hybrid, stays", SkillCatalog.by_id(&"thorn_volley") != null)

func _test_trail() -> void:
	var u := _pathfinder(&"escape_route")
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_walk(b, u, Vector2i(4, 1))
	_check("trail: the tiles walked", (u.item_state.get(&"trail", []) as Array).has(Vector2i(2, 1)))
	_check("escape route: back to a tile of the Trail", _use(b, u, &"escape_route", Vector2i(2, 1)) and u.cell == Vector2i(2, 1))
	_check("escape route: not off it", not _use(b, u, &"escape_route", Vector2i(2, 3)))
	var r := _pathfinder(&"trail_runner", Vector2i(1, 4))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(1, 5))
	var b2 := _arena([r, ally, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_walk(b2, r, Vector2i(5, 4))
	_check("trail runner: on yourself", _use(b2, r, &"trail_runner", r.cell, 3))
	_check("trail runner Tier 3: an ally's walk on your Trail is free", b2._trail_free(ally, [Vector2i(2, 4), Vector2i(3, 4), Vector2i(3, 5)]) == 2)

func _test_closing_in() -> void:
	var u := _pathfinder(&"interdict_shot", Vector2i(1, 1))
	u.learn(SkillCatalog.by_id(&"overtake"))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(5, 5))
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, ally, e])
	e.cell = Vector2i(5, 3)
	b._note_closing(e, Vector2i(5, 1))
	_check("closing in: ended within 2 of the ally, nearer than it started", e.item_state.get(&"closing_in") == ally)
	var window := {"kind": &"closing", "attacker": e, "victim": ally, "stacks": 0, "physical": true, "melee": false}
	u.ap = 4.0
	_check("interdict shot: ready", u.ready_retaliation(window) == SkillCatalog.by_id(&"interdict_shot"))
	_check("interdict shot: an Interdict window opened", not b._windows.is_empty())
	b._windows.clear()
	u.cell = Vector2i(3, 2)
	_check("overtake: between the enemy and its ally", _use(b, u, &"overtake", e.cell, 3) and u.cell == Vector2i(5, 4))

func _test_tether() -> void:
	var u := _pathfinder(&"tether", Vector2i(1, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b := _arena([u, ally, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("tether: to an ally", _use(b, u, &"tether", ally.cell) and u.guards.has(&"tether"))
	_walk(b, ally, Vector2i(2, 6))
	_check("tether: you follow it", Grid.distance(u.cell, ally.cell) < Grid.distance(Vector2i(1, 1), ally.cell))

func _test_long_eye() -> void:
	var u := _pathfinder(&"lend_an_eye")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(1, 3))
	ally.equipment.try_equip(load("res://data/items/crossbow.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([u, ally, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("lend an eye: on an ally", _use(b, u, &"lend_an_eye", ally.cell) and ally.has_status(&"long_eye"))
	var bolt := ally.weapon_for(null).ability
	var far := _bare(Unit.Side.ENEMY, ally.cell + Vector2i(Rules.range_of(ally, bolt), 0))
	_check("long eye: the crossbow at maximum range meets its condition", Rules.weapon_condition(ally, far, bolt, [ally, far]).begins_with("at maximum range"))

func _test_drive_and_volley() -> void:
	var u := _pathfinder(&"drive_back", Vector2i(1, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var b := _arena([u, ally, e])
	var hp := e.hp + e.physical_armor
	_check("drive back: it hits", _use(b, u, &"drive_back", e.cell, 2, 20))
	_check("drive back: pushed straight away from the ally, no damage", e.cell == Vector2i(6, 3) and e.hp + e.physical_armor == hp)
	var v := _pathfinder(&"disengage_volley", Vector2i(1, 1))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(4, 4))
	var a1 := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var a2 := _bare(Unit.Side.ENEMY, Vector2i(4, 5))
	var b2 := _arena([v, mate, a1, a2])
	_check("disengage volley: every enemy next to the ally", b2.victims_at(v, SkillCatalog.by_id(&"disengage_volley"), mate.cell).size() == 2)

func _test_hound() -> void:
	var u := _pathfinder(&"hound")
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	var still := []
	var ran := []
	b.damage_dealt.connect(func(_a, v, n, _i) -> void: (ran if e.stride_walked() > 0 else still).append(n))
	for i in 20:
		b.rng.seed = i
		u.cooldowns.clear()
		_use(b, u, &"hound", e.cell, 1, 15)
	e.item_state[&"stride"] = 3
	for i in 20:
		b.rng.seed = i
		u.cooldowns.clear()
		_use(b, u, &"hound", e.cell, 1, 15)
	var sum := func(a: Array) -> int: return a.reduce(func(x, y): return x + y, 0)
	_check("hound: more against an enemy that walked 3", sum.call(ran) > sum.call(still))

func _test_intercept() -> void:
	var u := _pathfinder(&"intercept", Vector2i(1, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var archer := _bare(Unit.Side.ENEMY, Vector2i(3, 6))
	var b := _arena([u, ally, archer])
	_check("intercept: set", _use(b, u, &"intercept", u.cell, 3) and int(u.guards.get(&"intercept", 0)) == 40)
	_check("intercept: a ranged hit on the ally deals 40% less", b._intercept(archer, ally, 10) == 6)
	_check("intercept: once", b._intercept(archer, ally, 10) == 10)

func _test_spooked() -> void:
	var u := _pathfinder(&"spooking_shot", Vector2i(1, 1))
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var b := _arena([u, e])
	e.armor_shred_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"spooking_shot"), e, {"hit": true}, {}, u)
	_check("spooking shot: Spooked II at 3", e.status_in(&"spooked") == &"spooked_2")
	var before := Grid.distance(e.cell, u.cell)
	b._spooked_step(e)   # what its turn start does
	_check("spooked II: it backs 2 tiles away at its turn start", Grid.distance(e.cell, u.cell) == before + 2)

func _shoot(b: Battle, u: Unit, id: StringName, cell: Vector2i, dir := Vector2i.ZERO) -> bool:
	Rules.forced_d20 = 20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var a: Ability = u.weapon_for(null).ability if id == &"" else SkillCatalog.by_id(id)
	var ok := b.use_ability(u, a, cell, false, null, dir)
	Rules.forced_d20 = 0
	return ok

## The owner's additions of 2026-11-15: Boomerang Shot, Prey Circuit, Barbed Tether, Running Fire, Momentum.
func _test_additions() -> void:
	# Boomerang Shot
	var u := _pathfinder(&"boomerang_shot")
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, e])
	_check("boomerang shot: shoots", _shoot(b, u, &"boomerang_shot", e.cell) and e.hp < 400)
	var rebound: Array = b.board_objects.filter(func(o: Dictionary) -> bool: return o["kind"] == &"boomerang")
	_check("boomerang shot: it rebounds to a tile between you", rebound.size() == 1 and rebound[0]["cell"] == Vector2i(3, 1))
	var ap := u.ap
	u.cell = Vector2i(3, 1)
	b._catch_boomerang(u)
	_check("boomerang shot: walking onto it catches it, AP back, cooldown reset", u.ap > ap and not u.on_cooldown(SkillCatalog.by_id(&"boomerang_shot")) and b.board_objects.is_empty())
	_shoot(b, u, &"boomerang_shot", e.cell)
	b._ranger_turn_end(u)
	_check("boomerang shot: uncaught, it is gone when your turn ends", b.board_objects.is_empty())
	# Prey Circuit
	var p := _pathfinder(&"prey_circuit", Vector2i(1, 4))
	var prey := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 5))
	var passed := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var pb := _arena([p, prey, near, passed])
	_check("prey circuit: marks the Prey and channels", _shoot(pb, p, &"prey_circuit", prey.cell) and pb.channels.has(p))
	_check("prey circuit: again, free, picks the dash tile", _shoot(pb, p, &"prey_circuit", Vector2i(4, 4)) and pb._prey_of(p)["dash"] == Vector2i(4, 4))
	_check("prey circuit: not a tile off the line", not _shoot(pb, p, &"prey_circuit", Vector2i(3, 6)))
	Rules.forced_d20 = 20
	for i in 3:
		pb._tick_objects()
	_check("prey circuit: every 3 ticks a stray hits the nearest other enemy near the Prey", near.hp < 400)
	var passed_hp := passed.hp
	for i in 6:
		pb._tick_objects()
	Rules.forced_d20 = 0
	_check("prey circuit: at the end you dash", p.cell == Vector2i(4, 4) and not pb.channels.has(p))
	_check("prey circuit: the enemy passed is pushed aside and becomes the Prey", passed.cell.x == 3 and passed.cell.y != 4 and passed.hp < passed_hp)
	var q := _pathfinder(&"prey_circuit", Vector2i(1, 4))
	var runner := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var qb := _arena([q, runner])
	_shoot(qb, q, &"prey_circuit", runner.cell)
	runner.cell = Vector2i(11, 8)
	qb._tick_objects()
	_check("prey circuit: out of range, the Prey is lost", not qb.channels.has(q) and qb.board_objects.is_empty())
	# Barbed Tether
	var t := _pathfinder(&"barbed_tether")
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var tb := _arena([t, mate, foe])
	_check("barbed tether: past the ally to the first enemy", _shoot(tb, t, &"barbed_tether", Vector2i(3, 1)) and foe.hp < 400 and mate.hp == 400)
	_check("barbed tether: you dart to a free tile 2 from it", Grid.distance(t.cell, foe.cell) == 2 and t.cell != Vector2i(1, 1))
	var shred := foe.armor_shred_stacks
	for i in 4:
		tb._barbed_shred(t, foe)
	_check("barbed: each of your hits builds 1 more Armor Shred, up to 3", foe.armor_shred_stacks == mini(shred + 3, Tuning.MAX_STACKS))
	for i in Tuning.BARBED_TICKS:
		tb._tick_objects()
	_check("barbed: 12 ticks", tb.board_objects.is_empty())
	# Running Fire
	var r := _pathfinder(&"running_fire", Vector2i(1, 4))
	var up1 := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var up2 := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var rb := _arena([r, up1, up2])
	_check("running fire: run 2 tiles, shooting up the line after each", _shoot(rb, r, &"running_fire", Vector2i(3, 4), Vector2i(0, -1)) and r.cell == Vector2i(3, 4) and up1.hp < 400 and up2.hp < 400)
	_check("running fire: not past its tiles", not _shoot(rb, r, &"running_fire", Vector2i(6, 4), Vector2i(0, -1)))
	# Momentum
	var m := _pathfinder(&"momentum")
	var x := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var mb := _arena([m, x])
	var rate := m.tiles_per_ap()
	_check("momentum: taken", _shoot(mb, m, &"momentum", m.cell))
	for i in 3:
		_shoot(mb, m, &"", x.cell)
	mb._ranger_turn_end(m)
	mb._momentum_turn(m)
	_check("momentum: +1 Move a hit on your next turn, up to 2", int(m.item_state.get(&"momentum_move_now", 0)) == 2 and m.tiles_per_ap() > rate)
