extends RefCounted
## Builds the dice board (overworld-board-design-v5.md 3.6) from one RandomNumberGenerator: same rng state in, same board out.
## Replaces map_generator.gd for new runs. Numbers in data/run/board_tuning.gd.
## Shape (DS1 areas): HUB -> 6 areas (2 per zone, archetypes ring / plaza / gauntlet / uneven fork) glued at gate rooms -> the late
## junction -> the approach (an uneven fork) -> CASTLE_GATE -> the castle elite layers (RunTuning.CASTLE_ELITES) -> BOSS.
## Around it: 2 center roads (north / south of the main road, crossing doors), 3 Sigil spurs (rooms 1..2 BATTLE, 3 RIVAL_CAMP,
## 4 CAMPFIRE, 5 MINIBOSS), 2..3 elite spurs, one LINK per spur, a SHORTCUT per spur, the LIFT, the SKIP gate, one DROP, one HIDDEN link.
## Placement: every node gets a uv anchor (x = west to east along the trunk, y = north to south) that overworld_sites.gd turns into a
## search band, so the board keeps the old map's land (the anchors are laid out so roads do not cross: center roads above / below
## the trunk, spurs in the gaps between them, north and south coasts).

const RunMap = preload("res://scripts/run/run_map.gd")
const BoardGraph = preload("res://scripts/run/board/board_graph.gd")
const RunTuning = preload("res://scripts/run/run_tuning.gd")
const T = preload("res://data/run/board_tuning.gd")

const HUB := BoardGraph.HUB_ID
const BIOMES: Array[StringName] = [&"plains", &"forest", &"ridge"]
## Trunk segments (6 areas, then the approach) as u ranges, west to east. The late junction is the gate at SEG_U[6].x.
const SEG_U: Array[Vector2] = [
	Vector2(0.00, 0.13), Vector2(0.13, 0.29), Vector2(0.29, 0.44), Vector2(0.44, 0.58),
	Vector2(0.58, 0.72), Vector2(0.72, 0.85), Vector2(0.85, 1.0),
]
const TRUNK_V := 0.5
const NORTH_ROAD_V := 0.25
const SOUTH_ROAD_V := 0.75
## Half the lateral room of an area: wide in zone 0 / the approach, narrow where the center roads run above and below.
const AREA_HALF_V := [0.16, 0.16, 0.12, 0.12, 0.12, 0.13, 0.16]

var g: BoardGraph
var rng: RandomNumberGenerator
var _trunk_biomes: Array[StringName] = []

static func generate(rng_in: RandomNumberGenerator) -> BoardGraph:
	var best: BoardGraph = null
	for attempt in T.MAX_ATTEMPTS:
		var gen = (load("res://scripts/run/board/board_generator.gd") as GDScript).new()
		gen.rng = rng_in
		var graph: BoardGraph = gen._build()
		best = graph
		var errs: Array[String] = validate(graph)
		if errs.is_empty():
			break
		if attempt == T.MAX_ATTEMPTS - 1:
			push_warning("BoardGenerator: board failed validation %d times, using the last one: %s" % [T.MAX_ATTEMPTS, "; ".join(errs)])
	return best

# --- building -------------------------------------------------------------------------------------------------------------

func _node(type: int, uv: Vector2, depth: int, zone: int, area: int, kind: StringName, branch: int, biome: StringName) -> int:
	var n := RunMap.MapNode.new()
	n.id = g.nodes.size()
	n.type = type
	n.uv = Vector2(clampf(uv.x, 0.0, 1.0), clampf(uv.y, 0.02, 0.98))
	n.board_depth = clampi(depth, 0, 12)
	n.zone = zone
	n.area = area
	n.area_kind = kind
	n.branch = branch
	n.biome = biome
	g.nodes.append(n)
	return n.id

func _edge(a: int, b: int, kind: int = BoardGraph.EdgeKind.ROAD) -> BoardGraph.BoardEdge:
	var e := BoardGraph.BoardEdge.new()
	e.id = g.edges.size()
	e.a = a
	e.b = b
	e.kind = kind
	g.edges.append(e)
	return e

func _uv(id: int) -> Vector2:
	return g.hub_uv if id == HUB else g.nodes[id].uv

func _depth_at(u: float) -> int:
	return clampi(floori(u * float(T.TRUNK_DEPTH)), 0, T.TRUNK_DEPTH - 1)

func _zone_at(u: float) -> int:
	return clampi(floori(u * 3.0 / SEG_U[6].x), 0, 2)

func _biome_at(u: float) -> StringName:
	return _trunk_biomes[_zone_at(u)]

## A trunk / center road room at `uv`: depth, zone and biome from its u.
func _room(type: int, uv: Vector2, area: int, kind: StringName) -> int:
	return _node(type, uv, _depth_at(uv.x), _zone_at(uv.x), area, kind, -1, _biome_at(uv.x))

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _build() -> BoardGraph:
	g = BoardGraph.new()
	g.seed_used = rng.seed
	_trunk_biomes.assign(BIOMES)
	_shuffle(_trunk_biomes)
	g.spur_biomes.assign(BIOMES)
	_shuffle(g.spur_biomes)
	# 1. Area archetypes per zone (3.2a): zone 0 opens on a battle-only ring or fork, then the first plaza.
	var kinds := _pick_archetypes()
	# 2. The trunk: HUB, six areas glued at gate rooms, the late junction, the approach, the castle gate.
	var entry := HUB
	var area_records: Array = []
	for k in 6:
		var su: Vector2 = SEG_U[k]
		var is_last := k == 5
		var gate_type := RunMap.NodeType.CAMPFIRE if is_last or rng.randf() < T.JUNCTION_CAMPFIRE_CHANCE else RunMap.NodeType.BATTLE
		if k == 0:
			gate_type = RunMap.NodeType.BATTLE   # the first area is battle only (3.3)
		var rec := _build_area(kinds[k], k, entry, su, AREA_HALF_V[k], gate_type)
		area_records.append(rec)
		entry = rec["exit"]
	g.late_junction_id = entry
	var approach := _build_area(&"uneven_fork", 6, entry, SEG_U[6], AREA_HALF_V[6], RunMap.NodeType.CASTLE_GATE)
	approach["kind"] = &"approach"
	area_records.append(approach)
	g.castle_gate_id = approach["exit"]
	g.nodes[g.castle_gate_id].uv = Vector2(1.0, TRUNK_V)
	for i in area_records.size():
		var rec: Dictionary = area_records[i]
		g.areas.append({"id": i, "kind": rec["kind"], "zone": mini(i >> 1, 2) if i < 6 else 2, "rooms": rec["rooms"], "gates": [rec["entry"], rec["exit"]]})
	# 3. Fixed content (3.3): the first plaza (SKIP target, its approach spoke is the village), elites in the middle areas, one more shop.
	_fix_content(area_records)
	# 4. Center roads, crossing doors, the DROP and the HIDDEN link.
	var center := _build_center_roads(area_records)
	# 5. Sigil spurs, elite spurs, links, passages.
	_build_spurs(area_records, center)
	_build_elite_spurs(area_records, approach, center)
	_build_passages()
	_build_drop_and_hidden(area_records, center)
	# 6. Locks (section 7).
	_build_locks(area_records, center)
	_place_keys_and_quests()
	# 7. The castle (layers RunTuning.LAYERS .. BOSS_LAYER) and the RunMap adapter (layers, next_ids, col).
	_build_castle()
	_even_u()
	_relax()
	_build_adapter()
	return g

## Archetype per area, 2 per zone. No two zones share the same pair, PLAZA at most PLAZA_MAX times, zone 0 = (ring | uneven fork, plaza).
func _pick_archetypes() -> Array[StringName]:
	var out: Array[StringName] = []
	out.append(&"ring" if rng.randf() < 0.6 else &"uneven_fork")
	out.append(&"plaza")
	var pairs: Array = [[out[0], out[1]]]
	var plazas := 1
	for z in [1, 2]:
		for guard in 64:
			var a: StringName = T.ARCHETYPES[rng.randi() % T.ARCHETYPES.size()]
			var b: StringName = T.ARCHETYPES[rng.randi() % T.ARCHETYPES.size()]
			var np := plazas + int(a == &"plaza") + int(b == &"plaza")
			if a == b or np > T.PLAZA_MAX:
				continue
			var dup := false
			for p in pairs:
				if (p[0] == a and p[1] == b) or (p[0] == b and p[1] == a):
					dup = true
			if dup and guard < 63:
				continue
			pairs.append([a, b])
			plazas = np
			out.append(a)
			out.append(b)
			break
	return out

## One area between `entry` (an existing room, or the HUB) and a new exit gate room of `exit_type` at the east end of `su`.
## Returns {kind, entry, exit, rooms: Array[int] (gates excluded), north: room id (north-most), south: room id, plaza_centre, spokes}.
func _build_area(kind: StringName, idx: int, entry: int, su: Vector2, hv: float, exit_type: int) -> Dictionary:
	var rec := {"kind": kind, "entry": entry, "rooms": [], "plaza_centre": -1, "spokes": {}, "chord": -1, "elite": -1}
	var u0 := su.x
	var u1 := su.y
	var w := u1 - u0
	var cu := (u0 + u1) * 0.5
	var rooms: Array = rec["rooms"]
	var battle := RunMap.NodeType.BATTLE
	var exit_id := -1
	match kind:
		&"ring":
			var r: Vector2i = T.AREA_ROOMS[&"ring"]
			var n := rng.randi_range(r.x, r.y)
			var ring: Array[int] = []
			for k in n:
				# Angles from just past west, going north first (v small = north); the entry closes the loop on the west side.
				var ang := PI + PI / float(n + 1) + TAU * float(k) / float(n + 1)
				var uv := Vector2(cu + cos(ang) * w * 0.40, TRUNK_V - sin(ang) * hv)
				ring.append(_room(battle, uv, idx, kind))
			rooms.append_array(ring)
			_edge(entry, ring[0])
			for k in range(n - 1):
				_edge(ring[k], ring[k + 1])
			_edge(ring[n - 1], entry)
			exit_id = _room(exit_type, Vector2(u1, TRUNK_V), idx, kind)
			# 1..2 exits: the ring rooms nearest east.
			var order := ring.duplicate()
			order.sort_custom(func(a: int, b: int) -> bool: return g.nodes[a].uv.x > g.nodes[b].uv.x)
			_edge(order[0], exit_id)
			if rng.randf() < 0.5:
				_edge(order[1], exit_id)
			# The chord across the middle: north-most to south-most ring room (a lock candidate).
			var north := ring[0]
			var south := ring[0]
			for id in ring:
				if g.nodes[id].uv.y < g.nodes[north].uv.y:
					north = id
				if g.nodes[id].uv.y > g.nodes[south].uv.y:
					south = id
			if g.edge_between(north, south) == null:
				rec["chord"] = _edge(north, south).id
		&"plaza":
			var r: Vector2i = T.AREA_ROOMS[&"plaza"]
			var n := rng.randi_range(r.x, r.y)
			var c := _room(RunMap.NodeType.CAMPFIRE, Vector2(cu, TRUNK_V), idx, kind)
			rec["plaza_centre"] = c
			var west := _room(battle, Vector2(u0 + w * 0.22, TRUNK_V), idx, kind)
			var east := _room(battle, Vector2(u1 - w * 0.2, TRUNK_V), idx, kind)
			var north := _room(battle, Vector2(cu, TRUNK_V - hv), idx, kind)
			var south := _room(battle, Vector2(cu, TRUNK_V + hv), idx, kind)
			rooms.append_array([c, west, east, north, south])
			_edge(entry, west)
			_edge(west, c)
			_edge(c, east)
			_edge(c, north)
			_edge(c, south)
			rec["spokes"] = {"w": west, "e": east, "n": north, "s": south}
			# Alcoves (dead ends) to reach n rooms: off the north / south spokes, east and west of them.
			var spots: Array = [[north, Vector2(cu - w * 0.28, TRUNK_V - hv * 0.9)], [south, Vector2(cu + w * 0.28, TRUNK_V + hv * 0.9)],
					[north, Vector2(cu + w * 0.28, TRUNK_V - hv * 0.9)], [south, Vector2(cu - w * 0.28, TRUNK_V + hv * 0.9)]]
			for k in mini(n - 5, spots.size()):
				var al := _room(battle, spots[k][1], idx, kind)
				rooms.append(al)
				_edge(spots[k][0], al)
			exit_id = _room(exit_type, Vector2(u1, TRUNK_V), idx, kind)
			_edge(east, exit_id)
		&"gauntlet":
			var r: Vector2i = T.AREA_ROOMS[&"gauntlet"]
			var n := rng.randi_range(r.x, r.y)
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			var b1 := _room(battle, Vector2(u0 + w * 0.22, TRUNK_V), idx, kind)
			var el := _room(RunMap.NodeType.ELITE, Vector2(cu, TRUNK_V), idx, kind)
			rec["elite"] = el
			rooms.append_array([b1, el])
			_edge(entry, b1)
			_edge(b1, el)
			exit_id = _room(exit_type, Vector2(u1, TRUNK_V), idx, kind)
			var last := el
			if n >= 5:
				var b2 := _room(battle, Vector2(u1 - w * 0.2, TRUNK_V), idx, kind)
				rooms.append(b2)
				_edge(el, b2)
				last = b2
			_edge(last, exit_id)
			# Side loop bypassing the elite: b1 -> s1 (-> s2) -> last.
			var loop_n := clampi(n - rooms.size(), 1, 2)
			var prev := b1
			for k in loop_n:
				var t := (float(k) + 1.0) / float(loop_n + 1)
				var s := _room(battle, Vector2(lerpf(u0 + w * 0.22, u1 - w * 0.2, t), TRUNK_V + side * hv), idx, kind)
				rooms.append(s)
				_edge(prev, s)
				prev = s
			_edge(prev, last if last != el else exit_id)
		&"uneven_fork":
			# Short and nasty (2 rooms, the second an ELITE past zone 0) vs long and safe (4 rooms), between the same gates.
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			if idx == 6:
				side = -1.0   # the approach: short route north, long route south (the south center road joins it)
			exit_id = _room(exit_type, Vector2(u1, TRUNK_V), idx, kind)
			var s1 := _room(battle, Vector2(u0 + w * 0.33, TRUNK_V + side * hv * 0.45), idx, kind)
			var s2 := _room(RunMap.NodeType.ELITE if idx >= 2 else battle, Vector2(u0 + w * 0.66, TRUNK_V + side * hv * 0.45), idx, kind)
			if idx >= 2:
				rec["elite"] = s2
			rooms.append_array([s1, s2])
			_edge(entry, s1)
			_edge(s1, s2)
			_edge(s2, exit_id)
			var prev := entry
			var long: Array[int] = []
			for k in 4:
				var t := (float(k) + 1.0) / 5.0
				var bulge := sin(t * PI)
				var l := _room(battle, Vector2(lerpf(u0, u1, t), TRUNK_V - side * hv * (0.35 + 0.65 * bulge)), idx, kind)
				long.append(l)
				rooms.append(l)
				_edge(prev, l)
				prev = l
			_edge(prev, exit_id)
			rec["long"] = long
	rec["exit"] = exit_id
	# North-most / south-most rooms of the area (spur, link and center road anchors).
	var north_id: int = rooms[0]
	var south_id: int = rooms[0]
	for id: int in rooms:
		if g.nodes[id].uv.y < g.nodes[north_id].uv.y:
			north_id = id
		if g.nodes[id].uv.y > g.nodes[south_id].uv.y:
			south_id = id
	rec["north"] = north_id
	rec["south"] = south_id
	return rec

func _fix_content(recs: Array) -> void:
	# The first plaza: SKIP target, its west (approach) spoke is the village; its alcoves hold an elite past zone 0's battles.
	for rec: Dictionary in recs:
		if rec["kind"] == &"plaza":
			g.first_plaza_id = rec["plaza_centre"]
			g.nodes[rec["spokes"]["w"]].type = RunMap.NodeType.SHOP
			break
	# Middle areas (zones 1-2, not the gauntlet / fork which have their own): at most one ELITE each, by weight.
	var shop_placed := false
	for i in range(2, 6):
		var rec: Dictionary = recs[i]
		var plain: Array[int] = []
		for id: int in rec["rooms"]:
			if g.nodes[id].type == RunMap.NodeType.BATTLE and id != rec["north"] and id != rec["south"]:
				plain.append(id)
		_shuffle(plain)
		if rec["elite"] < 0 and not plain.is_empty() and rng.randi_range(0, 99) < 55:
			g.nodes[plain.pop_back()].type = RunMap.NodeType.ELITE
		if not shop_placed and not plain.is_empty() and (i == 3 or rng.randi_range(0, 99) < 30):
			g.nodes[plain.pop_back()].type = RunMap.NodeType.SHOP
			shop_placed = true
	# A second plaza's alcove gets an elite (the "alcove" of 3.2a).
	var plazas := 0
	for rec: Dictionary in recs:
		if rec["kind"] != &"plaza":
			continue
		plazas += 1
		if plazas == 2 and rec["rooms"].size() > 5:
			g.nodes[rec["rooms"][5]].type = RunMap.NodeType.ELITE

## North and south center roads (3.2a CENTER_ROADS). North: from the first plaza's north spoke east to the north-most room of area 4.
## South: from the first plaza's south spoke east to the approach's long route; its middle room is a CAMPFIRE (spur B leaves from it).
## Crossing doors: CENTER_CROSS_LINKS per road to the nearest main-road room below / above. Returns {north: [ids], south: [ids], cross: [edge ids]}.
func _build_center_roads(recs: Array) -> Dictionary:
	var out := {"north": [], "south": [], "cross": []}
	var plaza: Dictionary = {}
	for rec: Dictionary in recs:
		if rec["kind"] == &"plaza":
			plaza = rec
			break
	var n_start: int = plaza["spokes"]["n"]
	var s_start: int = plaza["spokes"]["s"]
	var n_end: int = recs[4]["north"]
	var approach: Dictionary = recs[6]
	var s_end: int = (approach["long"] as Array)[1]
	for road in [["north", n_start, n_end, NORTH_ROAD_V], ["south", s_start, s_end, SOUTH_ROAD_V]]:
		var a: int = road[1]
		var b: int = road[2]
		var ua: float = g.nodes[a].uv.x
		var ub: float = g.nodes[b].uv.x
		var k := rng.randi_range(T.CENTER_ROAD_ROOMS.x, T.CENTER_ROAD_ROOMS.y)
		var ids: Array = out[road[0]]
		var prev := a
		for i in k:
			var t := (float(i) + 1.0) / float(k + 1)
			var wob := rng.randf_range(-0.025, 0.025)
			var type := RunMap.NodeType.BATTLE
			if road[0] == "south" and i == k >> 1:
				type = RunMap.NodeType.CAMPFIRE
			var id := _room(type, Vector2(lerpf(ua, ub, t), float(road[3]) + wob), -1, &"center")
			ids.append(id)
			_edge(prev, id)
			prev = id
		_edge(prev, b)
		# Crossing doors to the main road: the trunk room nearest (in u) each chosen center room, on the road's side of the trunk.
		var picks := ids.duplicate()
		_shuffle(picks)
		var made := 0
		for cid: int in picks:
			if made >= T.CENTER_CROSS_LINKS:
				break
			var best := -1
			var best_d := INF
			for rec: Dictionary in recs.slice(1, 6):
				var cand: int = rec["north"] if road[0] == "north" else rec["south"]
				var d := absf(g.nodes[cand].uv.x - g.nodes[cid].uv.x)
				if d < best_d and g.edge_between(cand, cid) == null and d < 0.08:
					best_d = d
					best = cand
			if best >= 0:
				out["cross"].append(_edge(cid, best).id)
				made += 1
	return out

## Sigil spurs A..C (3.2b): A off the first area's north-most room (north-west), B off the south center road's campfire along the
## south coast, C off the late junction going north. Rooms 1..2 BATTLE, 3 RIVAL_CAMP, 4 CAMPFIRE, 5 MINIBOSS. One LINK each from room
## 2 or 3 to a room at least one zone later.
func _build_spurs(recs: Array, center: Dictionary) -> void:
	var south_ids: Array = center["south"]
	var camp: int = south_ids[south_ids.size() >> 1] if not south_ids.is_empty() else recs[2]["south"]
	for id: int in south_ids:
		if g.nodes[id].type == RunMap.NodeType.CAMPFIRE:
			camp = id
	var forks: Array[int] = [recs[0]["north"], camp, g.late_junction_id]
	# Spurs wind along the coasts so they are long on the fixed land (spec 20..26 spaces): A up from the first area then east along the
	# north coast, B down from the south road's campfire then east along the south coast, C up from the late junction then west along
	# the north coast. Waypoints per room (rooms 1..5), uv.
	var paths: Array = [
		[Vector2(0.12, 0.21), Vector2(0.19, 0.08), Vector2(0.28, 0.05), Vector2(0.37, 0.05), Vector2(0.47, 0.08)],
		[Vector2(0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.0, 0.0), Vector2(0.0, 0.0)],
		[Vector2(0.86, 0.35), Vector2(0.84, 0.20), Vector2(0.79, 0.09), Vector2(0.71, 0.06), Vector2(0.62, 0.07)],
	]
	var cb: Vector2 = g.nodes[camp].uv
	paths[1] = [Vector2(cb.x + 0.04, 0.86), Vector2(cb.x + 0.10, 0.93), Vector2(cb.x + 0.18, 0.94), Vector2(cb.x + 0.26, 0.93),
			Vector2(minf(cb.x + 0.34, 0.9), 0.91)]
	var set_pieces: Array[String] = ["ELITE_PASS", "ELITE_CAVE", "ELITE_FORT"]
	_shuffle(set_pieces)
	var rivals: Array[int] = [0, 1, 2]
	_shuffle(rivals)
	g.rival_spur.resize(3)
	g.rival_camps.resize(3)
	for s in 3:
		var fork := forks[s]
		g.spur_forks.append(fork)
		var biome: StringName = g.spur_biomes[s]
		# Spur difficulty: A easiest, C hardest (3.2b), but capped so a rival spawning on room 3 can walk out of its own spur
		# (rival spec 1.7): B and C leave from deep forks (the south road, the late junction).
		var base_depth: int = mini(g.nodes[fork].depth(), [0, 1, 2][s])
		var rooms: Array[int] = []
		var prev := fork
		for k in T.SPUR_LEN + 1:
			var p: Vector2 = paths[s][k]
			p += Vector2(rng.randf_range(-0.01, 0.01), rng.randf_range(-0.01, 0.01))
			var type := RunMap.NodeType.BATTLE
			match k:
				2: type = RunMap.NodeType.RIVAL_CAMP
				3: type = RunMap.NodeType.CAMPFIRE
				4: type = RunMap.NodeType.MINIBOSS
			var id := _node(type, p, base_depth + k + 1, -1, -1, &"spur", s, biome)
			if type == RunMap.NodeType.MINIBOSS:
				g.nodes[id].site_key = set_pieces[s]
			rooms.append(id)
			_edge(prev, id)
			prev = id
		g.spur_rooms.append(rooms)
		# Rival i's camp is on spur rival_spur[i].
		var rival: int = rivals[s]
		g.rival_spur[rival] = s
		g.rival_camps[rival] = rooms[2]
	# LINKs: A room 3 -> north road room 2 (zone 1); B room 2 -> the south road room after the campfire; C room 2 -> the approach's short route.
	var north_ids: Array = center["north"]
	var link_targets: Array[int] = [
		north_ids[mini(1, north_ids.size() - 1)],
		south_ids[mini(south_ids.find(camp) + 1, south_ids.size() - 1)],
		(recs[6]["rooms"] as Array)[0],
	]
	var link_from: Array[int] = [2, 1, 1]
	for s in 3:
		var a: int = (g.spur_rooms[s] as Array)[link_from[s]]
		var b: int = link_targets[s]
		if g.edge_between(a, b) == null and a != b:
			_edge(a, b, BoardGraph.EdgeKind.LINK)

## Elite spurs (2..3): BATTLE then ELITE, dead ends. One off the HUB (south-west), one south off the approach's long route, the optional
## third south-west off the south road's first room.
func _build_elite_spurs(recs: Array, approach: Dictionary, center: Dictionary) -> void:
	var n := rng.randi_range(T.ELITE_SPURS.x, T.ELITE_SPURS.y)
	var plans: Array = [
		[HUB, Vector2(0.0, 0.70), Vector2(0.04, 0.84)],
		[(approach["long"] as Array)[2], Vector2(0.0, 0.0), Vector2(0.0, 0.0)],
		[center["south"][0], Vector2(0.0, 0.0), Vector2(0.0, 0.0)],
	]
	var lp: Vector2 = g.nodes[(approach["long"] as Array)[2]].uv
	plans[1][1] = Vector2(lp.x, minf(lp.y + 0.10, 0.92))
	plans[1][2] = Vector2(lp.x + 0.02, minf(lp.y + 0.19, 0.96))
	var sp: Vector2 = g.nodes[center["south"][0]].uv
	plans[2][1] = Vector2(sp.x - 0.03, minf(sp.y + 0.10, 0.92))
	plans[2][2] = Vector2(sp.x - 0.07, minf(sp.y + 0.18, 0.96))
	for i in n:
		var from: int = plans[i][0]
		var u: float = (plans[i][1] as Vector2).x
		var depth := _depth_at(u) + 1
		var b1 := _node(RunMap.NodeType.BATTLE, plans[i][1], depth, _zone_at(u), -1, &"elite_spur", 3 + i, _biome_at(u))
		var el := _node(RunMap.NodeType.ELITE, plans[i][2], depth + 1, _zone_at(u), -1, &"elite_spur", 3 + i, _biome_at(u))
		_edge(from, b1)
		_edge(b1, el)

## SHORTCUT per Sigil spur (room 4 campfire -> the fork; opens from room 4), the LIFT (late junction -> HUB; opens from the junction),
## the SKIP gate (HUB -> the first plaza's campfire; locked, 7.4).
func _build_passages() -> void:
	for s in 3:
		var deep: int = (g.spur_rooms[s] as Array)[3]
		var e := _edge(deep, g.spur_forks[s], BoardGraph.EdgeKind.SHORTCUT)
		e.open_side = deep
	var lift := _edge(g.late_junction_id, HUB, BoardGraph.EdgeKind.LIFT)
	lift.open_side = g.late_junction_id
	_edge(HUB, g.first_plaza_id, BoardGraph.EdgeKind.SKIP)

## One DROP (a north road room falls one way into the area below and later) and one HIDDEN road (an area 2 room to the south road).
func _build_drop_and_hidden(recs: Array, center: Dictionary) -> void:
	var north_ids: Array = center["north"]
	var from: int = north_ids[north_ids.size() - 1]
	var to: int = recs[4]["rooms"][0]
	var best_d := INF
	for id: int in recs[4]["rooms"]:
		if id == recs[4]["north"]:
			continue
		var d := absf(g.nodes[id].uv.x - g.nodes[from].uv.x)
		if d < best_d:
			best_d = d
			to = id
	var drop := _edge(from, to, BoardGraph.EdgeKind.DROP)
	drop.open_side = from
	# HIDDEN: an area 2 / 3 room to a south road room with no road between them yet (the crossing doors may have taken the nearest pair).
	var south_ids: Array = center["south"]
	for pair in [[recs[2]["south"], south_ids[0]], [recs[2]["south"], south_ids[mini(1, south_ids.size() - 1)]], [recs[3]["south"], south_ids[0]],
			[recs[1]["south"], south_ids[mini(1, south_ids.size() - 1)]]]:
		if g.edge_between(pair[0], pair[1]) == null and pair[0] != pair[1]:
			_edge(pair[0], pair[1], BoardGraph.EdgeKind.HIDDEN)
			break

## Locks (7.1, 7.3): the SKIP gate always; then LOCKS_TOTAL on LINKs, a ring chord, an elite-spur road and a crossing door, at most one
## per area. Requirement alternatives scale with the lock's depth band.
func _build_locks(recs: Array, center: Dictionary) -> void:
	for e in g.edges:
		if e.kind == BoardGraph.EdgeKind.SKIP:
			_add_lock(e, BoardGraph.LockKind.SKIP, 1)
	var cands: Array = []
	for e in g.edges:
		if e.kind == BoardGraph.EdgeKind.LINK:
			cands.append(e)
	for rec: Dictionary in recs:
		if int(rec["chord"]) >= 0:
			cands.append(g.edges[rec["chord"]])
	for e in g.edges:
		if e.kind == BoardGraph.EdgeKind.ROAD and e.a >= 0 and e.b >= 0 and g.nodes[e.b].area_kind == &"elite_spur" \
				and g.nodes[e.b].type == RunMap.NodeType.ELITE:
			cands.append(e)
	if not (center["cross"] as Array).is_empty():
		cands.append(g.edges[center["cross"][0]])
	_shuffle(cands)
	var want := rng.randi_range(T.LOCKS_TOTAL.x, T.LOCKS_TOTAL.y)
	var used_areas := {}
	for e: BoardGraph.BoardEdge in cands:
		if g.locks.size() - 1 >= want:
			break
		var area: int = g.nodes[e.a].area if e.a >= 0 else -1
		if area >= 0 and used_areas.has(area):
			continue
		if area >= 0:
			used_areas[area] = true
		var band := BoardGraph.band_of(maxi(g.depth_of(e.a), g.depth_of(e.b)))
		var kind := BoardGraph.LockKind.GATE
		var r := rng.randi_range(0, 2)
		if r == 0:
			kind = BoardGraph.LockKind.BARRICADE
		elif r == 1 and band >= 1:
			kind = BoardGraph.LockKind.WARD
		_add_lock(e, kind, band)

## Keys (7.3): each locked gate's key drops from a fight room reachable from the HUB over unlocked roads (so never behind its own lock), at a
## depth <= the lock's + 1, ELITE first. Quests (7.4): the gatekeeper's skip quest asks for a d3..d4 ELITE; each ward's quest for the nearest
## ELITE / MINIBOSS outside it. Both rewards open their lock.
func _place_keys_and_quests() -> void:
	var free := func(x) -> bool: return x.kind == BoardGraph.EdgeKind.ROAD and x.lock_id < 0
	var open_nodes := _reach(g, HUB, free)
	var taken := {}
	for lk: Dictionary in g.locks:
		var depth: int = lk["depth"]
		match int(lk["kind"]):
			BoardGraph.LockKind.GATE:
				var best := _pick_room(open_nodes, taken, depth + 1, [RunMap.NodeType.ELITE, RunMap.NodeType.BATTLE], depth)
				if best >= 0:
					g.key_drops[best] = lk["key"]
					taken[best] = true
			BoardGraph.LockKind.WARD:
				var target := _pick_room(open_nodes, taken, depth + 2, [RunMap.NodeType.ELITE, RunMap.NodeType.MINIBOSS], depth)
				if target >= 0:
					g.quests.append({"id": StringName("q_ward_%d" % int(lk["id"])), "lock": int(lk["id"]),
							"text": "The seal answers to strength. Defeat the %s guarding the road nearby and it will yield." % ("lord" if g.nodes[target].type == RunMap.NodeType.MINIBOSS else "warband"),
							"goal": {"kind": &"clear", "node": target}, "reward": {"kind": &"open_lock", "lock": int(lk["id"])}})
			BoardGraph.LockKind.SKIP:
				var target := _pick_room(open_nodes, taken, 5, [RunMap.NodeType.ELITE], 3)
				if target >= 0:
					g.quests.append({"id": &"q_gatekeeper", "lock": int(lk["id"]),
							"text": "The gatekeeper will open the old road to the plaza once the warband east of here is broken.",
							"goal": {"kind": &"clear", "node": target}, "reward": {"kind": &"open_lock", "lock": int(lk["id"])}})

## A room of one of `types` in `pool`, depth <= max_depth, not in `taken`, closest to `want_depth` (types in order of preference).
func _pick_room(pool: Dictionary, taken: Dictionary, max_depth: int, types: Array, want_depth: int) -> int:
	for t: int in types:
		var best := -1
		for id: int in pool:
			if id == HUB or taken.has(id) or g.nodes[id].type != t or g.nodes[id].depth() > max_depth or g.nodes[id].area_kind == &"castle":
				continue
			if best < 0 or absi(g.nodes[id].depth() - want_depth) < absi(g.nodes[best].depth() - want_depth) 					or (absi(g.nodes[id].depth() - want_depth) == absi(g.nodes[best].depth() - want_depth) and id < best):
				best = id
		if best >= 0:
			return best
	return -1

func _add_lock(e: BoardGraph.BoardEdge, kind: int, band: int) -> void:
	var id := g.locks.size()
	var reqs: Array[Dictionary] = []
	var key := &""
	match kind:
		# The spec's Rogue / Arcane / Divine ranks map to this project's disciplines: nimble hands = ranger, magic = cinder / torrent,
		# brute force = warrior.
		BoardGraph.LockKind.BARRICADE:
			reqs.append({"kind": &"stat", "stat": &"str", "value": T.REQ_STAT_BY_BAND[band]})
			reqs.append({"kind": &"rank", "discipline": &"warrior", "value": T.REQ_RANK_BY_BAND[band] + 1})
			reqs.append({"kind": &"roll", "stat": &"str", "dc_bonus": 2})
		BoardGraph.LockKind.GATE:
			key = StringName("iron_key_r%d" % id)
			reqs.append({"kind": &"item", "item": key})
			reqs.append({"kind": &"rank", "discipline": &"ranger", "value": T.REQ_RANK_BY_BAND[band] + 1})
		BoardGraph.LockKind.WARD:
			reqs.append({"kind": &"rank", "discipline": &"cinder", "value": T.REQ_RANK_BY_BAND[band]})
			reqs.append({"kind": &"rank", "discipline": &"torrent", "value": T.REQ_RANK_BY_BAND[band]})
			reqs.append({"kind": &"quest", "quest": StringName("q_ward_%d" % id)})
		BoardGraph.LockKind.SKIP:
			reqs.append({"kind": &"quest", "quest": &"q_gatekeeper"})
			reqs.append({"kind": &"stat", "stat": &"str", "value": T.REQ_STAT_BY_BAND[2] + 1})
	g.locks.append({"id": id, "kind": kind, "edge": e.id, "depth": maxi(g.depth_of(e.a), g.depth_of(e.b)), "reqs": reqs, "key": key})
	e.lock_id = id

## Castle elite layers and the boss, as map_generator.gd builds them: CASTLE_ELITES nodes per layer, edges between consecutive layers,
## the gate -> every layer 1 elite, the last layer -> boss, plus a second route from the layer below it.
func _build_castle() -> void:
	var layer_ids: Array = []
	var depth := T.TRUNK_DEPTH
	for li in RunTuning.CASTLE_ELITES.size():
		var n: int = RunTuning.CASTLE_ELITES[li]
		var ids: Array[int] = []
		var cols := _castle_cols(n)
		for c: int in cols:
			var id := _node(RunMap.NodeType.ELITE, Vector2(1.0, TRUNK_V), depth + li, 2, -1, &"castle", -1, _trunk_biomes[2])
			g.nodes[id].uv = Vector2(-1.0, -1.0)   # the castle places them on its wards
			g.nodes[id].layer = RunTuning.LAYERS + li
			g.nodes[id].col = c
			ids.append(id)
		layer_ids.append(ids)
	var boss := _node(RunMap.NodeType.BOSS, Vector2(1.0, TRUNK_V), depth + layer_ids.size(), 2, -1, &"castle", -1, _trunk_biomes[2])
	g.nodes[boss].uv = Vector2(-1.0, -1.0)
	g.nodes[boss].layer = RunTuning.BOSS_LAYER
	g.nodes[boss].col = (RunTuning.COLUMNS - 1) >> 1
	g.boss_id = boss
	for id: int in layer_ids[0]:
		_edge(g.castle_gate_id, id)
	for li in range(layer_ids.size() - 1):
		var from: Array = layer_ids[li]
		var to: Array = layer_ids[li + 1]
		# Each node links to the nearest column(s) above; every upper node gets at least one.
		for a: int in from:
			var best: int = to[0]
			for b: int in to:
				if absi(g.nodes[b].col - g.nodes[a].col) < absi(g.nodes[best].col - g.nodes[a].col):
					best = b
			if g.edge_between(a, best) == null:
				_edge(a, best)
		for b: int in to:
			if g.node_edges(b).size() == 0:
				_edge(from[0], b)
	for id: int in layer_ids[layer_ids.size() - 1]:
		_edge(id, boss)
	if layer_ids.size() >= 2:
		var below: Array = layer_ids[layer_ids.size() - 2]
		_edge(below[rng.randi() % below.size()], boss)

static func _castle_cols(n: int) -> Array[int]:
	var cols: Array[int] = []
	if n <= 1:
		cols.append((RunTuning.COLUMNS - 1) >> 1)
		return cols
	for k in n:
		var c := roundi(float(k) * float(RunTuning.COLUMNS - 1) / float(n - 1))
		if not cols.has(c):
			cols.append(c)
	return cols

## Even density along the trunk: rank every placed room by u and move it EVEN_U of the way to its quantile (ties by id, so deterministic).
## The castle gate stays at u 1.
func _even_u() -> void:
	var ids: Array[int] = []
	for n in g.nodes:
		if n.uv.x >= 0.0 and n.id != g.castle_gate_id:
			ids.append(n.id)
	ids.sort_custom(func(a: int, b: int) -> bool:
		var ua: float = g.nodes[a].uv.x
		var ub: float = g.nodes[b].uv.x
		return ua < ub if ua != ub else a < b)
	var n := ids.size()
	for k in n:
		var q := (float(k) + 0.5) / float(n) * 0.97
		var node = g.nodes[ids[k]]
		node.uv.x = lerpf(node.uv.x, q, T.EVEN_U)

## Spread pass: a few steps of a force layout on the designed anchors (no random numbers). Every pair of rooms closer than RELAX_SPACING
## pushes apart, every road pulls its ends towards RELAX_SPACING, the land edges (u 0..1, v 0.04..0.96) hold them in. The HUB (not a node)
## and the castle gate stay put, so the trunk still runs west to east; the shapes keep their order because the steps are small.
func _relax() -> void:
	var ids: Array[int] = []
	for n in g.nodes:
		if n.uv.x >= 0.0 and n.id != g.castle_gate_id:
			ids.append(n.id)
	var sx := T.RELAX_U_SCALE
	var target := T.RELAX_SPACING
	for step in T.RELAX_STEPS:
		var move := {}
		for id in ids:
			move[id] = Vector2.ZERO
		for i in ids.size():
			var a: int = ids[i]
			var pa: Vector2 = g.nodes[a].uv
			for j in range(i + 1, ids.size()):
				var b: int = ids[j]
				var d := (g.nodes[b].uv - pa) * Vector2(sx, 1.0)
				var len := d.length()
				if len < target and len > 0.0001:
					var push := d / len * (target - len) * 0.5
					move[a] -= push
					move[b] += push
		for e in g.edges:
			if not e.is_road() or e.a == HUB or e.b == HUB or g.nodes[e.a].uv.x < 0.0 or g.nodes[e.b].uv.x < 0.0:
				continue
			var d := (g.nodes[e.b].uv - g.nodes[e.a].uv) * Vector2(sx, 1.0)
			var len := d.length()
			if len > target * T.ROAD_MAX_SPAN and len > 0.0001:
				var pull := d / len * (len - target * T.ROAD_MAX_SPAN) * T.ROAD_PULL
				if move.has(e.a):
					move[e.a] += pull
				if move.has(e.b):
					move[e.b] -= pull
		for id in ids:
			var m: Vector2 = move[id] * T.RELAX_RATE
			var p: Vector2 = g.nodes[id].uv + Vector2(m.x / sx, m.y)
			g.nodes[id].uv = Vector2(clampf(p.x, 0.0, 0.99), clampf(p.y, 0.04, 0.96))

## RunMap adapter (3.5): every road edge in the lower-id end's next_ids (HUB edges only as layers[0]), layers by u band, col by v.
func _build_adapter() -> void:
	var hub_next: Array[int] = []
	for e in g.edges:
		if not e.is_road():
			continue
		if e.a == HUB or e.b == HUB:
			hub_next.append(e.other(HUB))
			continue
		var lo := mini(e.a, e.b)
		var hi := maxi(e.a, e.b)
		g.nodes[lo].next_ids.append(hi)
	g.layers.clear()
	for l in RunTuning.BOSS_LAYER + 1:
		g.layers.append([] as Array[int])
	for n in g.nodes:
		if n.area_kind == &"castle":
			(g.layers[n.layer] as Array[int]).append(n.id)
			continue
		n.col = clampi(roundi(n.uv.y * float(RunTuning.COLUMNS - 1)), 0, RunTuning.COLUMNS - 1)
		if hub_next.has(n.id):
			n.layer = 0
		elif n.id == g.castle_gate_id:
			n.layer = RunTuning.LAYERS - 1
		else:
			n.layer = clampi(1 + floori(n.uv.x * float(RunTuning.LAYERS - 2)), 1, RunTuning.LAYERS - 2)
		(g.layers[n.layer] as Array[int]).append(n.id)
	# Empty castle layers past CASTLE_ELITES (none today) would break castle_elite_ids(); trim to the boss layer.
	while g.layers.size() > RunTuning.BOSS_LAYER + 1:
		g.layers.pop_back()

# --- validation (3.7, data only) ------------------------------------------------------------------------------------------

## Problems as text, [] = valid.
static func validate(gr: BoardGraph) -> Array[String]:
	var out: Array[String] = []
	# Free path: only unlocked ROAD edges (no LINK lock, HIDDEN, passages).
	var free := func(e) -> bool: return e.kind == BoardGraph.EdgeKind.ROAD and e.lock_id < 0
	if not _reach(gr, HUB, free).has(gr.castle_gate_id):
		out.append("no free path HUB -> CASTLE_GATE")
	# Every node from the HUB over ROAD + LINK (locks openable).
	var roads := func(e) -> bool: return e.kind == BoardGraph.EdgeKind.ROAD or e.kind == BoardGraph.EdgeKind.LINK
	var seen := _reach(gr, HUB, roads)
	for n in gr.nodes:
		if not seen.has(n.id):
			out.append("node %d (%s) not reachable over roads" % [n.id, n.area_kind])
	# Archetypes: zone pairs distinct, PLAZA at most PLAZA_MAX.
	var plazas := 0
	var pairs := {}
	for a: Dictionary in gr.areas:
		if a["kind"] == &"plaza":
			plazas += 1
	for z in 3:
		var k0: StringName = gr.areas[z * 2]["kind"]
		var k1: StringName = gr.areas[z * 2 + 1]["kind"]
		var key := "%s+%s" % [mini(T.ARCHETYPES.find(k0), T.ARCHETYPES.find(k1)), maxi(T.ARCHETYPES.find(k0), T.ARCHETYPES.find(k1))]
		if pairs.has(key):
			out.append("zone %d repeats archetype pair %s / %s" % [z, k0, k1])
		pairs[key] = true
	if plazas > T.PLAZA_MAX:
		out.append("%d plazas (max %d)" % [plazas, T.PLAZA_MAX])
	# Spurs: one MINIBOSS dead end (only road: back along the spur), one RIVAL_CAMP, a CAMPFIRE.
	var mb_free := 0
	var strict := func(e) -> bool: return e.kind == BoardGraph.EdgeKind.ROAD and e.lock_id < 0
	var strict_seen := _reach(gr, HUB, strict)
	for s in gr.spur_rooms.size():
		var rooms: Array = gr.spur_rooms[s]
		var types := {}
		for id: int in rooms:
			types[gr.nodes[id].type] = int(types.get(gr.nodes[id].type, 0)) + 1
		if int(types.get(RunMap.NodeType.MINIBOSS, 0)) != 1 or int(types.get(RunMap.NodeType.RIVAL_CAMP, 0)) != 1 \
				or int(types.get(RunMap.NodeType.CAMPFIRE, 0)) < 1:
			out.append("spur %d content %s" % [s, str(types)])
		var mb: int = rooms[rooms.size() - 1]
		var road_n := 0
		for e in gr.node_edges(mb):
			if e.is_road():
				road_n += 1
		if road_n != 1:
			out.append("spur %d MINIBOSS has %d roads (dead end wants 1)" % [s, road_n])
		if strict_seen.has(mb):
			mb_free += 1
	if mb_free < 2:
		out.append("only %d MINIBOSS reachable without locks / hidden / skip / drop" % mb_free)
	for e in gr.edges:
		if e.kind == BoardGraph.EdgeKind.SHORTCUT:
			var s := -1
			for k in gr.spur_rooms.size():
				if (gr.spur_rooms[k] as Array).has(e.open_side):
					s = k
			if s < 0 or (gr.spur_rooms[s] as Array).find(e.open_side) != 3:
				out.append("shortcut %d open side %d is not the deep end" % [e.id, e.open_side])
	# Keys / quests: a gate's key must be reachable without its own lock (the key itself is placed by B6; here: the lock's near side).
	for lk: Dictionary in gr.locks:
		var e: BoardGraph.BoardEdge = gr.edges[lk["edge"]]
		if e.kind == BoardGraph.EdgeKind.SKIP:
			continue
		var without := func(x) -> bool: return (x.kind == BoardGraph.EdgeKind.ROAD or x.kind == BoardGraph.EdgeKind.LINK) and x.id != e.id
		var r := _reach(gr, HUB, without)
		if not r.has(e.a) and not r.has(e.b):
			out.append("lock %d: neither side reachable without it" % lk["id"])
	for lk: Dictionary in gr.locks:
		if int(lk["kind"]) == BoardGraph.LockKind.GATE and not gr.key_drops.values().has(lk["key"]):
			out.append("lock %d: no key placed" % lk["id"])
	if gr.layers.size() != RunTuning.BOSS_LAYER + 1 or not (gr.layers[RunTuning.LAYERS - 1] as Array).has(gr.castle_gate_id):
		out.append("adapter layers broken")
	return out

## Node ids reachable from `from` over edges where ok.call(edge) is true (both ways).
static func _reach(gr: BoardGraph, from: int, ok: Callable) -> Dictionary:
	var seen := {from: true}
	var stack: Array[int] = [from]
	while not stack.is_empty():
		var cur: int = stack.pop_back()
		for e in gr.edges:
			if (e.a != cur and e.b != cur) or not ok.call(e):
				continue
			var o := e.other(cur)
			if not seen.has(o):
				seen[o] = true
				stack.append(o)
	return seen
