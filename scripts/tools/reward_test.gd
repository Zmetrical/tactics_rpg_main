extends SceneTree
## godot --headless --path . -s res://scripts/tools/reward_test.gd  (roadmap Phase 6). Expect FAILS 0.
## Gear stats, the item pool, the 1-of-3 offer. Never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const BoardActor = preload("res://scripts/run/board/board_actor.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Loot = preload("res://scripts/run/loot.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const Weapons = preload("res://scripts/battle/weapons.gd")
const Classes = preload("res://scripts/run/progression/classes.gd")
const PartyUnit = preload("res://scripts/run/progression/party_unit.gd")
const Checks = preload("res://scripts/run/board/checks.gd")
const Progression = preload("res://scripts/run/progression/progression.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const Unit = preload("res://scripts/battle/unit.gd")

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
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _gear(fields: Dictionary, type: int = Item.ItemType.RING) -> Item:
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
	m.equipment.mods.assign([5, 5, 5, 5, 5])
	Classes.apply_limits(m.equipment, Classes.id_of(m))
	return m

func _test_stats() -> void:
	var u := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var base := {"move": u.move_range, "jump": u.jump, "spd": u.spd, "ac": u.ac, "hp": u.max_hp, "slots": u.skill_slots, "pr": u.physical_resistance, "mr": u.magic_resistance}
	var ring := _gear({"move_bonus": 1, "jump_bonus": 1, "spd_bonus": 3, "ac_bonus": 2, "hp_bonus": 4, "memory_bonus": 1, "physical_resist": 0.1, "magic_resist": 0.15, "ap_regen_bonus": 0.25, "damage_flat": 2})
	u.equipment.try_equip(ring)
	_check("move_bonus", u.move_range == base["move"] + 1)
	_check("jump_bonus", u.jump == base["jump"] + 1)
	_check("spd_bonus", u.spd == base["spd"] + 3)
	_check("ac_bonus", u.ac == base["ac"] + 2)
	_check("hp_bonus", u.max_hp == base["hp"] + 4)
	_check("memory_bonus", u.skill_slots == base["slots"] + 1)
	_check("physical_resist", is_equal_approx(u.physical_resistance, base["pr"] + 0.1))
	_check("magic_resist", is_equal_approx(u.magic_resistance, base["mr"] + 0.15))
	var ap := u.ap
	u.start_turn()
	_check("ap_regen_bonus", is_equal_approx(u.ap, minf(ap + 2.25, u.max_ap)))
	var slot := u.equipment.pick_ring_slot()
	for s: int in [Equipment.Slot.RING_1, Equipment.Slot.RING_2]:
		if u.equipment.get_item(s) == ring:
			slot = s
	_check("damage_flat", Rules.scaling_bonus(u, u.equipment.get_item(Equipment.Slot.MAIN_HAND).ability) >= 2)
	for i in 3:
		u.equipment.unequip(slot)
		u.equipment.try_equip(ring, slot)
	u.equipment.unequip(slot)
	_check("swapping_gear_changes_nothing_permanent", u.move_range == base["move"] and u.jump == base["jump"] and u.spd == base["spd"] and u.ac == base["ac"] and u.max_hp == base["hp"] and u.skill_slots == base["slots"] and is_equal_approx(u.physical_resistance, base["pr"]))
	var low := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	low.hp = 3
	low.equipment.try_equip(_gear({"hp_bonus": -100}))
	_check("hp_penalty_never_kills", low.hp >= 1 and low.max_hp >= 1)
	var penalised_slot := Equipment.Slot.RING_1
	low.equipment.unequip(penalised_slot)
	_check("hp returns when removed", low.max_hp == int(low.data.max_hp))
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
	_check("about_40_items", plain >= 38 and plain <= 46)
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
	_check("take_adds_to_the_bag", Loot.take(_item("copper_ring"), empty) and empty.placements().size() == 1)

func _test_gaps() -> void:
	var armored := _member("fighter")
	armored.equipment.try_equip(_item("iron_cuirass"))
	var built := PartyUnit.build(armored, Vector2i.ZERO)
	_check("party_units_start_fights_with_full_armor", built.max_physical_armor > 0 and built.physical_armor == built.max_physical_armor)
	var mage_unit := Unit.new(load("res://data/units/mage.tres"), Unit.Side.PLAYER, Vector2i.ZERO)
	_check("negative_stat_can_still_equip: the Mage holds its staff", mage_unit.equipment.get_item(Equipment.Slot.MAIN_HAND) != null)
	var checker := Equipment.new()
	checker.mods.assign([-1, 0, 0, 0, 0])
	_check("negative_stat_can_still_equip: no requirement, no refusal", checker.requirement_error(_item("copper_ring")) == "")
	_check("negative_stat_still_fails_a_real_requirement", checker.requirement_error(_item("spear")) != "")
	var m := _member("fighter")
	var full: int = m.unit_data.max_hp
	m.equipment.try_equip(_item("glass_charm"))
	_check("member_max_hp_counts_gear: progression", Progression.max_hp(m) == full - 6)
	_check("member_max_hp_counts_gear: member", m.max_hp() == full - 6)
	_check("member_max_hp_counts_gear: checks", Checks.max_hp(m) == full - 6)
	m.equipment.unequip(Equipment.Slot.AMULET)
	_check("member_max_hp_returns", Progression.max_hp(m) == full)
	var weak := _member("mage")
	_check("usable_by_reads_stats: mage can't lift a greataxe class-wise", not Loot.usable_by(_item("greataxe"), [weak]))
	var scout := _member("ranger")
	var needs := _item("shortbow").duplicate() as Item
	needs.req_dex = 9
	_check("usable_by_reads_stats: needs more DEX", not Loot.usable_by(needs, [scout]))
	scout.stat_bonus[&"dex"] = 9
	_check("usable_by_reads_stats: counts level-up stats", Loot.usable_by(needs, [scout]))
