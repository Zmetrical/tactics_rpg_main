extends SceneTree
## godot --headless -s res://scripts/tests/weapon_form_test.gd  Expect FAILS 0.
## Each weapon family's attack form, on the real Battle (docs/decisions/combat/2026-11-03-weapon-identity.md).
const AiBrain = preload("res://scripts/battle/ai_brain.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")

var fails := 0


func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1


func _init() -> void:
	Rules.forced_d20 = 20   # every attack lands, so forms can be read
	_test_spear()
	_test_axe()
	_test_bow()
	_test_crossbow()
	_test_mace()
	_test_dagger()
	_test_ai()
	Rules.forced_d20 = 0
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)


func _unit(file: String, side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % file), side, cell)
	u.max_hp = 500
	u.hp = 500
	return u


func _armed(weapon: String, cell: Vector2i) -> Unit:
	var u := _unit("fighter", Unit.Side.PLAYER, cell)
	u.equipment.mods = [5, 5, 5, 5, 5]
	u.equipment.unequip(Equipment.Slot.MAIN_HAND)
	u.equipment.unequip(Equipment.Slot.OFF_HAND)
	u.equipment.try_equip(load("res://data/items/%s.tres" % weapon), Equipment.Slot.MAIN_HAND)
	return u


func _battle(units: Array) -> Battle:
	var g := Grid.new()
	for x in 9:
		for y in 9:
			g.set_tile(Vector2i(x, y), 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	return Battle.new(g, units, rng)


func _ability(u: Unit):
	return u.equipment.get_item(Equipment.Slot.MAIN_HAND).ability


func _test_spear() -> void:
	var a := _armed("spear", Vector2i(2, 4))
	var near := _unit("goblin", Unit.Side.ENEMY, Vector2i(3, 4))
	var far := _unit("goblin", Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _battle([a, near, far])
	var s = _ability(a)
	_check("spear hits both tiles of its line", b.victims_at(a, s, far.cell).size() == 2)
	_check("spear can't aim off a straight line", not Rules.legal_aim(a, s, a.cell, Vector2i(3, 5)))
	var ally := _unit("mage", Unit.Side.PLAYER, Vector2i(3, 4))
	var b2 := _battle([a, ally, far])
	_check("spear hits an ally in the line", b2.victims_at(a, s, far.cell).has(ally))


func _test_axe() -> void:
	var a := _armed("greataxe", Vector2i(4, 4))
	var front := _unit("goblin", Unit.Side.ENEMY, Vector2i(5, 4))
	var flank := _unit("goblin", Unit.Side.ENEMY, Vector2i(5, 5))
	var ally := _unit("mage", Unit.Side.PLAYER, Vector2i(5, 3))
	var behind := _unit("goblin", Unit.Side.ENEMY, Vector2i(3, 4))
	var b := _battle([a, front, flank, ally, behind])
	var s = _ability(a)
	var hit: Array = b.victims_at(a, s, front.cell)
	_check("axe arc hits front, flank and the ally in it", hit.has(front) and hit.has(flank) and hit.has(ally))
	_check("axe arc misses behind", not hit.has(behind))
	_check("axe costs more AP", s.ap_cost > 1.5)
	_check("axe Advantage with 2 enemies next to you", Rules.weapon_condition(a, front, s, b.units) != "")


func _test_bow() -> void:
	var a := _armed("shortbow", Vector2i(1, 4))
	var t := _unit("goblin", Unit.Side.ENEMY, Vector2i(2, 4))
	var b := _battle([a, t])
	var s = _ability(a)
	_check("bow can't hit next to it", not Rules.legal_aim(a, s, a.cell, t.cell))
	_check("use_ability refuses it", not b.use_ability(a, s, t.cell))
	t.cell = a.cell + Vector2i(s.range_tiles, 0)
	_check("bow reaches its maximum", Rules.legal_aim(a, s, a.cell, t.cell))
	_check("bow Advantage at maximum range", Rules.weapon_condition(a, t, s, b.units) != "")
	t.cell = a.cell + Vector2i(2, 0)
	_check("no bow Advantage closer", Rules.weapon_condition(a, t, s, b.units) == "")


func _test_crossbow() -> void:
	var a := _armed("crossbow", Vector2i(1, 4))
	var first := _unit("goblin", Unit.Side.ENEMY, Vector2i(3, 4))
	var second := _unit("goblin", Unit.Side.ENEMY, Vector2i(5, 4))
	var b := _battle([a, first, second])
	var s = _ability(a)
	var hit: Array = b.victims_at(a, s, second.cell)
	_check("crossbow hits the first unit in the line", hit.size() == 1 and hit[0] == first)
	_check("crossbow needs a straight line", not Rules.legal_aim(a, s, a.cell, Vector2i(3, 5)))
	a.moved = false
	_check("crossbow fires standing still", Rules.legal_aim(a, s, a.cell, first.cell))
	a.moved = true
	_check("crossbow can't fire after moving", not Rules.legal_aim(a, s, a.cell, first.cell))


func _test_mace() -> void:
	var a := _armed("mace", Vector2i(3, 4))
	var t := _unit("goblin", Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _battle([a, t])
	var s = _ability(a)
	_check("mace no Advantage on open ground", Rules.weapon_condition(a, t, s, b.units) == "")
	b._resolve(a, s, [t], t.cell)
	_check("mace pushes the target 1 tile", t.cell == Vector2i(5, 4))
	var wall := _unit("goblin", Unit.Side.ENEMY, Vector2i(6, 4))
	a.cell = Vector2i(4, 4)
	var b2 := _battle([a, t, wall])
	_check("mace Advantage with the target's back to a unit", Rules.weapon_condition(a, t, s, b2.units) != "")
	var before := t.hp
	b2._resolve(a, s, [t], t.cell)
	_check("a blocked push doesn't move", t.cell == Vector2i(5, 4))
	_check("a blocked push hurts more", t.hp < before)
	# Into fire
	var a3 := _armed("mace", Vector2i(3, 4))
	var t3 := _unit("goblin", Unit.Side.ENEMY, Vector2i(4, 4))
	var b3 := _battle([a3, t3])
	b3.field._set_fire(Vector2i(5, 4))
	var hp3 := t3.hp
	b3._resolve(a3, s, [t3], t3.cell)
	_check("pushed into fire stands on it", t3.cell == Vector2i(5, 4))
	_check("pushed into fire burns", t3.hp < hp3)


func _test_dagger() -> void:
	var a := _armed("dagger", Vector2i(3, 4))
	var t := _unit("goblin", Unit.Side.ENEMY, Vector2i(4, 4))
	var b := _battle([a, t])
	t.ap = t.max_ap   # it can pay for the swing
	_check("walking off draws an attack before stabbing", b._can_opportunity_attack(t, a, a.cell, Vector2i(2, 4)))
	b._resolve(a, _ability(a), [t], t.cell)
	_check("after a stab, walking off draws none", not b._can_opportunity_attack(t, a, a.cell, Vector2i(2, 4)))
	a.start_turn()
	_check("that lasts one turn", a.free_walk == false)


func _test_ai() -> void:
	# A spear enemy: the AI must aim along its line, and find the hit.
	var e := _armed("spear", Vector2i(2, 4))
	e.side = Unit.Side.ENEMY
	var near := _unit("fighter", Unit.Side.PLAYER, Vector2i(4, 4))
	var b := _battle([e, near])
	b.current = e
	e.ap = e.max_ap
	var plan := AiBrain.plan_turn(b, e)
	_check("AI spear plans an attack", plan["ability"] == _ability(e))
	_check("AI spear aim is legal from where it stands", Rules.legal_aim(e, plan["ability"], plan["cell"], plan["aim"]))
	# A bow enemy with a target next to it steps away to shoot.
	var bowman := _armed("shortbow", Vector2i(4, 4))
	bowman.side = Unit.Side.ENEMY
	var close := _unit("fighter", Unit.Side.PLAYER, Vector2i(5, 4))
	var b2 := _battle([bowman, close])
	b2.current = bowman
	bowman.ap = bowman.max_ap
	bowman.moved = false
	var plan2 := AiBrain.plan_turn(b2, bowman)
	_check("AI bow never shoots next to it", plan2["ability"] == null or Grid.distance(plan2["cell"], plan2["aim"]) >= 2)
	# A crossbow enemy doesn't plan to walk and fire.
	var xbow := _armed("crossbow", Vector2i(1, 1))
	xbow.side = Unit.Side.ENEMY
	var off := _unit("fighter", Unit.Side.PLAYER, Vector2i(7, 7))
	var b3 := _battle([xbow, off])
	b3.current = xbow
	xbow.ap = xbow.max_ap
	xbow.moved = false
	var plan3 := AiBrain.plan_turn(b3, xbow)
	_check("AI crossbow doesn't walk and fire", plan3["ability"] == null or plan3["cell"] == xbow.cell)
	# A mace enemy prefers the push into fire.
	var m := _armed("mace", Vector2i(3, 4))
	m.side = Unit.Side.ENEMY
	var victim := _unit("fighter", Unit.Side.PLAYER, Vector2i(4, 4))
	var b4 := _battle([m, victim])
	b4.current = m
	var w := {"damage": 1.0, "kill": 0.0, "wounded": 0.0, "caster": 0.0}
	var plain: float = AiBrain.action_value(b4, m, m.cell, _ability(m), victim.cell, w)
	b4.field._set_fire(Vector2i(5, 4))
	var into_fire: float = AiBrain.action_value(b4, m, m.cell, _ability(m), victim.cell, w)
	_check("AI values a push into fire", into_fire > plain)
