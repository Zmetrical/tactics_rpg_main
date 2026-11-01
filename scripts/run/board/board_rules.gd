extends RefCounted
## Movement rules every actor shares (overworld-board-design-v5.md 5.3, 7, 8, 11.2). Static, pure: the graph, the board state and the
## actor's own numbers in, answers out. The turn director (player), board_ai.gd (rivals, monster groups) and the sim test all use it.
## kind: &"player" / &"rival" / &"monster". sigils: how many the actor holds (the castle gate checks its own, 11.2).
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const RunMap = preload("res://scripts/run/run_map.gd")

const PASSAGE_KEY := -100       # opened_locks key of a SHORTCUT / LIFT passage: PASSAGE_KEY - edge id

static func passage_key(e: BoardGraph.BoardEdge) -> int:
	return PASSAGE_KEY - e.id

static func passage_open(st: RefCounted, e: BoardGraph.BoardEdge) -> bool:
	return st.opened_locks.has(passage_key(e))

## The lock id that keeps `e` shut now, -1 = none (or open). SKIP carries its own lock.
static func closed_lock(st: RefCounted, e: BoardGraph.BoardEdge) -> int:
	if e.lock_id >= 0 and not st.opened_locks.has(e.lock_id):
		return e.lock_id
	return -1

static func is_safe_room(g: BoardGraph, id: int) -> bool:
	if id == BoardGraph.HUB_ID:
		return true
	var t: int = g.nodes[id].type
	return t == RunMap.NodeType.CAMPFIRE or t == RunMap.NodeType.SHOP

static func index_in(g: BoardGraph, e: BoardGraph.BoardEdge, sid: int) -> int:
	if sid == g.room_space[e.a]:
		return -1
	if sid == g.room_space[e.b]:
		return e.spaces.size()
	return e.spaces.find(sid)

## Whether a step from -> to along edge `edge_id` is allowed now. Closed locks are not (the director offers them as doors to open).
static func can_step(g: BoardGraph, st: RefCounted, from: int, to: int, edge_id: int, kind: StringName, sigils: int) -> bool:
	var e: BoardGraph.BoardEdge = g.edges[edge_id]
	match e.kind:
		BoardGraph.EdgeKind.HIDDEN:
			if not st.found_hidden.has(e.id):
				return false
		BoardGraph.EdgeKind.SHORTCUT, BoardGraph.EdgeKind.LIFT:
			if kind == &"monster" or not passage_open(st, e):
				return false
		BoardGraph.EdgeKind.SKIP:
			if kind == &"monster":
				return false
		BoardGraph.EdgeKind.DROP:
			if kind == &"monster":
				return false
			var forward := index_in(g, e, to) > index_in(g, e, from)
			if forward != (e.open_side == e.a):
				return false
	if closed_lock(st, e) >= 0:
		return false
	if kind == &"monster" and g.is_room_space(to) and is_safe_room(g, g.space_node(to)):
		return false
	# Into the castle (an edge from the gate inward): 2 Sigils, the actor's own (11.2).
	if (e.a == g.castle_gate_id or e.b == g.castle_gate_id):
		var other := e.other(g.castle_gate_id)
		if other >= 0 and g.nodes[other].area_kind == &"castle" and g.is_room_space(from) and g.space_node(from) == g.castle_gate_id and sigils < 2:
			return false
		if kind == &"monster" and other >= 0 and g.nodes[other].area_kind == &"castle":
			return false
	return true

static func legal_next(g: BoardGraph, st: RefCounted, sid: int, came_from: int, kind: StringName, sigils: int) -> Array[int]:
	var out: Array[int] = []
	for v: Vector2i in g.links(sid):
		if v.x == came_from or out.has(v.x):
			continue
		if can_step(g, st, sid, v.x, v.y, kind, sigils):
			out.append(v.x)
	return out

## Doors next to `sid`: [Vector2i(next space, lock id)] for every link on a closed ROAD / LINK / SKIP lock (the player may try to open it).
static func doors(g: BoardGraph, st: RefCounted, sid: int, came_from: int) -> Array:
	var out: Array = []
	for v: Vector2i in g.links(sid):
		if v.x == came_from:
			continue
		var e: BoardGraph.BoardEdge = g.edges[v.y]
		if e.kind == BoardGraph.EdgeKind.HIDDEN and not st.found_hidden.has(e.id):
			continue
		var lk := closed_lock(st, e)
		if lk >= 0:
			out.append(Vector2i(v.x, lk))
	return out

## Closed SHORTCUT / LIFT passages whose deep (openable) end is room `node_id`.
static func openable_passages(g: BoardGraph, st: RefCounted, node_id: int) -> Array:
	var out: Array = []
	for e in g.edges:
		if (e.kind == BoardGraph.EdgeKind.SHORTCUT or e.kind == BoardGraph.EdgeKind.LIFT) and e.open_side == node_id and not passage_open(st, e):
			out.append(e)
	return out

## Steps from every space to `goal_space` over allowed moves (both directions of each link checked from the mover's side), -1 = none.
## A BFS from the goal over reversed links; the dictionary holds only reachable spaces.
static func distances_to(g: BoardGraph, st: RefCounted, goal_space: int, kind: StringName, sigils: int) -> Dictionary:
	var dist := {goal_space: 0}
	var queue: Array[int] = [goal_space]
	var head := 0
	while head < queue.size():
		var cur := queue[head]
		head += 1
		for v: Vector2i in g.links(cur):
			if dist.has(v.x):
				continue
			if not can_step(g, st, v.x, cur, v.y, kind, sigils):
				continue
			dist[v.x] = int(dist[cur]) + 1
			queue.append(v.x)
	return dist
