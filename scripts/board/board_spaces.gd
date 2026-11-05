extends RefCounted
## B3 (overworld-board-design-v5.md 4.1): turns the routed roads into board spaces. Pure logic, no nodes, no random numbers outside the
## seeded rng here: the same board + the same road segments give the same spaces.
## Every room is a space; every road segment point (overworld_road_segments.gd) except the END points (the room is that space) is a space,
## shared by every edge through its cell (so a FORK point is a junction). Passages (SHORTCUT / SKIP / DROP / LIFT) get PASSAGE_SPACES spaces of
## their own between their mouths. Space types are rolled per road space by depth band (SPACE_WEIGHTS) with the rules: fixed points (TURN /
## STAIR / BRIDGE / GATE / FORK) and passages stay BLANK, no AMBUSH next to an AMBUSH, no TRAP within 1 space of a room.
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const Segs = preload("res://scripts/world/overworld_road_segments.gd")
const T = preload("res://data/run/board_tuning.gd")
const Cfg = preload("res://data/world/overworld_fog_cfg.gd")

const SALT := 0xB0A2D

## `segs` = overworld_road_segments result over layout.roads. `room_pos` = Callable(node id) -> Vector3 (stand point), may be invalid.
## Fills g.spaces / room_space / point_space, every edge's `spaces`, the adjacency. Returns problems as text ([] = all edges had points).
## `y_of` = Callable(Vector2i road key, Vector2i world cell) -> float, the road surface on that cell of that road, for spaces moved off their
## segment point (even spacing) and the extra spaces a short road gets.
## spaces a short road gets (ROAD_MIN_SPACES); invalid = ground 0.
static func build(g: BoardGraph, segs: RefCounted, seed: int, room_pos: Callable = Callable(), y_of: Callable = Callable()) -> Array[String]:
	var out: Array[String] = []
	g.clear_spaces()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed ^ SALT
	# Rooms (the HUB first).
	var ids: Array[int] = [BoardGraph.HUB_ID]
	for n in g.nodes:
		ids.append(n.id)
	for id in ids:
		var s := BoardGraph.BoardSpace.new()
		s.node = id
		s.depth = g.depth_of(id)
		s.biome = &"plains" if id == BoardGraph.HUB_ID else g.nodes[id].biome
		if room_pos.is_valid():
			s.pos = room_pos.call(id)
		g.room_space[id] = g.add_space(s)
	# Road keys through each point: only SPACE points and true junctions (a FORK where roads sharing a room split) are spaces; TURN /
	# STAIR / BRIDGE / GATE studs and FORKs of roads that merely touch are walked over (they stay as small studs on the road).
	var users := {}
	for key: Vector2i in segs.edge_points:
		for pid in (segs.edge_points[key] as PackedInt32Array):
			if not users.has(pid):
				users[pid] = []
			(users[pid] as Array).append(key)
	var point_spaces := {}   # segment point id -> Array[int] space ids on it
	var edge_key := {}       # road edge id -> its road key in segs (Vector2i(from, to) as routed)
	var space_edges := {}    # space id -> Array[BoardEdge] using it
	for e in g.edges:
		var ra: int = g.room_space[e.a]
		var rb: int = g.room_space[e.b]
		var chain := PackedInt32Array()
		if e.is_road():
			var key := Vector2i(e.a, e.b)
			var flip := false
			if not segs.edge_points.has(key):
				key = Vector2i(e.b, e.a)
				flip = true
			if not segs.edge_points.has(key):
				out.append("edge %d (%d -> %d, %s): no road segment points" % [e.id, e.a, e.b, BoardGraph.EDGE_NAMES[e.kind]])
				continue
			var pts: PackedInt32Array = segs.edge_points[key]
			if flip:
				pts = pts.duplicate()
				pts.reverse()
			for pid in pts:
				if not _is_space_point(segs, pid, users):
					continue
				# A point is one space for every edge through it that shares a room with an edge already on it (roads fanning out of a
				# door: a fork). Roads of unrelated edges that cross or run over the same cells on the crowded land get their own space
				# there (an overpass), so a crossing never joins routes the board keeps apart (locks, drops, dead-end spurs).
				var sid := -1
				for cand: int in point_spaces.get(pid, []):
					var all_share := true
					for other: BoardGraph.BoardEdge in space_edges[cand]:
						if not (other.a == e.a or other.a == e.b or other.b == e.a or other.b == e.b):
							all_share = false
							break
					if all_share:
						sid = cand
						break
				if sid < 0:
					var s := BoardGraph.BoardSpace.new()
					s.edge = e.id
					s.point = pid
					s.fixed = segs.is_fixed(pid)
					s.depth = maxi(g.depth_of(e.a), g.depth_of(e.b))
					s.biome = _biome(g, e)
					s.pos = segs.point_pos(pid)
					sid = g.add_space(s)
					if not point_spaces.has(pid):
						point_spaces[pid] = []
						g.point_space[pid] = sid
					(point_spaces[pid] as Array).append(sid)
					space_edges[sid] = []
				if not (space_edges[sid] as Array).has(e):
					(space_edges[sid] as Array).append(e)
				if chain.is_empty() or chain[chain.size() - 1] != sid:
					chain.append(sid)
			_pad_road(g, segs, e, key, flip, chain, y_of)
			_cap_road(g, e, chain, space_edges, room_pos)
		else:
			# Passage: fixed 2..3 spaces between the two mouths (a tunnel, lift or collapsed bridge; 3.4 "passage length fix").
			var n := rng.randi_range(T.PASSAGE_SPACES.x, T.PASSAGE_SPACES.y)
			for k in n:
				var s := BoardGraph.BoardSpace.new()
				s.edge = e.id
				s.fixed = true
				s.depth = maxi(g.depth_of(e.a), g.depth_of(e.b))
				s.biome = _biome(g, e)
				if room_pos.is_valid():
					s.pos = (room_pos.call(e.a) as Vector3).lerp(room_pos.call(e.b), float(k + 1) / float(n + 1))
				chain.append(g.add_space(s))
		e.spaces = chain
		if e.is_road() and (segs.edge_points.has(Vector2i(e.a, e.b)) or segs.edge_points.has(Vector2i(e.b, e.a))):
			edge_key[e.id] = Vector2i(e.a, e.b) if segs.edge_points.has(Vector2i(e.a, e.b)) else Vector2i(e.b, e.a)
		var prev := ra
		for sid in chain:
			g.link_spaces(prev, sid, e.id)
			prev = sid
		g.link_spaces(prev, rb, e.id)
	_even_out(g, segs, edge_key, space_edges, y_of)
	_roll_types(g, rng)
	return out

## Short road: extra spaces (no segment point) in the middle of the widest gaps between the road's spaces, measured in its own cells
## (the trimmed path, door to door), until it has ROAD_MIN_SPACES (SPUR_ROAD_MIN_SPACES on a Sigil spur).
static func _pad_road(g: BoardGraph, segs: RefCounted, e: BoardGraph.BoardEdge, key: Vector2i, flip: bool, chain: PackedInt32Array,
		y_of: Callable) -> void:
	var spur := e.a >= 0 and e.b >= 0 and g.nodes[e.a].branch >= 0 and g.nodes[e.a].branch <= 2 and g.nodes[e.b].branch == g.nodes[e.a].branch
	spur = spur or (e.b >= 0 and g.nodes[e.b].area_kind == &"spur" and g.nodes[e.b].branch <= 2 and g.spur_forks.has(e.a))
	var want := T.SPUR_ROAD_MIN_SPACES if spur else T.ROAD_MIN_SPACES
	if chain.size() >= want or not segs.edge_cells.has(key):
		return
	var cells: Array = (segs.edge_cells[key] as Array).duplicate()
	if flip:
		cells.reverse()
	var n := cells.size()
	if n == 0:
		return
	# Cell index of each space already on the road (nearest cell), with the two rooms as -1 and n.
	var at: Array[float] = []
	for sid in chain:
		var p: Vector3 = g.spaces[sid].pos
		var best := 0
		var best_d := INF
		for i in n:
			var c: Vector2i = cells[i]
			var d := Vector2(c.x - p.x, c.y - p.z).length_squared()
			if d < best_d:
				best_d = d
				best = i
		at.append(float(best))
	while chain.size() < want:
		var lo := -1.0
		var gap_k := 0
		var widest := -1.0
		for k in chain.size() + 1:
			var a := -1.0 if k == 0 else at[k - 1]
			var b := float(n) if k == chain.size() else at[k]
			if b - a > widest:
				widest = b - a
				gap_k = k
				lo = a
		var ci := clampi(roundi(lo + widest * 0.5), 0, n - 1)
		var c: Vector2i = cells[ci]
		var s := BoardGraph.BoardSpace.new()
		s.edge = e.id
		s.depth = maxi(g.depth_of(e.a), g.depth_of(e.b))
		s.biome = _biome(g, e)
		var y := float(y_of.call(key, c)) if y_of.is_valid() else 0.0
		s.pos = Vector3(float(c.x), y, float(c.y))
		var sid := g.add_space(s)
		chain.insert(gap_k, sid)
		at.insert(gap_k, float(ci))

## The road's cells a -> b (segs.edge_cells is in the routed key's order).
static func cells_ab(g: BoardGraph, segs: RefCounted, e: BoardGraph.BoardEdge) -> Array:
	var key := Vector2i(e.a, e.b)
	if segs.edge_cells.has(key):
		return (segs.edge_cells[key] as Array).duplicate()
	key = Vector2i(e.b, e.a)
	if not segs.edge_cells.has(key):
		return []
	var c: Array = (segs.edge_cells[key] as Array).duplicate()
	c.reverse()
	return c

## Index of space `sid` on edge `e`'s cells a -> b: -1 = room a, size = room b, else the cell under it (nearest).
static func index_on(g: BoardGraph, e: BoardGraph.BoardEdge, sid: int, cells: Array) -> int:
	if sid == g.room_space[e.a]:
		return -1
	if sid == g.room_space[e.b]:
		return cells.size()
	var p: Vector3 = g.spaces[sid].pos
	var best := 0
	var best_d := INF
	for i in cells.size():
		var c: Vector2i = cells[i]
		var d := Vector2(c.x - p.x, c.y - p.z).length_squared()
		if d < best_d:
			best_d = d
			best = i
	return best

## Even spacing (owner: "circle placing and spacing is wonky"): on every road the spaces only that road uses are spread at equal steps
## along its cells between its fixed anchors (the rooms and the junction spaces it shares with roads out of the same room).
static func _even_out(g: BoardGraph, segs: RefCounted, edge_key: Dictionary, space_edges: Dictionary, y_of: Callable) -> void:
	for eid: int in edge_key:
		var e: BoardGraph.BoardEdge = g.edges[eid]
		var cells := cells_ab(g, segs, e)
		var n := cells.size()
		if n == 0 or e.spaces.is_empty():
			continue
		var key: Vector2i = edge_key[eid]
		# Anchor positions (cell index) and the runs of own spaces between them.
		var chain: Array = [g.room_space[e.a]]
		chain.append_array(Array(e.spaces))
		chain.append(g.room_space[e.b])
		var idx: Array[int] = []
		for sid: int in chain:
			idx.append(index_on(g, e, sid, cells))
		var k := 0
		while k < chain.size() - 1:
			var j := k + 1
			while j < chain.size() - 1 and _own(space_edges, chain[j]):
				j += 1
			var run := j - k - 1
			if run > 0:
				var lo := float(idx[k])
				var hi := float(idx[j])
				for r in run:
					var ci := clampi(roundi(lo + (hi - lo) * float(r + 1) / float(run + 1)), 0, n - 1)
					var c: Vector2i = cells[ci]
					var y := float(y_of.call(key, c)) if y_of.is_valid() else g.spaces[chain[k + 1 + r]].pos.y
					g.spaces[chain[k + 1 + r]].pos = Vector3(float(c.x), y, float(c.y))
			k = j

static func _own(space_edges: Dictionary, sid: int) -> bool:
	return not space_edges.has(sid) or (space_edges[sid] as Array).size() == 1   # padded spaces are never shared

## Max road length (owner): a road that had to wind far around blocked ground keeps at most ROAD_MAX_SPACES_PAD more spaces than its
## straight (city-block) distance holds at SEG_SPACING; the extra own spaces are dropped evenly (junction spaces it shares stay).
static func _cap_road(g: BoardGraph, e: BoardGraph.BoardEdge, chain: PackedInt32Array, space_edges: Dictionary, room_pos: Callable) -> void:
	if not room_pos.is_valid():
		return
	var pa: Vector3 = room_pos.call(e.a)
	var pb: Vector3 = room_pos.call(e.b)
	var straight := absf(pa.x - pb.x) + absf(pa.z - pb.z)
	var cap := maxi(T.ROAD_MIN_SPACES, ceili(straight / Cfg.SEG_SPACING) + T.ROAD_MAX_SPACES_PAD)
	var own: Array[int] = []
	for k in chain.size():
		if _own(space_edges, chain[k]):
			own.append(k)
	var extra := chain.size() - cap
	if extra <= 0 or own.is_empty():
		return
	var drop := {}
	var n := mini(extra, own.size())
	for i in n:
		drop[own[floori((float(i) + 0.5) * float(own.size()) / float(n))]] = true
	var kept := PackedInt32Array()
	for k in chain.size():
		if drop.has(k):
			g.spaces[chain[k]].dropped = true
		else:
			kept.append(chain[k])
	chain.clear()
	chain.append_array(kept)

static func _is_space_point(segs: RefCounted, pid: int, users: Dictionary) -> bool:
	var kind: int = segs.point_kind[pid]
	if kind == Segs.SPACE:
		return true
	if kind != Segs.FORK:
		return false
	var keys: Array = users.get(pid, [])
	if keys.size() < 2:
		return false
	var k0: Vector2i = keys[0]
	for room in [k0.x, k0.y]:
		var all_have := true
		for k: Vector2i in keys:
			if k.x != room and k.y != room:
				all_have = false
				break
		if all_have:
			return true
	return false

static func _biome(g: BoardGraph, e: BoardGraph.BoardEdge) -> StringName:
	for id in [e.b, e.a]:
		if id != BoardGraph.HUB_ID and g.nodes[id].biome != &"":
			return g.nodes[id].biome
	return &"plains"

static func _roll_types(g: BoardGraph, rng: RandomNumberGenerator) -> void:
	for s in g.spaces:
		if s.node != -9 or s.fixed or s.dropped or s.edge < 0 or not g.edges[s.edge].is_road():
			continue
		var w: Array = T.SPACE_WEIGHTS[BoardGraph.band_of(s.depth)]
		var near_room := false
		var near_ambush := false
		for nb in g.neighbours(s.id):
			if g.is_room_space(nb):
				near_room = true
			elif g.spaces[nb].type == BoardGraph.SpaceType.AMBUSH:
				near_ambush = true
		var total := 0
		for k in w.size():
			if _allowed(k, near_room, near_ambush):
				total += int(w[k])
		var roll := rng.randi_range(0, total - 1)
		for k in w.size():
			if not _allowed(k, near_room, near_ambush):
				continue
			roll -= int(w[k])
			if roll < 0:
				s.type = k
				break

static func _allowed(k: int, near_room: bool, near_ambush: bool) -> bool:
	if k == BoardGraph.SpaceType.TRAP and near_room:
		return false
	if k == BoardGraph.SpaceType.AMBUSH and near_ambush:
		return false
	return true

## Shortest walk in spaces from room `a` to room `b` over edges where ok.call(edge) is true, -1 = none. Rooms count as spaces.
static func space_distance(g: BoardGraph, a: int, b: int, ok: Callable) -> int:
	var start: int = g.room_space[a]
	var goal: int = g.room_space[b]
	var dist := {start: 0}
	var queue: Array[int] = [start]
	var head := 0
	while head < queue.size():
		var cur := queue[head]
		head += 1
		if cur == goal:
			return int(dist[cur])
		for v: Vector2i in g.links(cur):
			if dist.has(v.x) or not ok.call(g.edges[v.y]):
				continue
			dist[v.x] = int(dist[cur]) + 1
			queue.append(v.x)
	return -1
