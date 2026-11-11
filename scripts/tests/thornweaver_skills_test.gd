extends SceneTree
## godot --headless --path . -s res://scripts/tests/thornweaver_skills_test.gd  Expect FAILS 0.
## The Thornweaver's skills of 2026-11-12 (docs/backlog/thornweaver_skills.md): channeled brambles and Bound skills from them,
## pulls, Grapple, Barbed Hold, Hedge Line, and Snared, Disarmed, Tangled and Briar Ward. Never touches the run save.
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
	_test_pulls()
	_test_guards()
	_test_spells()
	_test_payoffs()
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

func _weaver(ids: Array, cell := Vector2i(1, 1)) -> Unit:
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
		if s.archetype == &"thornweaver" and s.personal_to == "" and not s.is_hybrid():
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Thornweaver has its 20", count == 20)
	for id: StringName in [&"thorn_lash", &"vine_snare", &"thorn_flick"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Thorn Touch (Mor) stays", SkillCatalog.by_id(&"thorn_touch") != null)

func _test_ground() -> void:
	var u := _weaver([&"bramble_patch", &"hedge_line", &"briar_ward", &"thorn_burst", &"creeping_vines"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(7, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(1, 4))
	var b := _arena([u, foe, ally])
	_check("bound: nothing without your brambles", not _use(b, u, &"thorn_burst", Vector2i(3, 1)))
	_check("bramble patch: a channeled 2x2", _use(b, u, &"bramble_patch", Vector2i(3, 1)) and b.own_brambles(u).size() == 4)
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	b.units.append(near)
	var hp := near.hp
	_check("thorn burst: a tile of your brambles bursts", _use(b, u, &"thorn_burst", Vector2i(4, 1)) and near.hp < hp)
	_check("thorn burst: only at your brambles", not _use(b, u, &"thorn_burst", Vector2i(6, 6)))
	_check("creeping vines: they grow toward the target", _use(b, u, &"creeping_vines", foe.cell) and b.own_brambles(u).has(Vector2i(5, 1)))
	near.cell = Vector2i(3, 2)
	b._enter_ground(near)
	_check("brambles: a unit in them is Restrained I", near.has_status(&"restrained"))
	_use(b, u, &"briar_ward", ally.cell)
	ally.cell = Vector2i(4, 2)
	b._enter_ground(ally)
	_check("briar ward: not Restrained by brambles", not ally.has_status(&"restrained"))
	var h := _weaver([&"hedge_line"], Vector2i(1, 6))
	var b2 := _arena([h, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("hedge line: 4 tiles on from the aim", _use(b2, h, &"hedge_line", Vector2i(3, 6)) and b2.own_brambles(h).has(Vector2i(6, 6)))
	var walker := _bare(Unit.Side.ENEMY, Vector2i(4, 6))
	b2.units.append(walker)
	_check("hedge line: a walk into it ends there", b2._in_hedge(walker))
	walker.statuses[Tuning.STATUS_BRIAR_WARD] = 2
	_check("hedge line: Briar Ward walks through", not b2._in_hedge(walker))

func _test_pulls() -> void:
	var u := _weaver([&"bramble_patch", &"grasping_roots", &"vine_lasso", &"pull_together"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, foe])
	_use(b, u, &"bramble_patch", Vector2i(3, 1))
	_check("grasping roots: pulled 1 tile into your brambles", _use(b, u, &"grasping_roots", foe.cell) and foe.cell == Vector2i(4, 1))
	var l := _weaver([&"vine_lasso"])
	var far := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b2 := _arena([l, far])
	_check("vine lasso: with no brambles, toward you", _use(b2, l, &"vine_lasso", far.cell) and far.cell == Vector2i(3, 1))
	var a := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var c := _bare(Unit.Side.ENEMY, Vector2i(6, 3))
	b2.units.append(a)
	b2.units.append(c)
	l.learn(SkillCatalog.by_id(&"pull_together"))
	far.cell = Vector2i(11, 8)   # out of the pair's reach
	var pt := _use(b2, l, &"pull_together", a.cell)
	_check("pull together: each a tile toward the other", pt and a.cell == Vector2i(4, 3) and c.cell == Vector2i(5, 3))

func _test_guards() -> void:
	var u := _weaver([&"grapple", &"bramble_patch", &"barbed_hold", &"hold_for_the_party", &"lash_back"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, foe])
	_check("grapple: an enemy next to you", _use(b, u, &"grapple", foe.cell, 2) and foe.grappled_by() == u)
	_check("grapple: neither can walk", u.walk_budget() == 0 and foe.walk_budget() == 0)
	u.guards.clear()
	_check("grapple: it ends with the guard", foe.grappled_by() == null and foe.walk_budget() > 0)
	_use(b, u, &"bramble_patch", Vector2i(3, 2))
	var held := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	b.units.append(held)
	_check("barbed hold: a guard", _use(b, u, &"barbed_hold", u.cell) and u.guards.has(&"barbed"))
	var hp := held.hp
	_check("barbed hold: stepping out, barbs and its move ends", b._barbed_hold(held, Vector2i(5, 3)) and held.hp < hp)
	_check("barbed hold: once", not b._barbed_hold(held, Vector2i(5, 3)))
	var hurt := _bare(Unit.Side.PLAYER, Vector2i(5, 2))
	b.units.append(hurt)
	var window := {"kind": &"hit", "attacker": held, "victim": hurt, "stacks": 0, "physical": true, "melee": true}
	u.reacted = false
	u.ap = 4.0
	u.battery = [u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	var ready: Ability = u.ready_retaliation(window)
	_check("lash back: answers a hit on an ally next to your brambles", ready != null and ready.get("retaliates") == &"lash")
	hurt.cell = Vector2i(10, 8)
	_check("lash back: not one far from them", u.ready_retaliation(window) == null)
	_use(b, u, &"hold_for_the_party", u.cell, 3)
	var mate := _bare(Unit.Side.PLAYER, Vector2i(5, 5))
	b.units.append(mate)
	held.add_status(&"restrained", 2)
	var hit := SkillCatalog.by_id(&"snag")
	var up := false
	for i in 20:
		up = up or b._thorn_mods(mate, held, hit, 4) > 4
	_check("hold for the party: allies' hits on a Restrained enemy are steps up", up)

func _test_spells() -> void:
	var u := _weaver([&"snag", &"barbs", &"thorn_harvest", &"strangling_growth", &"untangle", &"bramble_patch"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b := _arena([u, foe, ally])
	u.battery.clear()
	b.current = u
	u.ap = 4.0
	u.earned_energy = false
	var hp := foe.hp
	_check("snag: a small hit", b.use_ability(u, SkillCatalog.by_id(&"snag"), foe.cell) and foe.hp < hp)
	_check("snag: its Base earns a pip", u.energy_held() == 1)
	var barbed := _use(b, u, &"barbs", foe.cell, 2)
	_check("barbs: Armor Shred, not Fracture", barbed and foe.armor_shred_stacks == 2 and foe.fracture_stacks == 0)
	_check("strangling growth: only at a Restrained target", not _use(b, u, &"strangling_growth", foe.cell))
	foe.add_status(&"restrained", 2)
	var ct := foe.ct
	_check("strangling growth: its turn comes later", _use(b, u, &"strangling_growth", foe.cell, 3) and foe.ct < ct)
	ally.add_status(&"restrained", 2)
	ally.add_status(&"tangled_1", 2)
	_check("untangle: Restrained and Tangled go", _use(b, u, &"untangle", ally.cell) and not ally.has_status(&"restrained") and ally.status_in(&"tangled") == &"")
	_use(b, u, &"bramble_patch", Vector2i(4, 1))
	var hf := foe.hp
	_check("thorn harvest: units in your brambles are hit", _use(b, u, &"thorn_harvest", u.cell) and foe.hp < hf)
	_check("thorn harvest: those brambles are gone", b.field.surface_at(Vector2i(4, 1)) == &"" and b.own_brambles(u).is_empty())

func _test_payoffs() -> void:
	var u := _weaver([&"snare", &"disarm", &"vine_link"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var mate := _bare(Unit.Side.ENEMY, Vector2i(8, 1))
	var b := _arena([u, e, mate])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"snare"), e, {"success": false}, {}, u)
	_check("snare: Snared II at 3", e.status_in(&"snared") == &"snared_2")
	_check("snared II: it can't walk, and it's Restrained", e.walk_budget() == 0 and e.is_restrained())
	e.statuses.clear()
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"snare"), e, {"success": false}, {}, u)
	_check("snared III: it loses its turn", b._iced_turn(e))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(9, 8))
	boss.stun_resist = true
	boss.fracture_stacks = 5
	b.units.append(boss)
	b._consume_stacks(SkillCatalog.by_id(&"snare"), boss, {"success": false}, {}, u)
	_check("a boss gets Snared II for III", boss.status_in(&"snared") == &"snared_2")
	e.statuses.clear()
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"disarm"), e, {"success": false}, {}, u)
	var swing := SkillDef.new()
	swing.weapon_dice = true
	swing.ap_cost = 1.0
	_check("disarmed II: no weapon skills", e.status_in(&"disarmed") == &"disarmed_2" and not e.can_use(swing))
	e.statuses.clear()
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"vine_link"), e, {"success": false}, {}, u)
	_check("vine link: Tangled II, tied to the nearest other enemy", e.status_in(&"tangled") == &"tangled_2" and e.item_state.get(&"tangled_to") == mate)
	b._tangle_drag(e)
	_check("tangled II: the tied unit is dragged 2 tiles after it", mate.cell == Vector2i(6, 1))
