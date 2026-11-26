extends SceneTree
## godot --headless --path . -s res://scripts/tests/mender_skills_test.gd  Expect FAILS 0.
## The Mender after the rework of 2026-11-15 (docs/backlog/mender_skills.md, "Rework"): Cocoon, Kindred Link and Heal Link,
## Moonglow, Leaf Leap, Grove Drift, Swift Bloom, Dewdrop and the kept skills. Never touches the run save.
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
	_test_cocoon()
	_test_links()
	_test_moonglow_and_leap()
	_test_grove()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 100
	u.ap = 4.0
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

func _mender(ids: Array, cell := Vector2i(1, 4)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"verdant": 2}
	u.skill_slots = 40
	for id in ids:
		u.learn(SkillCatalog.by_id(id))
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, keep_cd := false) -> bool:
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	if not keep_cd:
		u.cooldowns.clear()
	return b.use_ability(u, SkillCatalog.by_id(id), cell)

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"mender" and s.personal_to == "" and not s.instant:
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Mender has its 13", count == 13)
	for id: StringName in [&"triage", &"mend_chain", &"bud", &"regrowth", &"purge", &"empower", &"lifebond", &"soft_mend", &"battle_hymn"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Lume's own is Dewdrop", SkillCatalog.by_id(&"dewdrop").personal_to == "Lume")
	_check("the Divine role's Instant is Swift Bloom", SkillCatalog.by_id(&"swift_bloom") != null and SkillCatalog.by_id(&"swift_bloom").instant)
	var priest: Array = load("res://data/units/war_priest.tres").skill_ids
	_check("the War Priest has Kindred Link and Grasping Roots", priest.has(&"kindred_link") and priest.has(&"grasping_roots") and not priest.has(&"triage"))

func _test_cocoon() -> void:
	var u := _mender([&"cocoon"])
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 4))
	var b := _arena([u, mate])
	_check("cocoon: an adjacent ally, off the board", _use(b, u, &"cocoon", mate.cell) and b.unit_at(Vector2i(2, 4)) == null and not b.grid.has_tile(mate.cell))
	_check("cocoon: it loses its turn and heals", b._iced_turn(mate) and mate.hp > 100)
	_check("cocoon: again, 1 AP, placed within 3", _use(b, u, &"cocoon", Vector2i(3, 5), true) and mate.cell == Vector2i(3, 5))

func _test_links() -> void:
	var u := _mender([&"kindred_link", &"swift_bloom"])
	var mate := _bare(Unit.Side.PLAYER, Vector2i(3, 4))
	var other := _bare(Unit.Side.PLAYER, Vector2i(1, 6))
	var b := _arena([u, mate, other])
	var armor := u.defense_buff(true)
	_check("kindred link: heals the ally now", _use(b, u, &"kindred_link", mate.cell) and mate.hp > 100)
	_check("kindred link: linked, and you have +2 Armor", mate.item_state.get(&"kindred_by") == u and u.defense_buff(true) == armor + 2)
	var hp := mate.hp
	b._verdant_turn(mate)
	_check("kindred link: within 4, it heals at its turn start", mate.hp > hp)
	hp = mate.hp
	_use(b, u, &"swift_bloom", other.cell)
	_check("heal link: your other heals heal it for half", other.hp > 100 and mate.hp > hp)
	mate.cell = Vector2i(10, 8)
	b._verdant_turn(mate)
	_check("kindred link: beyond 4 it breaks", not mate.item_state.has(&"kindred_by"))

func _test_moonglow_and_leap() -> void:
	var u := _mender([&"moonglow", &"leaf_leap", &"dewdrop"])
	var near := _bare(Unit.Side.PLAYER, Vector2i(3, 4))
	var far := _bare(Unit.Side.PLAYER, Vector2i(9, 4))
	var b := _arena([u, near, far])
	_check("moonglow: every ally within 3, you too, gains Healing", _use(b, u, &"moonglow", u.cell) and u.has_status(&"healing") and near.has_status(&"healing") and not far.has_status(&"healing"))
	var pulled := _bare(Unit.Side.PLAYER, Vector2i(4, 1))
	var lb := _arena([u, pulled])
	var start := pulled.cell
	_check("leaf leap: leap with a heal", _use(lb, u, &"leaf_leap", Vector2i(2, 2)) and u.cell == Vector2i(2, 2) and u.hp > 100)
	_check("leaf leap: the nearest ally within 3 is pulled toward you", Grid.distance(pulled.cell, u.cell) < Grid.distance(start, u.cell))
	var d := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var db := _arena([u, d])
	_check("dewdrop: an ally heals now and next turn", _use(db, u, &"dewdrop", d.cell) and d.hp > 100 and d.has_status(&"healing"))

func _test_grove() -> void:
	var u := _mender([&"grove", &"grove_drift", &"bloom_burst"])
	var b := _arena([u])
	_check("grove: still a channel", _use(b, u, &"grove", Vector2i(3, 4)) and not b.own_grove(u).is_empty())
	var first: Vector2i = b.own_grove(u)[0]
	_check("grove drift: the Grove moves up to 3", _use(b, u, &"grove_drift", first + Vector2i(2, 0)) and b.own_grove(u).has(first + Vector2i(2, 0)) and not b.own_grove(u).has(first))
