extends SceneTree
## godot --headless --path . -s res://scripts/tests/assassin_skills_test.gd  Expect FAILS 0.
## The Assassin's skills of 2026-11-11 (docs/backlog/assassin_skills.md): channeled Smoke, moves, tempo, Ambush,
## Slip the Net, Evade, its stack payoffs and their statuses. Pure logic, never touches the run save.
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
	_test_smokescreen()
	_test_moves()
	_test_tempo()
	_test_strikes()
	_test_control()
	_test_payoffs()
	_test_evade()
	_test_reactions()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, 0, 0, 0, 0]
	u._uncapped_hp = 400
	u.max_hp = 400
	u.hp = 400
	u.ap = 4.0
	return u

func _arena(units: Array) -> Battle:
	var g := Grid.new()
	for x in 9:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

## An Assassin with a dagger that knows `id`, with Energy to pay for it.
func _assassin(id: StringName, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	u.discipline_ranks = {&"rogue": 2}
	u.skill_slots = 12   # room for the several skills some checks learn
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1) -> bool:
	Rules.forced_d20 = 20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"assassin":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Assassin has its 17", count == 17)
	_check("Backstab and Death Mark are cut", SkillCatalog.by_id(&"backstab") == null and SkillCatalog.by_id(&"death_mark") == null)

func _test_smokescreen() -> void:
	var u := _assassin(&"smokescreen")
	var e := _bare(Unit.Side.ENEMY, Vector2i(7, 7))
	var b := _arena([u, e])
	_check("smokescreen: aimed at an empty tile", _use(b, u, &"smokescreen", Vector2i(3, 3)))
	_check("smokescreen: Smoke on the tile and the 4 around it", b.field.surface_at(Vector2i(3, 3)) == &"smoke" and b.field.surface_at(Vector2i(3, 4)) == &"smoke")
	_check("smokescreen: it holds for 20 ticks", int(b.field.tiles[Vector2i(3, 3)]["ticks"]) == 20 and b.channels.has(u))
	_check("smokescreen: a channeler makes no opportunity attacks", not b._can_opportunity_attack(u, e, Vector2i(1, 2), Vector2i(1, 3)))
	u.learn(SkillCatalog.by_id(&"vanish"))
	_check("vanish: into the Smoke", _use(b, u, &"vanish", Vector2i(3, 3)) and u.cell == Vector2i(3, 3))
	_check("moving keeps the channel", b.channels.has(u))
	u.learn(SkillCatalog.by_id(&"lurk"))
	_use(b, u, &"lurk", u.cell)
	_check("acting lets the Smoke go", not b.channels.has(u) and b.field.surface_at(Vector2i(3, 4)) == &"")
	var c := _assassin(&"smokescreen")
	var b2 := _arena([c, _bare(Unit.Side.ENEMY, Vector2i(7, 7))])
	_use(b2, c, &"smokescreen", Vector2i(4, 4))
	c.statuses[&"stun"] = 2
	b2._check_channels()
	_check("smokescreen: Stunned III breaks the channel", not b2.channels.has(c) and b2.field.surface_at(Vector2i(4, 4)) == &"")

func _test_moves() -> void:
	var u := _assassin(&"shadowstep")
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	e.facing = Vector2i(-1, 0)
	var b := _arena([u, e])
	_check("shadowstep: to the tile behind the enemy", _use(b, u, &"shadowstep", e.cell) and u.cell == Vector2i(4, 1))
	_check("shadowstep: now behind it", Rules.is_behind(u, e))
	var l := _assassin(&"lurk")
	var b2 := _arena([l, _bare(Unit.Side.ENEMY, Vector2i(5, 5))])
	_check("lurk: on yourself", _use(b2, l, &"lurk", l.cell) and l.has_status(&"lurking"))
	l.standing_on = &"smoke"
	_check("lurk: in Smoke your condition is met", Rules.weapon_condition(l, b2.units[1], l.weapon_for(null).ability, b2.units) != "")
	l.standing_on = &""
	_check("lurk: out of Smoke it isn't forced", not Rules.weapon_condition(l, b2.units[1], l.weapon_for(null).ability, b2.units).begins_with("Lurk"))
	var p := _assassin(&"pendulum", Vector2i(1, 1))
	var t := _bare(Unit.Side.ENEMY, Vector2i(1, 4))
	var b3 := _arena([p, t])
	var hp := t.hp + t.physical_armor
	_check("pendulum: reaches 3 tiles out", _use(b3, p, &"pendulum", t.cell))
	_check("pendulum: strikes", t.hp + t.physical_armor < hp)
	_check("pendulum: and returns to where it started", p.cell == Vector2i(1, 1))

func _test_tempo() -> void:
	var u := _assassin(&"pass_the_baton")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b := _arena([u, ally, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	u.ct = 100
	ally.ct = 40
	_check("pass the baton: aimed at an ally", _use(b, u, &"pass_the_baton", ally.cell))
	b._apply_tempo(u)
	_check("pass the baton: the two swap turn-order places", u.ct == 40 and ally.ct == 100)
	var bider := _assassin(&"bide")
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var b2 := _arena([bider, e])
	bider.spd = 10
	e.spd = 10
	e.ct = 70
	_check("bide: aimed at an enemy", _use(b2, bider, &"bide", e.cell))
	b2._apply_tempo(bider)
	_check("bide: you act right after it", bider.ct == 100 - 10 * 4)

func _test_strikes() -> void:
	var u := _assassin(&"exploit")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, e])
	e.statuses[&"exposed"] = 2
	Rules.forced_d20 = 20
	u.ap = 4.0
	b.use_ability(u, SkillCatalog.by_id(&"exploit"), e.cell)
	_check("exploit: 1 AP back on an Exposed target", is_equal_approx(u.ap, 4.0 - 2.0 + 1.0))
	_check("exploit: once a turn", u.item_state.has(&"exploit_used"))
	Rules.forced_d20 = 0
	var seam := SkillCatalog.by_id(&"seam_strike")
	_check("seam strike: +30 / 40 / 50% at most", is_equal_approx(seam.seam_max, 0.3) and is_equal_approx((seam.at_tier(3) as SkillDef).seam_max, 0.5))

func _test_control() -> void:
	var u := _assassin(&"isolate", Vector2i(2, 2))
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var friend := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var b := _arena([u, e, friend])
	_check("isolate: it hits", _use(b, u, &"isolate", e.cell, 2))
	_check("isolate: the enemy is moved straight away from its ally", e.cell == Vector2i(3, 0))
	var p := _assassin(&"pivot_throw", Vector2i(2, 2))
	var t := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b2 := _arena([p, t])
	_check("pivot throw: it hits", _use(b2, p, &"pivot_throw", t.cell))
	_check("pivot throw: the two swap tiles", p.cell == Vector2i(3, 2) and t.cell == Vector2i(2, 2))
	_check("pivot throw: the enemy faces away", t.facing == Vector2i(-1, 0) and Rules.is_behind(p, t))

func _test_payoffs() -> void:
	var u := _assassin(&"clipped_tendon")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, e])
	e.spd = 10
	e.ct = 50
	e.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"clipped_tendon"), e, {"hit": true}, {}, u)
	_check("clipped tendon: 5 stacks for Dragging III, 40 ticks later", e.status_in(&"dragging") == &"dragging_3" and e.ct == 50 - 400)
	e.armor_shred_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"spoil_the_guard"), e, {"hit": true}, {}, u)
	_check("spoil the guard: Stiff Neck II", e.status_in(&"stiff_neck") == &"stiff_neck_2")
	var facing := e.facing
	e.face_toward(e.cell + Vector2i(0, 1))
	_check("stiff neck II: it can't turn", e.facing == facing)
	e.armor_shred_stacks = 4
	b._consume_stacks(SkillCatalog.by_id(&"slip_the_reflex"), e, {"hit": true}, {}, u)
	_check("slip the reflex: Flat-Footed II", e.status_in(&"flat_footed") == &"flat_footed_2")
	_check("flat-footed: no opportunity attack", not b._can_opportunity_attack(e, u, Vector2i(1, 1), Vector2i(0, 1)))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(6, 6))
	boss.stun_resist = true
	boss.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"clipped_tendon"), boss, {"hit": true}, {}, u)
	_check("a boss gets Dragging II", boss.status_in(&"dragging") == &"dragging_2")
	var sn := _bare(Unit.Side.ENEMY, Vector2i(5, 5))
	sn.facing = Vector2i(1, 0)
	sn.add_status(&"stiff_neck_1", 2)
	sn.face_toward(sn.cell + Vector2i(0, 1))
	sn.face_toward(sn.cell + Vector2i(-1, 0))
	_check("stiff neck I: it turns once", sn.facing == Vector2i(0, 1))

func _test_evade() -> void:
	var u := _assassin(&"evade")
	var e := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	e.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([u, e])
	_check("evade: on yourself", _use(b, u, &"evade", u.cell) and int(u.guards.get(&"evade", 0)) == 1)
	_check("evade: a melee attack on you has Disadvantage", Rules.get_roll_mode(e, u, e.weapon_for(null).ability, b.units) == Rules.Mode.DIS)

func _test_reactions() -> void:
	var u := _assassin(&"slip_the_net", Vector2i(4, 4))
	u.ap = 4.0
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 6))
	var b := _arena([u, e])
	var window := {"kind": &"adjacent", "attacker": e, "victim": u, "stacks": 0, "physical": true, "melee": true}
	_check("slip the net: ready when an enemy steps next to you", u.ready_retaliation(window) == SkillCatalog.by_id(&"slip_the_net"))
	_check("slip the net: never in a stack window", not u.instant_fits(SkillCatalog.by_id(&"slip_the_net"), true, true))
	e.cell = Vector2i(4, 5)
	var plan := b._slip_plan(u, window)
	_check("slip the net: the AI moves away", not plan.is_empty() and Grid.distance(plan["aim"], e.cell) > 1)
	var a := _assassin(&"ambush", Vector2i(2, 2))
	a.facing = Vector2i(1, 0)
	var mover := _bare(Unit.Side.ENEMY, Vector2i(5, 2))
	var b2 := _arena([a, mover])
	b2.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	var hp := mover.hp + mover.physical_armor
	Rules.forced_d20 = 20
	mover.cell = Vector2i(3, 2)
	b2._offer_ambush(mover, Vector2i(3, 2))
	Rules.forced_d20 = 0
	_check("ambush: an enemy stepping onto the faced tile is struck", mover.hp + mover.physical_armor < hp)
