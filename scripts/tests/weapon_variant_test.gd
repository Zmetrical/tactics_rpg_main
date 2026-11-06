extends SceneTree
## godot --headless --path . -s res://scripts/tests/weapon_variant_test.gd  Expect FAILS 0.
## The weapon-variant tier 3 items (docs/inventory/item_design.md rule 5, scripts/battle/weapon_variants.gd). Pure logic, never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ItemText = preload("res://ui/inventory/item_text.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const SkillDef = preload("res://scripts/skills/skill_def.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const WV = preload("res://scripts/battle/weapon_variants.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")

const FILES := {WV.FURY: "fury_engine", WV.REAPER: "reapers_meter", WV.COIL: "stormcoil", WV.EMBER: "ember_edge", WV.TWIN: "twinstrike_bracer",
		WV.CLEAVER: "cleaver_teeth", WV.BRAZIER: "radiant_brazier", WV.SUNDER: "sundering_chain", WV.SURGE: "spellsurge_crown"}

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_items_and_cards()
	_test_fury()
	_test_reaper()
	_test_stormcoil()
	_test_ember()
	_test_twinstrike()
	_test_cleaver()
	_test_brazier()
	_test_sunder()
	_test_surge()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

# --- Helpers ---------------------------------------------------------------------------------------------------

func _bare(side: int, cell: Vector2i) -> Unit:
	var u := Unit.new(load("res://data/units/goblin.tres"), side, cell)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	u.mods = [0, 0, 0, 0, 0]
	u._uncapped_hp = 40
	u.max_hp = 40
	u.hp = 40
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

## A unit holding `weapon` (data/items file) and wearing `id`'s item.
func _wearer(id: StringName, weapon: String, cell := Vector2i(1, 1)) -> Unit:
	var u := _bare(Unit.Side.PLAYER, cell)
	u.equipment.try_equip(load("res://data/items/%s.tres" % weapon), Equipment.Slot.PRIMARY)
	u.equipment.try_equip(load("res://data/items/%s.tres" % FILES[id]), Equipment.Slot.MAIN_1)
	return u

func _attack(b: Battle, u: Unit, cell: Vector2i) -> bool:
	Rules.forced_d20 = 20
	b.current = u
	b.state = Battle.State.WAIT_INPUT
	u.ap = 4.0
	var ok := b.use_ability(u, u.weapon_for(null).ability, cell)
	Rules.forced_d20 = 0
	return ok

func _skill() -> Ability:
	var s := SkillDef.new()
	s.display_name = "Test skill"
	s.skill_id = &"test_skill"
	s.damage_type = Ability.DamageType.PHYSICAL
	return s

# --- Tests -----------------------------------------------------------------------------------------------------

func _test_items_and_cards() -> void:
	for id: StringName in FILES:
		var it: Item = load("res://data/items/%s.tres" % FILES[id])
		_check("%s is tier 3 with its passive" % FILES[id], it != null and it.tier == 3 and it.passives.size() == 1 and it.passives[0].id == id)
	_check("catalog card shows every group", WV.card_lines(WV.FURY).size() == 5)
	var sword := WV.card_lines(WV.REAPER, Weapons.Type.SWORD)
	_check("a sword shows only light melee", sword.size() == 2 and sword[1].begins_with("Light melee") and not sword[1].contains("Spear"))
	var spear := WV.card_lines(WV.REAPER, Weapons.Type.SPEAR)
	_check("a spear shows its twist", spear[1].contains("reach"))
	_check("no weapon shows the core only", WV.card_lines(WV.COIL, Weapons.Type.NONE).size() == 1)
	var tip := ItemText.tooltip(load("res://data/items/fury_engine.tres"), Weapons.Type.MACE)
	var said := ""
	for sec: Dictionary in tip["sections"]:
		said += " ".join(sec.get("lines", sec.get("body", [])))
	_check("the item card shows the live line", said.contains("Heavy melee") and not said.contains("Ranged:"))

func _test_fury() -> void:
	var u := _wearer(WV.FURY, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var w := _bare(Unit.Side.ENEMY, Vector2i(1, 2))
	var b := _arena([u, v, w])
	v.hp = 400
	v.max_hp = 400
	w.hp = 400
	w.max_hp = 400
	var sword := u.weapon_for(null).ability
	_check("focus: the sword attack lands", _attack(b, u, v.cell))
	_check("focus: a sword's first hit alone with the target gives 3", u.item_state.get(&"fury", 0) == 3)
	_check("focus: the target shows Focused", v.item_state.get(&"focused", 0) == 3)
	_attack(b, u, v.cell)
	_attack(b, u, v.cell)
	_check("focus: caps at 4 stacks", u.item_state.get(&"fury", 0) == 4)
	_check("focus: +2 a stack against the focused enemy", WV.damage(b, u, v, sword, 10) == 18)
	_check("focus: nothing against another enemy", WV.damage(b, u, w, sword, 10) == 10)
	_attack(b, u, w.cell)
	_check("focus: another enemy starts again", u.item_state.get(&"fury", 0) == 1 and not v.item_state.has(&"focused"))
	_check("focus: a 40% cleave gets 40% of the bonus", WV.damage(b, u, w, sword, 4, 0.4) == 5)
	w.hp = 1
	_attack(b, u, w.cell)
	_check("focus: dropping the target ends it", u.item_state.get(&"fury", 0) == 0 and not u.item_state.has(&"focus_target"))
	var axe := _wearer(WV.FURY, "hatchet")
	var a1 := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var a2 := _bare(Unit.Side.ENEMY, Vector2i(2, 2))
	var a3 := _bare(Unit.Side.ENEMY, Vector2i(2, 0))
	b = _arena([axe, a1, a2, a3])
	for e: Unit in [a1, a2, a3]:
		e.hp = 400
		e.max_hp = 400
	_attack(b, axe, a1.cell)
	_check("focus: an axe swing on 3 enemies counts once", axe.item_state.get(&"fury", 0) == 1)
	var bow := _wearer(WV.FURY, "hunting_bow")
	var f1 := _bare(Unit.Side.ENEMY, Vector2i(1, 4))
	var f2 := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	b = _arena([bow, f1, f2])
	f2.hp = 400
	f2.max_hp = 400
	bow.item_state[&"fury"] = 4
	bow.item_state[&"focus_target"] = f1
	_attack(b, bow, f2.cell)
	_check("focus: ranged keeps half on a new target", bow.item_state.get(&"fury", 0) == 3)

func _test_reaper() -> void:
	var u := _wearer(WV.REAPER, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	_check("reaper: no accuracy penalty", WV.accuracy(u, null) == 0)
	var cost := u.ap_cost_of(u.weapon_for(null).ability)
	v.hp = 1
	_attack(b, u, v.cell)
	_check("reaper: a drop gives a stack", u.item_state.get(&"reaper", 0) == 1)
	_check("reaper: the first drop each turn gives back 1 AP", is_equal_approx(u.ap, 4.0 - cost + 1.0))
	_check("reaper: a light weapon's drop gives +1 Move", WV.move_bonus(u) == 1)
	u.item_state[&"reaper"] = 3
	_check("reaper: 3 stacks give +3 damage", WV.damage(b, u, v, u.weapon_for(null).ability, 10) == 13)
	u.go_down(2)
	_check("reaper: going Down loses every stack", not u.item_state.has(&"reaper"))
	var bow := _wearer(WV.REAPER, "hunting_bow")
	var base := Rules.range_of(bow, bow.weapon_for(null).ability)
	bow.item_state[&"reaper"] = 3
	_check("reaper: a bow at 3 stacks has +1 range and +10% accuracy", Rules.range_of(bow, bow.weapon_for(null).ability) == base + 1 and WV.accuracy(bow, null) == 10)
	var xbow := _wearer(WV.REAPER, "crossbow")
	xbow.item_state[&"reaper"] = 3
	xbow.moved = true
	_check("reaper: a crossbow at 3 stacks fires after moving", WV.may_fire_after_moving(xbow, xbow.weapon_for(null).ability))

func _test_stormcoil() -> void:
	var u := _wearer(WV.COIL, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var near := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, v, near])
	v.hp = 400
	v.max_hp = 400
	_attack(b, u, v.cell)
	_attack(b, u, v.cell)
	_check("stormcoil: no arc before the third hit", near.hp == 40)
	_attack(b, u, v.cell)
	_check("stormcoil: the third hit charges and arcs for 5", near.hp == 35 and u.item_state.get(&"coil_charges", 0) == 0)
	var lone := _wearer(WV.COIL, "longsword")
	var boss := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([lone, boss, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	boss.hp = 400
	boss.max_hp = 400
	for i in 9:
		_attack(b, lone, boss.cell)
	_check("stormcoil: with no one near, charges store up to 2", lone.item_state.get(&"coil_charges", 0) == 2)

func _test_ember() -> void:
	var u := _wearer(WV.EMBER, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	var sword := u.weapon_for(null).ability
	var cost := u.ap_cost_of(sword)
	WV.after_action(b, u, _skill(), [], v.cell)
	_check("ember: a skill lights it", u.item_state.has(&"ember"))
	_check("ember: a sword's lit attack deals +8", WV.damage(b, u, v, sword, 10) == 18)
	_check("ember: a light weapon's lit attack costs 1 less AP", is_equal_approx(u.ap_cost_of(sword), maxf(cost - 1.0, 0.0)))
	_attack(b, u, v.cell)
	_check("ember: the attack spends it", not u.item_state.has(&"ember") and u.item_state.has(&"ember_used"))
	WV.after_action(b, u, _skill(), [], v.cell)
	_check("ember: once per turn", not u.item_state.has(&"ember"))
	u.start_turn()
	WV.after_action(b, u, _skill(), [], v.cell)
	_check("ember: lights again next turn", u.item_state.has(&"ember"))

func _test_twinstrike() -> void:
	var u := _wearer(WV.TWIN, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	v.hp = 400
	v.max_hp = 400
	var hits := [0]
	b.damage_dealt.connect(func(_a, who, _n, _i) -> void: if who == v: hits[0] += 1)
	_attack(b, u, v.cell)
	_check("twinstrike: no repeat without walking", hits[0] == 1)
	u.start_turn()
	u.item_state[&"walked"] = 2
	_attack(b, u, v.cell)
	_check("twinstrike: walking 2 tiles repeats the first attack", hits[0] == 3)
	_attack(b, u, v.cell)
	_check("twinstrike: only the first attack repeats", hits[0] == 4)

func _test_cleaver() -> void:
	var u := _wearer(WV.CLEAVER, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var side := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	var b := _arena([u, v, side, ally])
	v.hp = 400
	v.max_hp = 400
	_attack(b, u, v.cell)
	_check("cleaver: an enemy next to the target is hit", side.hp < 40)
	_check("cleaver: an ally next to the target is not", ally.hp == 40)
	var spear := _wearer(WV.CLEAVER, "spear")
	var front := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var past := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	b = _arena([spear, front, past])
	front.hp = 400
	front.max_hp = 400
	_attack(b, spear, front.cell)
	_check("cleaver: a spear hits the enemy just past its line", past.hp < 40)

func _test_brazier() -> void:
	var u := _wearer(WV.BRAZIER, "longsword")
	var close := _bare(Unit.Side.ENEMY, Vector2i(3, 1))
	var away := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	var b := _arena([u, close, away])
	var rows := WV.on_turn_start(b, close)
	_check("brazier: an enemy within 2 takes 3", rows.size() == 1 and close.hp == 37)
	_check("brazier: an enemy at 4 takes nothing", WV.on_turn_start(b, away).is_empty())
	var mace := _wearer(WV.BRAZIER, "mace")
	b = _arena([mace, close, away])
	close.hp = 40
	_check("brazier: a mace's aura is radius 1", WV.on_turn_start(b, close).is_empty())

func _test_sunder() -> void:
	var u := _wearer(WV.SUNDER, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	v.hp = 400
	v.max_hp = 400
	_attack(b, u, v.cell)
	_check("sunder: a sword's first hit alone gives 3", v.item_state.get(&"sunder_ac", 0) == 3)
	_check("sunder: everyone hits it more often", WV.accuracy(_bare(Unit.Side.PLAYER, Vector2i.ZERO), v) == 15)
	_attack(b, u, v.cell)
	_attack(b, u, v.cell)
	_check("sunder: caps at 4", v.item_state.get(&"sunder_ac", 0) == 4)
	WV.on_turn_start(b, v)
	WV.on_turn_start(b, v)
	_check("sunder: gone after 2 of its turns", not v.item_state.has(&"sunder_ac"))
	var staff := _wearer(WV.SUNDER, "ember_staff")
	b = _arena([staff, v])
	_attack(b, staff, v.cell)
	_check("sunder: a staff's spell lowers saves instead", v.item_state.get(&"sunder_save", 0) >= 1 and not v.item_state.has(&"sunder_ac"))

func _big(energy: int, magical := false) -> Ability:
	var s := _skill()
	s.energy_cost = energy
	if magical:
		s.damage_type = Ability.DamageType.MAGICAL
	return s

func _test_surge() -> void:
	var u := _wearer(WV.SURGE, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(3, 3))
	var b := _arena([u, v])
	var sword := u.weapon_for(null).ability
	_check("surge: a skill under 2 Energy gets nothing", WV.damage(b, u, v, _big(1), 20) == 20)
	_check("surge: a 2 Energy skill deals +25%", WV.damage(b, u, v, _big(2), 20) == 25)
	_check("surge: a tier counts toward the cost", WV.damage(b, u, v, _big(1), 20, 1.0, 2) == 25)
	_check("surge: no weapon tax", WV.damage(b, u, v, sword, 10) == 10)
	WV.after_action(b, u, _big(2), [], v.cell)
	_check("surge: light melee's next weapon attack deals +2", WV.damage(b, u, v, sword, 10) == 12)
	var staff := _wearer(WV.SURGE, "ember_staff")
	b = _arena([staff, v])
	_check("surge: a staff's 2 Energy spell deals +25%", WV.damage(b, staff, v, _big(2, true), 20) == 25)
	_check("surge: a staff's free basic spell gets nothing", WV.damage(b, staff, v, staff.weapon_for(null).ability, 20) == 20)
