extends SceneTree
## godot --headless --path . -s res://scripts/tests/frostbinder_skills_test.gd  Expect FAILS 0.
## The Frostbinder's skills of 2026-11-11 (docs/backlog/frostbinder_skills.md): channeled ice, Bound skills from it, the Wet I
## finishers, the marks and setups, and Chilled, Frozen, Brittle and Encased. Never touches the run save.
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
	_test_ice()
	_test_bound()
	_test_finishers()
	_test_marks()
	_test_statuses()
	_test_reactions()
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

func _frost(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"torrent": 2}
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
		if s.archetype == &"frostbinder" and s.personal_to == "":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Frostbinder has its 18", count == 18)
	_check("Glacial Spike and Ice Shard are cut", SkillCatalog.by_id(&"glacial_spike") == null and SkillCatalog.by_id(&"ice_shard") == null)

func _test_ice() -> void:
	var u := _frost([&"frost_field"])
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("frost field: ice on a 2x2", _use(b, u, &"frost_field", Vector2i(3, 3)) and b.own_ice(u).size() == 4)
	var f := _frost([&"freeze_the_pool"])
	var b2 := _arena([f, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	b2.field.apply(&"water", [Vector2i(3, 3), Vector2i(4, 3), Vector2i(8, 8)])
	_check("freeze the pool: the water in a 3x3 freezes", _use(b2, f, &"freeze_the_pool", Vector2i(3, 3)) and b2.field.surface_at(Vector2i(4, 3)) == &"ice" and b2.field.surface_at(Vector2i(8, 8)) == &"water")
	b2._end_channel(f, "")
	_check("freeze the pool: water again when it ends", b2.field.surface_at(Vector2i(4, 3)) == &"water")

func _test_bound() -> void:
	var u := _frost([&"frost_field", &"icicle_burst", &"ice_block", &"glide", &"glaze"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b := _arena([u, e])
	_check("bound: nothing without your ice", not _use(b, u, &"icicle_burst", Vector2i(4, 3)))
	_use(b, u, &"frost_field", Vector2i(3, 3))
	var hp := e.hp
	_check("icicle burst: from a tile of your ice, the unit beside it", _use(b, u, &"icicle_burst", Vector2i(4, 3)) and e.hp < hp)
	_check("icicle burst: not from a tile that isn't your ice", not _use(b, u, &"icicle_burst", Vector2i(6, 6)))
	_check("ice block: on your ice it blocks the tile", _use(b, u, &"ice_block", Vector2i(3, 4)) and not b._free_tile(Vector2i(3, 4)))
	_check("glaze: ice spreads under the enemy", _use(b, u, &"glaze", e.cell) and b.own_ice(u).has(e.cell) and e.standing_on == &"ice")
	u.cell = Vector2i(3, 3)
	_check("glide: from your ice, slide along it", _use(b, u, &"glide", Vector2i(4, 3)) and u.cell == Vector2i(5, 3) or u.cell == Vector2i(4, 3))
	b._end_channel(u, "")
	_check("the blocks go with the channel", b._free_tile(Vector2i(3, 4)))

func _test_finishers() -> void:
	var u := _frost([&"frost_field", &"deep_freeze", &"flash_freeze", &"absolute_zero"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var b := _arena([u, e])
	_use(b, u, &"frost_field", Vector2i(3, 3))
	_check("deep freeze: refused on a dry target", not _use(b, u, &"deep_freeze", e.cell))
	e.add_status(&"wet", 2)
	var hp := e.hp
	_check("deep freeze: an enemy on your ice that is Wet I", _use(b, u, &"deep_freeze", e.cell) and e.hp < hp)
	var t := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
	t.add_status(&"wet", 2)
	b.units.append(t)
	_use(b, u, &"flash_freeze", t.cell)
	_check("flash freeze: Wet I is spent", not t.has_status(&"wet"))
	var z := _bare(Unit.Side.ENEMY, Vector2i(1, 5))
	b.units.append(z)
	_check("absolute zero: it charges", _use(b, u, &"absolute_zero", z.cell) and b.is_charging(u))
	var zh := z.hp
	b._resolve_cast(b.pending_cast_of(u))
	_check("absolute zero: nothing on a dry target", z.hp == zh)

func _test_marks() -> void:
	var u := _frost([&"frostbite_mark", &"needle_volley", &"cold_read", &"shatterpoint"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	_check("frostbite mark: marked", _use(b, u, &"frostbite_mark", e.cell, 2) and int(e.item_state.get(&"frostbite", 0)) == 2)
	_check("frostbite mark: spent on the next hit", b._frost_mods(u, e, SkillCatalog.by_id(&"cold_read"), 5) > 5 and not e.item_state.has(&"frostbite"))
	var f := e.fracture_stacks
	_use(b, u, &"needle_volley", e.cell)
	_check("needle volley: three hits, 3 Fracture", e.fracture_stacks >= f + 3)
	e.moved = false
	var raised := false
	for _try in 10:   # a step's gain can roll +0 on its own
		raised = raised or b._frost_mods(u, e, SkillCatalog.by_id(&"cold_read"), 5) > 5
	_check("cold read: one step up on a still target", raised)
	var s := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	b.units.append(s)
	b.field.apply(&"water", [Vector2i(3, 3)])
	b.field.apply(&"cold", [Vector2i(3, 3)])
	_check("shatterpoint: only on ice", not _use(b, u, &"shatterpoint", Vector2i(6, 6)))
	var hp := s.hp
	_check("shatterpoint: hits on the ice, and it turns to water", _use(b, u, &"shatterpoint", Vector2i(3, 3)) and s.hp < hp and b.field.surface_at(Vector2i(3, 3)) == &"water")

func _test_statuses() -> void:
	var u := _frost([&"freeze_solid", &"brittle", &"encase"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"freeze_solid"), e, {"success": false}, {}, u)
	_check("freeze solid: Chilled II, AC 4 lower", e.status_in(&"chilled") == &"chilled_2" and Rules.chilled_ac(e) == 4)
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"freeze_solid"), e, {"success": false}, {}, u)
	_check("freeze solid: Frozen III at 5", e.has_status(&"frozen_3"))
	_check("frozen III: it loses its turn", b._iced_turn(e) and not e.has_status(&"frozen_3"))
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"brittle"), e, {"success": false}, {}, u)
	var dagger: Ability = load("res://data/items/dagger.tres").ability
	_check("brittle II: the next physical hit +50%, once", b._frost_mods(u, e, dagger, 10) == 15 and b._frost_mods(u, e, dagger, 10) == 10)
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	b.units.append(ally)
	_check("encase: on an ally", _use(b, u, &"encase", ally.cell) and ally.has_status(&"encased"))
	b._apply_damage(e, ally, 20, {}, Ability.DamageType.PHYSICAL)
	_check("encased: the next hit does nothing", ally.hp == 400)
	_check("encased: it skips its turn", b._iced_turn(ally))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(8, 8))
	boss.stun_resist = true
	boss.fracture_stacks = 5
	b.units.append(boss)
	b._consume_stacks(SkillCatalog.by_id(&"freeze_solid"), boss, {"success": false}, {}, u)
	_check("a boss gets Chilled II for Frozen III", boss.status_in(&"chilled") == &"chilled_2")

func _test_reactions() -> void:
	var u := _frost([&"frost_field", &"cold_snap"])
	u.ap = 6.0
	var mover := _bare(Unit.Side.ENEMY, Vector2i(6, 3))
	var b := _arena([u, mover])
	_use(b, u, &"frost_field", Vector2i(3, 3))
	u.ap = 6.0
	u.battery = [u.energy_type, u.energy_type] as Array[int]
	b.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	var hp := mover.hp
	mover.cell = Vector2i(4, 3)
	b._offer_ambush(mover, Vector2i(4, 3))
	_check("cold snap: an enemy stepping onto your ice is struck", mover.hp < hp)
	var i := _frost([&"iceshatter"], Vector2i(2, 2))
	i.ap = 6.0
	i.battery = [i.energy_type, i.energy_type] as Array[int]
	var hitter := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var wet := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	wet.add_status(&"wet", 2)
	var b2 := _arena([hitter, i, wet])
	var window := {"kind": &"assist", "attacker": wet, "victim": hitter, "stacks": 0, "physical": false, "melee": false}
	_check("iceshatter: ready when an ally hits a Wet I enemy", i.ready_retaliation(window) == SkillCatalog.by_id(&"iceshatter"))
	b2._note_hit(hitter, wet, SkillCatalog.by_id(&"iceshatter"))
	_check("iceshatter: an assist window opens", not b2._windows.is_empty())
