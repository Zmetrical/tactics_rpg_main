extends SceneTree
## godot --headless --path . -s res://scripts/tests/itemization_test.gd  Expect FAILS 0.
## Item model and equipment slots (docs/inventory/itemization.md). Pure logic, never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Battle = preload("res://scripts/battle/battle.gd")
const Classes = preload("res://scripts/progression/classes.gd")
const ClassTable = preload("res://data/run/class_table.gd")
const Grid = preload("res://scripts/battle/grid.gd")
const Tuning = preload("res://scripts/battle/combat_tuning.gd")
const BoardActor = preload("res://scripts/board/board_actor.gd")
const BoardState = preload("res://scripts/board/board_state.gd")
const Crystals = preload("res://scripts/progression/crystals.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Loot = preload("res://scripts/run/loot.gd")
const Rules = preload("res://scripts/battle/rules.gd")
const ShopLogic = preload("res://scripts/run/shop_logic.gd")
const Unit = preload("res://scripts/battle/unit.gd")
const UnitData = preload("res://scripts/battle/unit_data.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_item_model()
	_test_slots()
	_test_battle_slots()
	_test_stash()
	_test_no_rolls()
	print("FAILS %d" % fails)
	quit(1 if fails > 0 else 0)

func _all_items() -> Array:
	var out: Array = []
	for f in DirAccess.get_files_at("res://data/items"):
		if f.ends_with(".tres"):
			out.append(load("res://data/items/" + f))
	return out

func _potion(n: int) -> Item:
	var p: Item = load("res://data/items/health_potion.tres").duplicate()
	p.count = n
	return p

func _stat_item(stat: int, amount: int) -> Item:
	var it := Item.new()
	it.item_type = Item.ItemType.MAIN
	it.display_name = "Stat item"
	match stat:
		Ability.Stat.STR: it.str_bonus = amount
		Ability.Stat.DEX: it.dex_bonus = amount
		Ability.Stat.CON: it.con_bonus = amount
		Ability.Stat.INT: it.int_bonus = amount
		Ability.Stat.WIS: it.wis_bonus = amount
	return it

func _test_item_model() -> void:
	var shield: Item = load("res://data/items/tower_shield.tres")
	_check("shield is a main item", shield.item_type == Item.ItemType.MAIN)
	_check("shield keeps its kind", shield.off_hand_kind == &"shield")
	_check("armor is a main item", (load("res://data/items/iron_helm.tres") as Item).item_type == Item.ItemType.MAIN)
	_check("a greataxe is still a weapon", (load("res://data/items/greataxe.tres") as Item).is_weapon())
	_check("consumables stack to 3", (load("res://data/items/health_potion.tres") as Item).stack_limit() == 3)
	_check("gear doesn't stack", shield.stack_limit() == 1)
	var built := Item.new(); built.combine_gold = 18
	var part := Item.new(); part.price = 30
	built.recipe = [part, part]
	_check("recipe price adds up", built.total_price() == 78)
	_check("every item has a price", _all_items().all(func(i: Item) -> bool: return i.total_price() > 0 or i.item_type == Item.ItemType.KEY))

func _test_slots() -> void:
	var eq := Equipment.new()
	var axe: Item = load("res://data/items/greataxe.tres")
	var shield: Item = load("res://data/items/tower_shield.tres")
	_check("two-hander goes to primary", eq.try_equip(axe).slot == Equipment.Slot.PRIMARY)
	_check("shield goes to main with a two-hander", eq.try_equip(shield).slot == Equipment.Slot.MAIN_1)
	_check("a weapon can't take a main slot", not eq.can_equip(axe, Equipment.Slot.MAIN_2))
	_check("shield counts in main", eq.total_defense(&"physical_armor") == shield.physical_armor)
	eq.move(Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1)
	_check("backpack counts for nothing", eq.total_defense(&"physical_armor") == 0.0)
	var sword: Item = load("res://data/items/longsword.tres")
	eq.try_equip(sword, Equipment.Slot.SECONDARY)
	_check("secondary grants no attack", eq.granted_abilities() == [axe.ability])
	eq.swap_weapons()
	_check("swap makes it active", eq.get_item(Equipment.Slot.PRIMARY) == sword)
	var a := _potion(2); var b := _potion(2)
	eq.try_equip(a, Equipment.Slot.MAIN_2)
	var r := eq.try_equip(b, Equipment.Slot.MAIN_2)
	_check("stacks merge to 3", a.count == 3 and r.displaced.size() == 1 and r.displaced[0].count == 1)
	var cap := Equipment.new()
	for i in 4:
		cap.try_equip(_stat_item(Ability.Stat.STR, 1))
	_check("item stats cap at 3", cap.total_stat_bonus(Ability.Stat.STR) == 3)

## A class unit with no run and no save: wearing only the longsword in Primary.
func _test_unit(class_id: StringName) -> Unit:
	var u := Unit.new(load("res://data/units/%s.tres" % class_id), Unit.Side.PLAYER, Vector2i.ZERO)
	for slot in Equipment.ALL_SLOTS:
		u.equipment.unequip(slot)
	Classes.apply_to_unit(u, class_id)
	u.equipment.try_equip(load("res://data/items/longsword.tres"), Equipment.Slot.PRIMARY)
	u.refill_defense()
	return u

func _mod_with(u: Unit, item: Item, stat: int) -> int:
	u.equipment.try_equip(item, Equipment.Slot.MAIN_2)
	return u.mods[stat]

func _test_battle_slots() -> void:
	var u := _test_unit(&"fighter")
	var sword: Item = u.equipment.get_item(Equipment.Slot.PRIMARY)
	var g := Grid.new()
	for x in 4:
		for y in 4:
			g.set_tile(Vector2i(x, y), 0)
	var battle := Battle.new(g, [u], RandomNumberGenerator.new())
	battle.current = u
	battle.state = Battle.State.WAIT_INPUT
	var active := Ability.new()
	active.cooldown_turns = 2
	var plates_8 := Item.new()
	plates_8.item_type = Item.ItemType.MAIN
	plates_8.display_name = "Plates"
	plates_8.physical_armor = 8
	plates_8.ability = active
	var str_item := _stat_item(Ability.Stat.STR, 1)
	var base_str := u.mods[Ability.Stat.STR]
	_check("Mail baseline", u.max_physical_armor == 8 and u.max_magic_barrier == 3)
	u.ap = 0.0
	_check("no AP, no swap", not battle.swap_weapons(u))
	_check("refused swap changes nothing", u.equipment.get_item(Equipment.Slot.PRIMARY) == sword)
	u.ap = 4.0
	_check("swap costs 1 AP", battle.swap_weapons(u) and is_equal_approx(u.ap, 3.0))
	_check("empty primary after swap is allowed", u.equipment.get_item(Equipment.Slot.PRIMARY) == null)
	u.equipment.try_equip(plates_8, Equipment.Slot.MAIN_1)
	u.physical_armor = u.max_physical_armor
	_check("plates raise the ceiling", u.max_physical_armor == 16)
	_check("moving out costs 1 AP", battle.move_item(u, Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1) and is_equal_approx(u.ap, 2.0))
	_check("ceiling drops and clamps", u.physical_armor == 8)
	battle.move_item(u, Equipment.Slot.BACK_1, Equipment.Slot.MAIN_1)
	_check("moving back never refills", u.physical_armor == 8 and u.max_physical_armor == 16)
	_check("stat item feeds mods", _mod_with(u, str_item, Ability.Stat.STR) == base_str + 1)
	var twin := _test_unit(&"fighter")
	twin.spend(active)
	var ticks_spent := 0
	while twin.on_cooldown(active):
		twin.start_turn()
		ticks_spent += 1
	var ticks_moved := 0
	while u.on_cooldown(active):
		u.start_turn()
		ticks_moved += 1
	_check("moved active waits as long as a spent one", ticks_moved == ticks_spent and ticks_spent == active.cooldown_turns + 1)
	u.equipment.try_equip(plates_8, Equipment.Slot.MAIN_1)
	u.ap = 0.5
	_check("no AP, no item move", not battle.move_item(u, Equipment.Slot.MAIN_1, Equipment.Slot.BACK_1) and u.equipment.get_item(Equipment.Slot.MAIN_1) == plates_8)
	var ac0 := u.ac
	var ac_item := Item.new()
	ac_item.item_type = Item.ItemType.MAIN
	ac_item.ac_bonus = 1
	u.equipment.try_equip(ac_item, Equipment.Slot.MAIN_3)
	_check("AC item adds AC", u.ac == ac0 + 1)
	var regen := Item.new()
	regen.item_type = Item.ItemType.MAIN
	regen.hp_regen = 3
	regen.armor_regen = 2
	regen.barrier_regen = 1
	u.equipment.try_equip(regen, Equipment.Slot.MAIN_4)
	u.hp = 10
	u.physical_armor = 5
	u.magic_barrier = 0
	u.start_turn()
	_check("regen at turn start", u.hp == 13 and u.physical_armor == 7 and u.magic_barrier == 1)
	u.physical_armor = u.max_physical_armor - 1
	u.start_turn()
	_check("regen stops at the maximum", u.physical_armor == u.max_physical_armor)
	var enemy := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i.ZERO)
	var goblin_data: UnitData = load("res://data/units/goblin.tres")
	for slot in Equipment.ALL_SLOTS:
		enemy.equipment.unequip(slot)
	_check("no class, no baseline", enemy.max_physical_armor == goblin_data.physical_armor and enemy.max_magic_barrier == goblin_data.magic_barrier)
	var foe := Unit.new(load("res://data/units/goblin.tres"), Unit.Side.ENEMY, Vector2i(1, 0))
	var probe := Ability.new()
	probe.accuracy = 50
	var before := Rules.hit_chance(u, foe, probe)
	var sights := Item.new()
	sights.item_type = Item.ItemType.MAIN
	sights.accuracy_bonus = 10
	sights.crit_range = 1
	u.equipment.try_equip(sights, Equipment.Slot.MAIN_5)
	_check("accuracy feeds hit chance", Rules.hit_chance(u, foe, probe) == before + 10)
	var rng := RandomNumberGenerator.new()
	var cheap := Ability.new()
	cheap.accuracy = 100
	var plain_unit := _test_unit(&"fighter")
	_check("crit range 0: a 19 hits without a crit", Rules.resolve_attack(rng, 19, plain_unit, foe, cheap)["hit"] and not Rules.resolve_attack(rng, 19, plain_unit, foe, cheap)["crit"])
	_check("crit range 1: a 19 crits", Rules.resolve_attack(rng, 19, u, foe, cheap)["crit"])
	var mage_m := BoardActor.Member.new()
	mage_m.unit_data = load("res://data/units/mage.tres")
	mage_m.class_id = &"mage"
	mage_m.current_hp = 10
	_check("Mage can't use a greataxe", not Loot.usable_by(load("res://data/items/greataxe.tres"), [mage_m]))
	_check("Mage can use a staff", Loot.usable_by(load("res://data/items/quarterstaff.tres"), [mage_m]))
	_check("tuning costs", Tuning.AP_SWAP_COST == 1.0 and Tuning.AP_ITEM_MOVE_COST == 1.0)
	_check("pool baseline table", ClassTable.POOL_BASELINE[ClassTable.PLATE] == [14, 2] and ClassTable.POOL_BASELINE[ClassTable.NONE] == [2, 4])


func _gear() -> Item:
	var it := Item.new()
	it.item_type = Item.ItemType.MAIN
	it.display_name = "Gear"
	return it

func _key(id: StringName) -> Item:
	var it := Item.new()
	it.item_type = Item.ItemType.KEY
	it.display_name = "Key"
	it.board_effect = id
	return it

func _check_add(s: Inventory, it: Item) -> void:
	if s.add(it) == null:
		_check("add refused with room left", false)

func _test_stash() -> void:
	var board := BoardState.new()
	var s := Inventory.new()
	for i in 12:
		_check_add(s, _gear())
	_check("13th refused", s.add(_gear()) == null and s.items().size() == 12)
	_check("stash is full", s.is_full())
	_check("keys ignore a full stash", s.add(_key(&"iron_key_r1")) != null and s.has_key(&"iron_key_r1"))
	_check("keys take no stash slot", s.items().size() == 12 and s.keys().size() == 1)
	var entry := {"name": "Aldric", "cell": Vector2i.ZERO, "items": [_gear()]}
	board.crystals[0] = [entry]
	_check("a full stash leaves the crystal holding it", not Crystals.collect(board, 0, entry, s) and entry["items"].size() == 1)
	var first: Item = s.items()[0]
	s.remove(first)
	_check("remove frees a slot", s.items().size() == 11 and not s.is_full())
	_check("then the crystal empties", Crystals.collect(board, 0, entry, s) and not board.crystals.has(0))
	s.remove(s.keys()[0])
	_check("a removed key is gone", not s.has_key(&"iron_key_r1"))
	var t := Inventory.new()
	var a := _potion(2)
	_check("a potion goes in", t.add(a) == a)
	_check("a second potion merges", t.add(_potion(1)) != null and t.items().size() == 1 and a.count == 3)
	_check("overflow takes a new slot", t.add(_potion(2)) != null and t.items().size() == 2 and a.count == 3)
	var u := Inventory.new()
	for i in 11:
		u.add(_gear())
	var p1 := _potion(2)
	u.add(p1)
	_check("a merge-only add works on a full stash", u.is_full() and u.add(_potion(1)) != null and p1.count == 3)
	var v := Inventory.new()
	for i in 10:
		v.add(_gear())
	var p2 := _potion(2)
	v.add(p2)
	v.add(_potion(2))   # 1 merges, 1 takes the last slot
	_check("a split into the last slot works", v.is_full() and p2.count == 3 and v.items().back().count == 1)
	var w := Inventory.new()
	for i in 11:
		w.add(_gear())
	var p3 := _potion(2)
	w.add(p3)
	_check("a split that cannot fit changes nothing", w.is_full() and w.add(_potion(2)) == null and p3.count == 2 and w.items().size() == 12)

func _test_no_rolls() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var fixed := true
	var plain := true
	for i in 200:
		var a := Loot.roll_item(rng, 11, 6)
		var base: Item = load(a.resource_path) if a.resource_path != "" else null
		plain = plain and not a.has_meta("rarity")
		for b in Loot.base_items():
			if b.display_name == a.display_name:
				base = b
		fixed = fixed and base != null and a.hp_bonus == base.hp_bonus and a.ac_bonus == base.ac_bonus and a.physical_armor == base.physical_armor and a.magic_barrier == base.magic_barrier and a.damage_flat == base.damage_flat
		if a.ability != null and base != null and base.ability != null:
			fixed = fixed and a.ability.damage_bonus == base.ability.damage_bonus
	_check("roll_item returns the base item's name and numbers", fixed)
	_check("rolled items carry no rarity", plain)
	var helm: Item = load("res://data/items/iron_helm.tres")
	_check("shop price is the item's price", ShopLogic.price_of(helm) == helm.price and helm.price > 0)
