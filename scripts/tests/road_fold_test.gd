extends SceneTree
## Road encounters (docs/decisions/exploration/2026-11-17-road-encounters.md): at most ROAD_SCENES_MAX road scenes per road,
## the rest folded, the map untouched. Reads the cached worlds of seeds 1-3 from user:// (never writes).
## godot --headless --path . -s res://scripts/tests/road_fold_test.gd
const World = preload("res://scripts/explore/explore_world.gd")
const RoadFold = preload("res://scripts/explore/road_fold.gd")
const Tune = preload("res://data/run/explore_tuning.gd")

var failed := 0
var walked := 0   # seeds whose walk checks ran


func _check(what: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", what])
	if not ok:
		failed += 1


func _init() -> void:
	var tested := 0
	for sd in [1, 2, 3]:
		var w = World.load_cache(sd)
		if w == null:
			print("seed %d: no cached world, skipped" % sd)
			continue
		tested += 1
		_seed(sd, w)
	_check("at least one cached world tested", tested > 0)
	_check("the walk checks ran on some seed", walked > 0)
	print("failed: %d" % failed)
	quit(1 if failed > 0 else 0)


## A road square that could fold: a path square with two ways, not a junction.
static func _chain_square(w, id: int) -> bool:
	var l = w.location(id)
	return l != null and l.kind == &"path" and l.exits.size() == 2 and l.shape != &"junction"


static func _must_keep(w, id: int) -> bool:
	var l = w.location(id)
	return l.modifier != &"none" or l.exits.any(func(x) -> bool: return x.lock_id >= 0)


## Every road as [end_a, [squares in order], end_b].
static func _roads(w) -> Array:
	var out: Array = []
	var seen := {}
	for id in w.ids():
		if _chain_square(w, id):
			continue
		for x in w.location(id).exits:
			if not _chain_square(w, x.to) or seen.has(x.to):
				continue
			var squares: Array[int] = []
			var prev: int = id
			var cur: int = x.to
			while _chain_square(w, cur) and not seen.has(cur):
				seen[cur] = true
				squares.append(cur)
				var nxt := -1
				for y in w.location(cur).exits:
					if y.to != prev:
						nxt = y.to
				prev = cur
				cur = nxt
			out.append([id, squares, cur])
	return out


func _seed(sd: int, w) -> void:
	var count_before: int = w.ids().size()
	var fold: Dictionary = RoadFold.folded(w)
	var roads := _roads(w)
	var cap: int = Tune.ROAD_SCENES_MAX
	var over := []
	var bad_kind := []
	var bad_lock := []
	var content_lost := []
	var short_touched := []
	var both_ways := []
	var folded_roads := 0
	for r: Array in roads:
		var squares: Array[int] = r[1]
		var kept := squares.filter(func(id: int) -> bool: return not fold.has(id))
		if kept.size() < squares.size():
			folded_roads += 1
		if kept.size() > cap and not kept.all(func(id: int) -> bool: return _must_keep(w, id)):
			over.append(squares)
		if squares.size() <= cap and kept.size() != squares.size():
			short_touched.append(squares)
		for id: int in squares:
			if fold.has(id) and _must_keep(w, id):
				bad_lock.append(id)
		var musts := squares.filter(func(id: int) -> bool: return _must_keep(w, id)).size()
		var content := squares.filter(func(id: int) -> bool: return not _must_keep(w, id) and w.location(id).space_type != 0)
		if musts + content.size() <= cap:
			for id: int in content:
				if fold.has(id):
					content_lost.append(id)
		# Walking the road from either end passes the same folded squares.
		if squares.size() > cap and fold.has(squares[0]):
			var fwd: Array[int] = RoadFold.next_kept(w, r[0], squares[0])
			var back_from: int = squares[squares.size() - 1]
			var lead := 0
			while lead < squares.size() and fold.has(squares[lead]):
				lead += 1
			var expect: Array[int] = []
			for k in lead:
				expect.append(squares[k])
			if fwd != expect:
				both_ways.append([squares, fwd])
			if fold.has(back_from):
				var bwd: Array[int] = RoadFold.next_kept(w, r[2], back_from)
				var tail: Array[int] = []
				var k2 := squares.size() - 1
				while k2 >= 0 and fold.has(squares[k2]):
					tail.append(squares[k2])
					k2 -= 1
				if bwd != tail:
					both_ways.append([squares, bwd])
	for id in fold.keys():
		var l = w.location(id)
		if l.kind == &"room" or l.shape == &"junction" or l.exits.size() != 2:
			bad_kind.append(id)
	print("seed %d: %d roads, %d folded, %d squares folded" % [sd, roads.size(), folded_roads, fold.size()])
	_check("seed %d: at most %d scenes per road: %s" % [sd, cap, str(over.slice(0, 3))], over.is_empty())
	_check("seed %d: rooms and junctions never fold: %s" % [sd, str(bad_kind.slice(0, 5))], bad_kind.is_empty())
	_check("seed %d: locks, gates, bridges and stairs never fold: %s" % [sd, str(bad_lock.slice(0, 5))], bad_lock.is_empty())
	_check("seed %d: content is kept before plain squares: %s" % [sd, str(content_lost.slice(0, 5))], content_lost.is_empty())
	_check("seed %d: roads of 1 or 2 squares are untouched" % sd, short_touched.is_empty())
	_check("seed %d: the same both ways: %s" % [sd, str(both_ways.slice(0, 2))], both_ways.is_empty())
	_check("seed %d: some long road folds" % sd, folded_roads > 0)
	_check("seed %d: next_kept is empty toward a kept square" % sd, RoadFold.next_kept(w, w.hub, w.location(w.hub).exits[0].to).is_empty() or fold.has(w.location(w.hub).exits[0].to))
	# The walk: a tick (enter call) per folded square, then the kept square; an actor on a folded square stops it there.
	var long_road: Array = []
	for r: Array in roads:
		var sq: Array[int] = r[1]
		if sq.size() >= 4 and fold.has(sq[0]) and fold.has(sq[1]):
			long_road = r
			break
	if long_road.is_empty():
		print("seed %d: no road starts with two folded squares, walk checks skipped" % sd)
	else:
		walked += 1
		var sq: Array[int] = long_road[1]
		var lead: Array[int] = RoadFold.next_kept(w, long_road[0], sq[0])
		var calls: Array = []
		var res: Dictionary = RoadFold.walk(w, long_road[0], sq[0], func(prev: int, s: int) -> bool:
			calls.append([prev, s])
			return false)
		var kept_after: int = sq[lead.size()] if lead.size() < sq.size() else int(long_road[2])
		_check("seed %d: a folded road costs a tick per square" % sd, calls.size() == lead.size() and calls[0] == [long_road[0], sq[0]])
		_check("seed %d: the walk ends on the next kept square" % sd, res["stop"] == kept_after and res["via"] == lead[lead.size() - 1])
		var stopped: Dictionary = RoadFold.walk(w, long_road[0], sq[0], func(_prev: int, s: int) -> bool: return s == sq[1])
		_check("seed %d: an actor on a folded square stops the walk there" % sd, stopped["stop"] == sq[1] and stopped["via"] == sq[0])
		var none: Dictionary = RoadFold.walk(w, sq[sq.size() - 1], int(long_road[2]), func(_p: int, _s: int) -> bool: return true)
		_check("seed %d: toward a kept square nothing is walked" % sd, none["stop"] == int(long_road[2]) and none["via"] == sq[sq.size() - 1] or fold.has(int(long_road[2])))
	var again = World.load_cache(sd)
	_check("seed %d: deterministic" % sd, RoadFold.folded(again) == fold)
	_check("seed %d: the map is untouched" % sd, w.ids().size() == count_before)
