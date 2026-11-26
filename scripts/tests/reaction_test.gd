extends SceneTree
## godot --headless -s res://scripts/tests/reaction_test.gd  Reactions, instants and the stack reset (docs/decisions/combat/2026-11-04-reactions-and-stack-reset.md). Prints PASS / FAIL lines.

const Ability = preload("res://scripts/battle/ability.gd")
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const SkillCatalog = preload("res://scripts/skills/skill_catalog.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")

var failed := 0

func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1

func _init() -> void:
	_stack_size()
	_reset()
	_energy_cap()
	_buffs()
	_windows()
	_chain()
	_ai_purse()
	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)

func _unit(side := Unit.Side.PLAYER, cell := Vector2i.ZERO, hp := 30) -> Unit:
	var d := UnitData.new()
	d.display_name = "U%d,%d" % [cell.x, cell.y]
	d.max_hp = hp
	d.move = 4
	d.jump = 1
	var u := Unit.new(d, side, cell)
	u.ap = 5.0
	return u

func _with(u: Unit, id: StringName) -> Unit:
	u.set_discipline_rank(SkillCatalog.by_id(id).discipline, 1)
	u.learn(SkillCatalog.by_id(id))
	return u

func _battle(units: Array, current: Unit) -> Battle:
	var g := Grid.new()
	for x in 12:
		for y in 12:
			g.set_tile(Vector2i(x, y), 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var b := Battle.new(g, units, rng)
	b.current = current
	b._turn_unit = current
	b.state = Battle.State.WAIT_INPUT
	b.oa_decider = func(_r: Unit, _m: Unit) -> bool: return false
	b.reaction_decider = func(_r: Unit, _v: Unit) -> bool: return true
	return b

func _auto(dice: String, type := Ability.DamageType.MAGICAL) -> Ability:
	var a := Ability.new()
	a.display_name = "Test hit"
	a.roll = Ability.Roll.AUTO
	a.damage_dice = dice
	a.damage_type = type
	a.range_tiles = 11
	a.ap_cost = 0.0
	return a

func _stack_size() -> void:
	var small := _unit(Unit.Side.ENEMY, Vector2i.ZERO, 10)
	small.take_damage(3, Ability.DamageType.PHYSICAL)
	_check("a small unit needs at least 3 impact for a stack", small.armor_shred_stacks == 1)
	small = _unit(Unit.Side.ENEMY, Vector2i.ZERO, 10)
	small.take_damage(2, Ability.DamageType.PHYSICAL)
	_check("2 impact is no stack on a small unit", small.armor_shred_stacks == 0)
	var big := _unit(Unit.Side.ENEMY, Vector2i.ZERO, 200)
	big.take_damage(8, Ability.DamageType.PHYSICAL)
	_check("a big unit needs at most 8 impact for a stack", big.armor_shred_stacks == 1)
	var capped := _unit(Unit.Side.ENEMY, Vector2i.ZERO, 500)
	var report := capped.take_damage(100, Ability.DamageType.PHYSICAL)
	_check("the cap is 5", capped.armor_shred_stacks == 5)
	_check("a hit reports the stacks it left", int(report["crossed"]) == 5)
	_check("a hit on a unit already at the cap still opens a window", int(capped.take_damage(1, Ability.DamageType.PHYSICAL)["crossed"]) == 5)
	capped = _unit(Unit.Side.ENEMY, Vector2i.ZERO, 500)
	capped.armor_shred_stacks = 4
	_check("a small hit at 4 stacks still opens a window", int(capped.take_damage(1, Ability.DamageType.PHYSICAL)["crossed"]) == 4)
	_check("a hit of the other type does not", int(capped.take_damage(1, Ability.DamageType.MAGICAL)["crossed"]) == 0)
	capped = _unit(Unit.Side.ENEMY, Vector2i.ZERO, 500)
	capped.armor_shred_stacks = 2
	_check("below 3 stacks opens none", int(capped.take_damage(1, Ability.DamageType.PHYSICAL)["crossed"]) == 0)

func _reset() -> void:
	var u := _unit(Unit.Side.ENEMY, Vector2i.ZERO, 100)
	u.take_damage(32, Ability.DamageType.PHYSICAL)   # threshold 8: 4 stacks
	var held := u.armor_shred_stacks
	u.start_turn()
	_check("fed stacks are kept whole", u.armor_shred_stacks == held and held > 0)
	u.start_turn()
	_check("unfed stacks are lost entirely", u.armor_shred_stacks == 0)
	u.take_damage(32, Ability.DamageType.PHYSICAL)
	u.fracture_stacks = 3
	u.start_turn()
	_check("each type keeps its own count of feeding", u.armor_shred_stacks > 0 and u.fracture_stacks == 0)

func _energy_cap() -> void:
	var a := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var e := _unit(Unit.Side.ENEMY, Vector2i(2, 1), 500)
	var b := _battle([a, e], a)
	var hit := _auto("1d4")
	b.use_ability(a, hit, e.cell)
	b.use_ability(a, hit, e.cell)
	_check("two hits in a turn make one pip", a.battery.size() == 1)
	a.start_turn()
	b.use_ability(a, hit, e.cell)
	_check("the next turn makes another", a.battery.size() == 2)

func _buffs() -> void:
	var u := _with(_unit(), &"swift_bloom")   # Battle Hymn was cut 2026-11-15: Swift Bloom is the support Instant now
	var ally := _unit(Unit.Side.PLAYER, Vector2i(1, 0))
	ally.hp = maxi(ally.max_hp - 6, 1)
	var low := ally.hp
	var b := _battle([u, ally], u)
	u.battery.append(u.energy_type)
	var used := b.use_ability(u, SkillCatalog.by_id(&"swift_bloom"), ally.cell)
	_check("a support instant can be used on an ally", used)
	_check("own-turn cost is 2 AP", u.ap == 3.0)
	_check("it heals the ally", ally.hp > low)
	var ward := SkillDef.new()   # a Barrier-restoring Instant (Water Ward was cut on 2026-11-11)
	ward.instant = true
	ward.heals = true
	ward.barrier_buff = 6
	ward.range_tiles = 4
	ward.energy_cost = 1
	ward.ap_cost = 2.0
	ward.discipline = &"torrent"
	var w := _unit()
	w.set_discipline_rank(&"torrent", 1)
	w.learn(ward)
	var hurt := _unit(Unit.Side.PLAYER, Vector2i(1, 0))
	hurt.magic_barrier = 4
	hurt.add_defense_buff(false, 8)
	var b2 := _battle([w, hurt], w)
	w.battery.append(w.energy_type)
	b2.use_ability(w, ward, hurt.cell)
	_check("a lower Barrier Up never replaces a higher one", hurt.resist_points(false) == 12)

func _instant(bonus: int, physical := false) -> Ability:
	var a := _auto("1d1", Ability.DamageType.PHYSICAL if physical else Ability.DamageType.MAGICAL)
	a.display_name = "Big instant %d" % bonus
	a.instant = true
	a.ap_cost = 2.0
	a.damage_bonus = bonus
	return a

func _armed(cell: Vector2i, a: Ability, side := Unit.Side.PLAYER) -> Unit:
	var u := _unit(side, cell)
	u.abilities.append(a)
	return u

func _windows() -> void:
	var attacker := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var shred_ally := _armed(Vector2i(1, 3), _instant(6, true))
	var fracture_ally := _armed(Vector2i(1, 5), _instant(6))
	var target := _unit(Unit.Side.ENEMY, Vector2i(3, 2), 500)
	target.armor_shred_stacks = 4
	var b := _battle([attacker, shred_ally, fracture_ally, target], attacker)
	var started: Array[Unit] = []
	b.reaction_started.connect(func(u: Unit) -> void: started.append(u))
	var hit := _auto("1d1", Ability.DamageType.PHYSICAL)
	b.use_ability(attacker, hit, target.cell)
	_check("a hit at 4 stacks opens a window", not started.is_empty())
	_check("only the matching type reacts", started == [shred_ally])
	_check("the reaction cost 1 AP and the instant's 2", shred_ally.ap == 2.0)
	_check("it can't react again before its own turn", shred_ally.reacted)
	_check("current goes back to the turn's owner", b.current == attacker)
	_check("the windows closed", not b.windows_active and not b.input_locked())
	_check("a reaction earns no pip", shred_ally.battery.is_empty())
	var soft := _unit(Unit.Side.ENEMY, Vector2i(3, 6), 500)
	soft.armor_shred_stacks = 2
	var b2 := _battle([attacker, shred_ally, fracture_ally, soft], attacker)
	shred_ally.reacted = false
	shred_ally.ap = 5.0
	started.clear()
	b2.reaction_started.connect(func(u: Unit) -> void: started.append(u))
	b2.use_ability(attacker, hit, soft.cell)
	_check("below 3 stacks nobody reacts", started.is_empty())

## One unit a side. Defenders first, and only with a defensive instant. A reaction's hit opens a window only by reaching a new threshold.
func _chain() -> void:
	var attacker := _unit(Unit.Side.PLAYER, Vector2i(1, 1))
	var big_one := _armed(Vector2i(1, 3), _instant(20))     # from 3 stacks past 5
	var big_two := _armed(Vector2i(1, 4), _instant(20))
	var big_three := _armed(Vector2i(1, 5), _instant(20))
	var foe_healer := _unit(Unit.Side.ENEMY, Vector2i(5, 2))
	var hymn := SkillDef.new()   # a stat-buff Instant, as Battle Hymn was (cut 2026-11-15): the defensive answer here
	hymn.instant = true
	hymn.heals = true
	hymn.apply_status = &"battle_hymn"
	hymn.apply_status_turns = 2
	hymn.range_tiles = 4
	hymn.energy_cost = 1
	hymn.ap_cost = 2.0
	hymn.discipline = &"verdant"
	foe_healer.set_discipline_rank(&"verdant", 1)
	foe_healer.learn(hymn)
	foe_healer.battery.append(foe_healer.energy_type)
	var foe_mage := _armed(Vector2i(6, 2), _instant(1), Unit.Side.ENEMY)
	var target := _unit(Unit.Side.ENEMY, Vector2i(3, 2), 500)
	target.fracture_stacks = 2
	var b := _battle([attacker, big_one, big_two, big_three, foe_healer, foe_mage, target], attacker)
	var order: Array[Unit] = []
	b.reaction_started.connect(func(u: Unit) -> void: order.append(u))
	var hit := _auto("1d1")
	hit.damage_bonus = 8
	b.use_ability(attacker, hit, target.cell)
	_check("the hit unit's side reacts first, with a defensive instant", not order.is_empty() and order[0] == foe_healer)
	_check("a damage instant can't defend", not order.has(foe_mage))
	_check("a reaction reaching a new threshold opens another", order.count(big_one) + order.count(big_two) + order.count(big_three) == 2)
	_check("past that, a reaction's hit opens none", order.count(big_one) + order.count(big_two) + order.count(big_three) < 3)
	_check("nobody reacted twice", order.count(foe_healer) == 1 and order.count(big_one) <= 1 and order.count(big_two) <= 1)
	_check("the windows closed after the chain", not b.windows_active and b.current == attacker)

## The AI counts the activation and the walk: it won't plan what it can't finish.
func _ai_purse() -> void:
	var foe := _with(_unit(Unit.Side.ENEMY, Vector2i(1, 1)), &"flash")
	foe.battery.append(foe.energy_type)
	var far := _unit(Unit.Side.PLAYER, Vector2i(9, 1))   # 8 away, range 4: needs 4 tiles
	var b := _battle([foe, far], far)
	foe.ap = 3.0
	_check("3 AP can't pay a walk as well", AiBrain.plan_reaction(b, foe, false, false).is_empty())
	foe.ap = 5.0
	var plan := AiBrain.plan_reaction(b, foe, false, false)
	_check("5 AP pays for 1, a walk of 2 AP, and 2", not plan.is_empty() and plan["ability"] == SkillCatalog.by_id(&"flash"))
	_check("a magical instant can't answer a Shred window", AiBrain.plan_reaction(b, foe, false, true).is_empty())
	far.cell = Vector2i(3, 1)
	foe.ap = 3.0
	plan = AiBrain.plan_reaction(b, foe, false, false)
	_check("3 AP is enough with the target in range", not plan.is_empty() and plan["cell"] == foe.cell)
	foe.ap = 2.0
	_check("2 AP is not", foe.ready_instant(false, false) == null)
