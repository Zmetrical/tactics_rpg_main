extends RefCounted
## Turns a version 1 run save into version 2 (docs/inventory/itemization.md "Old saves"). Runs in memory on load; the file is
## rewritten only by the next normal save. Weapons with a base .tres stay as that base. Everything else refunds at the old prices,
## except keys, which are never sold: they go to the pouch, or stay where a crystal or cache holds them.
##
## An old rolled item comes back through `loader` from a .tres with the old fields: item_type is the raw old int and rarity is in
## its meta. An item still in data/items/ has been converted, so its own price is the old one.
const Equipment = preload("res://scripts/inventory/equipment.gd")
const Inventory = preload("res://scripts/inventory/inventory.gd")
const Item = preload("res://scripts/inventory/item.gd")

const ITEMS_DIR := "res://data/items"

## Copied from the old RunTuning, by old ItemType (WEAPON, HEAD, TORSO, LEGS, BRACE, RING, AMULET, CONSUMABLE, KEY).
const OLD_SLOT_PRICE := [30, 18, 25, 18, 10, 22, 22, 10, 0]
const OLD_RARITY_MULT := [1.0, 1.5, 2.2, 4.0]
## The old paper-doll slots: HEAD 0, TORSO 1, LEGS 2, BRACE 3, then these, then RING_1, RING_2, AMULET and four consumable slots.
const OLD_MAIN_HAND := 4
const OLD_OFF_HAND := 5
## The old ItemType each old slot held, to price a worn item whose file is gone.
const OLD_SLOT_TYPE := [1, 2, 3, 4, 0, 0, 5, 5, 6, 7, 7, 7, 7]


## Copies from_dir to to_dir, subfolders too. Does nothing if to_dir exists, so the first backup is never overwritten.
static func backup_once(from_dir: String, to_dir: String) -> Error:
	if DirAccess.dir_exists_absolute(to_dir):
		return OK
	return _copy_dir(from_dir, to_dir)


static func _copy_dir(from_dir: String, to_dir: String) -> Error:
	var err := DirAccess.make_dir_recursive_absolute(to_dir)
	if err != OK:
		return err
	if not DirAccess.dir_exists_absolute(from_dir):
		return OK
	for f in DirAccess.get_files_at(from_dir):
		err = DirAccess.copy_absolute(from_dir.path_join(f), to_dir.path_join(f))
		if err != OK:
			return err
	for sub in DirAccess.get_directories_at(from_dir):
		err = _copy_dir(from_dir.path_join(sub), to_dir.path_join(sub))
		if err != OK:
			return err
	return OK


## The res:// base weapon this old item becomes, or null. A plain weapon is its own base. A rolled one matches the base whose
## name is inside its rolled name, longest name first, in the same weapon family.
static func match_weapon(item: Item) -> Item:
	if item == null or not item.is_weapon():
		return null
	if item.resource_path.begins_with(ITEMS_DIR + "/") and ResourceLoader.exists(item.resource_path):
		return item
	var best: Item = null
	for f in ResourceLoader.list_directory(ITEMS_DIR):
		if not f.ends_with(".tres"):
			continue
		var base := load(ITEMS_DIR.path_join(f)) as Item
		if base == null or not base.is_weapon() or base.weapon_type != item.weapon_type or not item.display_name.contains(base.display_name):
			continue
		if best == null or base.display_name.length() > best.display_name.length():
			best = base
	return best


## Gold for an old item: its own price or else the old price of its type, times its old rarity, for each one in a stack.
static func refund(item: Item) -> int:
	var price: int = item.price if item.price > 0 else OLD_SLOT_PRICE[clampi(int(item.item_type), 0, OLD_SLOT_PRICE.size() - 1)]
	var mult: float = OLD_RARITY_MULT[clampi(int(item.get_meta("rarity", 0)), 0, OLD_RARITY_MULT.size() - 1)]
	return roundi(price * mult) * maxi(item.count, 1)


## Version 2 data from version 1 data, which stays as it was. `loader` is path -> Item, null when the file is gone.
static func migrate_v1(data: Dictionary, loader: Callable) -> Dictionary:
	var d: Dictionary = data.duplicate(true)
	var gold := int(d["gold"])
	var stash := []
	for md: Dictionary in d["party"]:
		var moved := _migrate_member(md, loader)
		gold += moved["gold"] + _into_stash(stash, moved["spill"])
	var bag := _split(d["bag"].map(func(e: Dictionary) -> String: return e["item"]), loader)
	gold += bag["gold"] + _into_stash(stash, bag["weapons"])
	d["bag"] = stash
	d["keys"] = bag["keys"]
	var extra: Dictionary = d["board_extra"]
	var holders: Array = extra.get("caches", {}).values()
	for entries: Array in extra.get("crystals", {}).values():
		holders.append_array(entries)
	for holder: Dictionary in holders:
		var held := _split(holder["items"], loader)
		holder["items"] = _paths(held["weapons"]) + held["keys"]
		if holder.has("gold"):
			holder["gold"] = int(holder["gold"]) + held["gold"]
		else:
			gold += held["gold"]
	for ad: Dictionary in d["actors"]:
		_migrate_actor(ad, loader)
	d["gold"] = gold
	d["version"] = 2
	return d


## A rival keeps its own refunds, and its loot list has no limit.
static func _migrate_actor(ad: Dictionary, loader: Callable) -> void:
	var held := _split(ad["items"], loader)
	var gold := int(ad["gold"]) + int(held["gold"])
	var items: Array = _paths(held["weapons"]) + held["keys"]
	for md: Dictionary in ad["party"]:
		var moved := _migrate_member(md, loader)
		gold += moved["gold"]
		items.append_array(_paths(moved["spill"]))
	ad["items"] = items
	ad["gold"] = gold


## Moves one member to the new slots. Returns {gold, spill}: its refunds, and the matched weapons no slot took.
static func _migrate_member(md: Dictionary, loader: Callable) -> Dictionary:
	var old: Dictionary = md["equip"]
	var equip := {}
	var spill := []
	var gold := 0
	var slots: Array = old.keys()
	slots.sort()
	var extras := []
	for slot in slots:
		var it: Item = loader.call(String(old[slot]))
		if it == null:   # the file is gone, but the slot still says what it was
			gold += OLD_SLOT_PRICE[OLD_SLOT_TYPE[int(slot)]]
			continue
		var base := match_weapon(it)
		if base == null:
			gold += refund(it)
		elif int(slot) == OLD_MAIN_HAND:
			equip[Equipment.Slot.PRIMARY] = base.resource_path
		elif int(slot) == OLD_OFF_HAND:
			equip[Equipment.Slot.SECONDARY] = base.resource_path
		else:
			extras.append({"path": base.resource_path, "refund": refund(it)})
	for i in extras.size():
		if i < Equipment.BACK_SLOTS.size():
			equip[Equipment.BACK_SLOTS[i]] = extras[i]["path"]
		else:
			spill.append(extras[i])
	md["equip"] = equip
	return {"gold": gold, "spill": spill}


## Sorts a list of old items. Returns {weapons, keys, gold}: matched weapons as {path, refund}, key paths, and the rest's refunds.
static func _split(paths: Array, loader: Callable) -> Dictionary:
	var weapons := []
	var keys := []
	var gold := 0
	for path: String in paths:
		var it: Item = loader.call(path)
		if it == null:
			push_warning("save_migration: %s is gone, nothing to keep or refund" % path)
			continue
		var base := match_weapon(it)
		if base != null:
			weapons.append({"path": base.resource_path, "refund": refund(it)})
		elif int(it.item_type) == Item.ItemType.KEY:
			keys.append(path)
		else:
			gold += refund(it)
	return {"weapons": weapons, "keys": keys, "gold": gold}


## Puts weapons in the stash while it has room. Returns the refund for those that don't fit.
static func _into_stash(stash: Array, weapons: Array) -> int:
	var gold := 0
	for w: Dictionary in weapons:
		if stash.size() < Inventory.SIZE:
			stash.append(w["path"])
		else:
			gold += w["refund"]
	return gold


static func _paths(weapons: Array) -> Array:
	return weapons.map(func(w: Dictionary) -> String: return w["path"])
