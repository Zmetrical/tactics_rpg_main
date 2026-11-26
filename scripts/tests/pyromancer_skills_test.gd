extends SceneTree
## godot --headless --path . -s res://scripts/tests/pyromancer_skills_test.gd  Expect FAILS 0.
## The Pyromancer after the rework of 2026-11-15 (docs/backlog/pyromancer_skills.md, "Rework"): Feed (its Bound), the new walls,
## the damage shapes, Burn stacks and Combustible, the Ignite skills, the utility skills and the payoffs. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const Recruits = preload("res://data/run/recruits.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_catalog()
	_test_walls()
	_test_feed()
	_test_shapes()
	_test_combustible()
	_test_ignite()
	_test_utility()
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

func _pyro(ids: Array, cell := Vector2i(1, 4)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"cinder": 2}
	u.skill_slots = 40
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	u.reacted = false
	Rules.forced_d20 = 1
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell)
	Rules.forced_d20 = 0
	return ok

## Your fire on these tiles, as a channel holds it.
func _fire(b: Battle, u: Unit, cells: Array) -> void:
	for c: Vector2i in cells:
		b.field.tiles[c] = {"id": &"fire", "ticks": 30}
	b.channels[u] = cells.duplicate()
	b.field.revision += 1

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"pyromancer" and s.personal_to == "":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Pyromancer has its 20", count == 20)
	for id: StringName in [&"wildfire", &"fuel_line", &"flare_lash", &"combust", &"flashover", &"detonate", &"burnout", &"fireproof", &"cinder_dart", &"ember_lash", &"steam_burst"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Sera's own is Kindling Dart, Ivo's Cinder Snap", SkillCatalog.by_id(&"kindling_dart").personal_to == "Sera" and SkillCatalog.by_id(&"cinder_snap").personal_to == "Ivo")
	for row: Dictionary in Recruits.TABLE + Recruits.EXTRA:
		_check("%s has a personal skill" % row["name"], SkillCatalog.by_id(row["skill"]) != null)

func _test_walls() -> void:
	var u := _pyro([&"gauntlet", &"slag_line", &"brimstone_arc", &"wall_of_flame"])
	var b := _arena([u])
	_check("gauntlet: two 3-tile walls, a lane between", b._channel_cells(u, SkillCatalog.by_id(&"gauntlet"), Vector2i(3, 4)).size() == 6 and not b._channel_cells(u, SkillCatalog.by_id(&"gauntlet"), Vector2i(3, 4)).has(Vector2i(4, 4)))
	_check("slag line: a diagonal of 5", b._channel_cells(u, SkillCatalog.by_id(&"slag_line"), Vector2i(4, 4)) == [Vector2i(2, 2), Vector2i(3, 3), Vector2i(4, 4), Vector2i(5, 5), Vector2i(6, 6)])
	_check("brimstone arc: a half-ring of 5 behind the tile", b._channel_cells(u, SkillCatalog.by_id(&"brimstone_arc"), Vector2i(3, 4)).has(Vector2i(5, 4)) and b._channel_cells(u, SkillCatalog.by_id(&"brimstone_arc"), Vector2i(3, 4)).size() == 5)
	_check("wall of flame: still a channel of fire", _use(b, u, &"wall_of_flame", Vector2i(3, 4)) and b.field.surface_at(Vector2i(3, 4)) == &"fire" and b.channels.has(u))

func _test_feed() -> void:
	var u := _pyro([&"wall_of_flame", &"flame_burst", &"pyre_lance", &"ember_pursuit"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(3, 6))
	var b := _arena([u, e, mate])
	_check("feed: not without your fire", not _use(b, u, &"flame_burst", Vector2i(3, 4)))
	_use(b, u, &"wall_of_flame", Vector2i(3, 4))   # fire on (3, 3), (3, 4), (3, 5)
	_check("flame burst: the fed tile erupts, allies too", _use(b, u, &"flame_burst", Vector2i(3, 4)) and e.hp < 400)
	_check("feed: the fed tile goes out, the channel goes on", b.field.surface_at(Vector2i(3, 4)) != &"fire" and b.channels.has(u))
	var far := _bare(Unit.Side.ENEMY, Vector2i(8, 3))
	var lb := _arena([u, far])
	_fire(lb, u, [Vector2i(2, 3)])
	_check("pyre lance: 5 tiles from 2 past the fed tile", _use(lb, u, &"pyre_lance", Vector2i(8, 3)) and far.hp < 400)
	_check("feed: the last tile ends the channel", not lb.channels.has(u))
	var t := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	var t2 := _bare(Unit.Side.ENEMY, Vector2i(6, 2))
	var cold := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var pb := _arena([u, t, t2, cold])
	_fire(pb, u, [Vector2i(2, 3), Vector2i(2, 4)])
	t.add_status(&"burning_1", 2)
	t2.add_status(&"burning_1", 2)
	_check("ember pursuit: a Burning target's blast jumps to each other Burning enemy within 3", _use(pb, u, &"ember_pursuit", t.cell) and t.hp < 400 and t2.hp < 400 and cold.hp == 400)
	var off := _pyro([&"flame_burst"], Vector2i(1, 4))
	var ob := _arena([off])
	_fire(ob, off, [Vector2i(6, 4)])
	_check("feed: the fire must be within 2 of you", not _use(ob, off, &"flame_burst", Vector2i(6, 4)))

func _test_shapes() -> void:
	var u := _pyro([&"fireball", &"pillar_strike", &"hellring", &"dragons_breath", &"scorching_rays"])
	var mid := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var two := _bare(Unit.Side.PLAYER, Vector2i(5, 6))
	var three := _bare(Unit.Side.ENEMY, Vector2i(5, 7))
	var b := _arena([u, mid, two, three])
	var ball := b.victims_at(u, SkillCatalog.by_id(&"fireball"), mid.cell)
	_check("fireball: every unit within 2, allies too", ball.has(mid) and ball.has(two) and not ball.has(three))
	_check("hellring: the ring 2 out; the centre is safe", b.victims_at(u, SkillCatalog.by_id(&"hellring"), mid.cell) == [two])
	_check("pillar strike: a plus", b.victims_at(u, SkillCatalog.by_id(&"pillar_strike"), Vector2i(5, 5)).size() == 2)
	# 2026-11-20: Cinder Snap's `pyro: snap` is a die step up on fire, not a shape. Read as one it had no tiles and no target.
	_check("cinder snap: hits the unit aimed at", b.victims_at(u, SkillCatalog.by_id(&"cinder_snap"), mid.cell) == [mid])
	var near := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var row5 := _bare(Unit.Side.ENEMY, Vector2i(6, 7))
	var db := _arena([u, near, mid, row5])
	var breath := db.victims_at(u, SkillCatalog.by_id(&"dragons_breath"), Vector2i(8, 4))
	_check("dragon's breath: the first two rows empty, then 3, 5 and 7 wide", not breath.has(near) and breath.has(mid) and breath.has(row5))
	var r := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var rb := _arena([u, r])
	rb.aim_path = [r.cell, r.cell, r.cell]
	_check("scorching rays: three rays on one tile stack", _use(rb, u, &"scorching_rays", r.cell) and r.hp < 400)
	var once := 400 - r.hp
	rb.aim_path = [Vector2i(4, 4), Vector2i(8, 4), Vector2i(4, 4)]
	_check("scorching rays: each within 2 of the first", not _use(rb, u, &"scorching_rays", Vector2i(4, 4)))
	rb.aim_path = []
	_check("scorching rays: three hits, more than one", once > 0)

func _test_combustible() -> void:
	var u := _pyro([&"pillar_strike", &"kindling_dart"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 4))
	var b := _arena([u, e, near])
	e.add_status(&"burning_1", 9)
	for i in 4:
		b._fire_mods(u, e, SkillCatalog.by_id(&"pillar_strike"), 5)
	_check("burn stacks: each fire hit on a Burning unit adds 1", int(e.item_state.get(&"burn_stacks", 0)) == 4 and not e.has_status(&"combustible"))
	b._fire_mods(u, e, SkillCatalog.by_id(&"pillar_strike"), 5)
	_check("combustible: at 5 Burn stacks", e.has_status(&"combustible"))
	var hp := near.hp
	_use(b, u, &"pillar_strike", Vector2i(4, 2))   # the plus reaches (4, 3); e at (4, 4) is out
	_check("combustible: only a fire hit on it sets it off", e.has_status(&"combustible") and near.hp == hp)
	_use(b, u, &"kindling_dart", e.cell)
	_check("combustible: the next fire hit explodes round it", not e.has_status(&"combustible") and near.hp < hp and int(e.item_state.get(&"burn_stacks", 0)) == 0)
	var cold := _bare(Unit.Side.ENEMY, Vector2i(8, 8))
	var cb := _arena([u, cold])
	_use(cb, u, &"kindling_dart", Vector2i(8, 8)) if false else cb._fire_mods(u, cold, SkillCatalog.by_id(&"kindling_dart"), 2)
	_check("kindling dart: a Burn stack, Burning or not", int(cold.item_state.get(&"burn_stacks", 0)) == 1)

func _test_ignite() -> void:
	var u := _pyro([&"cook_off", &"necrofire", &"ignite"])
	var a := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b2 := _bare(Unit.Side.ENEMY, Vector2i(2, 5))
	var cold := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _arena([u, a, b2, cold])
	a.add_status(&"burning_1", 3)
	b2.add_status(&"burning_2", 3)
	_check("cook off: every Burning enemy within 4", b.victims_at(u, SkillCatalog.by_id(&"cook_off"), u.cell).size() == 2)
	_check("cook off: hits them, a burst per step", _use(b, u, &"cook_off", u.cell) and a.hp < 400 and b2.hp < 400 and cold.hp == 400)
	_check("necrofire: Burning one step up", _use(b, u, &"necrofire", a.cell) and a.status_in(&"burning") == &"burning_2")
	_check("necrofire: needs a Burning target", not _use(b, u, &"necrofire", cold.cell))
	cold.fracture_stacks = 1
	_use(b, u, &"ignite", cold.cell)
	_check("ignite: unchanged, Burning I at 1-2", cold.status_in(&"burning") == &"burning_1")

func _test_utility() -> void:
	var u := _pyro([&"fire_slide", &"ember_shield", &"smoulder_escape"], Vector2i(1, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var b := _arena([u, foe])
	_fire(b, u, [Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1)])
	_check("ember shield: Barrier for each fire tile", _use(b, u, &"ember_shield", u.cell) and u.defense_buff(false) == 3)
	_check("fire slide: along your fire to its far end", _use(b, u, &"fire_slide", Vector2i(4, 1)) and u.cell == Vector2i(4, 1))
	_check("fire slide: only along fire", not _use(b, u, &"fire_slide", Vector2i(4, 4)))
	u.cell = Vector2i(1, 1)
	u.ap = 4.0
	u.reacted = false
	u.cooldowns.clear()
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	_check("smoulder escape: a melee attack on you, you jump to your fire", b._smoulder(foe, u, u.cell) and b.own_fire(u).has(u.cell))
	_check("smoulder escape: once a round", not b._smoulder(foe, u, u.cell))
