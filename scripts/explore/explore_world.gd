extends RefCounted
## The exploration world (docs/exploration/exploration_mode.md 5): one Location per non-dropped board space (rooms and road squares), its exits
## (one per board link, on a compass side + slot), region, shape, modifier, the scene variant and how that scene is turned to fit.
## Pure data, built once per run from explore_pipeline.gd's result, cached as JSON (to_dict / from_dict). No nodes, no global rng.
## Compass: N = -Z, E = +X, S = +Z, W = -X (the overview's axes). Path squares use scene sides after (mirror, rot): see side_of().
const BoardGraph = preload("res://scripts/board/board_graph.gd")
const RunMapScript = preload("res://scripts/world/run_map.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")
const Style = preload("res://scripts/world/overworld_style.gd")
const Regions = preload("res://data/run/explore_regions.gd")
const Picker = preload("res://scripts/explore/scene_picker.gd")

const N := 0
const E := 1
const S := 2
const W := 3
const SIDE_NAMES: Array[String] = ["N", "E", "S", "W"]
## Sides a path square scene is authored with (tools/make_scenes.py PATH_SHAPES).
const CANON := {&"end": [N], &"straight": [N, S], &"turn": [N, E], &"t": [N, E, S], &"cross": [N, E, S, W]}
const ROOM_SLOTS := 3          # exits per side for rooms and junctions (D24)
const PATH_MAX_EXITS := 4      # more -> junction scene (D25)
## Board castle ward kinds (data/world/overworld_castle_cfg.gd ELITE_KINDS + BASTION) -> castle scene set.
const WARD_SCENES := {"BARBICAN": "barbican", "HALL": "hall", "CHAPEL_COURT": "chapel", "ARCADE": "arcade", "WATCH_KEEP": "watch", "BASTION": "bastion"}
const CASTLE_ROOM_TYPES: Array[String] = ["castle_gate", "keep", "barbican", "hall", "chapel", "arcade", "watch", "bastion"]


class Exit extends RefCounted:
	var dir := 0                 # world side N / E / S / W
	var slot := 0                # 0..2 on rooms / junctions, 0 on path squares
	var to := -1                 # neighbour location id
	var edge_id := -1
	var lock_id := -1
	var edge_kind := 0           # BoardGraph.EdgeKind
	var scene_exit := ""         # the scene's Exits child that is this exit ("N0", "E2"...)

	func name() -> String:
		return "%s%d" % [SIDE_NAMES[dir], slot]

	func to_dict() -> Dictionary:
		return {"dir": dir, "slot": slot, "to": to, "edge": edge_id, "lock": lock_id, "ek": edge_kind, "se": scene_exit}

	static func from_dict(d: Dictionary) -> Exit:
		var x := Exit.new()
		x.dir = int(d["dir"])
		x.slot = int(d["slot"])
		x.to = int(d["to"])
		x.edge_id = int(d["edge"])
		x.lock_id = int(d["lock"])
		x.edge_kind = int(d["ek"])
		x.scene_exit = String(d["se"])
		return x


class Location extends RefCounted:
	var id := 0                  # = BoardSpace.id
	var room_node := -9          # node id (HUB_ID -1 for the hub), -9 for a road square
	var kind := &"path"          # &"room" / &"path"
	var room_type := ""          # rooms: hub / shop / campfire / battle / elite / miniboss / rival_camp / castle_gate / keep / ward kinds
	var node_type := -1          # RunMapScript.NodeType, -1 for the hub and road squares
	var space_type := 0          # BoardGraph.SpaceType (rooms: BLANK)
	var region := &""            # explore_regions.gd KEYS
	var biome := &""             # battle roster biome
	var depth := 0
	var pos := Vector3.ZERO      # island position (cells), overview marker
	var exits: Array[Exit] = []
	var shape := &""             # end / straight / turn / t / cross / junction / room
	var modifier := &"none"      # none / stair / bridge / gate
	var high_dir := -1           # stair squares: the world side of the top
	var mirror := false          # path squares: scene mirrored on x, then ...
	var rot := 0                 # ... turned rot x 90 degrees clockwise (N -> E)
	var scene_path := ""

	func exit_to(loc_id: int) -> Exit:
		for x in exits:
			if x.to == loc_id:
				return x
		return null

	func to_dict() -> Dictionary:
		var xs := []
		for x in exits:
			xs.append(x.to_dict())
		return {"id": id, "room": room_node, "kind": String(kind), "rt": room_type, "nt": node_type, "st": space_type,
				"region": String(region), "biome": String(biome), "depth": depth, "pos": [pos.x, pos.y, pos.z], "exits": xs,
				"shape": String(shape), "mod": String(modifier), "high": high_dir, "mirror": mirror, "rot": rot, "scene": scene_path}

	static func from_dict(d: Dictionary) -> Location:
		var l := Location.new()
		l.id = int(d["id"])
		l.room_node = int(d["room"])
		l.kind = StringName(d["kind"])
		l.room_type = String(d["rt"])
		l.node_type = int(d["nt"])
		l.space_type = int(d["st"])
		l.region = StringName(d["region"])
		l.biome = StringName(d["biome"])
		l.depth = int(d["depth"])
		var p: Array = d["pos"]
		l.pos = Vector3(float(p[0]), float(p[1]), float(p[2]))
		for xd: Dictionary in d["exits"]:
			l.exits.append(Exit.from_dict(xd))
		l.shape = StringName(d["shape"])
		l.modifier = StringName(d["mod"])
		l.high_dir = int(d["high"])
		l.mirror = bool(d["mirror"])
		l.rot = int(d["rot"])
		l.scene_path = String(d["scene"])
		return l


var seed := 0
var locations := {}              # id -> Location
var hub := -1                    # the HUB's location id (run start)
var problems: Array[String] = [] # validator / fallback lines
var build_ms := 0.0


func location(id: int) -> Location:
	return locations.get(id)


func ids() -> Array:
	var out: Array = locations.keys()
	out.sort()
	return out


## Scene side for a canonical scene side `c` under (mirror, rot): mirror swaps E / W, then rot turns clockwise.
static func side_of(c: int, mirror: bool, rot: int) -> int:
	var s := (4 - c) % 4 if mirror else c
	return (s + rot) % 4


static func _snap(a: Vector3, b: Vector3) -> int:
	var d := Vector2(b.x - a.x, b.z - a.z)
	if absf(d.x) >= absf(d.y):
		return E if d.x >= 0.0 else W
	return S if d.y >= 0.0 else N


## --- Build ---------------------------------------------------------------------------------------------------------------

## `pipe` = explore_pipeline.gd run() result.
static func build(pipe: Dictionary, p_seed: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var w = load("res://scripts/explore/explore_world.gd").new()
	w.seed = p_seed
	var g = pipe["graph"]
	var castle = pipe.get("castle")
	for s in g.spaces:
		if s.dropped:
			continue
		var l := Location.new()
		l.id = s.id
		l.depth = s.depth
		l.pos = s.pos
		if g.is_room_space(s.id):
			l.kind = &"room"
			l.room_node = s.node
			l.room_type = _room_type(g, castle, s.node)
			l.node_type = -1 if s.node == BoardGraph.HUB_ID else g.type_of(s.node)
			if s.node == BoardGraph.HUB_ID:
				w.hub = s.id
		else:
			l.space_type = s.type
		w.locations[s.id] = l
	for id in w.ids():
		var l: Location = w.locations[id]
		l.region = _region(g, pipe["terrain"], l)
		l.biome = Regions.BATTLE_BIOME.get(l.region, &"plains")
		_exits(w, g, l)
		if l.kind == &"path" and l.shape != &"junction":
			_modifier(g, pipe, l, w)
			_fit(l, w)
		l.scene_path = Picker.pick(l, p_seed, w.problems)
	w.dump_spaces(g)
	w.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return w


static func _room_type(g, castle, node_id: int) -> String:
	if node_id == BoardGraph.HUB_ID:
		return "hub"
	match g.type_of(node_id):
		RunMapScript.NodeType.SHOP: return "shop"
		RunMapScript.NodeType.CAMPFIRE: return "campfire"
		RunMapScript.NodeType.BATTLE: return "battle"
		RunMapScript.NodeType.MINIBOSS: return "miniboss"
		RunMapScript.NodeType.RIVAL_CAMP: return "rival_camp"
		RunMapScript.NodeType.CASTLE_GATE: return "castle_gate"
		RunMapScript.NodeType.BOSS: return "keep"
		RunMapScript.NodeType.ELITE:
			if castle != null and castle.hosts(node_id) and castle.ward_of(node_id) != null:
				return WARD_SCENES.get(String(castle.ward_of(node_id).kind), "barbican")
			return "elite"
	return "battle"


static func _region(g, t, l: Location) -> StringName:
	if l.kind == &"room" and CASTLE_ROOM_TYPES.has(l.room_type):
		return &"CASTLE"
	if l.kind == &"path":
		var s = g.spaces[l.id]
		if s.edge >= 0:
			var e = g.edges[s.edge]
			if _castle_node(g, e.a) and _castle_node(g, e.b):
				return &"CASTLE"
	var c := Vector2i(roundi(l.pos.x), roundi(l.pos.z))
	for r in 7:
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var ix: int = c.x + dx - t.x0
				var iz: int = c.y + dz - t.z0
				if ix < 0 or iz < 0 or ix >= t.nx or iz >= t.nz or t.region_kinds.size() != t.nx * t.nz:
					continue
				var k: int = t.region_kinds[iz * t.nx + ix]
				if k < Style.REGION_KEY_NAMES.size():
					return StringName(Style.REGION_KEY_NAMES[k])
	return &"RIVER_VALLEY"


static func _castle_node(g, id: int) -> bool:
	if id == BoardGraph.HUB_ID:
		return false
	var n = g.nodes[id]
	if n.area_kind == &"castle":
		return true
	var ty: int = g.type_of(id)
	return ty == RunMapScript.NodeType.BOSS or ty == RunMapScript.NodeType.CASTLE_GATE


static func _exits(w, g, l: Location) -> void:
	# One exit per neighbour: two board edges can share a pair of spaces (roads through a junction); walking between the two
	# locations is the same either way, so keep the edge without a lock, else the lowest edge id.
	var by_nb := {}
	for lk: Vector2i in g.links(l.id):
		if not w.locations.has(lk.x):
			continue
		if by_nb.has(lk.x):
			var cur: Vector2i = by_nb[lk.x]
			var cur_locked: bool = g.edges[cur.y].lock_id >= 0
			var new_locked: bool = g.edges[lk.y].lock_id >= 0
			if cur_locked == new_locked and lk.y >= cur.y or not cur_locked and new_locked:
				continue
		by_nb[lk.x] = lk
	var links: Array = by_nb.values()
	links.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var room_style := l.kind == &"room" or links.size() > PATH_MAX_EXITS
	if l.kind == &"path" and room_style:
		l.shape = &"junction"
	elif l.kind == &"room":
		l.shape = &"room"
	var cap := ROOM_SLOTS if room_style else 1
	var per_side := [[], [], [], []]
	for lk: Vector2i in links:
		var nb: Location = w.locations[lk.x]
		var d := _snap(l.pos, nb.pos)
		for alt: int in [d, (d + 1) % 4, (d + 3) % 4, (d + 2) % 4]:
			if (per_side[alt] as Array).size() < cap:
				d = alt
				break
		if (per_side[d] as Array).size() >= cap:
			w.problems.append("location %d: more than %d exits, link to %d dropped" % [l.id, cap * 4, lk.x])
			continue
		var x := Exit.new()
		x.dir = d
		x.to = lk.x
		x.edge_id = lk.y
		var e = g.edges[lk.y]
		x.edge_kind = e.kind
		x.lock_id = e.lock_id
		(per_side[d] as Array).append(x)
	for d in 4:
		var side: Array = per_side[d]
		# Slots run clockwise along the side (N: west -> east, E: north -> south, S: east -> west, W: south -> north).
		side.sort_custom(func(a: Exit, b: Exit) -> bool:
			var pa: Vector3 = w.locations[a.to].pos
			var pb: Vector3 = w.locations[b.to].pos
			var ka := pa.x if d == N else (pa.z if d == E else (-pa.x if d == S else -pa.z))
			var kb := pb.x if d == N else (pb.z if d == E else (-pb.x if d == S else -pb.z))
			return ka < kb or (ka == kb and a.to < b.to))
		var slots: Array = [0] if not room_style else ([1] if side.size() == 1 else ([0, 2] if side.size() == 2 else [0, 1, 2]))
		for i in side.size():
			var x: Exit = side[i]
			x.slot = slots[i]
			x.scene_exit = x.name()
			l.exits.append(x)
	l.exits.sort_custom(func(a: Exit, b: Exit) -> bool: return a.dir < b.dir or (a.dir == b.dir and a.slot < b.slot))
	if l.shape == &"":
		var sides: Array = []
		for x in l.exits:
			sides.append(x.dir)
		match sides.size():
			0, 1: l.shape = &"end"
			2: l.shape = &"straight" if absi(sides[0] - sides[1]) == 2 else &"turn"
			3: l.shape = &"t"
			_: l.shape = &"cross"


## Stair / bridge / gate from the road cells between this square and each neighbour (D26), first half of each segment.
static func _modifier(g, pipe: Dictionary, l: Location, w) -> void:
	if l.exits.size() != 2:
		return
	var roads: Dictionary = pipe["roads"]
	var gates: Dictionary = pipe.get("gates", {})
	var found := {"stair": false, "bridge": false, "gate": false}
	for x in l.exits:
		var e = g.edges[x.edge_id]
		if not e.is_road():
			continue
		var key := Vector2i(e.a, e.b)
		if not roads.has(key):
			key = Vector2i(e.b, e.a)
		if not roads.has(key):
			continue
		var cells: Array = roads[key]["cells"]
		var kinds: PackedByteArray = roads[key]["kinds"]
		var i0 := _nearest(cells, l.pos)
		var i1 := _nearest(cells, w.locations[x.to].pos)
		var mid := (i0 + i1) / 2
		var step := 1 if mid >= i0 else -1
		var i := i0
		while true:
			var k := int(kinds[i]) if i < kinds.size() else 0
			if gates.has(cells[i]):
				found["gate"] = true
			if k == PathsScript.KIND_BRIDGE:
				found["bridge"] = true
			elif k == PathsScript.KIND_STAIR or k == PathsScript.KIND_LONG:
				found["stair"] = true
			if i == mid:
				break
			i += step
	if found["gate"]:
		l.modifier = &"gate"
	elif found["bridge"]:
		l.modifier = &"bridge"
	elif found["stair"]:
		l.modifier = &"stair"
		var a: Exit = l.exits[0]
		var b: Exit = l.exits[1]
		l.high_dir = a.dir if w.locations[a.to].pos.y >= w.locations[b.to].pos.y else b.dir


static func _nearest(cells: Array, p: Vector3) -> int:
	var best := 0
	var bd := INF
	for i in cells.size():
		var c: Vector2i = cells[i]
		var d := Vector2(c.x - p.x, c.y - p.z).length_squared()
		if d < bd:
			bd = d
			best = i
	return best


## Picks (mirror, rot) so the canonical scene's sides land on the real exits (stairs: the scene's N top on high_dir), then names
## each exit's scene child. Rooms and junctions are never turned.
static func _fit(l: Location, w) -> void:
	var want := {}
	for x in l.exits:
		want[x.dir] = x
	var canon: Array = CANON[l.shape]
	for m: bool in [false, true]:
		for r in 4:
			var ok := true
			for c: int in canon:
				if not want.has(side_of(c, m, r)):
					ok = false
			if not ok or (l.modifier == &"stair" and side_of(N, m, r) != l.high_dir):
				continue
			l.mirror = m
			l.rot = r
			for c: int in canon:
				(want[side_of(c, m, r)] as Exit).scene_exit = "%s0" % SIDE_NAMES[c]
			return
	w.problems.append("location %d: no fit for %s %s" % [l.id, l.shape, l.modifier])


## --- Board spaces ----------------------------------------------------------------------------------------------------------
## The board graph's spaces only exist after the 25 s pipeline (board_spaces.gd needs the routed roads). The cache keeps them, so a
## run on a cached seed rebuilds the graph with BoardGen.generate (instant, same rng) and restore_spaces() instead of the pipeline.

var board_spaces := {}           # {spaces: [[id, edge, node, type, point, fixed, dropped, depth, biome, x, y, z]], edges: [[edge id, [space ids]]], adj: [[[nb, edge], ...] per space]}


func dump_spaces(g) -> void:
	var sp := []
	var adj := []
	for s in g.spaces:
		sp.append([s.id, s.edge, s.node, s.type, s.point, s.fixed, s.dropped, s.depth, String(s.biome), s.pos.x, s.pos.y, s.pos.z])
		var row := []
		for v: Vector2i in g.links(s.id):
			row.append([v.x, v.y])
		adj.append(row)
	var es := []
	for e in g.edges:
		es.append([e.id, Array(e.spaces)])
	board_spaces = {"spaces": sp, "edges": es, "adj": adj}


## JSON reads every number back as a float: put the dumped rows back to the types dump_spaces() wrote, so a cached world hashes
## like a freshly built one.
static func _typed_spaces(d: Dictionary) -> Dictionary:
	if d.is_empty():
		return d
	var sp := []
	for row: Array in d["spaces"]:
		sp.append([int(row[0]), int(row[1]), int(row[2]), int(row[3]), int(row[4]), bool(row[5]), bool(row[6]), int(row[7]),
				String(row[8]), float(row[9]), float(row[10]), float(row[11])])
	var es := []
	for row: Array in d["edges"]:
		var ids := []
		for v in row[1]:
			ids.append(int(v))
		es.append([int(row[0]), ids])
	var adj := []
	for row: Array in d["adj"]:
		var out := []
		for v: Array in row:
			out.append([int(v[0]), int(v[1])])
		adj.append(out)
	return {"spaces": sp, "edges": es, "adj": adj}


## Puts the dumped spaces back on a freshly generated graph of the same seed, exactly (order included): spaces, room_space,
## point_space, every edge's spaces, the adjacency lists.
func restore_spaces(g) -> bool:
	if board_spaces.is_empty() or not board_spaces.has("adj"):
		return false
	g.clear_spaces()
	for row: Array in board_spaces["spaces"]:
		var s := BoardGraph.BoardSpace.new()
		s.edge = int(row[1])
		s.node = int(row[2])
		s.type = int(row[3])
		s.point = int(row[4])
		s.fixed = bool(row[5])
		s.dropped = bool(row[6])
		s.depth = int(row[7])
		s.biome = StringName(row[8])
		s.pos = Vector3(float(row[9]), float(row[10]), float(row[11]))
		g.add_space(s)
		if s.node != -9:
			g.room_space[s.node] = s.id
		elif s.point >= 0:
			g.point_space[s.point] = s.id
	for row: Array in board_spaces["edges"]:
		var ids := PackedInt32Array()
		for v in row[1]:
			ids.append(int(v))
		g.edges[int(row[0])].spaces = ids
	var adj: Array = board_spaces["adj"]
	for i in adj.size():
		for v: Array in adj[i]:
			# link_spaces adds both directions; adding each space's own list in order keeps every list's order.
			var list: Array = g._adj.get(i, [])
			var lv := Vector2i(int(v[0]), int(v[1]))
			if not list.has(lv):
				list.append(lv)
			g._adj[i] = list
	return true


## Hash of what the board graph holds (nodes, edges, spaces, links), to prove a restored graph equals the pipeline's.
static func graph_hash(g) -> String:
	var parts := PackedStringArray()
	for n in g.nodes:
		parts.append("n%d:%d:%d:%s:%s" % [n.id, n.type, n.layer, String(n.biome), String(n.area_kind)])
	for e in g.edges:
		parts.append("e%d:%d:%d:%d:%d:%s" % [e.id, e.a, e.b, e.kind, e.lock_id, str(e.spaces)])
	for s in g.spaces:
		parts.append("s%d:%d:%d:%d:%d:%s:%.2f,%.2f,%.2f:%s" % [s.id, s.edge, s.node, s.type, s.depth, str(s.dropped), s.pos.x, s.pos.y, s.pos.z, str(g.links(s.id))])
	return "|".join(parts).sha256_text()


## --- Cache ---------------------------------------------------------------------------------------------------------------

func to_dict() -> Dictionary:
	var ls := []
	for id in ids():
		ls.append((locations[id] as Location).to_dict())
	return {"version": 2, "seed": seed, "hub": hub, "locations": ls, "board_spaces": board_spaces}


static func from_dict(d: Dictionary) -> RefCounted:
	var w = load("res://scripts/explore/explore_world.gd").new()
	w.seed = int(d["seed"])
	w.hub = int(d["hub"])
	for ld: Dictionary in d["locations"]:
		var l := Location.from_dict(ld)
		w.locations[l.id] = l
	w.board_spaces = _typed_spaces(d.get("board_spaces", {}))
	return w


func content_hash() -> String:
	return JSON.stringify(to_dict()).sha256_text()


static func cache_path(p_seed: int) -> String:
	return "user://explore_world_%d.json" % p_seed


func save_cache() -> Error:
	var f := FileAccess.open(cache_path(seed), FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(to_dict()))
	return OK


## null when there is no cache for the seed (or it is unreadable / an older version).
static func load_cache(p_seed: int) -> RefCounted:
	if not FileAccess.file_exists(cache_path(p_seed)):
		return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(cache_path(p_seed)))
	if not d is Dictionary or int((d as Dictionary).get("version", 0)) != 2:
		return null
	return from_dict(d)
