extends SceneTree
## godot --headless --path . -s res://scripts/tests/tidecaller_skills_test.gd  Expect FAILS 0.
## The Tidecaller's skills of 2026-11-11 (docs/backlog/tidecaller_skills.md): channeled water, Bound skills from it, and
## Held, Hardwater, Tidal Focus and Siphon. Never touches the run save.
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
	_test_water()
	_test_bound()
	_test_moves()
	_test_attacks()
	_test_phantom()
	_test_support()
	_test_payoffs()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, -20, 0, 0, 0]   # DEX -20: even a natural 20 fails its save, so the checks don't hang on the dice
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

func _tidecaller(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"torrent": 2}
	u.skill_slots = 20
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, dir := Vector2i.ZERO, tier := 1) -> bool:
	Rules.forced_d20 = 20   # the target's save rolls 1: it fails
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell, false, null, dir)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"tidecaller" and s.personal_to == "":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Tidecaller has its 22", count == 22)
	_check("Spout Lift is cut, the old Pull-style Whirlpool is the new twirl", SkillCatalog.by_id(&"spout_lift") == null and SkillCatalog.by_id(&"whirlpool").get("tremor_kind") == &"whirlpool")
	_check("Drench and Water Ward are cut", SkillCatalog.by_id(&"drench") == null and SkillCatalog.by_id(&"water_ward") == null)

func _test_water() -> void:
	var u := _tidecaller([&"tide_pool"])
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("tide pool: water on a 2x2", _use(b, u, &"tide_pool", Vector2i(3, 3)) and b.own_water(u).size() == 4 and b.field.surface_at(Vector2i(4, 4)) == &"water")
	var s := _tidecaller([&"spring"])
	var b2 := _arena([s, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("spring: water around you", _use(b2, s, &"spring", s.cell) and b2.field.surface_at(Vector2i(1, 2)) == &"water")
	b2.current = s
	b2.state = Battle.State.WAIT_INPUT
	s.ap = 4.0
	b2.move_unit(s, Vector2i(4, 1))
	_check("spring: it moves with you", b2.field.surface_at(Vector2i(4, 2)) == &"water" and b2.field.surface_at(Vector2i(1, 2)) == &"")
	var m := _tidecaller([&"moat"])
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var b3 := _arena([m, ally, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("moat: a ring around the ally, its tile dry", _use(b3, m, &"moat", ally.cell) and b3.field.surface_at(Vector2i(3, 4)) == &"water" and b3.field.surface_at(ally.cell) == &"")

func _test_bound() -> void:
	var u := _tidecaller([&"tide_pool", &"brine_spit", &"water_tentacle"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(7, 3))
	var b := _arena([u, e])
	_check("bound: nothing without your water", not _use(b, u, &"brine_spit", e.cell))
	_use(b, u, &"tide_pool", Vector2i(3, 3))
	_check("bound: from your water, within 3", _use(b, u, &"brine_spit", e.cell) and e.fracture_stacks >= 1)
	_check("bound: the channel holds", b.channels.has(u))
	var hp := e.hp
	_check("water tentacle: a line from your water", _use(b, u, &"water_tentacle", Vector2i(4, 3), Vector2i(1, 0)) and e.hp < hp)

func _test_moves() -> void:
	var u := _tidecaller([&"tide_pool", &"grasping_tide", &"wave_crest"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(6, 3))
	var b := _arena([u, e])
	_use(b, u, &"tide_pool", Vector2i(3, 3))
	_check("grasping tide: an enemy pulled into your water, Wet I", _use(b, u, &"grasping_tide", e.cell) and b.own_water(u).has(e.cell) and e.has_status(&"wet"))
	var w := _tidecaller([&"tide_pool", &"wave_crest"])
	var beside := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b2 := _arena([w, beside])
	_use(b2, w, &"tide_pool", Vector2i(3, 3))
	_check("wave crest: an enemy beside your water pushed away", _use(b2, w, &"wave_crest", w.cell) and beside.cell == Vector2i(6, 3))

func _ticks(b: Battle, n: int) -> void:
	for _i in n:
		b._tick_objects()

func _test_attacks() -> void:
	var u := _tidecaller([&"stream_beam"])
	var e1 := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var e2 := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(4, 1))
	var b := _arena([u, e1, e2, ally])
	_check("stream beam: pierces both enemies, spares the ally", _use(b, u, &"stream_beam", Vector2i(3, 1)) and e1.hp < 400 and e2.hp < 400 and ally.hp == 400)
	_check("stream beam: leaves water the caster holds", b.field.surface_at(Vector2i(2, 1)) == &"water" and b.own_water(u).has(Vector2i(2, 1)))
	var s := _tidecaller([&"splash"], Vector2i(1, 4))
	var cup := _bare(Unit.Side.ENEMY, Vector2i(4, 5))
	var safe := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b2 := _arena([s, cup, safe])
	_check("splash: the cup hits, the tile in front of it is safe", _use(b2, s, &"splash", Vector2i(4, 4)) and cup.hp < 400 and safe.hp == 400)
	var w := _tidecaller([&"whirlpool"], Vector2i(1, 4))
	var ring := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	var mid := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var b3 := _arena([w, ring, mid])
	_check("whirlpool: nothing lands at once", _use(b3, w, &"whirlpool", Vector2i(5, 4)) and ring.hp == 400)
	_ticks(b3, 8)
	_check("whirlpool: the twirl hits its ring, the centre is safe", ring.hp < 400 and mid.hp == 400)
	_check("whirlpool: leaves water round the tile", b3.field.surface_at(Vector2i(5, 3)) == &"water")
	var t1 := _tidecaller([&"tide_pool", &"tsunami"], Vector2i(1, 3))
	var rider := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b4 := _arena([t1, rider])
	_check("tsunami: needs your water", not _use(b4, t1, &"tsunami", Vector2i(5, 3)))
	_use(b4, t1, &"tide_pool", Vector2i(2, 3))
	_check("tsunami: cast from your water", _use(b4, t1, &"tsunami", Vector2i(5, 3)) and rider.hp == 400)
	_ticks(b4, 2)
	var once := rider.hp
	_check("tsunami: it hits once", once < 400)
	_ticks(b4, 4)
	_check("tsunami: and scoops the unit along, 3 deep, with no second hit", rider.cell == Vector2i(7, 3) and rider.hp == once)
	var t2 := _tidecaller([&"tide_pool", &"wave_collision"], Vector2i(1, 3))
	var pulled := _bare(Unit.Side.ENEMY, Vector2i(6, 0))
	var b5 := _arena([t2, pulled])
	_use(b5, t2, &"tide_pool", Vector2i(2, 3))
	_check("wave collision: cast from your water", _use(b5, t2, &"wave_collision", Vector2i(6, 3)))
	_ticks(b5, 2)
	var first := pulled.hp
	_check("wave collision: the near wave hits it", first < 400)
	_ticks(b5, 6)
	_check("wave collision: it is scooped to the middle and hit again", pulled.cell == Vector2i(6, 3) and pulled.hp < first)
	var sp := _tidecaller([&"tide_pool", &"waterspout"], Vector2i(1, 3))
	var crowd: Array = [sp]
	for x in range(5, 9):
		for y in range(2, 6):
			crowd.append(_bare(Unit.Side.ENEMY, Vector2i(x, y)))
	var b6 := _arena(crowd)
	_use(b6, sp, &"tide_pool", Vector2i(2, 3))
	_check("waterspout: cast from your water", _use(b6, sp, &"waterspout", Vector2i(6, 3)))
	_check("aim: waterspout shows its whole 4x4", b6.aim_cells(sp, SkillCatalog.by_id(&"waterspout"), Vector2i(6, 3)).size() == 16)
	_ticks(b6, 8)
	var struck := 0
	for e: Unit in crowd:
		if e != sp and e.hp < 400:
			struck += 1
	_check("waterspout: exactly 4 of the 16 tiles are struck", struck == 4)

func _test_phantom() -> void:
	var u := _tidecaller([&"tide_pool", &"phantom_tide"], Vector2i(1, 3))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(6, 3))
	var b := _arena([u, ally, foe])
	_use(b, u, &"tide_pool", Vector2i(3, 3))
	_check("phantom tide: an ally in your water", _use(b, u, &"phantom_tide", ally.cell) and ally.has_status(&"phantom"))
	b._apply_damage(foe, ally, 40, {}, Ability.DamageType.PHYSICAL)
	_check("phantom: half the lost HP stays as Phantom Health", ally.hp < 400 and ally.phantom_hp == (400 - ally.hp) / 2)
	var phantom := ally.phantom_hp
	var real := ally.hp
	ally.phantom_armed = true   # its next turn began with Phantom Health
	b.current = ally
	b._apply_damage(ally, foe, 10, {}, Ability.DamageType.MAGICAL)
	_check("phantom: a hit on an enemy turns it into real HP", ally.phantom_hp == 0 and ally.hp == real + phantom)
	b._apply_damage(foe, ally, 40, {}, Ability.DamageType.PHYSICAL)
	var left := ally.phantom_hp
	ally.phantom_armed = true
	b.current = ally
	b.state = Battle.State.WAIT_INPUT
	b.end_turn()
	_check("phantom: a turn with no hit shatters it", left > 0 and ally.phantom_hp == 0)

func _test_support() -> void:
	var u := _tidecaller([&"tide_pool", &"wellspout", &"hardwater", &"rinse", &"tidal_focus", &"shell_rise"])
	var ally := _bare(Unit.Side.PLAYER, Vector2i(4, 3))
	var dry := _bare(Unit.Side.PLAYER, Vector2i(8, 8))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	foe.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([u, ally, dry, foe])
	_use(b, u, &"tide_pool", Vector2i(3, 3))
	_check("wellspout: allies in your water gain Barrier Up, not those out of it", _use(b, u, &"wellspout", u.cell) and ally.defense_buff(false) == 3 and dry.defense_buff(false) == 0)
	_check("hardwater: only on an ally in your water", not _use(b, u, &"hardwater", dry.cell) and _use(b, u, &"hardwater", ally.cell) and ally.has_status(&"hardwater"))
	ally.physical_armor = 0
	ally.magic_barrier = 1000
	var hp := ally.hp
	b._apply_damage(foe, ally, 10, {}, Ability.DamageType.PHYSICAL)
	_check("hardwater: its higher Barrier cuts a physical hit", hp - ally.hp <= 3)
	ally.magic_barrier = 0
	ally.fracture_stacks = 3
	ally.armor_shred_stacks = 1
	_check("rinse: 2 stacks off, the larger pile first", _use(b, u, &"rinse", ally.cell) and ally.fracture_stacks == 1 and ally.armor_shred_stacks == 1)
	_check("tidal focus: on the ally", _use(b, u, &"tidal_focus", ally.cell) and ally.has_status(&"tidal_focus"))
	foe.add_status(&"wet", 2)
	_check("tidal focus: a Wet I target saves at Disadvantage", Rules.save_mode(ally, foe, SkillCatalog.by_id(&"brine_spit"), b.units) == Rules.Mode.DIS)
	ally.statuses.erase(&"barrier_up")
	_check("shell rise: set", _use(b, u, &"shell_rise", u.cell) and u.guards.has(&"shell"))
	b._guard_the_target(foe, foe.weapon_for(null).ability, ally.cell, [ally])
	_check("shell rise: Barrier Up before the hit", ally.defense_buff(false) == 4 and not u.guards.has(&"shell"))

func _test_payoffs() -> void:
	var u := _tidecaller([&"tide_pool", &"undertow_hold", &"saturate", &"siphon"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var b := _arena([u, e])
	_use(b, u, &"tide_pool", Vector2i(3, 3))
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"undertow_hold"), e, {"success": false}, {}, u)
	_check("undertow hold: Held II at 3", e.status_in(&"held") == &"held_2")
	_check("held II: it can't leave the water", b.occupied(e).has(Vector2i(5, 3)) and not b.occupied(e).has(Vector2i(3, 4)))
	e.statuses.clear()
	e.add_status(&"held_1", 2)
	_check("held I: tiles out of water cost one more", int(b.move_costs_for(e).get(Vector2i(6, 3), 0)) == 1 and not b.move_costs_for(e).has(Vector2i(3, 4)))
	var t := _bare(Unit.Side.ENEMY, Vector2i(9, 1))
	t.fracture_stacks = 4
	b._consume_stacks(SkillCatalog.by_id(&"saturate"), t, {"success": false}, {}, u)
	_check("saturate: Wet I for 2 turns at 3 or more, no water needed", int(t.statuses.get(&"wet", 0)) == 3)
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	b.units.append(ally)
	_check("siphon: on yourself", _use(b, u, &"siphon", u.cell) and u.has_status(&"siphon"))
	b._siphon(u, 5)
	_check("siphon: Barrier Up to the nearest ally", ally.defense_buff(false) == 5)
