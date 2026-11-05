extends RefCounted
## Shop rules: stock, prices, buying and selling. Pure logic, no nodes (docs/inventory/itemization.md).
## Every shop sells the same fixed list, unlimited: every basic, consumable and upgrade, and artifacts from
## RunTuning.ARTIFACT_MIN_DEPTH. Cursed items and enemy-only items (category NONE) are never sold.
## `unit` is anything with an `equipment`; a buy goes to its first free slot, else the stash.

const Catalog = preload("res://scripts/inventory/catalog.gd")
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")
const Recipes = preload("res://scripts/inventory/recipes.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")

static func price_of(item: Item) -> int:
	return item.total_price()

## What a shop at this depth sells. The files themselves: buy() hands out copies.
static func stock(depth: int) -> Array[Item]:
	var out: Array[Item] = []
	for item in Catalog.all():
		if item.category == Item.Category.NONE or item.category == Item.Category.CURSED or item.cursed:
			continue
		if item.item_type == Item.ItemType.KEY:
			continue
		if item.category == Item.Category.ARTIFACT and depth < RunTuning.ARTIFACT_MIN_DEPTH:
			continue
		out.append(item)
	return out

## What buy(item, ...) would cost this unit: an upgrade counts the parts it already holds.
static func cost(item: Item, unit, stash: Inventory) -> int:
	return Recipes.buy_missing_cost(item, unit, stash) if not item.recipe.is_empty() else price_of(item)

static func can_buy(item: Item, unit, stash: Inventory, gold: int) -> bool:
	if not item.recipe.is_empty():
		return Recipes.can_buy_and_combine(item, unit, stash, gold)
	return gold >= price_of(item) and _room_for(item, unit, stash)

## Gold left. Unchanged when refused. An upgrade is bought as "buy missing and combine".
static func buy(item: Item, unit, stash: Inventory, gold: int) -> int:
	if not can_buy(item, unit, stash, gold):
		return gold
	if not item.recipe.is_empty():
		return Recipes.buy_and_combine(item, unit, stash, gold)
	_give(item.instance(), unit, stash)
	return gold - price_of(item)

## Half the total price, rounded down, for each one in a stack.
static func sell_price(item: Item) -> int:
	return item.total_price() * RunTuning.SELL_PERCENT / 100 * maxi(item.count, 1)

## Sells `item` from the unit's slots or the stash. Gold after; unchanged when it isn't held there or is a key.
static func sell(item: Item, unit, stash: Inventory, gold: int) -> int:
	if item == null or item.item_type == Item.ItemType.KEY:
		return gold
	if stash.items().has(item):
		stash.remove(item)
		return gold + sell_price(item)
	if unit != null:
		for slot in Equipment.ALL_SLOTS:
			if unit.equipment.get_item(slot) == item:
				unit.equipment.unequip(slot)
				return gold + sell_price(item)
	return gold

static func _room_for(item: Item, unit, stash: Inventory) -> bool:
	if unit != null and unit.equipment.first_free_for(item) != Equipment.Slot.NONE:
		return true
	return stash.can_add(item)

static func _give(item: Item, unit, stash: Inventory) -> void:
	if unit != null:
		var slot: int = unit.equipment.first_free_for(item)
		if slot != Equipment.Slot.NONE and unit.equipment.try_equip(item, slot).ok:
			return
	stash.add(item)
