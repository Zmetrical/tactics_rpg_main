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
		WV.CLEAVER: "cleaver_teeth", WV.BRAZIER: "radiant_brazier", WV.SUNDER: "sundering_chain", WV.SURGE: "spellsurge_crown",
		WV.ANVIL: "anvil_plate", WV.CHALLENGE: "challengers_mark", WV.RAMPART: "rampart_ledger", WV.SPITE: "spite_plate",
		WV.STANDFAST: "standfast_greaves", WV.GUARDIAN: "guardians_pledge", WV.GRUDGE: "grudgekeeper", WV.GATE: "gatekeepers_chain",
		WV.LODESTONE: "lodestone_aegis", WV.SHIELDWALL: "shieldwall_standard",
		WV.SPRING: "overwound_spring", WV.SPILL: "spillway_cup", WV.SMOLDER: "smolderglass", WV.LONGSHOT: "longshot_prism",
		WV.GROUNDREAD: "groundreaders_lens", WV.REPRISAL: "reprisal_veil", WV.QUICK: "quickwhisper_locket", WV.SPECTRUM: "spectrum_prism",
		WV.CONCORD: "concord_thurible", WV.SHATTER: "shatterbell", WV.OVERFLOW: "overflow_phial", WV.WINDSTEP: "windstep_boots",
		WV.OPENER: "openers_gauntlet", WV.SANDGLASS: "sandglass_rivet", WV.WIDE: "wide_chalice", WV.DROVER: "drovers_crook",
		WV.LANTERN: "watchmans_lantern", WV.HORN: "hunting_horn", WV.PENNANT: "spite_pennant", WV.OATH: "oathbond_cord", WV.COURIER: "couriers_satchel"}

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
	_test_tanks()
	_test_mages()
	_test_supports()
	_test_caps()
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
	_check("focus: +8 against the focused enemy, capped to +5 by the item's own +3 damage", WV.damage(b, u, v, sword, 10) == 15)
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

## An enemy holding `weapon`, so it can attack.
func _armed(cell: Vector2i, weapon := "longsword") -> Unit:
	var e := _bare(Unit.Side.ENEMY, cell)
	e.equipment.try_equip(load("res://data/items/%s.tres" % weapon), Equipment.Slot.PRIMARY)
	e.hp = 400
	e.max_hp = 400
	return e

func _test_tanks() -> void:
	# Anvil Plate: +1 per 6 armor left. A second enemy next to the target keeps the sword's condition off.
	var u := _wearer(WV.ANVIL, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	u.max_physical_armor = 30
	u.physical_armor = 18
	var sword := u.weapon_for(null).ability
	_check("anvil: 18 armor left gives +3", WV.damage(b, u, v, sword, 10) == 13)
	u.physical_armor = 5
	_check("anvil: under 6 armor gives nothing", WV.damage(b, u, v, sword, 10) == 10)

	# Challenger's Mark: the target deals less to anyone else.
	u = _wearer(WV.CHALLENGE, "longsword")
	v = _armed(Vector2i(2, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	b = _arena([u, v, ally])
	_attack(b, u, v.cell)
	_check("challenger: the hit Challenges the target", v.has_status(&"challenged") and WV.challenger_of(v) == u)
	_check("challenger: 30% less to an ally (light melee)", WV.incoming(b, v, ally, v.weapon_for(null).ability, 20) == 14)
	_check("challenger: full damage to the wearer", WV.incoming(b, v, u, v.weapon_for(null).ability, 20) == 20)

	# Rampart Ledger: stacks at turn start next to an enemy, spent for armor.
	u = _wearer(WV.RAMPART, "longsword")
	v = _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	v.hp = 400
	v.max_hp = 400
	WV.on_turn_start(b, u)
	WV.on_turn_start(b, u)
	_check("rampart: two turn starts next to an enemy give 2 stacks", u.item_state.get(&"rampart", 0) == 2)
	u.max_physical_armor = 30
	u.physical_armor = 0
	_attack(b, u, v.cell)
	_check("rampart: the first landed attack spends them for 6 armor", u.physical_armor == 6 and not u.item_state.has(&"rampart"))
	var lone := _wearer(WV.RAMPART, "longsword")
	lone.item_state[&"rampart"] = 3
	WV.on_turn_start(_arena([lone, _bare(Unit.Side.ENEMY, Vector2i(8, 8))]), lone)
	_check("rampart: no enemy close loses them all", not lone.item_state.has(&"rampart"))

	# Spite Plate: a melee attacker gains Armor Shred.
	u = _wearer(WV.SPITE, "longsword")
	var e := _armed(Vector2i(2, 1))
	b = _arena([e, u])
	_attack(b, e, u.cell)
	_check("spite: the melee attacker gains Armor Shred", e.armor_shred_stacks >= 1 and e.item_state.has(&"spited"))

	# Standfast Greaves: Braced until it walks.
	u = _wearer(WV.STANDFAST, "hatchet")
	e = _armed(Vector2i(2, 1))
	b = _arena([u, e])
	_check("standfast: unmoved is Braced", WV.braced(u) and WV.unpushable(u))
	_check("standfast: heavy melee takes 20% less", WV.incoming(b, e, u, e.weapon_for(null).ability, 20) == 16)
	u.moved = true
	_check("standfast: walking ends it", not WV.braced(u) and WV.incoming(b, e, u, e.weapon_for(null).ability, 20) == 20)

	# Guardian's Pledge: takes a share of a melee hit on an ally next to it.
	var g := _wearer(WV.GUARDIAN, "hatchet", Vector2i(4, 4))
	ally = _bare(Unit.Side.PLAYER, Vector2i(4, 5))
	ally.hp = 400
	ally.max_hp = 400
	e = _armed(Vector2i(4, 6))
	b = _arena([e, g, ally])
	_check("guardian: covers a melee hit on the ally next to it", WV.guard(b, e, ally, e.weapon_for(null).ability) == [g, 0.5])
	var before := g.hp + g.physical_armor
	_attack(b, e, ally.cell)
	_check("guardian: its share lands on it", g.hp + g.physical_armor < before)

	# Grudgekeeper: stacks taken since its last turn become damage.
	u = _wearer(WV.GRUDGE, "longsword")
	v = _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	u.item_state[&"grudge_pending"] = 3
	WV.on_turn_start(b, u)
	_check("grudge: 3 stacks give +4 for light melee (its cap)", u.item_state.get(&"grudge", 0) == 4)
	_check("grudge: the bonus lands on its own turn", WV.damage(b, u, v, u.weapon_for(null).ability, 10) == 14)

	# Gatekeeper's Chain: an opportunity attack deals +2 and Slows.
	u = _wearer(WV.GATE, "longsword")
	v = _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	v.hp = 400
	v.max_hp = 400
	WV.tag_now = "reaction"
	_check("gate: an opportunity attack deals +2", WV.damage(b, u, v, u.weapon_for(null).ability, 10) == 12)
	WV.on_hit(b, u, v, u.weapon_for(null).ability)
	WV.tag_now = ""
	_check("gate: it leaves the target Slowed", v.has_status(Tuning.EFFECT_TIER2[Unit.StatusCategory.PHYSICAL]))
	_check("gate: light melee draws it from an enemy stepping next to it", WV.provokes(u, Vector2i(3, 1), Vector2i(2, 1)))

	# Lodestone Aegis: a skill aimed at it restores Barrier, and the first skill hit deals less.
	u = _wearer(WV.LODESTONE, "hatchet")
	e = _armed(Vector2i(5, 1))
	b = _arena([e, u])
	u.max_magic_barrier = 30
	u.magic_barrier = 0
	WV.on_committed(b, e, _skill(), u.cell)
	_check("lodestone: a skill aimed at it restores 4 Barrier", u.magic_barrier == 4)
	_check("lodestone: the first skill hit deals 30% less (heavy)", WV.incoming(b, e, u, _skill(), 20) == 14)
	_check("lodestone: only the first each round", WV.incoming(b, e, u, _skill(), 20) == 20)

	# Shieldwall Standard: a skill restores allies' Armor.
	u = _wearer(WV.SHIELDWALL, "longsword")
	ally = _bare(Unit.Side.PLAYER, Vector2i(1, 3))
	ally.max_physical_armor = 20
	ally.physical_armor = 0
	b = _arena([u, ally, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	WV.after_action(b, u, _skill(), [], Vector2i(7, 7))
	_check("shieldwall: an ally within 3 restores 4 Armor (light melee)", ally.physical_armor == 4)

func _magic(energy := 0, dice := "") -> Ability:
	var a := _big(energy, true)
	a.damage_dice = dice
	return a

func _test_mages() -> void:
	# Overwound Spring: 3 more ticks for +30%; a hit while charging removes the bonus.
	var u := _wearer(WV.SPRING, "ember_staff")
	var v := _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var b := _arena([u, v])
	var spell := _magic()
	_check("spring: no wind-up unless chosen", WV.extra_ticks(u, spell) == 0 and not u.item_state.has(&"wound"))
	WV.set_wind(u, true)
	_check("spring: a staff's wound-up cast takes 3 more ticks", WV.extra_ticks(u, spell) == 3 and u.item_state.has(&"wound"))
	var foe := _wearer(WV.SPRING, "ember_staff", Vector2i(2, 2))
	foe.side = Unit.Side.ENEMY
	_check("spring: an enemy with a hostile within 3 tiles doesn't wind up", WV.extra_ticks(foe, spell) == 0)
	WV.tag_now = "cast"
	_check("spring: the cast deals +30%", WV.damage(b, u, v, spell, 20) == 26)
	WV.tag_now = ""
	u.item_state.erase(&"wound")
	_check("spring: no wind-up, no bonus", WV.damage(b, u, v, spell, 20) == 20)

	# Spillway Cup: the overkill hits the nearest other unit.
	u = _wearer(WV.SPILL, "ember_staff")
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var near := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	b = _arena([u, v, near])
	var rows := WV.spill(b, u, v, _magic(), 7)
	_check("spill: 7 past its HP hits the nearest unit", rows.size() == 1 and near.hp == 33)
	_check("spill: capped at 10", WV.spill(b, u, v, _magic(), 30).size() == 1 and near.hp == 23)

	# Smolderglass: a spell Torments; the burn ticks at its turn start; Wet ends it.
	u = _wearer(WV.SMOLDER, "ember_staff")
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	v.hp = 100
	v.max_hp = 100
	b = _arena([u, v])
	WV.on_hit(b, u, v, _magic())
	_check("smolder: a spell Torments for 4% of max HP", v.item_state.get(&"torment", 0) == 4 and v.item_state.get(&"torment_turns", 0) == 2)
	WV.on_turn_start(b, v)
	_check("smolder: it burns at the target's turn start", v.hp == 96)
	v.add_status(Tuning.STATUS_WET, 1)
	WV.on_turn_start(b, v)
	_check("smolder: Wet puts it out", v.hp == 96 and not v.item_state.has(&"torment"))

	# Longshot Prism: +20% at 4 or more tiles, -20% within 2.
	u = _wearer(WV.LONGSHOT, "ember_staff")
	var far := _bare(Unit.Side.ENEMY, Vector2i(1, 6))
	var close := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([u, far, close])
	_check("longshot: +20% far away", WV.damage(b, u, far, _magic(), 20) == 24)
	_check("longshot: -20% close in", WV.damage(b, u, close, _magic(), 20) == 16)

	# Groundreader's Lens: the school's ground next to the target meets magic's condition.
	u = _wearer(WV.GROUNDREAD, "ember_staff")
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 4))
	b = _arena([u, v])
	_check("groundreader: no ground, no condition", WV.ground_near(u, v, &"cinder") == "")
	b.field.apply(&"oil", [Vector2i(4, 5)])
	_check("groundreader: oil next to the target counts for Cinder", WV.ground_near(u, v, &"cinder") != "")

	# Reprisal Veil: a hit Barrier fully absorbs gives a Ward; a hit to HP clears them.
	u = _wearer(WV.REPRISAL, "ember_staff")
	var e := _armed(Vector2i(2, 1))
	b = _arena([u, e])
	WV._mage_hurt(u, _magic(), {"to_defense": 5, "to_core": 0})
	WV._mage_hurt(u, _magic(), {"to_defense": 5, "to_core": 0})
	_check("reprisal: two absorbed spells give 2 Wards", u.item_state.get(&"ward", 0) == 2)
	_check("reprisal: the next spell deals +4", WV.damage(b, u, e, _magic(), 10) == 14)
	WV._mage_hurt(u, _magic(), {"to_defense": 0, "to_core": 3})
	_check("reprisal: a hit to HP clears them", not u.item_state.has(&"ward"))

	# Quickwhisper Locket: Instants cost 1 less as reactions, 1 more on the unit's own turn.
	u = _wearer(WV.QUICK, "ember_staff")
	e = _armed(Vector2i(5, 1))
	b = _arena([u, e])
	var instant := _magic()
	instant.set("instant", true)
	instant.ap_cost = 2.0
	b.current = u
	_check("quick: an Instant costs 1 more on its own turn", is_equal_approx(u.ap_cost_of(instant), 3.0))
	b.current = e
	_check("quick: and 1 less as a reaction", is_equal_approx(u.ap_cost_of(instant), 1.0))

	# Spectrum Prism: a new school +4, a repeat -20%.
	u = _wearer(WV.SPECTRUM, "longsword")
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	b = _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(5, 1))])
	var cinder := _magic()
	cinder.set("discipline", &"cinder")
	cinder.set("skill_id", &"t1")
	_check("spectrum: a school not used this turn deals +4", WV.damage(b, u, v, cinder, 20) == 24)
	WV.after_action(b, u, cinder, [], v.cell)
	_check("spectrum: the same school again deals 20% less", WV.damage(b, u, v, cinder, 20) == 16)

	# Concord Thurible: a heal on an ally gives you both +2 on the next skill.
	u = _wearer(WV.CONCORD, "ember_staff")
	var ally := _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	v = _bare(Unit.Side.ENEMY, Vector2i(6, 6))
	b = _arena([u, ally, v])
	var mend := _magic(0, "1d8")
	mend.set("heals", true)
	WV.on_support(b, u, mend, [ally])
	_check("concord: both get +2", u.item_state.get(&"concord", 0) == 2 and ally.item_state.get(&"concord", 0) == 2)
	_check("concord: an ally with no item gets it too", WV.damage(b, ally, v, _magic(), 10) == 12)

	# Shatterbell: a spell on 3 Fracture spends them and hits the enemies next to it.
	u = _wearer(WV.SHATTER, "ember_staff")
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	var side := _bare(Unit.Side.ENEMY, Vector2i(5, 1))
	b = _arena([u, v, side])
	v.fracture_stacks = 3
	var side_before := side.hp + side.magic_barrier
	WV.on_hit(b, u, v, _magic())
	_check("shatter: spends 3 Fracture", v.fracture_stacks == 0)
	_check("shatter: the enemy next to it takes damage and gains 1 Fracture", side.hp + side.magic_barrier < side_before and side.fracture_stacks >= 1)

	# Overflow Phial: a lost pip becomes +3 on the next skill or spell.
	u = _wearer(WV.OVERFLOW, "longsword")
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 1))
	b = _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(5, 1))])
	WV.on_pip_lost(u)
	WV.on_pip_lost(u)
	_check("overflow: two lost pips give +6", WV.damage(b, u, v, _magic(), 10) == 16)
	_check("overflow: light melee also gets +1 Move a pip", WV.move_bonus(u) == 2)
	_check("overflow: its Rupture is 1 tile wider", WV.rupture_radius_bonus(u) == 1)

	# Windstep Boots: after a skill, 2 free tiles if the walk ends farther from the nearest enemy.
	u = _wearer(WV.WINDSTEP, "ember_staff", Vector2i(3, 3))
	v = _bare(Unit.Side.ENEMY, Vector2i(4, 3))
	b = _arena([u, v])
	WV.after_action(b, u, _magic(), [], v.cell)
	_check("windstep: closer gives nothing", WV.free_walk_tiles(b, u, Vector2i(4, 4)) == 0)
	_check("windstep: farther gives 2 free tiles", WV.free_walk_tiles(b, u, Vector2i(1, 3)) == 2)
	_check("windstep: once a turn", WV.free_walk_tiles(b, u, Vector2i(1, 3)) == 0)

func _test_supports() -> void:
	# Opener's Gauntlet: a landed hit Sets the target; the next ally attack has Advantage, then it is spent.
	var u := _wearer(WV.OPENER, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var ally := _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	ally.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	var b := _arena([u, v, ally, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	v.hp = 400
	v.max_hp = 400
	_attack(b, u, v.cell)
	_check("opener: the hit Sets the target (light melee: 2 attacks)", v.item_state.get(&"set_left", 0) == 2 and WV.set_by_ally(ally, v) == u)
	_check("opener: the wearer's own attacks don't use it", not WV.set_advantage(u, v))
	_check("opener: an ally attack on it has Advantage", Rules.get_roll_mode(ally, v, ally.weapon_for(null).ability, b.units) == Rules.Mode.ADV)
	_check("opener: weapon attacks deal 3 less", WV.damage(b, u, v, u.weapon_for(null).ability, 10) == 7)
	WV.on_attacked(b, ally, v, ally.weapon_for(null).ability, true, true)
	WV.on_attacked(b, ally, v, ally.weapon_for(null).ability, true, true)
	_check("opener: spent after two ally attacks", not WV.set_advantage(ally, v))

	# Sandglass Rivet: the target's SPD drops until its next turn starts.
	u = _wearer(WV.SANDGLASS, "hatchet")
	v = _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([u, v])
	v.hp = 400
	v.max_hp = 400
	var spd := v.spd
	_attack(b, u, v.cell)
	_check("sandglass: a landed hit lowers SPD by 2", v.spd == spd - 2 and v.item_state.get(&"spd_down", 0) == 2)
	WV.on_turn_start(b, v)
	_check("sandglass: SPD comes back at its turn start", v.spd == spd)

	# Wide Chalice: +1 radius, and allies in the area are spared.
	u = _wearer(WV.WIDE, "ember_staff")
	ally = _bare(Unit.Side.PLAYER, Vector2i(4, 5))
	v = _bare(Unit.Side.ENEMY, Vector2i(6, 4))
	b = _arena([u, ally, v])
	var area := _magic(0, "1d6")
	area.area_radius = 1
	var hit := b.victims_at(u, area, Vector2i(4, 4))
	_check("wide: the ally in the area is spared", not hit.has(ally))
	_check("wide: +1 radius reaches 2 tiles", hit.has(v))

	# Drover's Crook: the hit pulls the target 1 tile in.
	u = _wearer(WV.DROVER, "spear")
	v = _bare(Unit.Side.ENEMY, Vector2i(1, 3))
	b = _arena([u, v])
	v.hp = 400
	v.max_hp = 400
	_attack(b, u, v.cell)
	_check("drover: a landed hit pulls the target 1 tile", v.cell == Vector2i(1, 2))

	# Watchman's Lantern: a skill aimed at an ally in the aura refills it first, once a round.
	u = _wearer(WV.LANTERN, "longsword")
	ally = _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	ally.max_physical_armor = 20
	ally.physical_armor = 0
	var e := _armed(Vector2i(6, 6))
	b = _arena([e, u, ally])
	WV.on_committed(b, e, _skill(), ally.cell)
	_check("lantern: a physical skill on an ally in the aura gives 4 Armor", ally.physical_armor == 4)
	WV.on_committed(b, e, _skill(), ally.cell)
	_check("lantern: once a round", ally.physical_armor == 4)

	# Hunting Horn: the first enemy hit is Hunted; allies' hits on it deal more.
	u = _wearer(WV.HORN, "hatchet")
	v = _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	ally = _bare(Unit.Side.PLAYER, Vector2i(3, 2))
	ally.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	b = _arena([u, v, ally])
	v.hp = 400
	v.max_hp = 400
	_attack(b, u, v.cell)
	_check("horn: the first enemy hit is Hunted", v.item_state.get(&"hunted_by") == u and v.item_state.get(&"hunted_hits", 0) == 1)
	_check("horn: an ally's hit gets +1 per hit already landed", WV.damage(b, ally, v, ally.weapon_for(null).ability, 10) == 11)

	# Spite Pennant: a bad status from an enemy skill gives the unit +2 on its next weapon attack.
	u = _wearer(WV.PENNANT, "longsword")
	ally = _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	ally.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	e = _armed(Vector2i(6, 6))
	b = _arena([e, u, ally])
	ally.add_status(&"exposed", 1)
	WV.on_status(b, e, ally, &"exposed")
	_check("pennant: the ally's next weapon attack deals +2", WV.damage(b, ally, e, ally.weapon_for(null).ability, 10) == 12)

	# Oathbond Cord: takes 25% of a hit on an ally next to it.
	u = _wearer(WV.OATH, "longsword")
	ally = _bare(Unit.Side.PLAYER, Vector2i(2, 1))
	e = _armed(Vector2i(3, 1))
	b = _arena([e, u, ally])
	_check("oath: covers an ally next to it for 25%", WV.guard(b, e, ally, e.weapon_for(null).ability) == [u, 0.25])

	# Courier's Satchel: a passed pip gives the ally +1 AP next turn.
	u = _wearer(WV.COURIER, "longsword")
	ally = _bare(Unit.Side.PLAYER, Vector2i(2, 2))
	b = _arena([u, ally])
	WV.on_pass(b, u, ally)
	_check("courier: the ally gets +1 AP at its next turn start", ally.item_state.get(&"rally_ap", 0) == 1)
	WV.on_turn_start(b, ally)
	_check("courier: light melee also gives +1 Move that turn", WV.move_bonus(ally) == 1)

func _test_caps() -> void:
	# docs/direction/power_budget.md rule 2, enforced in code.
	var u := _wearer(WV.FURY, "longsword")
	var v := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	var b := _arena([u, v, _bare(Unit.Side.ENEMY, Vector2i(3, 1))])
	var sword := u.weapon_for(null).ability
	u.item_state[&"fury"] = 4
	u.item_state[&"focus_target"] = v
	u.item_state[&"pennant"] = Weapons.Type.NONE
	u.item_state[&"concord"] = 6
	_check("caps: flat item damage stops at %d" % Tuning.BONUS_FLAT_MAX, WV.damage(b, u, v, sword, 20) <= 20 + Tuning.BONUS_FLAT_MAX)
	_check("caps: flat item damage never more than doubles a hit", WV.damage(b, u, v, sword, 3) == 6)
	var s := _wearer(WV.SPRING, "ember_staff")
	s.equipment.try_equip(load("res://data/items/longshot_prism.tres"), Equipment.Slot.MAIN_2)
	s.equipment.try_equip(load("res://data/items/spellsurge_crown.tres"), Equipment.Slot.MAIN_3)
	var far := _bare(Unit.Side.ENEMY, Vector2i(1, 7))
	b = _arena([s, far])
	s.item_state[&"wound"] = 0.3
	WV.tag_now = "cast"
	_check("caps: percent stops at +%d%%" % roundi(Tuning.BONUS_PERCENT_MAX * 100), WV.damage(b, s, far, _magic(2), 20) == 30)
	WV.tag_now = ""
	var t := _wearer(WV.STANDFAST, "hatchet")
	t.equipment.try_equip(load("res://data/items/lodestone_aegis.tres"), Equipment.Slot.MAIN_2)
	var e := _armed(Vector2i(2, 1))
	b = _arena([t, e])
	_check("caps: damage cut stops at %d%%" % roundi(Tuning.DAMAGE_CUT_MAX * 100), WV.incoming(b, e, t, _skill(), 20) == 12)
	var r := _wearer(WV.REAPER, "longsword")
	r.item_state[&"ap_given"] = 1.0
	var low := _bare(Unit.Side.ENEMY, Vector2i(2, 1))
	b = _arena([r, low, _bare(Unit.Side.ENEMY, Vector2i(8, 8))])
	low.hp = 1
	_attack(b, r, low.cell)
	var cost := r.ap_cost_of(r.weapon_for(null).ability)
	_check("caps: no AP refund once items gave 1 this turn", is_equal_approx(r.ap, 4.0 - cost))
	var m := _bare(Unit.Side.PLAYER, Vector2i(0, 0))
	m.mods = [14, 0, 0, 0, 0]
	_check("caps: a stat mod stops at %d" % Tuning.MOD_MAX, m.mod(0) == Tuning.MOD_MAX)
	m.item_state[&"rally_ap"] = 3
	m.ap = 0.0
	m.start_turn()
	_check("caps: Rally gives at most 1 AP", is_equal_approx(m.ap, minf(Tuning.AP_REGEN + 1.0, m.max_ap)))
