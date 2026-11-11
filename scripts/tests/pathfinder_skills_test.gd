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
	_check("the Pathfinder has its 11", count == 11)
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
