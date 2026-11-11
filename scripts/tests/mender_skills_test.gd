extends SceneTree
## godot --headless --path . -s res://scripts/tests/mender_skills_test.gd  Expect FAILS 0.
## The Mender's skills of 2026-11-12 (docs/backlog/mender_skills.md): the channeled Grove and Bound skills from it, heals with a
## cost or a delay, cleanses by tier, buffs, Last Leaf, and Wilted, Healing, Lifebond, Ward Seed, Empowered and Pollen.
## Never touches the run save.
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
	_test_grove()
	_test_heals()
	_test_cleanses()
	_test_buffs()
	_test_guards()
	_test_wilt()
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

func _mender(ids: Array, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.discipline_ranks = {&"verdant": 2}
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
		if s.archetype == &"mender" and s.personal_to == "" and not s.is_hybrid() and s.skill_id != &"battle_hymn":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Mender has its 20", count == 20)
	_check("Mend is cut", SkillCatalog.by_id(&"mend") == null)
	_check("Cleanse is cut", SkillCatalog.by_id(&"cleanse") == null)
	_check("Battle Hymn stays", SkillCatalog.by_id(&"battle_hymn") != null)

func _test_grove() -> void:
	var u := _mender([&"grove", &"bloom_burst", &"quickening", &"pollen_lift", &"root_mend"])
	var ally := _bare(Unit.Side.PLAYER, Vector2i(4, 2))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(11, 8))
	var b := _arena([u, ally, foe])
	_check("bound: nothing without your Grove", not _use(b, u, &"bloom_burst", u.cell))
	_check("grove: a channeled 2x2", _use(b, u, &"grove", Vector2i(3, 2)) and b.field.surface_at(Vector2i(4, 3)) == &"grove" and b.own_grove(u).size() == 4)
	ally.hp = 300
	_check("bloom burst: allies in your Grove restore HP", _use(b, u, &"bloom_burst", u.cell) and ally.hp > 300)
	_check("bloom burst: using a Bound skill keeps the Grove", b.channels.has(u))
	_check("pollen lift: allies in your Grove gain Pollen", _use(b, u, &"pollen_lift", u.cell, 2) and ally.has_status(Tuning.STATUS_POLLEN) and int(ally.item_state.get(&"pollen", 0)) == 2)
	var before := ally.ct
	_check("quickening: an ally in your Grove, its turn sooner", _use(b, u, &"quickening", ally.cell) and ally.ct != before)
	_check("quickening: not an ally outside it", not _use(b, u, &"quickening", Vector2i(11, 8)))
	_check("root mend: a guard", _use(b, u, &"root_mend", u.cell) and u.guards.has(&"rootmend"))
	ally.hp = 150
	b._root_mend(ally)
	_check("root mend: below half, it restores at once", ally.hp > 150 and not u.guards.has(&"rootmend"))
	b.current = ally
	ally.hp = 300
	b.end_turn()
	_check("grove: an ally ending its turn in it restores HP", ally.hp > 300)

func _test_heals() -> void:
	var u := _mender([&"triage", &"mend_chain", &"bud", &"regrowth", &"graft", &"thorn_prick"])
	var a1 := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var a2 := _bare(Unit.Side.PLAYER, Vector2i(4, 1))
	var a3 := _bare(Unit.Side.PLAYER, Vector2i(5, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var b := _arena([u, a1, a2, a3, foe])
	a1.hp = 300
	a2.hp = 200
	_check("triage: the lowest ally, wherever it is aimed", _use(b, u, &"triage", a1.cell) and a2.hp > 200 and a1.hp == 300)
	a1.hp = 300
	a2.hp = 300
	a3.hp = 300
	_check("mend chain: tier 2 jumps twice", _use(b, u, &"mend_chain", a1.cell, 2) and a1.hp > 300 and a2.hp > 300 and a3.hp > 300)
	a1.hp = 300
	_check("bud: it charges", _use(b, u, &"bud", a1.cell) and b.is_charging(u))
	b._resolve_cast(b.pending_cast_of(u))
	_check("bud: it lands on the ally on the tile", a1.hp > 300)
	_check("regrowth: Healing", _use(b, u, &"regrowth", a3.cell, 3) and a3.has_status(Tuning.STATUS_HEALING) and String(a3.item_state.get(&"healing_dice", "")) == "1d8")
	a1.hp = 300
	u.hp = 400
	_check("graft: up to 6 of your HP", _use(b, u, &"graft", a1.cell) and a1.hp == 306 and u.hp == 394)
	u.battery.clear()
	b.current = u
	u.ap = 4.0
	u.cooldowns.clear()
	u.earned_energy = false
	var tp := SkillCatalog.by_id(&"thorn_prick")
	var hp := foe.hp
	_check("thorn prick: a small hit", b.use_ability(u, tp, foe.cell) and foe.hp < hp)
	_check("thorn prick: its Base earns a pip", u.energy_held() == 1)

func _test_cleanses() -> void:
	var u := _mender([&"purge", &"absorb_affliction", &"extend", &"rescue_bloom"])
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var b := _arena([u, a, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	a.add_status(&"burning_2", 3)
	a.add_status(&"wet", 3)
	_use(b, u, &"purge", a.cell)
	_check("purge: its highest-tier bad status goes", a.status_in(&"burning") == &"" and a.has_status(&"wet"))
	a.add_status(&"burning_2", 3)
	_use(b, u, &"absorb_affliction", a.cell)
	_check("absorb affliction: onto you, a tier lower", a.status_in(&"burning") == &"" and u.status_in(&"burning") == &"burning_1")
	a.statuses[&"elusive"] = 2
	_use(b, u, &"extend", a.cell, 2)
	_check("extend: good statuses last longer", int(a.statuses[&"elusive"]) == 4)
	var down := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	b.units.append(down)
	down.hp = 0
	down.go_down(Tuning.DOWN_TURNS)
	_check("rescue bloom: a Down ally stands up from range", _use(b, u, &"rescue_bloom", down.cell) and not down.is_down() and down.hp == 100)

func _test_buffs() -> void:
	var u := _mender([&"ward_seed", &"empower", &"lifebond"])
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	a.discipline_ranks = {&"verdant": 2}
	a.skill_slots = 20
	a.learn(SkillCatalog.by_id(&"graft"))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, a, foe])
	_use(b, u, &"ward_seed", a.cell)
	_check("ward seed: no tier I bad status", not a.add_status(&"burning_1", 2) and a.add_status(&"burning_2", 2))
	_check("empower: on an ally", _use(b, u, &"empower", a.cell) and a.has_status(Tuning.STATUS_EMPOWERED))
	var mate := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	b.units.append(mate)
	mate.hp = 300
	a.hp = 400
	a.battery = [a.energy_type] as Array[int]
	b.current = a
	a.ap = 4.0
	_check("empower: the next tiered skill is a tier higher, at its own cost", b.use_ability(a, SkillCatalog.by_id(&"graft"), mate.cell) and mate.hp == 308 and a.energy_held() == 0 and not a.has_status(Tuning.STATUS_EMPOWERED))
	_check("lifebond: on an ally", _use(b, u, &"lifebond", a.cell, 3) and a.has_status(Tuning.STATUS_LIFEBOND))
	a.hp = 300
	var hits := Ability.new()
	hits.damage_dice = "1d4"
	hits.range_tiles = 1
	hits.ap_cost = 1.0
	hits.roll = Ability.Roll.AUTO
	b.current = a
	a.ap = 4.0
	var hp := foe.hp
	b.use_ability(a, hits, foe.cell)
	_check("lifebond: its hit restores 3 HP", foe.hp < hp and a.hp == 303)

func _test_guards() -> void:
	var u := _mender([&"last_leaf"])
	var a := _bare(Unit.Side.PLAYER, Vector2i(3, 1))
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, a, foe])
	_check("last leaf: a guard", _use(b, u, &"last_leaf", u.cell) and u.guards.has(&"leaf"))
	a.hp = 0
	_check("last leaf: a falling ally in range stays at 1 HP", b._last_leaf(a))
	_check("last leaf: once a battle", not _use(b, u, &"last_leaf", u.cell))

func _test_wilt() -> void:
	var u := _mender([&"wilt"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"wilt"), e, {"success": false}, {}, u)
	_check("wilt: Wilted II at 3", e.status_in(&"wilted") == &"wilted_2")
	e.hp = 300
	_check("wilted II: no healing", b._heal_hp(e, 20) == 0)
	e.statuses.erase(&"wilted_2")
	e.add_status(&"wilted_1", 2)
	_check("wilted I: healing halved", b._heal_hp(e, 20) == 10)
