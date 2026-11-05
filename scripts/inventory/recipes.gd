extends RefCounted
## Combining: parts plus gold make an item (docs/inventory/itemization.md). Static, pure logic, no nodes.
## Every entry point works out a plan first and changes nothing until that plan is known to fit, so a refused
## combine loses neither gold nor parts. `unit` is anything with an `equipment` (a Unit or a party member).
##
## Parts come from the unit's slots first, then the stash. Primary and Secondary are only searched for a weapon
## target, so building a trinket can't disarm anyone. The result goes to the first slot a part left, when its
## class allows that; else to the stash a part left, else to the first free slot, else to the stash.

const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")

const STASH := -1
const NO_ROOM := -2

## The direct parts of `target` this unit and stash can't supply.
static func missing(target: Item, unit, stash: Inventory) -> Array[Item]:
	var out: Array[Item] = []
	var plan := _new_plan()
	for part in target.recipe:
		if not _claim(part, target, unit, stash, plan):
			out.append(part)
	return out

## Gold to make `target` from what is owned: its fee, plus the fee or price of each part not owned, at every depth.
static func buy_missing_cost(target: Item, unit, stash: Inventory) -> int:
	return _full_plan(target, unit, stash).cost

static func can_combine(target: Item, unit, stash: Inventory, gold: int) -> bool:
	if target.recipe.is_empty() or gold < fee(target) or not missing(target, unit, stash).is_empty():
		return false
	return _landing(target, unit, stash, _full_plan(target, unit, stash)) != NO_ROOM

## Gold left. Unchanged when refused.
static func combine(target: Item, unit, stash: Inventory, gold: int) -> int:
	if not can_combine(target, unit, stash, gold):
		return gold
	var plan := _full_plan(target, unit, stash)
	_apply(target, unit, stash, plan)
	return gold - plan.cost

static func can_buy_and_combine(target: Item, unit, stash: Inventory, gold: int) -> bool:
	if target.recipe.is_empty():
		return false
	var plan := _full_plan(target, unit, stash)
	return gold >= plan.cost and _landing(target, unit, stash, plan) != NO_ROOM

## Buys every missing part and combines. Gold left. Unchanged when refused.
static func buy_and_combine(target: Item, unit, stash: Inventory, gold: int) -> int:
	if not can_buy_and_combine(target, unit, stash, gold):
		return gold
	var plan := _full_plan(target, unit, stash)
	_apply(target, unit, stash, plan)
	return gold - plan.cost

## What combining `item` costs when all its parts are in hand.
static func fee(item: Item) -> int:
	return item.price + item.combine_gold

# --- planning: nothing below this line changes anything until _apply ------------

static func _new_plan() -> Dictionary:
	return {"claims": [], "cost": 0, "used": {}}

## Owned parts claimed, at every depth, and the gold for the rest.
static func _full_plan(target: Item, unit, stash: Inventory) -> Dictionary:
	var plan := _new_plan()
	plan.cost = fee(target)
	for part in target.recipe:
		_plan_part(part, target, unit, stash, plan)
	return plan

static func _plan_part(part: Item, target: Item, unit, stash: Inventory, plan: Dictionary) -> void:
	if _claim(part, target, unit, stash, plan):
		return
	if part.recipe.is_empty():
		plan.cost += part.total_price()
		return
	plan.cost += fee(part)
	for sub in part.recipe:
		_plan_part(sub, target, unit, stash, plan)

## Reserves one owned copy of `part` for this plan. False when none is left.
static func _claim(part: Item, target: Item, unit, stash: Inventory, plan: Dictionary) -> bool:
	for slot in Equipment.ALL_SLOTS:
		if Equipment.is_weapon_slot(slot) and not target.is_weapon():
			continue
		if _reserve(unit.equipment.get_item(slot), part, slot, plan):
			return true
	for item in stash.items():
		if _reserve(item, part, STASH, plan):
			return true
	return false

static func _reserve(held: Item, part: Item, where: int, plan: Dictionary) -> bool:
	if held == null or not Item.same_base(held, part) or int(plan.used.get(held, 0)) >= held.count:
		return false
	plan.used[held] = int(plan.used.get(held, 0)) + 1
	plan.claims.append({"item": held, "where": where})
	return true

## Does this plan use up the claim's whole stack, so its slot or stash cell comes free?
static func _empties(claim: Dictionary, plan: Dictionary) -> bool:
	return int(plan.used[claim.item]) >= claim.item.count

## Where the result would land: a slot, STASH, or NO_ROOM when there is none even after the parts leave.
static func _landing(target: Item, unit, stash: Inventory, plan: Dictionary) -> int:
	var eq = unit.equipment
	var frees_stash := false
	for claim: Dictionary in plan.claims:
		if not _empties(claim, plan):
			continue
		if claim.where == STASH:
			frees_stash = true
		elif eq.can_equip(target, claim.where) and (Equipment.is_back_slot(claim.where) or eq.equip_error(target) == ""):
			return claim.where
	if frees_stash:
		return STASH
	var free: int = eq.first_free_for(target)
	if free != Equipment.Slot.NONE:
		return free
	return STASH if stash.can_add(target) else NO_ROOM

static func _apply(target: Item, unit, stash: Inventory, plan: Dictionary) -> void:
	var landing := _landing(target, unit, stash, plan)
	for claim: Dictionary in plan.claims:
		_take_one(claim, unit, stash)
	var result := target.instance()
	if landing == STASH:
		stash.add(result)
	else:
		unit.equipment.try_equip(result, landing)

static func _take_one(claim: Dictionary, unit, stash: Inventory) -> void:
	var item: Item = claim.item
	if item.count > 1:
		item.count -= 1
		if claim.where == STASH:
			stash.changed.emit()
		else:
			unit.equipment.slot_changed.emit(claim.where)
	elif claim.where == STASH:
		stash.remove(item)
	else:
		unit.equipment.unequip(claim.where)
