extends SceneTree
## godot --headless --path . -s res://scripts/tests/quakebreaker_skills_test.gd  Expect FAILS 0.
## The Quakebreaker's skills of 2026-11-12 (docs/backlog/quakebreaker_skills.md): the channeled Fissure and Quake Zone and Bound
## skills from them, charged quakes and Aftershock, Tremor Pulse, caster-breaking, Groundbreaker, and Unsteady, Shaken and Cracked.
## Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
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
	_test_quakes()
	_test_casters()
	_test_tools()
	_test_payoffs()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, -20, -20, 0, 0]   # DEX and CON -20: even a natural 20 fails its save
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

func _breaker(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tremor": 2}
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
		if s.archetype == &"quakebreaker" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Quakebreaker has its 20", count == 20)
	for id: StringName in [&"seismic_jolt", &"rending_quake", &"ground_snap"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)

func _test_ground() -> void:
	var u := _breaker([&"fissure", &"fault_spike", &"edge_collapse", &"fault_line"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(11, 8))
	var b := _arena([u, foe])
	_check("bound: nothing without your quake", not _use(b, u, &"fault_spike", Vector2i(4, 2)))
	_check("fissure: a 4-tile crack", _use(b, u, &"fissure", Vector2i(3, 1)) and b.own_quake(u).size() == 4 and b.field.surface_at(Vector2i(6, 1)) == &"fissure")
	var near := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	b.units.append(near)
	var hp := near.hp
	_check("fault spike: a unit next to your crack", _use(b, u, &"fault_spike", near.cell) and near.hp < hp)
	_check("edge collapse: pulled onto the crack", _use(b, u, &"edge_collapse", near.cell) and b.field.surface_at(near.cell) == &"fissure")
	_check("fissure: a unit on it is Unsteady I", near.has_status(&"unsteady_1"))
	var plain := near.charge_ticks_for(SkillCatalog.by_id(&"fault_line"))
	near.discipline_ranks = {&"tremor": 2}
	near.skill_slots = 20
	near.learn(SkillCatalog.by_id(&"fault_line"))
	_use(b, near, &"fault_line", Vector2i(1, 1))
	var cast = b.pending_cast_of(near)
	_check("unsteady I: its charge lands 2 ticks later", cast != null and cast.ticks_left == plain + 2)
	var z := _breaker([&"quake_zone", &"seismic_lag"], Vector2i(1, 6))
	var walker := _bare(Unit.Side.ENEMY, Vector2i(4, 6))
	var b2 := _arena([z, walker])
	var free_walk := walker.walk_budget()
	_check("quake zone: a 3x3", _use(b2, z, &"quake_zone", Vector2i(4, 6)) and b2.own_quake(z).size() == 9)
	_check("quake zone: it walks less in it", walker.walk_budget() < free_walk)
	var ct := walker.ct
	_check("seismic lag: enemies in your zone come later", _use(b2, z, &"seismic_lag", walker.cell) and walker.ct < ct)

func _test_quakes() -> void:
	var u := _breaker([&"fault_line", &"epicenter", &"aftershock", &"rattle", &"tremor_pulse"])
	var a := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(5, 1))
	var off := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var b := _arena([u, a, mate, off])
	_check("fault line: it charges", _use(b, u, &"fault_line", Vector2i(6, 1)) and b.is_charging(u))
	var ha := a.hp
	var hm := mate.hp
	var ho := off.hp
	b._resolve_cast(b.pending_cast_of(u))
	_check("fault line: every unit on the line, allies too", a.hp < ha and mate.hp < hm and off.hp == ho)
	_check("aftershock: it charges", _use(b, u, &"aftershock", u.cell) and b.is_charging(u))
	ha = a.hp
	b._resolve_cast(b.pending_cast_of(u))
	_check("aftershock: the last quake's tiles again", a.hp < ha)
	ho = off.hp
	_check("epicenter: it charges", _use(b, u, &"epicenter", Vector2i(3, 3)) and b.is_charging(u))
	b._resolve_cast(b.pending_cast_of(u))
	_check("epicenter: within 2 of the tile", off.hp < ho)
	var r := _breaker([&"rattle"])
	var e1 := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var e2 := _bare(Unit.Side.PLAYER, Vector2i(2, 3))
	var b2 := _arena([r, e1, e2])
	_check("rattle: a 3x3, allies too, 1 Fracture each", _use(b2, r, &"rattle", Vector2i(3, 3)) and e1.fracture_stacks >= 1 and e2.hp < 400)
	var t := _breaker([&"tremor_pulse"], Vector2i(6, 6))
	var close := _bare(Unit.Side.ENEMY, Vector2i(7, 7))
	var b3 := _arena([t, close])
	_check("tremor pulse: a channel", _use(b3, t, &"tremor_pulse", t.cell) and b3.channels.has(t))
	for i in Tuning.PULSE_TICKS:
		b3._tick_objects()
	_check("tremor pulse: each Pulse hurts and Fractures enemies near you", close.hp < 400 and close.fracture_stacks >= 1)

func _test_casters() -> void:
	var u := _breaker([&"grind", &"caster_hunter", &"barrier_breaker", &"disrupt"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	_check("grind: 2 Fracture", _use(b, u, &"grind", e.cell) and e.fracture_stacks >= 2)
	e.item_state[&"cast_spell"] = true
	var hunt := SkillCatalog.by_id(&"caster_hunter")
	var up := false
	for i in 20:
		up = up or b._quake_mods(u, e, hunt, 4) > 4
	_check("caster hunter: a step up on a caster", up)
	e.magic_barrier = 5
	e.max_magic_barrier = 5
	var hb := e.hp
	_check("barrier breaker: the Barrier breaks, nothing past it", _use(b, u, &"barrier_breaker", e.cell) and e.magic_barrier < 5 and e.hp == hb)
	u.reacted = false
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	var hp := e.hp
	var fr := e.fracture_stacks
	b._disrupt(e)
	_check("disrupt: an enemy starting a channel or charge nearby takes it", e.hp < hp and e.fracture_stacks > fr and u.reacted)

func _test_tools() -> void:
	var u := _breaker([&"groundbreaker", &"upend", &"burrow", &"shared_tremor"])
	var foe := _breaker([&"fissure"], Vector2i(8, 1))
	foe.side = Unit.Side.ENEMY
	var b := _arena([u, foe])
	_use(b, foe, &"fissure", Vector2i(7, 1))
	var tiles := b.own_quake(foe).size()
	_check("groundbreaker: the channeled tiles in it are torn up", _use(b, u, &"groundbreaker", Vector2i(5, 1)) and b.own_quake(foe).size() < tiles)
	var high := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	b.units.append(high)
	b.field.tiles[high.cell] = {"id": &"raised", "ticks": 20}
	b._ground_changed()
	_check("upend: not at an enemy level with you", not _use(b, u, &"upend", foe.cell))
	var hp := high.hp
	_check("upend: an enemy up high is hit and thrown down", _use(b, u, &"upend", high.cell) and high.hp < hp and high.cell != Vector2i(3, 3))
	b.grid.walls[Vector2i(2, 1)] = true
	_check("burrow: under a wall to a free tile", _use(b, u, &"burrow", Vector2i(3, 1)) and u.cell == Vector2i(3, 1))
	_check("shared tremor: a guard", _use(b, u, &"shared_tremor", u.cell) and u.guards.has(&"tremor_share"))
	high.add_status(&"shaken_1", 2)
	var mate := _bare(Unit.Side.PLAYER, Vector2i(9, 8))
	var up := false
	for i in 20:
		up = up or b._quake_mods(mate, high, SkillCatalog.by_id(&"grind"), 4) > 4
	_check("shared tremor: allies' hits on a Shaken enemy are steps up", up)

func _test_payoffs() -> void:
	var u := _breaker([&"shatter_focus", &"faultfinder", &"grind"])
	var e := _breaker([&"fissure", &"fault_line"], Vector2i(4, 1))
	e.side = Unit.Side.ENEMY
	var b := _arena([u, e])
	_use(b, e, &"fissure", Vector2i(6, 1))
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"shatter_focus"), e, {"success": false}, {}, u)
	_check("shaken II: its channel ends, and it can't start one", e.status_in(&"shaken") == &"shaken_2" and not b.channels.has(e) and not e.can_use(SkillCatalog.by_id(&"fissure")))
	e.statuses.clear()
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"shatter_focus"), e, {"success": false}, {}, u)
	_check("shaken III: no spells", e.status_in(&"shaken") == &"shaken_3" and not e.can_use(SkillCatalog.by_id(&"fault_line")))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(9, 8))
	boss.stun_resist = true
	boss.fracture_stacks = 5
	b.units.append(boss)
	b._consume_stacks(SkillCatalog.by_id(&"shatter_focus"), boss, {"success": false}, {}, u)
	_check("a boss gets Shaken II for III", boss.status_in(&"shaken") == &"shaken_2")
	e.statuses.clear()
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"faultfinder"), e, {"success": false}, {}, u)
	_check("faultfinder: Cracked II", e.status_in(&"cracked") == &"cracked_2")
	e.fracture_stacks = 0
	_use(b, u, &"grind", e.cell)
	_check("cracked II: a hit builds 2 more Fracture", e.fracture_stacks == 4)
