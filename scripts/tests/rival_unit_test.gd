extends SceneTree
## godot --headless -s res://scripts/tests/rival_unit_test.gd  (rival spec v2 13.2). Expect FAILS 0.
## Power monotonic in HP / gear, p_win(a, b) + p_win(b, a) = 1, the planner's known simple plan (hurt + campfire known -> travel + rest),
## deal acceptance moving with HP (a hurt Hoarder accepts, a full-HP Hunter refuses), EXP thresholds, recruit price and cap. Prints the
## power curve (the starting party against battle / elite / lord rooms by depth) used to tune rival_tuning.gd.
const Power = preload("res://scripts/rival/power.gd")
const Nego = preload("res://scripts/rival/negotiation.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Recruit = preload("res://scripts/progression/recruit_logic.gd")
const P = preload("res://data/run/progression_tuning.gd")
const Planner = preload("res://scripts/rival/goap/goap_planner.gd")
const GoapAction = preload("res://scripts/rival/goap/goap_action.gd")
const GoapGoal = preload("res://scripts/rival/goap/goap_goal.gd")
const ActorScript = preload("res://scripts/board/board_actor.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const BoardAI = preload("res://scripts/board/board_ai.gd")
const BuildLists = preload("res://data/rivals/build_lists.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _member(path: String) -> Object:
	var m := ActorScript.Member.new()
	m.unit_data = load(path)
	m.current_hp = int(m.unit_data.max_hp)
	m.equipment = Equipment.new()
	for it in m.unit_data.starting_equipment:
		m.equipment.try_equip(it)
	return m

func _pct(a: float, b: float) -> int:
	return roundi(100.0 * Power.p_win(a, b))

func _init() -> void:
	var party := [_member("res://data/units/fighter.tres"), _member("res://data/units/mage.tres"), _member("res://data/units/ranger.tres")]
	var full := Power.party_power(party)
	party[0].current_hp -= 10
	var hurt_power := Power.party_power(party)
	_check("power drops with HP (%.0f -> %.0f)" % [full, hurt_power], hurt_power < full)
	party[0].current_hp += 10
	var bare = _member("res://data/units/fighter.tres")
	var p0 := Power.party_power([bare])
	bare.equipment = Equipment.new()
	_check("power drops without gear (%.0f -> %.0f)" % [p0, Power.party_power([bare])], Power.party_power([bare]) <= p0)
	_check("p_win(a, b) + p_win(b, a) = 1", absf(Power.p_win(1000.0, 1600.0) + Power.p_win(1600.0, 1000.0) - 1.0) < 0.0001)
	var line := PackedStringArray()
	for d in [0, 2, 4, 6, 8]:
		line.append("d%d battle %d%% elite %d%% lord %d%%" % [d, _pct(full, Power.enemy_power(d, &"battle")), _pct(full, Power.enemy_power(d, &"elite")),
				_pct(full, Power.enemy_power(d, &"miniboss"))])
	print("  starting party %.0f: %s" % [full, " | ".join(line)])
	var duo := [_member("res://data/units/fighter.tres"), _member("res://data/units/orc.tres")]
	var dp := Power.party_power(duo)
	print("  rival duo (fighter + orc) %.0f: battle d0 %d%%, d3 %d%%, elite d3 %d%%, lord d5 %d%%" % [dp, _pct(dp, Power.enemy_power(0, &"battle")),
			_pct(dp, Power.enemy_power(3, &"battle")), _pct(dp, Power.enemy_power(3, &"elite")), _pct(dp, Power.enemy_power(5, &"miniboss"))])
	_check("a depth-0 battle room favours the starting party", Power.p_win(full, Power.enemy_power(0, &"battle")) > 0.7)
	# Planner: hurt, a campfire known -> travel_to + rest.
	var go := GoapAction.new()
	go.name = &"travel_to"
	go.target = 5
	go.cost = 2.0
	go.valid = func(s: Dictionary) -> bool: return int(s["at"]) != 5
	go.apply = func(s: Dictionary) -> Dictionary:
		var n := s.duplicate()
		n["at"] = 5
		return n
	var rest := GoapAction.new()
	rest.name = &"rest"
	rest.target = 5
	rest.cost = 0.5
	rest.valid = func(s: Dictionary) -> bool: return int(s["at"]) == 5 and int(s["hp"]) < 2
	rest.apply = func(s: Dictionary) -> Dictionary:
		var n := s.duplicate()
		n["hp"] = 2
		return n
	var goal := GoapGoal.new()
	goal.name = &"recover"
	goal.satisfied = func(s: Dictionary) -> bool: return int(s["hp"]) >= 2
	var start := {"at": 1, "hp": 0, "flask": 0, "gold": 0, "sigils": 0, "cleared": [], "bought": 0, "recruited": 0, "looted": 0, "opened": 0,
			"explored": 0, "beaten": 0}
	var res := Planner.plan(start, goal, [rest, go])
	var names: Array = (res["plan"] as Array).map(func(x) -> StringName: return x.name)
	_check("planner: hurt + campfire known -> travel_to, rest (%s)" % str(names), names == [&"travel_to", &"rest"])
	# Deals move with HP.
	var hunter = load("res://data/rivals/hunter.tres")
	var hoarder = load("res://data/rivals/hoarder.tres")
	var other := {"power": 900.0, "gold": 60, "sigils": 0, "keys": [], "hp_ratio": 1.0, "flask": 2, "campfire_near": true, "pers": null, "level": 1.0}
	var hurt := {"power": 300.0, "gold": 60, "sigils": 0, "keys": [], "hp_ratio": 0.25, "flask": 0, "campfire_near": false, "pers": hoarder, "level": 1.0}
	var strong := {"power": 2600.0, "gold": 60, "sigils": 0, "keys": [], "hp_ratio": 1.0, "flask": 2, "campfire_near": true, "pers": hunter, "level": 1.0}
	var truce := {"kind": Nego.TRUCE, "tip": false, "proposer": false}
	_check("hurt Hoarder accepts a truce", Nego.accepts(hurt, other, truce))
	_check("full-HP Hunter refuses a truce", not Nego.accepts(strong, other, truce))
	# EXP thresholds.
	var m = _member("res://data/units/ranger.tres")
	Progression.grant([m], P.LEVEL_EXP[1] - 1)
	_check("level 1 just under 20 EXP", m.level == 1)
	Progression.grant([m], 1)
	_check("level 2 at 20 EXP, +1 point, +%d HP" % P.LEVEL_HP, m.level == 2 and m.discipline_points == 1 and m.hp_bonus == P.LEVEL_HP)
	Progression.grant([m], P.LEVEL_EXP[2] - m.exp)
	_check("level 3 gives a stat point", m.level == 3 and m.stat_points == 1)
	_check("BATTLE EXP at depth 4 = %d" % Progression.exp_for(&"battle", 4), Progression.exp_for(&"battle", 4) == roundi(10 * 1.25))
	# Recruit price and cap.
	var node := RunMap.MapNode.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var offers := Recruit.offers_for(node, 4, rng)
	_check("%d offers, level 2 at depth 4, price %d" % [offers.size(), int(offers[0]["price"])], offers.size() == P.RECRUIT_OFFERS
			and int(offers[0]["level"]) == 2 and int(offers[0]["price"]) == P.RECRUIT_BASE_PRICE + 2 * P.RECRUIT_PRICE_PER_LEVEL)
	_check("no recruit at the party cap", not Recruit.can_recruit(offers[0], 999, P.PARTY_CAP))
	_check("offers persist", Recruit.offers_for(node, 4, rng) == offers)
	_test_rival_power()
	_test_rival_gear()
	_test_rival_buys()
	_test_rival_buy_fixes()
	print("FAILS: ", fails)
	quit(1 if fails > 0 else 0)

func _test_rival_power() -> void:
	var helm: Resource = load("res://data/items/iron_helm.tres")
	var plain = _member("res://data/units/fighter.tres")
	var base := Power.defense(plain)
	var packed = _member("res://data/units/fighter.tres")
	packed.equipment.try_equip(helm, Equipment.Slot.BACK_1)
	_check("a helm in the backpack adds no defense", Power.defense(packed) == base)
	var worn = _member("res://data/units/fighter.tres")
	worn.equipment.try_equip(helm, Equipment.Slot.MAIN_6)
	_check("a helm in Main adds its armor", Power.defense(worn) == base + float(helm.physical_armor) + float(helm.magic_barrier))
	var u = plain.unit_data
	_check("defense counts the class baseline", base == float(plain.current_hp + int(u.physical_armor) + int(u.magic_barrier) + 8 + 3 + _gear(plain)))

func _gear(m: Object) -> int:
	return int(m.equipment.total_defense(&"physical_armor") + m.equipment.total_defense(&"magic_barrier"))

func _test_rival_gear() -> void:
	var fighter = _member("res://data/units/fighter.tres")
	fighter.equipment.unequip(Equipment.Slot.PRIMARY)
	var short: Resource = load("res://data/items/shortsword.tres")
	var long: Resource = load("res://data/items/longsword.tres")
	fighter.equipment.try_equip(short, Equipment.Slot.PRIMARY)
	var gain := Power.gear_gain([fighter], long)
	var off = Power.auto_equip([fighter], long)
	_check("a longsword gains over a shortsword in Primary", gain > 0.0)
	_check("auto_equip wields it and returns the shortsword", off != null and off == [short] and fighter.equipment.get_item(Equipment.Slot.PRIMARY) == long)
	var tank = _member("res://data/units/fighter.tres")
	var ring: Resource = load("res://data/items/copper_ring.tres")
	for s in Equipment.MAIN_SLOTS:
		tank.equipment.unequip(s)
		tank.equipment.try_equip(ring.duplicate(), s)
	var plate: Resource = load("res://data/items/steel_plate.tres")
	_check("a full Main gains from a clearly better item", Power.gear_gain([tank], plate) > 0.0)
	var out = Power.auto_equip([tank], plate)
	_check("it replaces one Main item and returns it", out != null and out.size() == 1 and out[0].display_name == ring.display_name and Equipment.MAIN_SLOTS.any(func(s) -> bool: return tank.equipment.get_item(s) == plate))
	var mage = _member("res://data/units/mage.tres")
	_check("a class-forbidden weapon still gives 0", Power.gear_gain([mage], long) == 0.0 and Power.auto_equip([mage], long) == null)
	_check("a consumable is no gain", Power.gear_gain([fighter], load("res://data/items/health_potion.tres")) == 0.0)

func _test_rival_buys() -> void:
	var a := ActorScript.new()
	var fighter = _member("res://data/units/fighter.tres")
	a.party = [fighter]
	a.gold = 200
	var list: Array = BuildLists.FOR_CLASS[Classes.id_of(fighter)]
	# The first step the fighter doesn't already wear (its kit holds some list items), skipping weapons, which need to hit harder.
	var first: Resource = null
	for p: String in list:
		var step: Item = load(p)
		if first == null and not step.is_weapon() and not Equipment.ALL_SLOTS.any(func(s) -> bool: return fighter.equipment.get_item(s) != null and Item.same_base(fighter.equipment.get_item(s), step)):
			first = step
	var before := Power.party_power(a.party)
	var cost := ShopLogic.cost(first, fighter, Inventory.new())
	_check("the first step costs something", cost > 0)
	_check("a rival at a shop with 200 gold buys", BoardAI.buy_next(a))
	_check("it bought the first list step", Equipment.ALL_SLOTS.any(func(s) -> bool: return fighter.equipment.get_item(s) != null and Item.same_base(fighter.equipment.get_item(s), first)))
	_check("gold drops by its price", a.gold == 200 - cost)
	_check("Power rises", Power.party_power(a.party) > before)
	var broke := ActorScript.new()
	var poor = _member("res://data/units/fighter.tres")
	broke.party = [poor]
	broke.gold = 0
	var poor_before := Power.party_power(broke.party)
	_check("with 0 gold nothing is bought", not BoardAI.buy_next(broke) and broke.gold == 0 and Power.party_power(broke.party) == poor_before)
	var gear_before := 0
	for s in Equipment.ALL_SLOTS:
		gear_before += 1 if poor.equipment.get_item(s) != null else 0
	_check("with 0 gold the gear is unchanged", gear_before == Equipment.ALL_SLOTS.filter(func(s) -> bool: return poor.equipment.get_item(s) != null).size())
	_check("a reserve holds gold back", not BoardAI.buy_next(a, 99, a.gold))
	var steps := 0
	while BoardAI.buy_next(a) and steps < 20:
		steps += 1
	_check("a rival walks its list and stops when it can't pay", steps > 0 and steps < 20)
	_check("a bought step is not bought again", list.all(func(p: String) -> bool: return Equipment.ALL_SLOTS.filter(func(s) -> bool: return fighter.equipment.get_item(s) != null and Item.same_base(fighter.equipment.get_item(s), load(p))).size() <= 1))
	var rich := ActorScript.new()
	var lead = _member("res://data/units/fighter.tres")
	var second = _member("res://data/units/fighter.tres")
	rich.party = [lead, second]
	rich.gold = 5000
	while BoardAI.buy_next(rich, 99):
		pass
	var art := func(m) -> bool: return Equipment.ALL_SLOTS.any(func(s) -> bool: return m.equipment.get_item(s) != null and m.equipment.get_item(s).category == Item.Category.ARTIFACT)
	_check("the first member ends on its artifact", art.call(lead))
	_check("only the first member buys an artifact", not art.call(second))
	var shallow := ActorScript.new()
	var early = _member("res://data/units/fighter.tres")
	shallow.party = [early]
	shallow.gold = 5000
	while BoardAI.buy_next(shallow, 2):
		pass
	_check("no artifact before the shop sells one", not art.call(early))
	_check("every list step is a real item", BuildLists.FOR_CLASS.values().all(func(l: Array) -> bool: return l.all(func(p: String) -> bool: return ResourceLoader.exists(p))))
	_check("every list ends in an artifact", BuildLists.FOR_CLASS.values().all(func(l: Array) -> bool: return (load(l[-1]) as Item).category == Item.Category.ARTIFACT))
	_check("every class has a list", ClassTable.CLASSES.keys().all(func(k) -> bool: return BuildLists.FOR_CLASS.has(k)))

## Review fixes: a step that lands in the carried items still counts as had, and a bought weapon is wielded when it hits harder.
func _test_rival_buy_fixes() -> void:
	var a := ActorScript.new()
	var full = _member("res://data/units/fighter.tres")
	for s in Equipment.ALL_SLOTS:
		if full.equipment.get_item(s) == null:
			var filler := Item.new()
			filler.display_name = "Filler %d" % s
			filler.item_type = Item.ItemType.WEAPON if Equipment.is_weapon_slot(s) else Item.ItemType.MAIN
			full.equipment.force_place(filler, s)
	a.party = [full]
	a.gold = 500
	var steps := 0
	while BoardAI.buy_next(a) and steps < 30:
		steps += 1
	var copies := {}
	for it in a.items:
		copies[it.display_name] = int(copies.get(it.display_name, 0)) + 1
	_check("a full rival never buys a step twice into its carried items", copies.values().all(func(n: int) -> bool: return n <= 1))

	for pair: Array in [["res://data/units/ranger.tres", "res://data/items/longbow.tres"], ["res://data/units/mage.tres", "res://data/items/swift_staff.tres"]]:
		var r := ActorScript.new()
		var wielder = _member(pair[0])
		r.party = [wielder]
		r.gold = 500
		var weapon: Resource = load(pair[1])
		var before := Power.offense(wielder)
		var probe = _member(pair[0])
		probe.equipment.unequip(Equipment.Slot.PRIMARY)
		probe.equipment.try_equip(weapon, Equipment.Slot.PRIMARY)
		var with_new := Power.offense(probe)
		var guard := 0
		while guard < 10 and BoardAI.buy_next(r) and not Equipment.ALL_SLOTS.any(func(s) -> bool: return wielder.equipment.get_item(s) != null and Item.same_base(wielder.equipment.get_item(s), weapon)):
			guard += 1
		var wielded = wielder.equipment.get_item(Equipment.Slot.PRIMARY)
		var owned := Equipment.ALL_SLOTS.any(func(s) -> bool: return wielder.equipment.get_item(s) != null and Item.same_base(wielder.equipment.get_item(s), weapon))
		_check("%s: a rival buys a weapon only to wield it, and only when it hits harder (%.2f vs %.2f)" % [weapon.display_name, with_new, before], owned == (with_new > before) and (not owned or Item.same_base(wielded, weapon)))
		_check("%s: a rival never wields a weaker weapon after buying" % weapon.display_name, Power.offense(wielder) >= before)
