extends SceneTree
## godot --headless --path . -s res://scripts/tests/thornweaver_skills_test.gd  Expect FAILS 0.
## The Thornweaver after the rework of 2026-11-15 (docs/backlog/thornweaver_skills.md, "Rework"): the pitcher, Leash, Mirror
## Thorn, Seeds and their skills, Taproot, Sap, Reaching Vine, Spore Burst and the bramble skills. Never touches the run save.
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
	_test_pitcher()
	_test_leash_and_mirror()
	_test_seeds()
	_test_taproot_and_sap()
	_test_lines()
	_test_brambles()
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

func _weaver(ids: Array, cell := Vector2i(1, 4)) -> Unit:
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
	u.reacted = false
	Rules.forced_d20 = 1
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell)
	Rules.forced_d20 = 0
	return ok

func _ticks(b: Battle, n: int) -> void:
	for i in n:
		b._tick_objects()

func _brambles(b: Battle, u: Unit, cells: Array) -> void:
	for c: Vector2i in cells:
		b.field.tiles[c] = {"id": &"brambles", "ticks": 30}
	b.channels[u] = cells.duplicate()
	b.field.revision += 1

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"thornweaver" and s.personal_to == "":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Thornweaver has its 26", count == 26)
	for id: StringName in [&"sapling", &"barbed_hold", &"pull_together", &"grapple", &"snag", &"thorn_harvest", &"untangle", &"thorn_touch"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Mor's own is Seed Spit", SkillCatalog.by_id(&"seed_spit").personal_to == "Mor")
	_check("kept: Hedge Line, Bramble Patch, Thorn Burst, Snare", [&"hedge_line", &"bramble_patch", &"thorn_burst", &"snare"].all(func(id: StringName) -> bool: return SkillCatalog.by_id(id) != null))

func _test_pitcher() -> void:
	var u := _weaver([&"pitcher_bloom"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
	var b := _arena([u, e])
	_check("pitcher bloom: only a Restrained enemy", not _use(b, u, &"pitcher_bloom", e.cell))
	e.add_status(&"restrained", 2)
	e.fracture_stacks = 3
	_check("pitcher bloom: swallowed, off the board", _use(b, u, &"pitcher_bloom", e.cell) and b.unit_at(Vector2i(2, 4)) == null and not b.grid.has_tile(e.cell) and not e.has_status(&"restrained"))
	_check("pitcher bloom: it loses its turn and is digested, +1 a Fracture", b._iced_turn(e) and 400 - e.hp >= 4)
	_check("pitcher bloom: again, 1 AP, spit within 3, even on cooldown", _use(b, u, &"pitcher_bloom", Vector2i(4, 4), true) and e.cell == Vector2i(4, 4) and not e.item_state.has(&"held_by"))

func _test_leash_and_mirror() -> void:
	var u := _weaver([&"leash", &"mirror_thorn", &"bramble_patch"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b := _arena([u, e])
	e.fracture_stacks = 3
	_check("leash: on an enemy within 3", _use(b, u, &"leash", e.cell))
	b._verdant_turn_end(e)
	_check("leash: at the end of its turn, still near, it snaps: Snared II at 3", e.status_in(&"snared") == &"snared_2" and e.fracture_stacks == 0)
	var f := _bare(Unit.Side.ENEMY, Vector2i(3, 5))
	var u2 := _weaver([&"leash"], Vector2i(2, 6))
	var lb := _arena([u, u2, f])
	_use(lb, u, &"leash", f.cell)
	_use(lb, u2, &"leash", f.cell)
	lb._verdant_turn_end(f)
	_check("double leash: two snap together for Snared III", f.status_in(&"snared") == &"snared_3")
	var g := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var gb := _arena([u, g])
	_use(gb, u, &"leash", g.cell)
	g.cell = Vector2i(10, 8)
	gb._verdant_turn_end(g)
	_check("leash: walked out, nothing", g.status_in(&"snared") == &"")
	var mate := _bare(Unit.Side.PLAYER, Vector2i(1, 7))
	var mb := _arena([u, mate])
	_check("mirror thorn: on an ally", _use(mb, u, &"mirror_thorn", mate.cell))
	_use(mb, u, &"bramble_patch", Vector2i(3, 4))
	_check("mirror thorn: the patch lands again from the ally's tile", mb.field.surface_at(Vector2i(3, 4)) == &"brambles" and mb.field.surface_at(Vector2i(3, 7)) == &"brambles")

func _test_seeds() -> void:
	var u := _weaver([&"sow_seed", &"mass_sprout", &"burrow_step", &"sprout", &"parasite_seed", &"seed_spit"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 5))
	var b := _arena([u, e])
	for c: Vector2i in [Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4), Vector2i(4, 3)]:
		_use(b, u, &"sow_seed", c)
	_check("sow seed: at most 3, the oldest goes", b.seeds_of(u).size() == 3 and b._seed_at(u, Vector2i(3, 4)).is_empty())
	var start := u.cell
	_check("burrow step: swap places with a Seed", _use(b, u, &"burrow_step", Vector2i(5, 4)) and u.cell == Vector2i(5, 4) and not b._seed_at(u, start).is_empty())
	var x := _bare(Unit.Side.ENEMY, Vector2i(1, 3))
	var mb := _arena([u, x])
	mb._add_seed(u, Vector2i(1, 2), 30)
	u.cell = Vector2i(5, 5)
	_check("mass sprout: every Seed blooms at once, 2 to enemies near it", _use(mb, u, &"mass_sprout", u.cell) and x.hp == 398 and mb.seeds_of(u).is_empty())
	var y := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var sb := _arena([u, y])
	sb._add_seed(u, Vector2i(3, 5), 30)
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	u.reacted = false
	sb._apply_damage(u, y, 1, {}, Ability.DamageType.MAGICAL)
	var hp := y.hp
	_ticks(sb, Tuning.SPROUT_TICKS)
	_check("sprout: your hit near a Seed: it beams 2 ticks later, and withers", y.hp < hp and sb.seeds_of(u).is_empty())
	var z := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var pb := _arena([u, z])
	_use(pb, u, &"parasite_seed", z.cell)
	pb._apply_damage(u, z, 5, {}, Ability.DamageType.MAGICAL)
	_check("parasite seed: the first hit on it blooms for more", 400 - z.hp > 5 and not z.item_state.has(&"parasite"))
	var w := _bare(Unit.Side.ENEMY, Vector2i(5, 5))
	var wb := _arena([u, w])
	u.cell = Vector2i(5, 2)
	_check("seed spit: a hit and a Seed beside it", _use(wb, u, &"seed_spit", w.cell) and w.hp < 400 and wb.seeds_of(u).size() == 1)

func _test_taproot_and_sap() -> void:
	var u := _weaver([&"taproot", &"sap_blob"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _arena([u, e])
	_check("taproot: marks the enemy", _use(b, u, &"taproot", e.cell))
	e.cell = Vector2i(8, 4)
	_check("taproot: out of its circle, it is yanked back and hit", b._taproot_check(e) and e.cell == Vector2i(4, 4) and e.hp < 400)
	var f := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var fb := _arena([u, f])
	_use(fb, u, &"taproot", f.cell)
	_ticks(fb, Tuning.TAPROOT_TICKS)
	_check("taproot: when the time ends, too", f.hp < 400 and fb.board_objects.is_empty())
	var s := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var near := _bare(Unit.Side.PLAYER, Vector2i(3, 5))
	var sb := _arena([u, s, near])
	_check("sap blob: a slam, then Sap on its tile", _use(sb, u, &"sap_blob", s.cell) and s.hp < 400)
	var hp := s.hp
	_ticks(sb, Tuning.SAP_TICKS)
	_check("sap blob: it bursts at +6, allies too, cutting enemies' walks", s.hp < hp and near.hp < 400 and s.item_state.has(&"walk_cut"))
	var t := _bare(Unit.Side.ENEMY, Vector2i(2, 2))
	var tb := _arena([u, t])
	_use(tb, u, &"sap_blob", t.cell)
	t.cell = Vector2i(3, 2)
	u.cell = Vector2i(2, 2)
	tb._step_on_sap(u)
	_check("sap blob: step on it first, it bursts now and the cooldown resets", t.hp < 400 and not u.on_cooldown(SkillCatalog.by_id(&"sap_blob")))

func _test_lines() -> void:
	var u := _weaver([&"reaching_vine", &"spore_burst", &"rescue_vine", &"sap_blob"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _arena([u, e])
	_check("reaching vine: hits the enemies on a line of 4", _use(b, u, &"reaching_vine", Vector2i(5, 4)) and e.hp < 400 and e.item_state.has(&"walk_cut"))
	_check("vine reel: with no Sap, you are reeled to the farthest enemy hit", u.cell == Vector2i(3, 4))
	var c := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var hit := _bare(Unit.Side.ENEMY, Vector2i(2, 2))
	var cb := _arena([u, c, hit])
	u.cell = Vector2i(1, 2)
	cb.board_objects.append({"kind": &"sap", "owner": u, "cell": Vector2i(4, 2), "ticks": 6, "dice": "1d8", "ability": SkillCatalog.by_id(&"sap_blob")})
	_use(cb, u, &"reaching_vine", Vector2i(5, 2))
	_check("reaching vine: across your Sap, you charge to it dragging them", u.cell.x > 1 and hit.cell.x > 2)
	var first := _bare(Unit.Side.ENEMY, Vector2i(4, 6))
	var beside := _bare(Unit.Side.PLAYER, Vector2i(4, 7))
	var sb := _arena([u, first, beside])
	u.cell = Vector2i(1, 6)
	_check("spore burst: on the first unit and those next to it, allies too", _use(sb, u, &"spore_burst", Vector2i(6, 6)) and first.hp < 400 and beside.hp < 400)
	var mate := _bare(Unit.Side.PLAYER, Vector2i(6, 1))
	var rb := _arena([u, mate])
	u.cell = Vector2i(1, 1)
	_check("rescue vine: an ally pulled 3 toward you", _use(rb, u, &"rescue_vine", mate.cell) and mate.cell == Vector2i(3, 1))

func _test_brambles() -> void:
	var u := _weaver([&"bramble_bloom", &"overgrowth", &"harvest"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
	var b := _arena([u, e])
	_brambles(b, u, [Vector2i(3, 4), Vector2i(3, 5)])
	_check("bramble bloom: a tile of your brambles flowers", _use(b, u, &"bramble_bloom", Vector2i(3, 4)))
	b._verdant_turn_end(e)
	_check("bramble bloom: a unit ending its turn on it takes damage", e.hp < 400)
	_check("overgrowth: your brambles spread 1 in every direction", _use(b, u, &"overgrowth", u.cell) and b.field.surface_at(Vector2i(3, 6)) == &"brambles" and b.field.surface_at(Vector2i(2, 4)) == &"brambles")
	var hp := e.hp
	u.cooldowns[SkillCatalog.by_id(&"bramble_bloom")] = 3
	_check("harvest: your brambles in a line of 4 are used up, hitting the units next to them", _use(b, u, &"harvest", Vector2i(5, 4)) and e.hp < hp and b.field.surface_at(Vector2i(2, 4)) != &"brambles")
	_check("harvest: your Bound cooldowns reset", not u.on_cooldown(SkillCatalog.by_id(&"bramble_bloom")))
