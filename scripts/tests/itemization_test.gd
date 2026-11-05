extends SceneTree
## godot --headless --path . -s res://scripts/tests/itemization_test.gd  Expect FAILS 0.
## Item model and equipment slots (docs/inventory/itemization.md). Pure logic, never touches the run save.
const Ability = preload("res://scripts/battle/ability.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Item = preload("res://scripts/inventory/item.gd")

var fails := 0

func _check(label: String, ok: bool) -> void:
	print("%s %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		fails += 1

func _init() -> void:
	_test_item_model()
	_test_slots()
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
