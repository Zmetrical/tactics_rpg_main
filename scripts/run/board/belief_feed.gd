extends RefCounted
## Board side of the rivals' fog (rival spec v2 section 11): copies what an actor can see into its BeliefMap (scripts/run/rival/
## belief_map.gd). The rival brain never reads the board; this is the only bridge. Static.
## Seen = every space within R.VISION steps of the actor (any road link; not along unfound hidden roads), the rooms on them, the edges out of
## them (locks with requirements, open state; a closed shortcut's mouth shows as sealed), other actors standing there (a sighting).
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const Rules = preload("res://scripts/run/board/board_rules.gd")
const Power = preload("res://scripts/run/rival/power.gd")
const RunMap = preload("res://scripts/run/run_map.gd")
const R = preload("res://data/run/rival_tuning.gd")

const EDGE_KIND: Array[StringName] = [&"road", &"link", &"shortcut", &"skip", &"drop", &"hidden", &"lift"]

## Start of the run (11 "pinned at start"): the HUB, the three camps and the castle gate as icons; its own spawn spur known as a dead end.
static func setup(g: BoardGraph, st: RefCounted, a: RefCounted, spur: int) -> void:
	var b = a.belief
	var pins: Array[int] = [BoardGraph.HUB_ID, g.castle_gate_id]
	pins.append_array(g.rival_camps)
	for id in pins:
		var sid: int = g.room_space[id]
		b.pinned[id] = {"ntype": g.type_of(id), "pos": _xz(g, sid)}
	if spur >= 0 and spur < g.spur_rooms.size():
		for id: int in g.spur_rooms[spur]:
			b.spawn_spur.append(g.room_space[id])
		var lord: int = (g.spur_rooms[spur] as Array).back()
		b.spur_lord_pos = _xz(g, g.room_space[lord])
		b.spur_lord_depth = g.depth_of(lord)
	observe(g, st, a)
	b.dirty = true

static func _xz(g: BoardGraph, sid: int) -> Vector2:
	var p: Vector3 = g.spaces[sid].pos
	return Vector2(p.x, p.z)

## What `a` sees now from where it stands.
static func observe(g: BoardGraph, st: RefCounted, a: RefCounted) -> void:
	var b = a.belief
	b.round = st.clock()
	b.abyss = st.abyss()
	var seen := {a.space: true}
	var frontier: Array[int] = [a.space]
	for k in R.VISION:
		var nxt: Array[int] = []
		for c in frontier:
			for v: Vector2i in g.links(c):
				var e: BoardGraph.BoardEdge = g.edges[v.y]
				if e.kind == BoardGraph.EdgeKind.HIDDEN and not st.found_hidden.has(e.id):
					continue
				if not seen.has(v.x):
					seen[v.x] = true
					nxt.append(v.x)
		frontier = nxt
	for sid: int in seen:
		_see_space(g, st, b, sid)
	# Sightings: anyone on a seen space (the player too, as actor id 0).
	if st.space >= 0 and seen.has(st.space) and a.kind == &"rival":
		_sight(b, 0, "You", &"player", st.space, st.clock(), -1.0, -1, -1, [])
	for o in st.live_actors():
		if o == a or not seen.has(o.space):
			continue
		var pw := Power.party_power(o.party) if o.kind == &"rival" else -1.0
		var tags: Array[StringName] = []
		for it in o.items:
			tags.append(it.board_effect)
		_sight(b, o.id, o.name, o.kind, o.space, st.clock(), pw, o.sigils() if o.kind == &"rival" else 0, o.gold, tags)
	for sid: int in st.caches:
		if seen.has(sid) and not b.caches.has(sid):
			b.caches[sid] = int(st.caches[sid]["gold"]) + 60 * (st.caches[sid]["items"] as Array).size()
			b.mark("cache")
	for sid: int in b.caches.keys():
		if seen.has(sid) and not st.caches.has(sid):
			b.caches.erase(sid)

static func _sight(b, id: int, name: String, kind: StringName, sid: int, rnd: int, pw: float, sigils: int, gold: int, items: Array) -> void:
	var fresh: bool = not b.sightings.has(id) or int(b.sightings[id]["round"]) < rnd - 1
	b.sightings[id] = {"name": name, "kind": kind, "space": sid, "round": rnd, "power": pw, "sigils": sigils, "gold": gold, "items": items}
	if fresh and kind != &"monster":
		b.mark("sighted " + name)

static func _see_space(g: BoardGraph, st: RefCounted, b, sid: int) -> void:
	var s: BoardGraph.BoardSpace = g.spaces[sid]
	var room := g.is_room_space(sid)
	var node := s.node if room else -9
	var nt := g.type_of(node) if room else -2
	var known: bool = b.spaces.has(sid)
	b.spaces[sid] = {"node": node, "ntype": nt, "depth": s.depth, "stype": s.type, "cleared": room and node >= 0 and st.is_cleared(node),
			"consumed": st.is_consumed(sid), "pos": _xz(g, sid), "biome": s.biome}
	if room:
		b.rooms[node] = sid
		if not known and nt in [RunMap.NodeType.MINIBOSS, RunMap.NodeType.SHOP, RunMap.NodeType.CASTLE_GATE, RunMap.NodeType.BOSS, RunMap.NodeType.CAMPFIRE]:
			b.mark("found %d" % nt)
	var ls: Array = []
	for v: Vector2i in g.links(sid):
		var e: BoardGraph.BoardEdge = g.edges[v.y]
		if e.kind == BoardGraph.EdgeKind.HIDDEN and not st.found_hidden.has(e.id):
			continue
		ls.append(v)
		var open := true
		match e.kind:
			BoardGraph.EdgeKind.SHORTCUT, BoardGraph.EdgeKind.LIFT:
				open = Rules.passage_open(st, e)
			BoardGraph.EdgeKind.HIDDEN:
				open = st.found_hidden.has(e.id)
		if e.lock_id >= 0 and not st.opened_locks.has(e.lock_id):
			open = false
		var lk: Dictionary = g.lock(e.lock_id)
		var castle := e.a == g.castle_gate_id and e.b >= 0 and g.nodes[e.b].area_kind == &"castle"
		var was: bool = b.edges.has(e.id)
		b.edges[e.id] = {"kind": EDGE_KIND[e.kind], "open": open, "reqs": lk.get("reqs", []), "lock": e.lock_id if not open else -1,
				"a": g.room_space[e.a], "b": g.room_space[e.b], "oneway_from": g.room_space[e.open_side] if e.kind == BoardGraph.EdgeKind.DROP else -1,
				"key": lk.get("key", &""), "castle": castle, "open_side": g.room_space[e.open_side] if e.open_side != -1 and e.kind != BoardGraph.EdgeKind.DROP else -1}
		if not was and (e.lock_id >= 0 or e.kind != BoardGraph.EdgeKind.ROAD):
			b.mark("edge %s" % EDGE_KIND[e.kind])
	b.links[sid] = ls

## A tip from a truce (7.2): the giver's knowledge of one lock / shortcut / drop / hidden edge copied into the receiver's beliefs.
static func tip(giver, receiver, eid: int) -> void:
	if not giver.edges.has(eid):
		return
	receiver.edges[eid] = (giver.edges[eid] as Dictionary).duplicate()
	for sid in [int(giver.edges[eid]["a"]), int(giver.edges[eid]["b"])]:
		if giver.spaces.has(sid) and not receiver.spaces.has(sid):
			receiver.spaces[sid] = (giver.spaces[sid] as Dictionary).duplicate()
			receiver.links[sid] = (giver.links.get(sid, []) as Array).duplicate()
	receiver.mark("tip")
