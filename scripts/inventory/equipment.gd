extends RefCounted
## What one unit carries: Primary and Secondary weapons, 6 Main slots and a 3-slot Backpack.
## Only Primary and Main count (ACTIVE_SLOTS). Secondary and Backpack are carried and give nothing until moved.
## Pure logic, no nodes. The UI listens to slot_changed and calls try_equip / move / unequip.
##
## This class never keeps an item it displaces. Every call hands displaced items back
## (Result.displaced, or unequip's return value) so the caller can put them in the stash.
## preview() runs an equip on a copy first, to see what would come off.

const Ability = preload("res://scripts/battle/ability.gd")
const Item = preload("res://scripts/inventory/item.gd")

## Fired whenever a slot's item changes.
signal slot_changed(slot: int)

const Weapons = preload("res://scripts/battle/weapons.gd")

enum Slot { NONE = -1, PRIMARY, SECONDARY, MAIN_1, MAIN_2, MAIN_3, MAIN_4, MAIN_5, MAIN_6, BACK_1, BACK_2, BACK_3 }

const WEAPON_SLOTS: Array[int] = [Slot.PRIMARY, Slot.SECONDARY]
const MAIN_SLOTS: Array[int] = [Slot.MAIN_1, Slot.MAIN_2, Slot.MAIN_3, Slot.MAIN_4, Slot.MAIN_5, Slot.MAIN_6]
const BACK_SLOTS: Array[int] = [Slot.BACK_1, Slot.BACK_2, Slot.BACK_3]
## The slots whose items count: Primary and Main.
const ACTIVE_SLOTS: Array[int] = [Slot.PRIMARY, Slot.MAIN_1, Slot.MAIN_2, Slot.MAIN_3, Slot.MAIN_4, Slot.MAIN_5, Slot.MAIN_6]
const ALL_SLOTS: Array[int] = [
	Slot.PRIMARY, Slot.SECONDARY,
	Slot.MAIN_1, Slot.MAIN_2, Slot.MAIN_3, Slot.MAIN_4, Slot.MAIN_5, Slot.MAIN_6,
	Slot.BACK_1, Slot.BACK_2, Slot.BACK_3,
]

## Gear can add at most this much to one stat, and this much AC, however many pieces are worn.
const MAX_ITEM_STAT := 3
const MAX_ITEM_AC := 2

## Class limits (Classes.apply_limits). limit_label empty = no class, so no limits (enemies).
var limit_label := ""
var allowed_weapons: Array = []
var allowed_off_hand: Array = []

## Outcome of an equip attempt.
class Result extends RefCounted:
	var ok: bool = false
	## Slot the item ended up in (-1 when it failed).
	var slot: int = -1
	## Items that were taken off to make room, in the order they came off. Caller owns them now.
	var displaced: Array = []
	## Why it failed; empty on success.
	var reason: String = ""

var _items: Dictionary = {}   # Slot -> Item or null
## Set on preview copies: stack merges must not change the real items' counts.
var _dry := false

func _init() -> void:
	for s in ALL_SLOTS:
		_items[s] = null

# --- static lookups -----------------------------------------------------------

static func slot_label(slot: int) -> String:
	match slot:
		Slot.PRIMARY: return "Primary"
		Slot.SECONDARY: return "Secondary"
		Slot.MAIN_1, Slot.MAIN_2, Slot.MAIN_3, Slot.MAIN_4, Slot.MAIN_5, Slot.MAIN_6:
			return "Main %d" % (slot - Slot.MAIN_1 + 1)
		Slot.BACK_1, Slot.BACK_2, Slot.BACK_3:
			return "Backpack %d" % (slot - Slot.BACK_1 + 1)
	return "?"

static func is_weapon_slot(slot: int) -> bool:
	return WEAPON_SLOTS.has(slot)

static func is_main_slot(slot: int) -> bool:
	return MAIN_SLOTS.has(slot)

static func is_back_slot(slot: int) -> bool:
	return BACK_SLOTS.has(slot)

# --- queries ------------------------------------------------------------------

## "" when the wearer's class allows the item in its natural slot (or there is no class), else why not ("Knight can't use Crossbows.").
func equip_error(item: Item) -> String:
	if item == null:
		return "No item."
	if item.item_type == Item.ItemType.KEY:
		return "%s goes in the key pouch." % item.display_name
	return _class_error(item)

func _class_error(item: Item) -> String:
	if limit_label == "":
		return ""
	if item.is_weapon():
		return "" if allowed_weapons.has(item.weapon_type) else "%s can't use %ss." % [limit_label, Weapons.type_name(item.weapon_type)]
	if item.off_hand_kind != &"" and not allowed_off_hand.has(item.off_hand_kind):
		return "%s can't use a %s." % [limit_label, item.display_name]
	return ""

## Why `item` may not go in `slot` ("" when it may). Class limits bind Primary, Secondary and Main, not the backpack.
func _slot_error(item: Item, slot: int) -> String:
	if item == null or not ALL_SLOTS.has(slot):
		return "No item."
	if item.item_type == Item.ItemType.KEY:
		return "%s goes in the key pouch." % item.display_name
	if item.is_weapon():
		if is_main_slot(slot):
			return "%s needs a weapon slot." % item.display_name
	elif is_weapon_slot(slot):
		return "%s does not fit the %s slot." % [item.display_name, slot_label(slot)]
	if is_back_slot(slot):
		return ""
	return _class_error(item)

## Places without any check, displacing nothing it can't return: only for keeping an item from an older save (Classes.keep_worn).
## Goes in `slot` if that is free and holds it, else the first free slot that does.
func force_place(item: Item, slot: int) -> void:
	var target := slot
	if not ALL_SLOTS.has(target) or _items.get(target) != null or not can_equip(item, target):
		target = first_free_for(item)
	if target != Slot.NONE:
		_set_item(target, _own_copy(item))

func get_item(slot: int) -> Item:
	return _items.get(slot)

## Could this item go in this slot (ignoring what is already there and class limits)?
## A weapon fits Primary, Secondary or Backpack. Anything else except a key fits Main or Backpack.
func can_equip(item: Item, slot: int) -> bool:
	if item == null or not ALL_SLOTS.has(slot) or item.item_type == Item.ItemType.KEY:
		return false
	if is_back_slot(slot):
		return true
	return is_weapon_slot(slot) == item.is_weapon()

## The slot try_equip(item) would pick: a stack to join, else the first free slot (weapons Primary, Secondary, Backpack;
## others Main, Backpack). Class-barred items skip the slots the class can't use. NONE when nothing is free.
func first_free_for(item: Item) -> int:
	if item == null:
		return Slot.NONE
	var order: Array[int] = []
	if item.is_weapon():
		order.append_array(WEAPON_SLOTS)
	else:
		order.append_array(MAIN_SLOTS)
	order.append_array(BACK_SLOTS)
	if item.stack_limit() > 1:
		for s in order:
			var held: Item = _items[s]
			if _stacks_with(held, item) and held.count < held.stack_limit() and _slot_error(item, s) == "":
				return s
	for s in order:
		if _items[s] == null and can_equip(item, s) and _slot_error(item, s) == "":
			return s
	return Slot.NONE

## Everything held but not active: Secondary and the Backpack.
func carried() -> Array[Item]:
	var out: Array[Item] = []
	for s in [Slot.SECONDARY] + BACK_SLOTS:
		if _items[s] != null:
			out.append(_items[s])
	return out

## The attack the Primary weapon grants. Secondary gives nothing until swapped in.
func granted_abilities() -> Array[Ability]:
	var out: Array[Ability] = []
	var item: Item = _items[Slot.PRIMARY]
	if item != null and item.ability != null:
		out.append(item.ability)
	return out

## Abilities of the Main items (a usable's effect).
func item_actives() -> Array[Ability]:
	var out: Array[Ability] = []
	for s in MAIN_SLOTS:
		var item: Item = _items[s]
		if item != null and item.ability != null:
			out.append(item.ability)
	return out

## Every passive of the items that count: Primary and Main.
func active_passives() -> Array:
	var out: Array = []
	for s in ACTIVE_SLOTS:
		var item: Item = _items[s]
		if item != null:
			out.append_array(item.passives)
	return out

## Sum of one defense property ("physical_armor" or "magic_barrier") over Primary and Main.
func total_defense(property: StringName) -> float:
	var total := 0.0
	for s in ACTIVE_SLOTS:
		var item: Item = _items[s]
		if item != null:
			total += float(item.get(property))
	return total

## Item bonus to one stat (Ability.Stat order) over Primary and Main, capped at MAX_ITEM_STAT.
func total_stat_bonus(stat: int) -> int:
	var total := 0
	for s in ACTIVE_SLOTS:
		var item: Item = _items[s]
		if item != null:
			total += item.stat_bonuses()[stat]
	return mini(total, MAX_ITEM_STAT)

## Item bonus to AC over Primary and Main, capped at MAX_ITEM_AC.
func total_ac_bonus() -> int:
	var total := 0
	for s in ACTIVE_SLOTS:
		var item: Item = _items[s]
		if item != null:
			total += item.ac_bonus
	return mini(total, MAX_ITEM_AC)

## What equipping `item` would do, without doing it: the same rules run on a throwaway copy, so the answer
## (ok, reason, displaced) can never drift from try_equip. Lets the UI check there is stash room for what comes off.
func preview(item: Item, target_slot: int = Slot.NONE) -> Result:
	var copy = get_script().new()
	copy.limit_label = limit_label
	copy.allowed_weapons = allowed_weapons
	copy.allowed_off_hand = allowed_off_hand
	copy._items = _items.duplicate()
	copy._dry = true
	return copy.try_equip(item, target_slot)

# --- equip / move / unequip ---------------------------------------------------

## Equip into `target_slot`, or into first_free_for(item) when NONE (double-click). A full target is replaced and its item
## displaced. A consumable dropped on the same consumable merges up to its stack limit; the rest is displaced.
func try_equip(item: Item, target_slot: int = Slot.NONE) -> Result:
	if item == null:
		return _fail("No item.")
	var slot := target_slot
	if slot == Slot.NONE:
		slot = first_free_for(item)
		if slot == Slot.NONE:
			return _fail("No free slot for %s." % item.display_name)
	var error := _slot_error(item, slot)
	if error != "":
		return _fail(error)
	return _place(item, slot)

## Why move(from_slot, to_slot) would fail, "" when it wouldn't.
func move_error(from_slot: int, to_slot: int) -> String:
	var item: Item = _items.get(from_slot)
	if item == null:
		return "Nothing in the %s slot." % slot_label(from_slot)
	if from_slot == to_slot:
		return "Already there."
	var error := _slot_error(item, to_slot)
	if error != "":
		return error
	var other: Item = _items[to_slot]
	if other == null or (_stacks_with(other, item) and other.count < other.stack_limit()):
		return ""
	return _slot_error(other, from_slot)

## Move the item in `from_slot` to `to_slot`. A full target swaps back if that item fits `from_slot`; same consumables merge.
func move(from_slot: int, to_slot: int) -> Result:
	var error := move_error(from_slot, to_slot)
	if error != "":
		return _fail(error)
	var item: Item = _items[from_slot]
	var other: Item = _items[to_slot]
	var result := Result.new()
	if other == null:
		_set_item(from_slot, null)
		_set_item(to_slot, item)
	elif _stacks_with(other, item) and other.count < other.stack_limit():
		var rest := _merge(other, item)
		if rest == 0:
			_set_item(from_slot, null)
		elif not _dry:
			item.count = rest
	else:
		_set_item(from_slot, other)
		_set_item(to_slot, item)
	result.slot = to_slot
	result.ok = true
	return result

## Is there anything to swap? One weapon is enough: an empty Primary with a Secondary still swaps.
func can_swap_weapons() -> bool:
	return _items[Slot.PRIMARY] != null or _items[Slot.SECONDARY] != null

## Swap Primary and Secondary (either may be empty).
func swap_weapons() -> void:
	var a: Item = _items[Slot.PRIMARY]
	var b: Item = _items[Slot.SECONDARY]
	_set_item(Slot.PRIMARY, b)
	_set_item(Slot.SECONDARY, a)

## Take the item out of a slot and hand it back (null if the slot was empty).
func unequip(slot: int) -> Item:
	var item: Item = _items.get(slot)
	if item == null:
		return null
	_set_item(slot, null)
	return item

# --- internals ----------------------------------------------------------------

func _stacks_with(a: Item, b: Item) -> bool:
	return a != null and b != null and a != b and a.stack_limit() > 1 and a.item_type == b.item_type and a.display_name == b.display_name

## Add `src`'s count to `dst` up to the limit; returns what is left over. Preview copies change nothing.
func _merge(dst: Item, src: Item) -> int:
	var moved := mini(src.count, dst.stack_limit() - dst.count)
	if not _dry:
		dst.count += moved
	return src.count - moved

func _place(item: Item, slot: int) -> Result:
	var result := Result.new()
	var held: Item = _items[slot]
	if _stacks_with(held, item) and held.count < held.stack_limit():
		var rest := _merge(held, item)
		if rest > 0:
			var leftover: Item = item.duplicate() if _dry else item
			leftover.count = rest
			result.displaced.append(leftover)
		result.slot = slot
		result.ok = true
		return result
	_take_into(result, slot)
	_set_item(slot, _own_copy(item))
	result.slot = slot
	result.ok = true
	return result

## A stack's count changes as it is used, so a slot never holds a file's shared copy. Other items are never changed, so they stay shared.
func _own_copy(item: Item) -> Item:
	return item.duplicate() if item.stack_limit() > 1 and item.resource_path != "" and not _dry else item

func _fail(reason: String) -> Result:
	var result := Result.new()
	result.reason = reason
	return result

## Move whatever is in `slot` onto result.displaced.
func _take_into(result: Result, slot: int) -> void:
	var old: Item = _items[slot]
	if old == null:
		return
	_set_item(slot, null)
	result.displaced.append(old)

func _set_item(slot: int, item: Item) -> void:
	if _items[slot] == item:
		return
	_items[slot] = item
	slot_changed.emit(slot)
