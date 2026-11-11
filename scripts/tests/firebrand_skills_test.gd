extends SceneTree
## godot --headless --path . -s res://scripts/tests/firebrand_skills_test.gd  Expect FAILS 0.
## The Firebrand's skills of 2026-11-11 (docs/backlog/firebrand_skills.md): glare (Advantage against a target facing it),
## light that skips allies and Blinds those facing it, channeled light, and Transfixed and Washed Out. Never touches the run save.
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
	_test_glare()
	_test_light()
	_test_bound()
	_test_spells()
	_test_buffs()
	_test_payoffs()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i, face := Vector2i.ZERO) -> Unit:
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
	u.facing = face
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

func _brand(ids: Array, cell := Vector2i(1, 1)) -> Unit:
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
		if s.archetype == &"firebrand" and s.personal_to == "" and s.skill_id != &"flash":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Firebrand has its 18, and Flash", count == 18 and SkillCatalog.by_id(&"flash") != null)
	_check("Flame Arc is cut", SkillCatalog.by_id(&"flame_arc") == null)
	_check("Ember Lash moved to the Pyromancer", SkillCatalog.by_id(&"ember_lash").archetype == &"pyromancer")

func _test_glare() -> void:
	var u := _brand([&"glare"])
	var facing := _bare(Unit.Side.ENEMY, Vector2i(4, 1), Vector2i(-1, 0))
	var away := _bare(Unit.Side.ENEMY, Vector2i(1, 4), Vector2i(0, 1))
	var b := _arena([u, facing, away])
	var glare := SkillCatalog.by_id(&"glare")
	_check("glare: a target facing you meets the condition", Rules.weapon_condition(u, facing, glare, b.units) != "")
	_check("glare: one turned away doesn't", Rules.weapon_condition(u, away, glare, b.units) == "")
	_check("glare: the facing target saves at Disadvantage", Rules.save_mode(u, facing, glare, b.units) == Rules.Mode.DIS)

func _test_light() -> void:
	var u := _brand([&"halo", &"dispel_the_shadows"])
	var hider := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var b := _arena([u, hider])
	_check("halo: light on and around you", _use(b, u, &"halo", u.cell) and b.own_light(u).size() >= 3)
	hider.add_status(&"obscured", 2)
	b._enter_ground(hider)
	_check("light: nobody in it is Obscured", not hider.has_status(&"obscured"))
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	b.move_unit(u, Vector2i(4, 1))
	_check("halo: it moves with you", b.field.surface_at(Vector2i(4, 2)) == &"light" and b.field.surface_at(Vector2i(1, 2)) == &"")
	var smoke := _bare(Unit.Side.ENEMY, Vector2i(5, 3))
	b.units.append(smoke)
	b.field.apply(&"smoke", [Vector2i(5, 3), Vector2i(6, 3)])
	smoke.add_status(&"obscured", 2)
	_check("dispel the shadows: smoke cleared, Obscured ended", _use(b, u, &"dispel_the_shadows", Vector2i(5, 3)) and b.field.surface_at(Vector2i(6, 3)) == &"" and not smoke.has_status(&"obscured"))
	var l := _brand([&"lighthouse"])
	var b2 := _arena([l, _bare(Unit.Side.ENEMY, Vector2i(11, 8))])
	_check("lighthouse: a 5-tile beam", _use(b2, l, &"lighthouse", Vector2i(2, 1)) and b2.own_light(l).size() == 5 and b2.field.surface_at(Vector2i(6, 1)) == &"light")
	b2._turn_beam(l)
	_check("lighthouse: it turns clockwise at your turn start", b2.field.surface_at(Vector2i(1, 4)) == &"light" and b2.field.surface_at(Vector2i(4, 1)) == &"")

func _test_bound() -> void:
	var u := _brand([&"halo", &"corona_lash", &"solar_flare", &"glint"], Vector2i(4, 4))
	var facing := _bare(Unit.Side.ENEMY, Vector2i(5, 4), Vector2i(-1, 0))
	var away := _bare(Unit.Side.ENEMY, Vector2i(4, 5), Vector2i(0, 1))
	var b := _arena([u, facing, away])
	_check("bound: nothing without your light", not _use(b, u, &"solar_flare", u.cell))
	_use(b, u, &"halo", u.cell)
	var h1 := facing.hp
	var h2 := away.hp
	_check("solar flare: enemies in your light facing you", _use(b, u, &"solar_flare", u.cell) and facing.hp < h1 and away.hp == h2)
	var far := _bare(Unit.Side.ENEMY, Vector2i(4, 7))
	b.units.append(far)
	var hf := far.hp
	_check("corona lash: within 2 of your light", _use(b, u, &"corona_lash", far.cell) and far.hp < hf)
	u.ap = 6.0
	u.battery = [u.energy_type, u.energy_type] as Array[int]
	u.cooldowns.clear()
	b.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	var turner := _bare(Unit.Side.ENEMY, Vector2i(3, 4), Vector2i(-1, 0))
	b.units.append(turner)
	turner.item_state[&"prev_facing"] = Vector2i(-1, 0)
	turner.facing = Vector2i(1, 0)
	var ht := turner.hp
	b._offer_ambush(turner, turner.cell)
	_check("glint: an enemy in your light turning to face you takes a hit", turner.hp < ht)

func _test_spells() -> void:
	var u := _brand([&"glare", &"noon_beam", &"eclipse", &"dazzle_turn", &"moth_to_flame", &"afterimage"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(3, 1), Vector2i(-1, 0))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 1), Vector2i(-1, 0))
	var b := _arena([u, foe, ally])
	_check("noon beam: charged down a line", _use(b, u, &"noon_beam", Vector2i(4, 1)) and b.is_charging(u))
	var hf := foe.hp
	b._resolve_cast(b.pending_cast_of(u))
	_check("noon beam: light skips the ally, hits the enemy", foe.hp < hf and ally.hp == 400)
	_check("light: the ally facing you is Blinded", ally.has_status(&"blinded"))
	ally.turn_to(Vector2i(0, 1))
	_check("blinded: turning ends it", not ally.has_status(&"blinded"))
	var near := _bare(Unit.Side.ENEMY, Vector2i(1, 3), Vector2i(0, 1))
	b.units.append(near)
	_check("dazzle turn: enemies near you turn to face you", _use(b, u, &"dazzle_turn", u.cell) and near.faces(u.cell))
	var moth := _bare(Unit.Side.ENEMY, Vector2i(1, 5), Vector2i(0, -1))
	b.units.append(moth)
	_check("moth to flame: pulls an enemy that faces you", _use(b, u, &"moth_to_flame", moth.cell) and moth.cell == Vector2i(1, 4) or moth.cell == Vector2i(1, 3))
	_check("afterimage: a dart", _use(b, u, &"afterimage", Vector2i(1, 2)) or _use(b, u, &"afterimage", Vector2i(0, 1)))
	var e := _brand([&"eclipse"], Vector2i(6, 6))
	var watcher := _bare(Unit.Side.ENEMY, Vector2i(7, 6), Vector2i(-1, 0))
	var turned := _bare(Unit.Side.ENEMY, Vector2i(5, 6), Vector2i(-1, 0))
	var b2 := _arena([e, watcher, turned])
	_check("eclipse: charged on yourself", _use(b2, e, &"eclipse", e.cell) and b2.is_charging(e))
	b2._resolve_cast(b2.pending_cast_of(e))
	_check("eclipse: only enemies facing you", watcher.hp < 400 and turned.hp == 400)

func _test_buffs() -> void:
	var u := _brand([&"radiant_ward", &"pincer_light", &"warm_glow", &"shaded_eyes"])
	var foe := _bare(Unit.Side.ENEMY, Vector2i(2, 1), Vector2i(-1, 0))
	foe.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	var ally := _bare(Unit.Side.PLAYER, Vector2i(1, 2))
	var b := _arena([u, foe, ally])
	_check("radiant ward: set", _use(b, u, &"radiant_ward", u.cell))
	_check("radiant ward: a melee attack from an enemy facing you has Disadvantage", Rules.get_roll_mode(foe, u, foe.weapon_for(null).ability, b.units) == Rules.Mode.DIS)
	_check("warm glow: set", _use(b, u, &"warm_glow", u.cell, 3))
	u.hp = 300
	b._warm_glow(u)
	_check("warm glow: 3 HP for the enemy facing you", u.hp == 303)
	_check("shaded eyes: allies near you", _use(b, u, &"shaded_eyes", u.cell) and ally.has_status(&"shaded_eyes"))
	_check("pincer light: set", _use(b, u, &"pincer_light", u.cell, 3) and int(u.guards.get(&"pincer", 0)) == 3)

func _test_payoffs() -> void:
	var u := _brand([&"transfix", &"overexposure"])
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 4), Vector2i(0, 1))
	var b := _arena([u, e])
	e.fracture_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"transfix"), e, {"success": false}, {}, u)
	_check("transfix: Transfixed II at 3", e.status_in(&"transfixed") == &"transfixed_2")
	b._transfix_turn(e)
	_check("transfixed: it turns to face you at its turn start", e.faces(u.cell))
	var before := e.facing
	e.turn_to(Vector2i(0, 1))
	_check("transfixed II: it can't turn away", e.facing == before)
	e.statuses.clear()
	e.fracture_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"transfix"), e, {"success": false}, {}, u)
	_check("transfixed III: it loses its turn", b._iced_turn(e))
	e.fracture_stacks = 3
	e.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	b._consume_stacks(SkillCatalog.by_id(&"overexposure"), e, {"success": false}, {}, u)
	u.facing = Vector2i(0, 1)
	_check("washed out II: no Advantage at all", e.status_in(&"washed_out") == &"washed_out_2" and Rules.weapon_condition(e, u, e.weapon_for(null).ability, b.units) == "")
