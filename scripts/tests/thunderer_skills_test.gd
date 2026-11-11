extends SceneTree
## godot --headless --path . -s res://scripts/tests/thunderer_skills_test.gd  Expect FAILS 0.
## The Thunderer's skills of 2026-11-11 (docs/backlog/thunderer_skills.md): the shapes, Charge, the board objects (orb, held
## charge, rolling strike, ball), and Conductive, Linked, Insulated and Arcing. Never touches the run save.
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
	_test_shapes()
	_test_water_and_smoke()
	_test_charge()
	_test_orb()
	_test_head_roll_ball()
	_test_statuses()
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

func _thunderer(id: StringName, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"tempest": 2}
	u.skill_slots = 12
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1) -> bool:
	Rules.forced_d20 = 1   # saves fail
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)
	Rules.forced_d20 = 0
	return ok

func _hurt(u: Unit) -> bool:
	return u.hp < 400

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"thunderer" and not s.is_hybrid() and not s.instant:
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
			_check("%s is lightning" % s.display_name, s.lightning)
	_check("the Thunderer has its 17", count == 17)
	_check("Static Field is cut", SkillCatalog.by_id(&"static_field") == null)
	_check("Spark and Storm Surge stay", SkillCatalog.by_id(&"spark") != null and SkillCatalog.by_id(&"storm_surge") != null)

func _test_shapes() -> void:
	var u := _thunderer(&"arc_jump")
	var a := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var c := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var d := _bare(Unit.Side.PLAYER, Vector2i(6, 3))
	var far := _bare(Unit.Side.ENEMY, Vector2i(11, 8))
	var b := _arena([u, a, c, d, far])
	_check("arc jump: the target, then the nearest within 2, allies too", b.victims_at(u, SkillCatalog.by_id(&"arc_jump"), a.cell) == [a, c, d])
	var e := _arena([u, a, _bare(Unit.Side.ENEMY, Vector2i(7, 1)), far])
	var line := e.victims_at(u, SkillCatalog.by_id(&"bridge"), a.cell)
	_check("bridge: the target and its nearest fellow within 4", line.size() == 2)
	var eye := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(5, 5)), _bare(Unit.Side.ENEMY, Vector2i(5, 4)), far])
	_check("eyewall: the ring, not its center", eye.victims_at(u, SkillCatalog.by_id(&"eyewall"), Vector2i(5, 5)).size() == 1)
	var band := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(5, 1)), _bare(Unit.Side.ENEMY, Vector2i(5, 2)), _bare(Unit.Side.ENEMY, Vector2i(5, 3)), far])
	_check("sheet lightning: 3 wide across, 5 at Tier 2", band.victims_at(u, SkillCatalog.by_id(&"sheet_lightning"), Vector2i(5, 1)).size() == 2 and band.victims_at(u, SkillCatalog.by_id(&"sheet_lightning").at_tier(2), Vector2i(5, 2)).size() == 3)
	var crowd := _thunderer(&"crowd_surge")
	var t := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var n1 := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var n2 := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var n3 := _bare(Unit.Side.ENEMY, Vector2i(2, 3))
	var cb := _arena([crowd, t, n1, n2, n3])
	var stepped := cb._stepped_for_use(crowd, SkillCatalog.by_id(&"crowd_surge"), t.cell)
	_check("crowd surge: a die step per other enemy, at most 2", stepped.damage_dice == "1d10")

func _test_water_and_smoke() -> void:
	var u := _thunderer(&"ground_fault")
	var t := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var w := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var dry := _bare(Unit.Side.ENEMY, Vector2i(5, 6))
	var b := _arena([u, t, w, dry])
	b.field.apply(&"water", [Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)])
	var hit := b.victims_at(u, SkillCatalog.by_id(&"ground_fault"), t.cell)
	_check("ground fault: everyone else in the water, not the target", hit == [w])
	b.field.apply(&"smoke", [Vector2i(5, 6), Vector2i(5, 7)])
	_check("smoke arc: everyone in the joined smoke", b.victims_at(u, SkillCatalog.by_id(&"smoke_arc"), Vector2i(5, 7)) == [dry])

func _test_charge() -> void:
	var u := _thunderer(&"discharge")
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(4, 1))])
	for i in 5:
		u.item_state.erase(&"lightning_cast")
		b._gain_charge(u)
	_check("charge: one a turn with no lightning, at most 3", int(u.item_state.get(&"charge", 0)) == 3)
	u.item_state[&"lightning_cast"] = true
	b._gain_charge(u)
	_check("charge: none after a lightning turn", int(u.item_state.get(&"charge", 0)) == 3)
	var stepped := b._stepped_for_use(u, SkillCatalog.by_id(&"discharge"), Vector2i(4, 1))
	_check("discharge: three steps up, and spent", stepped.damage_dice == "1d12" and int(u.item_state.get(&"charge", 0)) == 0)

func _test_orb() -> void:
	var u := _thunderer(&"thunder_orb")
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var mid := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var b := _arena([u, e, mid])
	_check("thunder orb: down a line", _use(b, u, &"thunder_orb", Vector2i(4, 1)))
	_check("thunder orb: the first unit takes the small hit", _hurt(e))
	_check("thunder orb: it rests before it and blocks the tile", not b._free_tile(Vector2i(4, 1)) and b.channels.has(u))
	u.cell = Vector2i(4, 5)   # the caster walked: the return line passes through `mid`
	for i in 5:
		b._tick_objects()
	_check("thunder orb: after 5 ticks it flies back, hitting the line", _hurt(mid) and b._free_tile(Vector2i(4, 1)) and not b.channels.has(u))
	var c := _thunderer(&"thunder_orb")
	var b2 := _arena([c, _bare(Unit.Side.ENEMY, Vector2i(5, 1))])
	_use(b2, c, &"thunder_orb", Vector2i(4, 1))
	c.learn(SkillCatalog.by_id(&"arc_jump"))
	_use(b2, c, &"arc_jump", Vector2i(5, 1))
	_check("thunder orb: acting lets it vanish", b2.board_objects.is_empty() and not b2.channels.has(c))

func _test_head_roll_ball() -> void:
	var u := _thunderer(&"thunderhead")
	var e := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	var b := _arena([u, e])
	b.field.apply(&"water", [Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3)])
	_check("thunderhead: over water", _use(b, u, &"thunderhead", Vector2i(4, 3)))
	b._head_watch(e)
	_check("thunderhead: an enemy in its water sets it off", _hurt(e) and b.board_objects.is_empty())
	var r := _thunderer(&"rolling_thunder")
	var first := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var third := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var past := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var rb := _arena([r, first, third, past])
	_check("rolling thunder: aimed down a line", _use(rb, r, &"rolling_thunder", Vector2i(2, 1)))
	for i in 3 + Tuning.PULSE_TICKS * 3:
		rb._tick_objects()
	_check("rolling thunder: 3 tiles, then done", _hurt(first) and _hurt(third) and not _hurt(past) and rb.board_objects.is_empty())
	var ball := _thunderer(&"ball_lightning")
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var bb := _arena([ball, foe])
	_check("ball lightning: on a free tile", _use(bb, ball, &"ball_lightning", Vector2i(3, 1)))
	bb._objects_on_turn(foe)
	_check("ball lightning: strikes near it at an enemy's turn start", _hurt(foe))

func _test_statuses() -> void:
	var u := _thunderer(&"lightning_rod")
	var rod := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var near := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var b := _arena([u, rod, near])
	rod.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"lightning_rod"), rod, {"success": false}, {}, u)
	_check("lightning rod: Conductive II at 3", rod.status_in(&"conductive") == &"conductive_2")
	u.learn(SkillCatalog.by_id(&"arc_jump"))
	_check("conductive II: lightning on it reaches enemies within 2", b.victims_at(u, SkillCatalog.by_id(&"ground_fault"), rod.cell).is_empty() and b._lightning_reach(u, [rod]).has(near))
	near.add_status(&"insulated", 2)
	_check("insulated: lightning passes it by", not b._lightning_reach(u, [rod, near]).has(near))
	var l := _thunderer(&"linked_current")
	var x := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var y := _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	var lb := _arena([l, x, y])
	x.fracture_stacks = 3
	lb._consume_stacks(SkillCatalog.by_id(&"linked_current"), x, {"success": false}, {}, l)
	lb._apply_damage(l, x, 20, {}, Ability.DamageType.MAGICAL)
	_check("linked II: half the damage to the tied enemy", x.item_state.get(&"linked_to") == y and y.hp == 400 - 10)
	var lend := _thunderer(&"borrowed_lightning")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	ally.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var wet := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var ab := _arena([lend, ally, foe, wet])
	ab.field.apply(&"water", [Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2)])
	_check("borrowed lightning: Arcing on the ally", _use(ab, lend, &"borrowed_lightning", ally.cell) and ally.has_status(&"arcing"))
	Rules.forced_d20 = 20
	ab.current = ally
	ab.use_ability(ally, ally.weapon_for(null).ability, foe.cell)
	Rules.forced_d20 = 0
	_check("arcing: the strike runs through the water", _hurt(wet) and not ally.has_status(&"arcing"))
	var veil := _thunderer(&"faraday_veil", Vector2i(2, 3))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(4, 4))
	var vb := _arena([veil, mate, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("faraday veil: allies near the tile are Insulated", _use(vb, veil, &"faraday_veil", Vector2i(4, 5)) and mate.has_status(&"insulated"))
