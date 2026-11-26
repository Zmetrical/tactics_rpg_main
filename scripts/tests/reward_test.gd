extends SceneTree
## godot --headless --path . -s res://scripts/tests/reward_test.gd  (roadmap Phase 6). Expect FAILS 0.
## Gear stats, the item pool, the 1-of-3 offer. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Loot = preload("res://scripts/run/loot.gd")
const RunMap = preload("res://scripts/world/run_map.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const PartyUnit = preload("res://scripts/progression/party_unit.gd")
const Checks = preload("res://scripts/board/checks.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const P = preload("res://data/run/progression_tuning.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_stats()
	_test_pool()
	_test_offer()
	_test_gaps()
	_test_tiers()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _gear(fields: Dictionary, type: int = Item.ItemType.MAIN) -> Item:
	var it := Item.new()
	it.display_name = "Test"
	it.item_type = type
	for k: String in fields:
		it.set(k, fields[k])
	return it

func _member(file: String) -> Object:
	var m := BoardActor.Member.new()
	m.unit_data = load("res://data/units/%s.tres" % file)
	m.current_hp = m.unit_data.max_hp
	m.equipment = Equipment.new()
	Classes.apply_limits(m.equipment, Classes.id_of(m))
	return m

func _test_stats() -> void:
	var u := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var base := {"move": u.move_range, "jump": u.jump, "spd": u.spd, "ac": u.ac, "hp": u.max_hp, "slots": u.skill_slots, "pa": u.physical_armor, "mb": u.magic_barrier}
	var ring := _gear({"move_bonus": 1, "jump_bonus": 1, "spd_bonus": 3, "ac_bonus": 2, "hp_bonus": 4, "memory_bonus": 1, "physical_armor": 4, "magic_barrier": 6, "ap_max_bonus": 1.0, "damage_flat": 2})
	u.equipment.try_equip(ring)
	_check("move_bonus", u.move_range == base["move"] + 1)
	_check("jump_bonus", u.jump == base["jump"] + 1)
	_check("spd_bonus", u.spd == base["spd"] + 3)
	_check("ac_bonus", u.ac == base["ac"] + 2)
	_check("hp_bonus", u.max_hp == base["hp"] + 4)
	_check("memory_bonus", u.skill_slots == base["slots"] + 1)
	_check("physical_armor", u.physical_armor == base["pa"] + 4)
	_check("magic_barrier", u.magic_barrier == base["mb"] + 6)
	var ap := u.ap
	u.start_turn()
	_check("ap_max_bonus", is_equal_approx(u.max_ap, 6.0))
	var slot := _slot_of(u.equipment, ring)
	_check("damage_flat", Rules.scaling_bonus(u, u.equipment.get_item(Equipment.Slot.PRIMARY).ability) >= 2)
	for i in 3:
		u.equipment.unequip(slot)
		u.equipment.try_equip(ring, slot)
	u.equipment.unequip(slot)
	_check("swapping_gear_changes_nothing_permanent", u.move_range == base["move"] and u.jump == base["jump"] and u.spd == base["spd"] and u.ac == base["ac"] and u.max_hp == base["hp"] and u.skill_slots == base["slots"] and u.physical_armor == base["pa"])
	var low := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	low.hp = 3
	var kit_max := low.max_hp   # its kit may carry HP
	var low_item := _gear({"hp_bonus": -100})
	low.equipment.try_equip(low_item)
	_check("hp_penalty_never_kills", low.hp >= 1 and low.max_hp >= 1)
	var penalised_slot := _slot_of(low.equipment, low_item)
	low.equipment.unequip(penalised_slot)
	_check("hp returns when removed", low.max_hp == kit_max)
	var fast := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var a := Ability.new()
	a.charge_speed = 10
	_check("charge without gear is unchanged", fast.charge_ticks_for(a) == 10)
	fast.equipment.try_equip(_gear({"charge_bonus": 0.25}))
	_check("charge_bonus", fast.charge_ticks_for(a) == 8)
	var slow := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	slow.equipment.try_equip(_gear({"spd_bonus": -100, "move_bonus": -100}))
	_check("penalties keep spd and move positive", slow.spd >= 1 and slow.move_range >= 1)
	var m := _member("fighter")
	m.level = 4
	Classes.promote(m, &"knight")
	m.equipment.try_equip(_gear({"move_bonus": 1}))
	_check("gear_move_stacks_on_class_move", PartyUnit.build(m, Vector2i.ZERO).move_range == 4)
	var c := _gear({"cursed": true, "ac_bonus": -2, "damage_flat": 4})
	_check("cursed_is_labelled_in_the_summary", c.stat_summary().contains("Cursed") and c.stat_summary().contains("-2 AC") and c.stat_summary().contains("+4 damage"))
	_check("plain gear has no summary", Item.new().stat_summary() == "")

func _slot_of(eq: Equipment, item: Item) -> int:
	for s: int in Equipment.ALL_SLOTS:
		if eq.get_item(s) == item:
			return s
	return Equipment.Slot.NONE

func _all_items() -> Array[Item]:
	var out: Array[Item] = []
	for f in DirAccess.get_files_at("res://data/items"):
		var it := load("res://data/items/" + f.trim_suffix(".remap")) as Item
		if it != null and it.item_type != Item.ItemType.CONSUMABLE:
			out.append(it)
	return out

func _test_pool() -> void:
	var items := _all_items()
	var cursed := items.filter(func(i: Item) -> bool: return i.cursed)
	var plain := items.size() - cursed.size()
	print("note  %d items, %d cursed" % [plain, cursed.size()])
	_check("the catalog and the retired items are all here", plain >= 120)   # 130 when the catalog was generated: its items, the weapon lines and the retired items
	_check("six cursed items", cursed.size() == 6)
	var families := {}
	for it in items:
		if it.is_weapon() and it.weapon_type != Weapons.Type.NONE:
			families[it.weapon_type] = int(families.get(it.weapon_type, 0)) + 1
	for t in range(Weapons.Type.SWORD, Weapons.Type.STAFF + 1):
		_check("every_family_has_variants: %s" % Weapons.type_name(t), int(families.get(t, 0)) >= 2)
	var word := RegEx.create_from_string("(?i)\\b(when|if|instead)\\b")
	for it in items:
		_check("no_item_uses_rule_text: %s" % it.display_name, word.search(it.description) == null)
		if it.cursed:
			_check("every_cursed_item_has_upside_and_cost: %s" % it.display_name, (it.stat_summary() + it.defense_summary()).contains("+") and it.stat_summary().contains("-"))
	for f: String in ["bastard_sword", "rapier", "halberd", "javelin_spear", "war_hammer", "cudgel", "hatchet", "stiletto", "longbow", "hunting_bow", "arbalest", "hand_crossbow"]:
		var a: Ability = _item(f).ability
		var parts := a.damage_dice.split("d")
		var e: float = (parts[0].to_int() * (parts[1].to_int() + 1) / 2.0 + a.damage_bonus + floori(3 * Tuning.grade_multiplier(a.scaling_grade))) * a.accuracy / 100.0
		_check("wide_band_holds: %s %.1f" % [f, e], e >= 5.0 and e <= 7.5)
	_check("swift staff charges faster", _item("swift_staff").charge_bonus > 0.0)

func _item(file: String) -> Item:
	return load("res://data/items/%s.tres" % file)

func _node(type: int = RunMap.NodeType.BATTLE) -> RunMap.MapNode:
	var n := RunMap.MapNode.new()
	n.type = type
	return n

func _test_offer() -> void:
	var party: Array = [_member("fighter"), _member("ranger"), _member("mage")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var cursed := 0
	var total := 0
	var all_three := true
	var two_usable := true
	var distinct := true
	for i in 200:
		var offer: Array[Item] = Loot.offer(rng, _node(), party)
		all_three = all_three and offer.size() == 3
		var names := {}
		var usable := 0
		for it in offer:
			names[it.display_name] = true
			total += 1
			cursed += 1 if it.cursed else 0
			usable += 1 if Loot.usable_by(it, party) else 0
		distinct = distinct and names.size() == 3
		two_usable = two_usable and usable >= Loot.USABLE_MIN
	_check("offer_has_three_items", all_three)
	_check("offer_has_three_different_items", distinct)
	_check("at_least_two_usable", two_usable)
	print("note  %d of %d cards cursed" % [cursed, total])
	_check("about_one_in_six_cursed", cursed >= total * 0.12 and cursed <= total * 0.22)
	var lone: Array = [_member("mage")]
	var fills := true
	for i in 100:
		var offer := Loot.offer(rng, _node(), lone)
		fills = fills and offer.size() == 3 and offer.filter(func(it: Item) -> bool: return Loot.usable_by(it, lone)).size() >= Loot.USABLE_MIN
	_check("offer_always_fills", fills)
	_check("offer with no one left still fills", Loot.offer(rng, _node(), []).size() == 3)
	var r1 := RandomNumberGenerator.new()
	var r2 := RandomNumberGenerator.new()
	r1.seed = 5
	r2.seed = 5
	var a := Loot.offer(r1, _node(), party)
	var b := Loot.offer(r2, _node(), party)
	_check("offer_uses_the_passed_rng", a.map(func(i: Item) -> String: return i.display_name) == b.map(func(i: Item) -> String: return i.display_name))
	var no_cursed := true
	for i in 200:
		no_cursed = no_cursed and not Loot.roll_item(rng, 3).cursed
	_check("shops_stock_no_cursed", no_cursed)
	var dead := _member("fighter")
	dead.current_hp = 0
	_check("usable_by reads the living only", not Loot.usable_by(_item("quarterstaff"), [dead]))
	_check("rings suit everyone", Loot.usable_by(_item("copper_ring"), [_member("mage")]))
	_check("skip_gold is positive and below the fight's gold", Loot.skip_gold(_node()) > 0 and Loot.skip_gold(_node()) <= 15)
	var bag := Inventory.new()
	var filled := 0
	while bag.add(_item("greataxe").duplicate()) != null:
		filled += 1
	var big := _item("greataxe").duplicate()
	_check("full_bag_keeps_the_offer", not Loot.take(big, bag))
	var empty := Inventory.new()
	_check("take_adds_to_the_bag", Loot.take(_item("copper_ring"), empty) and empty.items().size() == 1)

func _test_gaps() -> void:
	var armored := _member("fighter")
	armored.equipment.try_equip(_item("iron_cuirass"))
	var built := PartyUnit.build(armored, Vector2i.ZERO)
	_check("party_units_wear_their_armor", built.physical_armor >= 8)
	var mage_unit := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	_check("negative_stat_can_still_equip: the Mage holds its staff", mage_unit.equipment.get_item(Equipment.Slot.PRIMARY) != null)
	var m := _member("fighter")
	var full: int = m.unit_data.max_hp
	var charm := _item("glass_charm")
	m.equipment.try_equip(charm)
	_check("member_max_hp_counts_gear: progression", Progression.max_hp(m) == full - 6)
	_check("member_max_hp_counts_gear: member", m.max_hp() == full - 6)
	_check("member_max_hp_counts_gear: checks", Checks.max_hp(m) == full - 6)
	m.equipment.unequip(_slot_of(m.equipment, charm))
	_check("member_max_hp_returns", Progression.max_hp(m) == full)
	var weak := _member("mage")
	_check("usable_by is a class check: mage can't lift a greataxe", not Loot.usable_by(_item("greataxe"), [weak]))

## Cards by depth (docs/inventory/itemization.md "How items are gained"): upgraded share among the plain cards, cursed among all.
func _tier_share(depth: int, offers: int) -> Dictionary:
	var party: Array = [_member("fighter"), _member("ranger"), _member("mage")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + depth
	var node := _node()
	node.layer = depth
	var out := {"cards": 0, "cursed": 0, "upgraded": 0, "artifact": 0, "two_usable": true, "copies": true}
	for i in offers:
		var offer: Array[Item] = Loot.offer(rng, node, party)
		var usable := 0
		for it in offer:
			out.cards += 1
			out.cursed += 1 if it.cursed else 0
			out.upgraded += 1 if not it.recipe.is_empty() and not it.cursed else 0
			out.artifact += 1 if it.category == Item.Category.ARTIFACT else 0
			out.copies = out.copies and it.resource_path == "" and it.base_path() != ""
			usable += 1 if Loot.usable_by(it, party) else 0
		out.two_usable = out.two_usable and usable >= Loot.USABLE_MIN
	return out

func _test_tiers() -> void:
	_check("upgraded chance starts at 15%", is_equal_approx(Loot.upgraded_chance(0), 0.15))
	_check("upgraded chance reaches 40% at the boss", is_equal_approx(Loot.upgraded_chance(RunTuning.BOSS_LAYER), 0.40))
	_check("upgraded chance stops at 40%", is_equal_approx(Loot.upgraded_chance(RunTuning.BOSS_LAYER + 5), 0.40))
	var start := _tier_share(0, 2000)
	var plain_start := float(start.cards - start.cursed)
	var up_start: float = start.upgraded / plain_start
	print("note  depth 0: %.1f%% upgraded, %.1f%% cursed" % [up_start * 100.0, start.cursed * 100.0 / start.cards])
	_check("depth 0: upgraded is 15%% within 3 (%.1f)" % (up_start * 100.0), absf(up_start - 0.15) <= 0.03)
	_check("cursed is 1 in 6 within 3", absf(float(start.cursed) / start.cards - 1.0 / 6.0) <= 0.03)
	var deep := _tier_share(RunTuning.BOSS_LAYER, 2000)
	var up_deep: float = deep.upgraded / float(deep.cards - deep.cursed)
	_check("boss depth: upgraded is 40%% within 3 (%.1f)" % (up_deep * 100.0), absf(up_deep - 0.40) <= 0.03)
	_check("no artifact is ever a card", start.artifact == 0 and deep.artifact == 0)
	_check("at least 2 usable cards", start.two_usable and deep.two_usable)
	_check("cards are copies that know their file", start.copies and deep.copies)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var rolled_up := 0
	var rolled_bonus := 0
	var bad := false
	for i in 2000:
		var a := Loot.roll_item(rng, 0)
		var b := Loot.roll_item(rng, 0, 1)
		rolled_up += 1 if not a.recipe.is_empty() else 0
		rolled_bonus += 1 if not b.recipe.is_empty() else 0
		bad = bad or a.cursed or b.cursed or a.category == Item.Category.ARTIFACT or b.category == Item.Category.ARTIFACT
	_check("an event roll uses the same pool", absf(rolled_up / 2000.0 - 0.15) <= 0.03 and not bad)
	_check("an event bonus adds 0.2 upgraded", absf(rolled_bonus / 2000.0 - 0.35) <= 0.03)
	_check("gold: start 80", RunTuning.START_GOLD == 80)
	_check("gold: battles 50 to 75, +12 a layer", RunTuning.BATTLE_GOLD_MIN == 50 and RunTuning.BATTLE_GOLD_MAX == 75 and RunTuning.GOLD_PER_LAYER == 12)
	var gold_node := _node()
	gold_node.layer = 2
	var g := Loot.gold_for(gold_node, rng)
	_check("a layer 2 battle pays 74 to 99", g >= 74 and g <= 99)
	# Road encounters (docs/decisions/exploration/2026-11-17-road-encounters.md): folding leaves 1.25 times fewer road fight
	# chances (scripts/tests/road_fold_pay.gd), so a road fight pays 1.25 times as much and the run total holds.
	_check("a road fight pays EXP_BY_SOURCE ambush 8", int(P.EXP_BY_SOURCE[&"ambush"]) == 8)
	_check("a road fight's gold is multiplied by 1.25", is_equal_approx(RunTuning.ROAD_GOLD_MULT, 1.25))
	var r1 := RandomNumberGenerator.new()
	r1.seed = 7
	var r2 := RandomNumberGenerator.new()
	r2.seed = 7
	var room_gold := Loot.gold_for(gold_node, r1)
	_check("a road fight pays its gold times ROAD_GOLD_MULT", Loot.gold_for(gold_node, r2, true) == roundi(room_gold * RunTuning.ROAD_GOLD_MULT))
	_check("a room fight's pay is unchanged", int(P.EXP_BY_SOURCE[&"battle"]) == 10 and Loot.gold_for(gold_node, r1) >= 74)

	# A full stash and full slots: the card stays open and the item is kept.
	var keeper := Holder.new()
	for slot in Equipment.ALL_SLOTS:
		keeper.equipment.try_equip(_gear({"physical_armor": 1}, Item.ItemType.WEAPON if Equipment.is_weapon_slot(slot) else Item.ItemType.MAIN), slot)
	var stash := Inventory.new()
	while not stash.is_full():
		stash.add(_gear({"hp_bonus": 1}))
	var card := _item("copper_ring").instance()
	_check("a full stash and slots refuse the card", not Loot.take(card, stash, [keeper]))
	_check("the refused card is kept, not placed", not stash.items().has(card) and Equipment.ALL_SLOTS.all(func(s: int) -> bool: return keeper.equipment.get_item(s) != card))
	var roomy := Holder.new()
	_check("a gain goes to a unit's first free slot first", Loot.take(card, stash, [roomy]) and roomy.equipment.get_item(Equipment.Slot.MAIN_1) == card)
	var dead := Holder.new()
	dead.current_hp = 0
	var ring := _item("jade_ring").instance()
	_check("a gain skips a fallen member", not Loot.take(ring, stash, [dead]) and dead.equipment.get_item(Equipment.Slot.MAIN_1) == null)

class Holder extends RefCounted:
	var equipment = preload("res://scripts/inventory/equipment.gd").new()
	var current_hp := 10
