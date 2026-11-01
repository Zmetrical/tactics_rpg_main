extends RefCounted
## One rival's knowledge (rival spec v2 section 11) and the read-only BeliefView its brain and controller use. Fair by construction: it is
## filled only by scripts/run/board/belief_feed.gd from what the rival could see (its own fog: VISION spaces around it, the pinned start
## reveals, tips), and this script never touches the board state or graph (rival_fairness_test.gd greps for that).
## Ids are the board's space / edge / node ids; the facts are copies, stale wherever the rival has not looked lately.
const R = preload("res://data/run/rival_tuning.gd")

const ROAD := -2        # node type of a road space
const HUB := -1         # node type / node id of the HUB

## space id -> {node, ntype, depth, stype (space type), cleared, consumed, pos: Vector2, biome}
var spaces := {}
## space id -> Array[Vector2i(neighbour space, edge id)] (neighbours may be unknown: that is the frontier)
var links := {}
## edge id -> {kind: StringName, open: bool, reqs: Array, lock: int, a: space, b: space, oneway_from: space or -1, key: StringName}
var edges := {}
## node id -> space id of every room seen
var rooms := {}
## Pinned at start (11): node id -> {ntype, pos: Vector2}; icons only, no roads.
var pinned := {}
## actor id -> {name, kind, space, round, power, sigils, gold, items: Array[StringName]} (last sighting)
var sightings := {}
var public_outs: Array[String] = []   # names of rivals known to be out (public event)
var round := 1
var abyss := 0.0
var spawn_spur: Array[int] = []       # space ids of its own spawn spur (a dead end it never explores past its lord)
var spur_lord_pos := Vector2.INF      # its own spur's lord (4.6 prior: the spur ends there); INF = none
var spur_lord_depth := 0
var caches := {}                      # space id -> estimated value
var dirty := false                    # new important knowledge since the last plan (4.7)
var dirty_why := ""

# --- the view: questions the brain / controller ask --------------------------------------------------------------------------

func knows(sid: int) -> bool:
	return spaces.has(sid)

func is_room(sid: int) -> bool:
	return spaces.has(sid) and int(spaces[sid]["ntype"]) != ROAD

func node_of(sid: int) -> int:
	return int(spaces[sid]["node"]) if spaces.has(sid) else -9

func ntype(sid: int) -> int:
	return int(spaces[sid]["ntype"]) if spaces.has(sid) else ROAD

## Whether this actor may cross edge `eid` from `from` now, as far as it knows: open locks, requirements it meets (`can_open`), found
## hidden roads, opened shortcuts, a drop only downhill, the castle only with 2 Sigils (`sigils`).
func passable(from: int, eid: int, can_open: Callable, sigils: int) -> bool:
	if not edges.has(eid):
		return false
	var e: Dictionary = edges[eid]
	var kind: StringName = e["kind"]
	if kind == &"hidden" and not bool(e["open"]):
		return false
	if (kind == &"shortcut" or kind == &"lift") and not bool(e["open"]):
		return false
	if kind == &"drop" and int(e["oneway_from"]) >= 0:
		# Down only: from the top room or along the passage away from it.
		if from == int(e["b"]):
			return false
	if int(e["lock"]) >= 0 and not bool(e["open"]):
		if not can_open.is_valid() or not bool(can_open.call(e)):
			return false
	if bool(e.get("castle", false)) and sigils < 2:
		return false
	return true

## Danger of standing on / passing `sid` (5.1), in rounds-ish units; `p_win_fn` = Callable(kind, depth) -> win chance.
func danger(sid: int, p_win_fn: Callable) -> float:
	if not spaces.has(sid):
		return 0.5   # unknown ground
	var s: Dictionary = spaces[sid]
	var d := 0.0
	var t := int(s["ntype"])
	if t == ROAD:
		if int(s["stype"]) == 5 and not bool(s["consumed"]):   # TRAP
			d += 0.6
		if int(s["stype"]) == 1 and not bool(s["consumed"]):   # AMBUSH (only on an exact landing)
			d += (1.0 - float(p_win_fn.call(&"ambush", int(s["depth"])))) * R.LOSS_WEIGHT / 6.0
	elif not bool(s["cleared"]):
		var kind := _fight_kind(t)
		if kind != &"":
			d += (1.0 - float(p_win_fn.call(kind, int(s["depth"])))) * R.LOSS_WEIGHT
	for id in sightings:
		var sg: Dictionary = sightings[id]
		if sg["kind"] == &"monster" and int(sg["space"]) == sid and round - int(sg["round"]) <= 2:
			d += (1.0 - float(p_win_fn.call(&"wander", int(s["depth"])))) * R.LOSS_WEIGHT * 0.5
	return d

static func _fight_kind(t: int) -> StringName:
	match t:
		0: return &"battle"
		1: return &"elite"
		4: return &"boss"
		5: return &"miniboss"
	return &""

## Danger-weighted shortest paths from `from` over what it knows (Dijkstra). Returns {dist: {sid: cost}, prev: {sid: sid}, steps: {sid: n}}.
## Unknown neighbours are reached (cost + 1) but not expanded: they are the frontier.
func paths_from(from: int, can_open: Callable, sigils: int, p_win_fn: Callable, risk: float) -> Dictionary:
	var dist := {from: 0.0}
	var steps := {from: 0}
	var prev := {}
	var heap_c := PackedFloat32Array([0.0])   # binary min-heap on cost
	var heap_s := PackedInt32Array([from])
	var done := {}
	while not heap_s.is_empty():
		var cur: int = heap_s[0]
		_heap_pop(heap_c, heap_s)
		if done.has(cur):
			continue
		done[cur] = true
		if not spaces.has(cur) and cur != from:
			continue   # frontier: reached, not walked through
		for v: Vector2i in links.get(cur, []):
			if done.has(v.x) or not passable(cur, v.y, can_open, sigils):
				continue
			var c := float(dist[cur]) + 1.0 + danger(v.x, p_win_fn) * risk
			if not dist.has(v.x) or c < float(dist[v.x]):
				dist[v.x] = c
				steps[v.x] = int(steps[cur]) + 1
				prev[v.x] = cur
				_heap_push(heap_c, heap_s, c, v.x)
	return {"dist": dist, "prev": prev, "steps": steps}

static func _heap_push(hc: PackedFloat32Array, hs: PackedInt32Array, c: float, s: int) -> void:
	hc.append(c)
	hs.append(s)
	var i := hc.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if hc[p] <= hc[i]:
			break
		var tc := hc[p]
		hc[p] = hc[i]
		hc[i] = tc
		var ts := hs[p]
		hs[p] = hs[i]
		hs[i] = ts
		i = p

static func _heap_pop(hc: PackedFloat32Array, hs: PackedInt32Array) -> void:
	var last := hc.size() - 1
	hc[0] = hc[last]
	hs[0] = hs[last]
	hc.resize(last)
	hs.resize(last)
	var i := 0
	while true:
		var l := i * 2 + 1
		var r := l + 1
		var m := i
		if l < last and hc[l] < hc[m]:
			m = l
		if r < last and hc[r] < hc[m]:
			m = r
		if m == i:
			break
		var tc := hc[m]
		hc[m] = hc[i]
		hc[i] = tc
		var ts := hs[m]
		hs[m] = hs[i]
		hs[i] = ts
		i = m

## Known spaces with at least one unknown neighbour (where exploring starts).
func frontier() -> Array[int]:
	var out: Array[int] = []
	for sid: int in spaces:
		for v: Vector2i in links.get(sid, []):
			if spaces.has(v.x) or not edges.has(v.y):
				continue
			var e: Dictionary = edges[v.y]
			# Only through ways it could walk: a sealed shortcut / lift, a hidden road, a closed lock are not a frontier.
			if e["kind"] in [&"hidden", &"shortcut", &"lift", &"skip"] and not bool(e["open"]):
				continue
			if int(e["lock"]) >= 0:
				continue
			out.append(sid)
			break
	return out

## Known rooms of node type `t` (and uncleared when `uncleared`), as space ids.
func rooms_of(t: int, uncleared := false) -> Array[int]:
	var out: Array[int] = []
	for sid: int in spaces:
		var s: Dictionary = spaces[sid]
		if int(s["ntype"]) == t and (not uncleared or not bool(s["cleared"])):
			out.append(sid)
	return out

func safe_rooms() -> Array[int]:
	var out: Array[int] = []
	for sid: int in spaces:
		var t := int(spaces[sid]["ntype"])
		if t == HUB or t == 2:   # HUB, CAMPFIRE
			out.append(sid)
	return out

func shops() -> Array[int]:
	var out: Array[int] = []
	for sid: int in spaces:
		var t := int(spaces[sid]["ntype"])
		if t == HUB or t == 3:   # HUB trader, SHOP
			out.append(sid)
	return out

## The pinned position (map xz) of a node it has not seen yet, or of a known room; Vector2.INF = unknown.
func pos_of_node(node_id: int) -> Vector2:
	if rooms.has(node_id):
		return spaces[rooms[node_id]]["pos"]
	if pinned.has(node_id):
		return pinned[node_id]["pos"]
	return Vector2.INF

func pos(sid: int) -> Vector2:
	return spaces[sid]["pos"] if spaces.has(sid) else Vector2.INF

func mark(why: String) -> void:
	dirty = true
	dirty_why = why
