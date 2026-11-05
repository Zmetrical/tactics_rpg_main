extends RefCounted
## Every item file in data/items, read once and sorted by path, so the same rng always gives the same pick.
## Static, pure logic. Files are never changed: use Item.instance() to hand one to a player.

const Item = preload("res://scripts/inventory/item.gd")

const ITEMS_DIR := "res://data/items"

static var _all: Array[Item] = []

static func all() -> Array[Item]:
	if not _all.is_empty():
		return _all
	var files: Array[String] = []
	for f in DirAccess.get_files_at(ITEMS_DIR):
		var file := f.trim_suffix(".remap")  # exported builds list resources as <n>.tres.remap
		if file.ends_with(".tres"):
			files.append(file)
	files.sort()
	for file in files:
		var item := load("%s/%s" % [ITEMS_DIR, file]) as Item
		if item != null:
			_all.append(item)
	return _all

static func by_category(cat: int) -> Array[Item]:
	var out: Array[Item] = []
	for item in all():
		if item.category == cat:
			out.append(item)
	return out

## The items with `item` in their recipe. `item` may be a copy: it matches by its base file.
static func builds_into(item: Item) -> Array[Item]:
	var out: Array[Item] = []
	for candidate in all():
		for part in candidate.recipe:
			if part != null and Item.same_base(part, item):
				out.append(candidate)
				break
	return out

## Everything built from parts, except artifacts, which shops hold back until deep in a run.
static func upgrades() -> Array[Item]:
	var out: Array[Item] = []
	for item in all():
		if not item.recipe.is_empty() and item.category != Item.Category.ARTIFACT:
			out.append(item)
	return out
