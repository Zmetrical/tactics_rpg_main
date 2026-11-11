extends SceneTree
## godot --headless --path . -s res://scripts/tests/pyromancer_skills_test.gd  Expect FAILS 0.
## The Pyromancer's skills of 2026-11-12 (docs/backlog/pyromancer_skills.md): channeled fire and oil, Bound skills from them,
## combustion, and Burning, Engulfed, Spreading, Scorched and Fireproof. Never touches the run save.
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
	_test_ground()
	_test_bound()
	_test_combustion()
	_test_statuses()
	_test_guards()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, -20, 0, 0, 0]   # DEX -20: even a natural 20 fails its save
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 400
	u.ap = 4.0
	u.physical_armor = 0
	u.magic_barrier = 0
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

func _pyro(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"cinder": 2}
	u.skill_slots = 20
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	return b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"pyromancer" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
			_check("%s is fire" % s.display_name, s.fire)
	_check("the Pyromancer has its 18", count == 18)
	_check("Pyre Burst is cut", SkillCatalog.by_id(&"pyre_burst") == null)

func _test_ground() -> void:
	var u := _pyro([&"wall_of_flame", &"fuel_line", &"wildfire"])
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("wall of flame: a 3-tile wall of fire", _use(b, u, &"wall_of_flame", Vector2i(4, 1)) and b.field.surface_at(Vector2i(4, 2)) == &"fire" and b.own_fire(u).size() >= 2)
	var f := _pyro([&"fuel_line"])
	var b2 := _arena([f, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("fuel line: oil on 4 tiles in a line", _use(b2, f, &"fuel_line", Vector2i(2, 1)) and b2.field.surface_at(Vector2i(5, 1)) == &"oil")
	var w := _pyro([&"wildfire"])
	var b3 := _arena([w, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	b3.field.apply(&"oil", [Vector2i(5, 3)])
	_check("wildfire: channeled fire", _use(b3, w, &"wildfire", Vector2i(3, 3)) and b3.field.surface_at(Vector2i(4, 3)) == &"fire")
	for i in Tuning.PULSE_TICKS:
		b3._tick_objects()
	_check("wildfire: it spreads into oil each Pulse", b3.field.surface_at(Vector2i(5, 3)) == &"fire" and b3.own_fire(w).has(Vector2i(5, 3)))

func _test_bound() -> void:
	var u := _pyro([&"wall_of_flame", &"flare_lash", &"flame_burst", &"ember_step", &"backdraft_jet"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(6, 1))
	var b := _arena([u, e])
	_check("bound: nothing without your fire", not _use(b, u, &"flare_lash", e.cell))
	_use(b, u, &"wall_of_flame", Vector2i(4, 1))
	var hp := e.hp
	_check("flare lash: within 2 of your fire", _use(b, u, &"flare_lash", e.cell) and e.hp < hp)
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	b.units.append(near)
	var hn := near.hp
	_check("flame burst: from a tile of your fire, those beside it", _use(b, u, &"flame_burst", Vector2i(4, 2)) and near.hp < hn)
	_check("ember step: to a free tile of your fire", _use(b, u, &"ember_step", Vector2i(4, 0)) and u.cell == Vector2i(4, 0))
	var j := _pyro([&"wall_of_flame", &"backdraft_jet"])
	var mover := _bare(Unit.Side.ENEMY, Vector2i(6, 1))
	var b2 := _arena([j, mover])
	_use(b2, j, &"wall_of_flame", Vector2i(4, 1))
	j.ap = 6.0
	j.battery = [j.energy_type, j.energy_type] as Array[int]
	b2.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	var hm := mover.hp
	mover.cell = Vector2i(5, 1)
	b2._offer_ambush(mover, Vector2i(5, 1))
	_check("backdraft jet: an enemy stepping next to your fire takes a jet", mover.hp < hm)

func _test_combustion() -> void:
	var u := _pyro([&"combust", &"flashover", &"detonate", &"cinder_rain", &"burnout", &"wall_of_flame"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	e.add_status(&"burning_2", 2)
	_use(b, u, &"combust", e.cell)
	_check("combust: the Burning is spent", e.status_in(&"burning") == &"")
	var on_fire := _bare(Unit.Side.ENEMY, Vector2i(2, 3))
	b.units.append(on_fire)
	b.field.apply(&"fire", [Vector2i(2, 3), Vector2i(8, 8)])
	var hp := on_fire.hp
	_check("flashover: fire within 3 flares and goes out", _use(b, u, &"flashover", u.cell) and on_fire.hp < hp and b.field.surface_at(Vector2i(2, 3)) == &"" and b.field.surface_at(Vector2i(8, 8)) == &"fire")
	var oily := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	b.units.append(oily)
	b.field.apply(&"oil", [Vector2i(3, 2), Vector2i(4, 2)])
	var ho := oily.hp
	_check("detonate: the oil explodes and is gone", _use(b, u, &"detonate", Vector2i(3, 2)) and oily.hp < ho and b.field.surface_at(Vector2i(4, 2)) == &"")
	b.field.apply(&"oil", [Vector2i(2, 5)])
	_check("cinder rain: it charges", _use(b, u, &"cinder_rain", Vector2i(2, 5)) and b.is_charging(u))
	b._resolve_cast(b.pending_cast_of(u))
	_check("cinder rain: the oil in it catches fire", b.field.surface_at(Vector2i(2, 5)) == &"fire")
	_use(b, u, &"wall_of_flame", Vector2i(1, 3))
	_check("burnout: a huge hit", _use(b, u, &"burnout", e.cell))
	_check("burnout: the channel ends, no fire next turn", not b.channels.has(u) and not _use(b, u, &"combust", e.cell))

func _test_statuses() -> void:
	var u := _pyro([&"ignite", &"spreading_burn", &"scorch", &"contagion"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var mate := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, e, mate])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"ignite"), e, {"success": false}, {}, u)
	_check("ignite: Burning II at 3", e.status_in(&"burning") == &"burning_2")
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"spreading_burn"), e, {"success": false}, {}, u)
	_check("spreading burn: Spreading II", e.status_in(&"spreading") == &"spreading_2")
	b._burn_turn(e)
	_check("burning II: 2 fire damage at its turn start", e.hp == 398)
	_check("spreading: its Burning spreads to the unit beside it", mate.status_in(&"burning") == &"burning_2")
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"scorch"), e, {"success": false}, {}, u)
	_check("scorched II: fire damage +50%", b._fire_taken(e, 10) == 15)
	var boss := _bare(Unit.Side.ENEMY, Vector2i(8, 8))
	boss.stun_resist = true
	boss.fracture_stacks = 5
	b.units.append(boss)
	b._consume_stacks(SkillCatalog.by_id(&"ignite"), boss, {"success": false}, {}, u)
	_check("a boss gets Burning II for Engulfed III", boss.status_in(&"burning") == &"burning_2")
	var g := _bare(Unit.Side.ENEMY, Vector2i(9, 8))
	g.fracture_stacks = 5
	b.units.append(g)
	b._consume_stacks(SkillCatalog.by_id(&"ignite"), g, {"success": false}, {}, u)
	_check("engulfed III: it loses its turn", b._iced_turn(g) and g.hp < 400)
	var c := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
	var next := _bare(Unit.Side.ENEMY, Vector2i(2, 6))
	b.units.append(c)
	b.units.append(next)
	c.add_status(&"burning_1", 2)
	c.item_state[&"contagion"] = u
	c.hp = 0
	b._contagion_check(c)
	_check("contagion: a marked Burning unit that falls passes its Burning on", next.status_in(&"burning") == &"burning_1")

func _test_guards() -> void:
	var u := _pyro([&"wall_of_flame", &"firebreak", &"fireproof"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(6, 2))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b := _arena([u, foe, ally])
	_use(b, u, &"wall_of_flame", Vector2i(4, 2))
	_check("firebreak: on yourself", _use(b, u, &"firebreak", u.cell) and u.has_status(&"firebreak"))
	_check("firebreak: enemies can't walk through your fire, allies can", b.occupied(foe).has(Vector2i(4, 2)) and not b.occupied(ally).has(Vector2i(4, 2)))
	_check("fireproof: on an ally", _use(b, u, &"fireproof", ally.cell) and ally.has_status(&"fireproof"))
	_check("fireproof: no fire damage", b._fire_taken(ally, 10) == 0)
