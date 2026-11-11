extends SceneTree
## godot --headless -s res://scripts/tests/energy_economy_test.gd  The AP and Energy rules (docs/decisions/combat/2026-11-03-ap-energy-economy.md). Prints PASS / FAIL lines.

const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Energy = preload("res://scripts/battle/energy.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Opportunities = preload("res://scripts/battle/opportunities.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")

var failed := 0

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _init() -> void:
	_ap_and_walk()
	_battery()
	await _actions()
	_generation()
	_earned_row()
	_rupture()
	_cooldowns()
	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)

func _unit(side := Unit.Side.PLAYER, cell := Vector2i.ZERO, move := 4) -> Unit:
	var d := UnitData.new()
	d.display_name = "U"
	d.max_hp = 500
	d.move = move
	d.jump = 1
	var u := Unit.new(d, side, cell)
	u.hp = 500
	u.ap = u.max_ap
	return u

func _grid() -> Grid:
	var g := Grid.new()
	for x in 10:
		for y in 10:
			g.set_tile(Vector2i(x, y), 0)
	return g

func _battle(units: Array) -> Battle:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var b := Battle.new(_grid(), units, rng)
	b.current = units[0]
	b.state = Battle.State.WAIT_INPUT
	b.oa_decider = func(_r: Unit, _m: Unit) -> bool: return true
	return b

func _hit(dice := "1d4") -> Ability:
	var a := Ability.new()
	a.roll = Ability.Roll.AUTO
	a.damage_dice = dice
	a.range_tiles = 9
	return a

func _ap_and_walk() -> void:
	var u := _unit()
	u.ap = 0.0
	u.start_turn()
	_check("a turn gives 4 AP", u.ap == 4.0)
	u.ap = 1.0
	u.start_turn()
	_check("1 AP carries over, up to 5", u.ap == 5.0)
	u.start_turn()
	_check("never past 5", u.ap == 5.0)
	u.ap = 4.0
	_check("Move 4 buys 2 tiles per AP", u.tiles_per_ap() == 2.0 and u.walk_budget() == 8)
	u.pay_walk(1)
	_check("1 tile costs a whole AP and leaves part of it paid", u.ap == 3.0 and u.stride == 1.0 and u.moved)
	u.pay_walk(1)
	_check("the paid tile is free", u.ap == 3.0 and u.stride == 0.0)
	var knight := _unit(Unit.Side.PLAYER, Vector2i.ZERO, 3)
	_check("Move 3: 2 AP walks 3 tiles", knight.ap_for_tiles(3) == 2.0 and knight.ap_for_tiles(1) == 1.0 and knight.ap_for_tiles(2) == 2.0)
	u.start_turn()
	_check("a new turn forgets the walk", u.stride == 0.0 and not u.moved)

func _battery() -> void:
	var u := _unit()
	for i in Tuning.BATTERY_SLOTS:
		_check("pip %d fits" % (i + 1), u.add_energy())
	_check("the 5th is lost", not u.add_energy() and u.battery.size() == Tuning.BATTERY_SLOTS)
	u.borrowed = Energy.Type.ARCANE
	_check("Borrow makes 5 in all", u.energy_held() == 5)

	var warrior := _unit()
	warrior.energy_type = Energy.Type.COMBAT
	var slam := SkillCatalog.by_id(&"shockwave_slam")   # 2 Energy, Combat
	warrior.borrowed = Energy.Type.ARCANE
	_check("one borrowed pip can't pay a cost of 2", not warrior.can_pay_energy(slam))
	warrior.battery = [Energy.Type.COMBAT] as Array[int]
	_check("own type plus a borrowed pip pays", warrior.can_pay_energy(slam))
	warrior.spend(slam)
	_check("paying spends both", warrior.energy_held() == 0)
	_check("and starts its cooldown", warrior.on_cooldown(slam))
	var anchor := SkillCatalog.by_id(&"pin_down")   # 1 Energy, Combat
	warrior.borrowed = Energy.Type.ARCANE
	_check("a borrowed pip of another type can't be the first", not warrior.can_pay_energy(anchor))
	warrior.borrowed = Energy.Type.COMBAT
	_check("a matching one can", warrior.can_pay_energy(anchor))

func _actions() -> void:
	var u := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var ally := _unit(Unit.Side.PLAYER, Vector2i(8, 8))
	var foe := _unit(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _battle([u, ally, foe])
	foe.ap = 1.0
	var dash: Ability = Opportunities.move_actions()[0]
	var jump: Ability = Opportunities.move_actions()[1]
	var off: Ability = Opportunities.move_actions()[2]
	var give: Ability = Opportunities.move_actions()[3]
	_check("dash won't turn a corner", not Rules.legal_aim(u, dash, u.cell, Vector2i(3, 3)))
	_check("dash won't run through a unit", not Rules.legal_aim(u, dash, u.cell, Vector2i(3, 1)))
	_check("dash goes up to Move", Rules.legal_aim(u, dash, u.cell, Vector2i(1, 5)) and not Rules.legal_aim(u, dash, u.cell, Vector2i(1, 6)))
	_check("jump goes over a unit", Rules.legal_aim(u, jump, u.cell, Vector2i(3, 1)))
	_check("jump stops at 2", not Rules.legal_aim(u, jump, u.cell, Vector2i(4, 1)))
	_check("disengage aims at yourself", Rules.legal_aim(u, off, u.cell, u.cell) and not Rules.legal_aim(u, off, u.cell, Vector2i(1, 2)))

	var ap := u.ap
	b.use_ability(u, jump, Vector2i(3, 1))
	_check("jump costs 1 AP and draws no attack", u.cell == Vector2i(3, 1) and u.ap == ap - 1.0 and foe.ap == 1.0)
	_check("jump counts as moving", u.moved)

	u.cell = Vector2i(2, 2)
	var left := u.ap
	b.use_ability(u, off, u.cell)
	_check("disengage costs 1", u.ap == left - 1.0 and u.free_walk)
	await b.move_unit(u, Vector2i(2, 4))
	_check("then walking off draws nothing", foe.ap == 1.0)

	var v := _unit(Unit.Side.PLAYER, Vector2i(2, 1))
	var foe2 := _unit(Unit.Side.ENEMY, Vector2i(3, 1))
	var sword := _hit()
	sword.range_tiles = 1
	foe2.abilities.append(sword)
	foe2.ap = 1.0
	var b2 := _battle([v, foe2])
	await b2.move_unit(v, Vector2i(1, 1))
	_check("an opportunity attack spends the 1 saved AP", foe2.ap == 0.0)

	var c := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	c.ap = 5.0
	var b3 := _battle([c, _unit(Unit.Side.ENEMY, Vector2i(6, 6))])
	b3.use_ability(c, dash, Vector2i(1, 4))
	_check("dash costs 1 and spends no walk", c.cell == Vector2i(1, 4) and c.ap == 4.0 and c.dashed)
	_check("once a turn", not c.can_use(dash))

	Rules.move_aim = b._move_aim_legal
	u.battery = [Energy.Type.COMBAT, Energy.Type.COMBAT] as Array[int]
	var before := u.ap
	_check("pass is legal to an ally anywhere", Rules.legal_aim(u, give, u.cell, ally.cell))
	_check("pass works", b.pass_energy(u, ally))
	_check("pass costs no AP", u.ap == before and u.battery.size() == 1 and ally.borrowed == Energy.Type.COMBAT)
	_check("a full Borrow slot refuses", not b.pass_energy(u, ally) and not Rules.legal_aim(u, give, u.cell, ally.cell))
	ally.battery.clear()
	b.current = ally
	_check("a borrowed pip can't be passed on", not ally.can_use(give) and not b.pass_energy(ally, u))

## The row of the blow that earned a pip says so, so the director can show it as that blow lands. Only a pip really earned.
func _earned_row() -> void:
	var u := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	u.energy_type = Energy.Type.ARCANE
	var foe := _unit(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _battle([u, foe])
	var rows: Array = []
	b.action_executed.connect(func(_user: Unit, _a: Ability, _c: Vector2i, results: Array, _t: String) -> void: rows.assign(results))   # a lambda can't reassign `rows`, only fill it
	b.use_ability(u, _hit(), foe.cell)
	_check("the blow that earns a pip marks its row", rows.any(func(r: Dictionary) -> bool: return r.get("unit") == foe and r.get("energy_earned") == Energy.Type.ARCANE))
	u.ap = 5.0
	b.use_ability(u, _hit(), foe.cell)
	_check("a second hit this turn earns none and marks nothing", not rows.any(func(r: Dictionary) -> bool: return r.has("energy_earned")))
	u.earned_energy = false
	u.ap = 5.0
	u.battery.assign([Energy.Type.ARCANE, Energy.Type.ARCANE, Energy.Type.ARCANE, Energy.Type.ARCANE])
	b.use_ability(u, _hit(), foe.cell)
	_check("a full Battery earns nothing to show", not rows.any(func(r: Dictionary) -> bool: return r.has("energy_earned")))

func _generation() -> void:
	var u := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	u.energy_type = Energy.Type.DIVINE
	var foe := _unit(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _battle([u, foe])
	var hit := _hit()
	for i in Tuning.YIELD_MAX:
		u.ap = 5.0
		u.earned_energy = false   # one pip a turn: each hit stands for a new turn
		b.use_ability(u, hit, foe.cell)
	_check("3 hits give 3 pips of the class type", u.battery.size() == 3 and u.battery[0] == Energy.Type.DIVINE)
	_check("then the enemy is Drained", foe.is_drained())
	u.earned_energy = false
	u.ap = 5.0
	b.use_ability(u, hit, foe.cell)
	_check("Drained gives nothing", u.battery.size() == 3)
	foe.start_turn()
	_check("its own turn clears Drained", not foe.is_drained())

	var strong := _hit()
	strong.energy_cost = 1
	u.ap = 5.0
	var held := u.energy_held()
	b.use_ability(u, strong, foe.cell)
	_check("a skill that spends Energy makes none", u.energy_held() == held - 1 and foe.yielded == 0)

	foe.yielded = Tuning.YIELD_MAX
	foe.hp = 1
	u.ap = 5.0
	var killer := _hit()
	killer.damage_bonus = 5
	u.earned_energy = false
	held = u.energy_held()
	b.use_ability(u, killer, foe.cell)
	_check("a killing blow gives a pip past Drained", not foe.is_alive() and u.energy_held() == held + 1)

	var a := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var near := _unit(Unit.Side.ENEMY, Vector2i(3, 1))
	var far := _unit(Unit.Side.ENEMY, Vector2i(4, 1))
	var b2 := _battle([a, near, far])
	var area := _hit()
	area.area_radius = 2
	b2.use_ability(a, area, Vector2i(3, 1))
	_check("an area action gives 1 pip, and only one enemy yields it", a.battery.size() == 1 and near.yielded + far.yielded == 1)

func _rupture() -> void:
	var u := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var foe := _unit(Unit.Side.ENEMY, Vector2i(5, 5))
	var friend := _unit(Unit.Side.ENEMY, Vector2i(5, 6))
	var other := _unit(Unit.Side.PLAYER, Vector2i(6, 5))
	var far := _unit(Unit.Side.ENEMY, Vector2i(8, 8))
	var b := _battle([u, foe, friend, other, far])
	foe.battery = [Energy.Type.COMBAT, Energy.Type.COMBAT] as Array[int]
	foe.hp = 1
	var killer := _hit()
	killer.damage_bonus = 5
	u.earned_energy = false
	b.use_ability(u, killer, foe.cell)
	_check("2 pips: friends and foes within 1 are hit", friend.hp < 500 and other.hp < 500)
	_check("nobody further is", far.hp == 500)
	_check("the pips are gone", foe.energy_held() == 0)

	var q := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var one := _unit(Unit.Side.ENEMY, Vector2i(5, 5))
	var by := _unit(Unit.Side.ENEMY, Vector2i(5, 6))
	var b2 := _battle([q, one, by])
	one.battery = [Energy.Type.COMBAT] as Array[int]
	one.hp = 1
	b2.use_ability(q, killer, one.cell)
	_check("1 pip doesn't rupture", by.hp == 500)

	var r := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var big := _unit(Unit.Side.ENEMY, Vector2i(5, 5))
	var two_off := _unit(Unit.Side.ENEMY, Vector2i(5, 7))
	var b3 := _battle([r, big, two_off])
	big.battery = [0, 0, 0, 0] as Array[int]
	big.hp = 1
	b3.use_ability(r, killer, big.cell)
	_check("4 pips reach 2 tiles", two_off.hp < 500)

	var hero := _unit(Unit.Side.PLAYER, Vector2i(5, 5))
	var pal := _unit(Unit.Side.PLAYER, Vector2i(5, 6))
	var attacker := _unit(Unit.Side.ENEMY, Vector2i(1, 1))
	var b4 := _battle([attacker, hero, pal])
	hero.battery = [0, 0] as Array[int]
	hero.hp = 1
	b4.use_ability(attacker, killer, hero.cell)
	_check("a party unit ruptures on going Down", hero.is_down() and pal.hp < 500)

func _cooldowns() -> void:
	var total := 0
	var count := 0
	var longest := 0
	var heavy := 0   # Tremor: heavy cooldowns on purpose, its own average (docs/decisions/combat/2026-11-12-tremor-rework.md)
	var heavy_count := 0
	for s in SkillCatalog.all():
		longest = maxi(longest, s.cooldown_turns)
		if s.discipline == &"tremor" and s.personal_to == "":
			heavy += s.cooldown_turns
			heavy_count += 1
		else:
			total += s.cooldown_turns
			count += 1
		if s.ap_cost not in [1.0, 2.0]:
			_check("%s costs 1 or 2 AP" % s.display_name, false)
	_check("the longest cooldown is 4", longest <= Tuning.COOLDOWN_MAX)
	_check("the average is about 2", absf(float(total) / count - 2.0) < 0.3)
	_check("Tremor's heavy cooldowns average about 3", heavy_count > 0 and absf(float(heavy) / heavy_count - 3.0) < 0.5)
	var u := _unit()
	var skill := SkillCatalog.by_id(&"sunder_bolt")   # cooldown 3: a tier would push past the cap
	u.battery = [u.energy_type, u.energy_type, u.energy_type] as Array[int]
	u.spend(skill)
	u.lengthen_cooldown(skill, 3)
	_check("a tier can't push past the cap", u.cooldown_left(skill) <= Tuning.COOLDOWN_MAX + 1)
