extends RefCounted
## The party's stash: SIZE plain slots, one item each (consumables stack up to Item.stack_limit()), plus a key pouch with
## no limit for KEY items (keys, Sigils). Pure logic, no nodes.
##
## An item is in the stash OR worn, never both. Two copies of the same Item resource are two entries.

const Item = preload("res://scripts/inventory/item.gd")

## Fired whenever an item is added, merged or removed.
signal changed

const SIZE := 12

var _items: Array[Item] = []
var _keys: Array[Item] = []

# --- queries ------------------------------------------------------------------

func items() -> Array[Item]:
	return _items

func keys() -> Array[Item]:
	return _keys

## Does the pouch hold a key whose board_effect is `id`?
func has_key(id: StringName) -> bool:
	for k in _keys:
		if k.board_effect == id:
			return true
	return false

func is_full() -> bool:
	return _items.size() >= SIZE

## Would add(item) succeed? Keys always; others when merging and a free slot together take the whole stack.
func can_add(item: Item) -> bool:
	if item.item_type == Item.ItemType.KEY:
		return true
	var rest := item.count - _merge_room(item)
	return rest <= 0 or not is_full()

# --- changes ------------------------------------------------------------------

## Puts `item` in the stash: KEY items in the pouch (always), consumables merge into matching stacks first.
## Returns the item, or the stack it merged into; null (and nothing changes) when it does not fit.
func add(item: Item) -> Item:
	if item.item_type == Item.ItemType.KEY:
		_keys.append(item)
		changed.emit()
		return item
	if not can_add(item):
		return null
	var held: Item = item
	var rest := item.count
	if item.stack_limit() > 1:
		for it in _items:
			if rest > 0 and _stacks_with(it, item):
				var moved := mini(rest, it.stack_limit() - it.count)
				it.count += moved
				rest -= moved
				held = it
	if rest > 0:
		item.count = rest
		_items.append(item)
		held = item
	changed.emit()
	return held

func remove(item: Item) -> void:
	if _items.has(item):
		_items.erase(item)
		changed.emit()
	elif _keys.has(item):
		_keys.erase(item)
		changed.emit()

# --- helpers ------------------------------------------------------------------

func _stacks_with(held: Item, item: Item) -> bool:
	return held != item and held.stack_limit() > 1 and held.item_type == item.item_type and held.display_name == item.display_name and held.count < held.stack_limit()

## How many of `item` the matching stacks can still take.
func _merge_room(item: Item) -> int:
	var room := 0
	if item.stack_limit() > 1:
		for it in _items:
			if _stacks_with(it, item):
				room += it.stack_limit() - it.count
	return room
