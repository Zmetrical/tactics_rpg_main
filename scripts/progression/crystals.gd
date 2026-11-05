extends RefCounted
## Crystals on the island (docs/decisions/party/2026-11-02-death-that-matters.md): gear only, the person is gone. Static, pure, no RunState.
## They live on BoardState, keyed by location, so rivals can reach them. An entry: {name, cell, items}.

const FROM_CRYSTAL := &"from_crystal"   # item meta: beating the rival who took it returns all of it

static func drop(board: Object, location: int, member_name: String, cell: Vector2i, items: Array) -> void:
	if not board.crystals.has(location):
		board.crystals[location] = []
	board.crystals[location].append({"name": member_name, "cell": cell, "items": items})

## A member is gone: its flask goes with it, so every other flask stays with its owner.
static func remove_member(party: Array, flask: Array, index: int) -> void:
	party.remove_at(index)
	if index < flask.size():
		flask.remove_at(index)

## Moves what fits to the bag. True when the crystal is empty and gone; what doesn't fit stays in it.
static func collect(board: Object, location: int, entry: Dictionary, bag: Object) -> bool:
	var left: Array = []
	for it in entry["items"]:
		if bag.add(it) == null:
			left.append(it)
	entry["items"] = left
	if not left.is_empty():
		return false
	var here: Array = board.crystals.get(location, [])
	here.erase(entry)
	if here.is_empty():
		board.crystals.erase(location)
	return true

## A rival stepping onto a location takes every crystal there. Returns the items; the caller gives them to the rival.
static func rival_takes(board: Object, location: int) -> Array:
	var out: Array = []
	for entry: Dictionary in board.crystals.get(location, []):
		for it in entry["items"]:
			it.set_meta(FROM_CRYSTAL, true)
			out.append(it)
	board.crystals.erase(location)
	return out
