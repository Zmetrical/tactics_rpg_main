extends SceneTree
## godot --headless --path . -s res://scripts/tests/deadeye_skills_test.gd  Expect FAILS 0.
## The Deadeye's skills of 2026-11-11 (docs/backlog/deadeye_skills.md): the Sightline, Slow Draw's tiers, the Quarry,
## Sunder Bolt, Snap Interrupt, Sidestep, Planted, Spotter, and Sighted, Suppressed and Rattled. Never touches the run save.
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
	_test_sightline()
	_test_slow_draw()
	_test_quarry()
	_test_double_and_sunder()
	_test_interrupt()
	_test_sidestep_and_planted()
	_test_spotter()
	_test_payoffs()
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
	for x in 12:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var b := Battle.new(g, units, RandomNumberGenerator.new())
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	return b

func _deadeye(id: StringName, cell := Vector2i(1, 1), weapon := "shortbow") -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/%s.tres" % weapon), Equipment.Slot.PRIMARY)
	u.discipline_ranks = {&"ranger": 2}
	u.skill_slots = 12
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i, tier := 1, d20 := 15) -> bool:
	Rules.forced_d20 = d20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id).at_tier(tier), cell)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var count := 0
	for s: SkillDef in SkillCatalog.all():
		if s.archetype == &"deadeye" and s.personal_to == "":
			count += 1
			_check("%s is tiered" % s.display_name, s.max_tier == 3)
	_check("the Deadeye has its 12", count == 12)
	for id: StringName in [&"aimed_shot", &"headshot", &"pin_shot"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)

func _test_sightline() -> void:
	var u := _deadeye(&"bullseye_line", Vector2i(1, 1), "crossbow")
	var a := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(5, 1))
	var c := _bare(Unit.Side.ENEMY, Vector2i(8, 1))
	var off := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	var b := _arena([u, a, ally, c, off])
	var line := b.victims_at(u, SkillCatalog.by_id(&"bullseye_line"), Vector2i(3, 1))
	_check("bullseye line: every unit on the line, allies too, in order", line == [a, ally, c])
	_check("bullseye line: not off the line", not line.has(off))
	var hp_a := a.hp + a.physical_armor
	var hp_c := c.hp + c.physical_armor
	_use(b, u, &"bullseye_line", Vector2i(3, 1), 1, 20)
	_check("bullseye line: the first and those behind are hit", a.hp + a.physical_armor < hp_a and c.hp + c.physical_armor < hp_c)

func _test_slow_draw() -> void:
	var s := SkillCatalog.by_id(&"slow_draw")
	_check("slow draw: 3 / 6 / 9 ticks", s.charge_ticks() == 3 and (s.at_tier(2) as Ability).charge_ticks() == 6 and (s.at_tier(3) as Ability).charge_ticks() == 9)
	var u := _deadeye(&"slow_draw")
	_check("slow draw: one / two / three steps up the weapon", Rules.dice_of(u, s) == "1d8" and Rules.dice_of(u, s.at_tier(3)) == "1d12")
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(4, 1))])
	_check("slow draw: aimed at a tile, it charges", _use(b, u, &"slow_draw", Vector2i(4, 1), 2) and b.is_charging(u))

func _test_quarry() -> void:
	var u := _deadeye(&"unbroken_aim")
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	var damage := []
	b.damage_dealt.connect(func(_a, v, n, _i) -> void: if v == e: damage.append(n))
	for i in 3:
		u.cooldowns.clear()
		_use(b, u, &"unbroken_aim", e.cell, 1, 20)
	_check("unbroken aim: the streak builds on its Quarry", int(u.item_state.get(&"quarry_streak", 0)) == 3)
	u.pay_walk(0)
	_check("unbroken aim: walking resets it", not u.item_state.has(&"quarry_streak"))

func _test_double_and_sunder() -> void:
	var u := _deadeye(&"double_nock")
	var e := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, e])
	var hits := [0]
	b.damage_dealt.connect(func(_a, v, _n, _i) -> void: if v == e: hits[0] += 1)
	_use(b, u, &"double_nock", e.cell, 1, 20)
	_check("double nock: two shots", hits[0] == 2)
	var s := _deadeye(&"sunder_bolt")
	var t := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	t.max_physical_armor = 3
	t.physical_armor = 3
	var b2 := _arena([s, t])
	var hp := t.hp
	_use(b2, s, &"sunder_bolt", t.cell, 3, 20)
	_check("sunder bolt: only Armor, never HP", t.physical_armor == 0 and t.hp == hp)

func _test_interrupt() -> void:
	var u := _deadeye(&"snap_interrupt")
	var caster := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, caster])
	var cast := Battle.PendingCast.new()
	cast.caster = caster
	cast.ability = SkillCatalog.by_id(&"slow_draw")
	cast.ticks_left = 2
	b.pending_casts.append(cast)
	_use(b, u, &"snap_interrupt", caster.cell, 2, 20)
	_check("snap interrupt: its charge lands 5 ticks later at Tier 2", cast.ticks_left == 7)

func _test_sidestep_and_planted() -> void:
	var u := _deadeye(&"sidestep")
	var b := _arena([u, _bare(Unit.Side.ENEMY, Vector2i(9, 7))])
	_check("sidestep: to a free tile next to you", _use(b, u, &"sidestep", Vector2i(2, 1)) and u.cell == Vector2i(2, 1))
	_check("sidestep: not walking, so Settled", not u.moved)
	var p := _deadeye(&"plant_your_feet")
	var b2 := _arena([p, _bare(Unit.Side.ENEMY, Vector2i(9, 7))])
	var shot := p.weapon_for(null).ability
	var reach := Rules.range_of(p, shot)
	_check("plant your feet: Planted", _use(b2, p, &"plant_your_feet", p.cell, 2) and p.has_status(&"planted"))
	_check("planted: +3 range at Tier 2", Rules.range_of(p, shot) == reach + 3)
	p.pay_walk(1)
	_check("planted: walking ends it", Rules.range_of(p, shot) == reach)

func _test_spotter() -> void:
	var u := _deadeye(&"spotters_call")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var near := _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	var far := _bare(Unit.Side.ENEMY, Vector2i(1, 7))
	var b := _arena([u, ally, near, far])
	var shot := u.weapon_for(null).ability
	var before := Rules.hit_chance(u, near, shot)
	_check("spotter's call: on an ally", _use(b, u, &"spotters_call", ally.cell) and ally.has_status(&"spotter"))
	_check("spotter: +10% near it", Rules.hit_chance(u, near, shot) == mini(before + 10, Tuning.HIT_CHANCE_MAX))
	_check("spotter: nothing far from it", Rules.status_accuracy(u, far) == 0)

func _test_payoffs() -> void:
	var u := _deadeye(&"sighted_shot")
	var e := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	e.equipment.try_equip(load("res://data/items/dagger.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([u, e])
	e.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"sighted_shot"), e, {"hit": true}, {}, u)
	_check("sighted shot: Sighted III, +30% to hit it", e.status_in(&"sighted") == &"sighted_3" and Rules.status_accuracy(u, e) == 30)
	e.armor_shred_stacks = 1
	b._consume_stacks(SkillCatalog.by_id(&"suppressing_fire"), e, {"hit": true}, {}, u)
	_check("suppressed I: -15% to hit", Rules.status_accuracy(e, u) == -15)
	e.statuses.erase(&"suppressed_1")
	e.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"suppressing_fire"), e, {"hit": true}, {}, u)
	b.current = e
	_check("suppressed III: it can't attack", not b.use_ability(e, e.weapon_for(null).ability, u.cell))
	e.armor_shred_stacks = 1
	b._consume_stacks(SkillCatalog.by_id(&"foul_the_reflex"), e, {"hit": true}, {}, u)
	var instant := SkillCatalog.by_id(&"spark")   # an Instant of 1d8
	_check("rattled I: its Instants roll one step less", e.status_in(&"rattled") == &"rattled_1" and Rules.dice_of(e, instant) == "1d6")
	var boss := _bare(Unit.Side.ENEMY, Vector2i(8, 8))
	boss.stun_resist = true
	boss.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"suppressing_fire"), boss, {"hit": true}, {}, u)
	_check("a boss gets Suppressed II", boss.status_in(&"suppressed") == &"suppressed_2")
