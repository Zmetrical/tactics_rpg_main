extends SceneTree
## godot --headless --path . -s res://scripts/tests/warrior_skills_test.gd  Expect FAILS 0.
## The Warrior line's skill set (docs/combat/skill_design.md): the Vanguard's leap, and the Sentinel's list of 2026-11-08
## (docs/backlog/sentinel_skills.md, built 2026-11-11): guards, restores, retaliations, weapon dice and stack payoffs.
## Pure logic, never touches the run save.
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WV = preload("res://scripts/battle/weapon_variants.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_catalog()
	_test_pounce()
	_test_weapon_dice()
	_test_challenge()
	_test_shield_wall()
	_test_vigil()
	_test_shared_burden()
	_test_restores()
	_test_guardian_leap()
	_test_watchful_guard()
	_test_retaliation()
	_test_bastion_blow()
	_test_payoffs()
	_test_weapon_riders()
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

## A Warrior holding a longsword that knows `id`, with Energy to pay for it.
func _warrior(id: StringName, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	u.discipline_ranks = {&"warrior": 2}
	u.learn(SkillCatalog.by_id(id))
	for i in 3:
		u.battery.append(u.energy_type)
	return u

func _use(b: Battle, u: Unit, id: StringName, cell: Vector2i) -> bool:
	Rules.forced_d20 = 20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, SkillCatalog.by_id(id), cell)
	Rules.forced_d20 = 0
	return ok

func _test_catalog() -> void:
	var set := 0
	for s: SkillDef in SkillCatalog.all():
		if s.discipline == &"warrior" and s.personal_to == "" and not s.instant:
			set += 1
	_check("the Warrior set has 21 skills, besides instants and personal ones (9 Vanguard, 12 Sentinel)", set == 21)
	_check("Leaping Strike's old id finds Lunge", SkillCatalog.by_id(&"leaping_strike") != null and SkillCatalog.by_id(&"leaping_strike").skill_id == &"lunge")
	_check("Iron Rebuke is cut", SkillCatalog.by_id(&"iron_rebuke") == null)
	for id: StringName in [&"shove", &"anchor_smash", &"stagger", &"punish", &"take_the_place"]:
		_check("%s is cut" % id, SkillCatalog.by_id(id) == null)
	_check("Hamstring moved to the Sentinel", SkillCatalog.by_id(&"hamstring").archetype == &"sentinel")
	_check("Counter Cut and Brace stay", SkillCatalog.by_id(&"counter_cut") != null and SkillCatalog.by_id(&"brace") != null)
	_check("Break Open and Skullsplitter spend stacks", SkillCatalog.by_id(&"break_open").consumes_stacks and SkillCatalog.by_id(&"skullsplitter").consumes_stacks)
	_check("Wide Cut pushes 2", SkillCatalog.by_id(&"wide_cut").push_tiles == 2)

## The Vanguard's weapon riders (docs/decisions/combat/2026-11-16-vanguard-conjuration.md): Haymaker's hit adds the wielder's
## family's rider. Sword: 1 more Armor Shred. Spear: the unit behind takes half. Axe: an enemy beside takes half. Mace: Exposed I.
func _test_weapon_riders() -> void:
	for row: Array in [["longsword", "sword"], ["javelin_spear", "spear"], ["hatchet", "axe"], ["mace", "mace"]]:
		var u := _warrior(&"haymaker", Vector2i(1, 4))
		u.equipment.unequip(Equipment.Slot.PRIMARY)
		u.equipment.try_equip(load("res://data/items/%s.tres" % row[0]), Equipment.Slot.PRIMARY)
		var v := _bare(Unit.Side.ENEMY, Vector2i(2, 4))
		var behind := _bare(Unit.Side.ENEMY, Vector2i(3, 4))
		var beside := _bare(Unit.Side.ENEMY, Vector2i(2, 5))
		var b := _arena([u, v, behind, beside])
		var said: Array[String] = []
		b.log_message.connect(func(m: String) -> void: said.append(m))
		var behind_hp := behind.hp
		var beside_hp := beside.hp
		_check("rider (%s): Haymaker hits" % row[1], _use(b, u, &"haymaker", v.cell) and v.hp < 400)
		match row[1]:
			"sword":
				_check("rider: the sword shreds one more", said.any(func(m: String) -> bool: return m.contains("sword's edge")))
			"spear":
				_check("rider: the spear runs through to the unit behind, for half", behind.hp < behind_hp)
			"axe":
				_check("rider: the axe cleaves an enemy beside, for half", beside.hp < beside_hp)
			"mace":
				_check("rider: the mace leaves the target Exposed I", v.has_status(&"exposed"))

func _test_pounce() -> void:
	var u := _warrior(&"pounce")
	var v := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, v])
	var hp := v.hp + v.physical_armor
	_check("pounce: it reaches an enemy Move tiles away", _use(b, u, &"pounce", v.cell))
	_check("pounce: it lands on the free tile next to it", u.cell == Vector2i(4, 1))
	_check("pounce: then strikes", v.hp + v.physical_armor < hp)


func _test_weapon_dice() -> void:
	var u := _warrior(&"pin_down")
	var pin := SkillCatalog.by_id(&"pin_down")
	_check("weapon dice: Pin Down's Base is the longsword's 1d8 one step down", Rules.dice_of(u, pin) == "1d6")
	_check("Tier 2 is the weapon's own", Rules.dice_of(u, pin.at_tier(2)) == "1d8")
	_check("Tier 3 one step up", Rules.dice_of(u, pin.at_tier(3)) == "1d10")
	_check("the weapon's bonus comes with it", Rules.bonus_of(u, pin) == 1)
	_check("steps stop at d4 and d12", Rules.steps_dice("1d4", -1) == "1d4" and Rules.steps_dice("1d12", 2) == "1d12")
	var taunt := SkillCatalog.by_id(&"taunting_blow")
	_check("range 0 on a weapon-dice skill reaches as the weapon does", Rules.range_of(u, taunt) == 1)

func _test_challenge() -> void:
	var u := _warrior(&"challenge")
	var worn := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var fresh := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(6, 6))
	worn.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	worn.armor_shred_stacks = 4
	fresh.armor_shred_stacks = 2
	var b := _arena([u, worn, fresh, ally])
	_check("challenge: it can be used on yourself", _use(b, u, &"challenge", u.cell))
	_check("challenge: an enemy with 3 Shred is Challenged II by you", worn.status_in(&"challenged") == &"challenged_2" and WV.challenger_of(worn) == u)
	_check("challenge: it spends 3", worn.armor_shred_stacks == 1)
	_check("challenge: one with 2 is left alone", fresh.status_in(&"challenged") == &"" and fresh.armor_shred_stacks == 2)
	_check("challenge: 40% less to anyone else", WV.incoming(b, worn, ally, worn.weapon_for(null).ability, 20) == 12)
	var lonely := _warrior(&"challenge")
	var b2 := _arena([lonely, _bare(Unit.Side.ENEMY, Vector2i(2, 1))])
	_check("challenge: nobody with stacks, nothing to aim at", b2.victims_at(lonely, SkillCatalog.by_id(&"challenge"), lonely.cell).is_empty())

func _enemy_hits(b: Battle, enemy: Unit, target_cell: Vector2i) -> void:
	enemy.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	Rules.forced_d20 = 15
	b.current = enemy
	b.state = Battle.State.WAIT_INPUT
	enemy.ap = 4.0
	b.use_ability(enemy, enemy.weapon_for(null).ability, target_cell)
	Rules.forced_d20 = 0

func _test_shield_wall() -> void:
	var u := _warrior(&"shield_wall", Vector2i(2, 2))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var enemy := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	var b := _arena([u, ally, enemy])
	_check("shield wall: it can be used", _use(b, u, &"shield_wall", u.cell))
	_check("shield wall: once", int(u.guards.get(&"wall", 0)) == 1)
	var ally_hp := ally.hp + ally.physical_armor
	var u_hp := u.hp + u.physical_armor
	_enemy_hits(b, enemy, Vector2i(3, 2))
	_check("shield wall: you swap to the ally's tile", u.cell == Vector2i(3, 2) and ally.cell == Vector2i(2, 2))
	_check("shield wall: and take the hit", u.hp + u.physical_armor < u_hp and ally.hp + ally.physical_armor == ally_hp)
	_check("shield wall: used up", int(u.guards.get(&"wall", 0)) == 0)
	u.start_turn()
	_check("shield wall: gone at your next turn", u.guards.is_empty())

func _test_vigil() -> void:
	var u := _warrior(&"vigil", Vector2i(1, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(4, 1))
	var enemy := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, ally, enemy])
	_check("vigil: it marks an ally", _use(b, u, &"vigil", ally.cell) and u.guards.has(&"vigil"))
	_enemy_hits(b, enemy, ally.cell)
	_check("vigil: you step next to it when it is attacked", Grid.distance(u.cell, ally.cell) == 1 and Grid.distance(u.cell, Vector2i(1, 1)) <= 2)

func _test_shared_burden() -> void:
	var u := _warrior(&"shared_burden", Vector2i(1, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var enemy := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	var b := _arena([u, ally, enemy])
	_check("shared burden: aimed at an ally", _use(b, u, &"shared_burden", ally.cell))
	ally.physical_armor = 0
	u.physical_armor = 0
	var a_hp := ally.hp
	var u_hp := u.hp
	b._apply_damage(enemy, ally, 20, {})
	_check("shared burden: the ally takes half", a_hp - ally.hp == 10)
	_check("shared burden: you take the other half", u_hp - u.hp == 10)

func _test_restores() -> void:
	var u := _warrior(&"hold_fast", Vector2i(2, 2))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	var far := _bare(Unit.Side.PLAYER, Vector2i(6, 6))
	var b := _arena([u, ally, far, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	_check("hold fast: it can be used", _use(b, u, &"hold_fast", u.cell))
	_check("hold fast: you and the ally next to you gain +4 Armor", u.defense_buff(true) == 4 and ally.defense_buff(true) == 4 and far.defense_buff(true) == 0)
	_check("hold fast: you can't walk this turn", u.walk_budget() == 0)
	var s := _warrior(&"shore_up", Vector2i(1, 1))
	var worn := _bare(Unit.Side.PLAYER, Vector2i(1, 4))
	var b2 := _arena([s, worn, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	_check("shore up: an ally within 4 gains +5 Armor", _use(b2, s, &"shore_up", worn.cell) and worn.defense_buff(true) == 5)
	worn.start_turn()
	worn.start_turn()
	_check("shore up: it lasts 3 turns", worn.defense_buff(true) == 5)
	worn.start_turn()
	_check("shore up: then it is gone", worn.defense_buff(true) == 0)

func _test_guardian_leap() -> void:
	var u := _warrior(&"guardian_leap", Vector2i(1, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(4, 1))
	var b := _arena([u, ally, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	var resist := ally.resistance(true)
	_check("guardian leap: it reaches an ally", _use(b, u, &"guardian_leap", ally.cell))
	_check("guardian leap: lands next to it", Grid.distance(u.cell, ally.cell) == 1)
	_check("guardian leap: the ally is Guarded, +4 Armor", ally.has_status(&"guarded") and ally.resistance(true) > resist)

func _test_watchful_guard() -> void:
	var u := _warrior(&"watchful_guard", Vector2i(2, 2))
	var mover := _bare(Unit.Side.ENEMY, Vector2i(4, 2))
	var b := _arena([u, mover])
	_check("watchful guard: it can be used", _use(b, u, &"watchful_guard", u.cell) and int(u.guards.get(&"watch", 0)) == 1)
	u.ap = 0.0
	_check("watchful guard: leaving 2 tiles draws a free swing", b._can_opportunity_attack(u, mover, Vector2i(4, 2), Vector2i(5, 2)))

func _test_retaliation() -> void:
	var u := _warrior(&"counter_cut", Vector2i(2, 2))
	u.learn(SkillCatalog.by_id(&"reprisal"))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 3))
	var enemy := _bare(Unit.Side.ENEMY, Vector2i(3, 2))
	u.ap = 6.0
	var melee_on_you := {"kind": &"hit", "attacker": enemy, "victim": u, "melee": true, "physical": true}
	var on_ally := {"kind": &"hit", "attacker": enemy, "victim": ally, "melee": true, "physical": true}
	var ranged_on_you := {"kind": &"hit", "attacker": enemy, "victim": u, "melee": false, "physical": true}
	_check("counter cut answers a melee hit on you", u.ready_retaliation(melee_on_you) == SkillCatalog.by_id(&"counter_cut"))
	_check("not a ranged one", u.ready_retaliation(ranged_on_you) == null)
	_check("reprisal answers a hit on an ally in reach", u.ready_retaliation(on_ally) == SkillCatalog.by_id(&"reprisal"))
	enemy.cell = Vector2i(6, 6)
	_check("not when the attacker is out of reach", u.ready_retaliation(on_ally) == null)
	_check("a retaliation never fits a stack window", not u.instant_fits(SkillCatalog.by_id(&"counter_cut"), false, true))
	var still := SkillCatalog.by_id(&"counter_cut")
	_check("counter cut: +25 / 35 / 50% if still", is_equal_approx(still.still_bonus, 0.25) and is_equal_approx((still.at_tier(3) as SkillDef).still_bonus, 0.5))

func _test_bastion_blow() -> void:
	var u := _warrior(&"bastion_blow")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v])
	_check("bastion blow: it strikes", _use(b, u, &"bastion_blow", v.cell))
	_check("bastion blow: you gain Armor Up, at most +3", u.defense_buff(true) > 0 and u.defense_buff(true) <= 3)

func _test_payoffs() -> void:
	var u := _warrior(&"hamstring")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v])
	v.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"hamstring"), v, {"hit": true}, {}, u)
	_check("hamstring: 5 stacks for Slow III", v.status_in(&"slow") == &"slow_3")
	v.statuses.clear()
	v.armor_shred_stacks = 3
	b._consume_stacks(SkillCatalog.by_id(&"pin_down"), v, {"hit": true}, {}, u)
	_check("pin down: 3 stacks for Restrained I over 2 turns", int(v.statuses.get(&"restrained", 0)) == 3)
	v.statuses.clear()
	v.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"taunting_blow"), v, {"hit": true}, {}, u)
	_check("taunting blow: 5 stacks for Challenged III, by you", v.status_in(&"challenged") == &"challenged_3" and WV.challenger_of(v) == u)
	var other := _bare(Unit.Side.PLAYER, Vector2i(4, 4))
	b.units.append(other)
	v.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	b.current = v
	v.ap = 4.0
	v.cell = Vector2i(4, 3)
	_check("Challenged III: it can't attack anyone but you", not b.use_ability(v, v.weapon_for(null).ability, other.cell))
	var boss := _bare(Unit.Side.ENEMY, Vector2i(6, 6))
	boss.stun_resist = true
	boss.armor_shred_stacks = 5
	b._consume_stacks(SkillCatalog.by_id(&"taunting_blow"), boss, {"hit": true}, {}, u)
	_check("a boss gets Challenged II instead", boss.status_in(&"challenged") == &"challenged_2")
