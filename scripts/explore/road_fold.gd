extends RefCounted
## Road encounters (docs/decisions/exploration/2026-11-17-road-encounters.md): a road between two stops loads at most
## ROAD_SCENES_MAX scenes. Its other squares are folded: the party passes them without loading their scene, a tick each
## (explore_view.gd _pass_folded). The map, the world cache and the save are untouched: the fold is worked out from the world.
## Static and pure, no autoloads (tests run it under -s).
const Tune = preload("res://data/run/explore_tuning.gd")


## Location id -> true for every folded road square. Deterministic; kept on the world as meta.
static func folded(world) -> Dictionary:
	if world.has_meta(&"road_fold"):
		return world.get_meta(&"road_fold")
	var out := {}
	var seen := {}
	var ids: Array = world.ids()
	ids.sort()
	for id: int in ids:
		if _chain(world, id):
			continue
		for x in world.location(id).exits:
			if not _chain(world, x.to) or seen.has(x.to):
				continue
			var road := _walk(world, id, x.to)
			for s: int in road:
				seen[s] = true
			for s: int in _fold_of(world, road):
				out[s] = true
	world.set_meta(&"road_fold", out)
	return out


static func is_folded(world, id: int) -> bool:
	return folded(world).has(id)


## The folded squares walked from `from_id` through `to_id` onward, in order, up to (not including) the first square that keeps
## its scene. [] when `to_id` is not folded.
static func next_kept(world, from_id: int, to_id: int) -> Array[int]:
	var fold := folded(world)
	var out: Array[int] = []
	var prev := from_id
	var cur := to_id
	while fold.has(cur):
		out.append(cur)
		var nxt := _other_end(world, cur, prev)
		prev = cur
		cur = nxt
	return out


## Leaving `from_id` toward `to_id`: calls enter.call(prev, square) for each folded square in turn (the caller moves the run a
## tick there) and stops early when it returns true (a rival or band stands there). Returns {"stop": the location whose scene
## loads, "via": the square walked just before it (its entrance side)}. Nothing folded: {"stop": to_id, "via": from_id}.
static func walk(world, from_id: int, to_id: int, enter: Callable) -> Dictionary:
	var prev := from_id
	var cur := to_id
	var fold := folded(world)
	while fold.has(cur):
		if bool(enter.call(prev, cur)):
			return {"stop": cur, "via": prev}
		var nxt := _other_end(world, cur, prev)
		prev = cur
		cur = nxt
	return {"stop": cur, "via": prev}


## A square a road runs through: a path square with two ways, not a junction.
static func _chain(world, id: int) -> bool:
	var l = world.location(id)
	return l != null and l.kind == &"path" and l.exits.size() == 2 and l.shape != &"junction"


## A square that must keep its scene: a gate, bridge or stair, or a lock on one of its ways.
static func _must_keep(world, id: int) -> bool:
	var l = world.location(id)
	return l.modifier != &"none" or l.exits.any(func(x) -> bool: return x.lock_id >= 0)


static func _other_end(world, id: int, came: int) -> int:
	for x in world.location(id).exits:
		if x.to != came:
			return x.to
	return -1


## The road's squares in order, from the square after `start`.
static func _walk(world, start: int, first: int) -> Array[int]:
	var road: Array[int] = []
	var prev := start
	var cur := first
	while _chain(world, cur) and not road.has(cur):
		road.append(cur)
		var nxt := _other_end(world, cur, prev)
		prev = cur
		cur = nxt
	return road


## Which squares of one road fold: keep must-keep squares, then content squares in road order, then evenly spaced plain ones,
## up to ROAD_SCENES_MAX kept.
static func _fold_of(world, road: Array[int]) -> Array[int]:
	var cap: int = Tune.ROAD_SCENES_MAX
	var out: Array[int] = []
	if road.size() <= cap:
		return out
	var keep := {}
	for s: int in road:
		if _must_keep(world, s):
			keep[s] = true
	for s: int in road:
		if keep.size() >= cap:
			break
		if not keep.has(s) and world.location(s).space_type != 0:
			keep[s] = true
	var plain: Array[int] = []
	for s: int in road:
		if not keep.has(s):
			plain.append(s)
	var room := cap - keep.size()
	for i in mini(room, plain.size()):
		keep[plain[floori((float(i) + 0.5) * float(plain.size()) / float(room))]] = true
	for s: int in road:
		if not keep.has(s):
			out.append(s)
	return out
