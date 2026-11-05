extends RefCounted
## Step 5a: terrain-aware A* for the RunMap edges. Pure logic (RefCounted), no nodes, no class_name (use preload). No voxel changes.
## Input: the flattened island terrain (heights_vox, land, water, biomes, region_kinds), the RunMap (read-only) and the layout of the
## placed sites (rooms = footprints). Output per edge: the cell list door to door + a class, in the road structure run_map_view reads.
## Castle outer wall (terrain meta "wall_cells", from scripts/world/overworld_castle_wall.gd): wall cells are never entered, an opening only by
## the paths of its own Layer 1 elite (owner approved, prompt pack v4.1 C9 Q5). No meta = no change.
## Entry zones (terrain meta "entry_zones", from the castle): stepping into a zone near where earlier paths stepped in costs ENTRY_REUSE_COST
## per earlier entry, so the paths into a castle ward spread over its ways in. No meta = no change.
## Search: 4-direction A* over (cell, heading), all door cells of the from footprint are start states, all door cells of the to
## footprint are goals, so the best door pair is found by the search itself.
## Class: always TRAIL (the wide ROAD class is no longer assigned). Routing order is unchanged,
## each shortest centre-to-centre first, ties by (from_id, to_id), so later paths merge into earlier ones.
## Costs (data/world/overworld_paths.gd): step 1; rise per voxel (small cheap, stair expensive); rise above MAX_STAIR_RISE forbidden in
## the strict pass; water never entered cell by cell, only crossed by a straight bridge move of <= MAX_BRIDGE_SPAN cells; forest / rock
## terms; turn penalty; cells of earlier paths cost REUSE_MULT; other nodes' footprints are blocked, their ring costs extra.
## Passes per edge, first that finds a path wins: 0 strict (local box, then whole grid), 1 long rises allowed (kind LONG, step 5c
## turns them into tunnels / switchbacks), 2 long bridges too. An edge no pass routes keeps the old corridor road (flag "fallback").
## Road dictionary (superset of OverworldLayout.roads): {from_id, to_id, cells, points, class, kinds, rises, cost, fallback}.
## cells run door cell (inside the from footprint) .. door cell (inside the to footprint), every step one orthogonal cell, bridge cells
## included. kinds / rises are parallel to cells: kind of the step INTO that cell (KIND_*), height change in voxels.
## No random numbers: same terrain + RunMap + sites = same paths.
const Cfg = preload("res://data/world/overworld_paths.gd")
const Style = preload("res://data/world/overworld_style.gd")
const RunMapScript = preload("res://scripts/world/run_map.gd")
const DebugScript = preload("res://scripts/world/debug/overworld_debug.gd")

const START_ID := -1
## Index = direction; d ^ 1 is the opposite (same order as OverworldLayout.DIRS).
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const CLASS_ROAD := 0
const CLASS_TRAIL := 1
const CLASS_NAMES: Array[String] = ["ROAD", "TRAIL"]
const KIND_FLAT := 0
const KIND_STAIR := 1
const KIND_BRIDGE := 2
const KIND_LONG := 3
const KIND_NAMES: Array[String] = ["flat", "stair", "bridge", "long"]

var nx := 0
var nz := 0
var x0 := 0
var z0 := 0
var build_ms := 0.0
var seed_used := 0
## Routed roads in routing order (roads first, then trails). One per RunMap edge (+ START -> each layer-0 node).
var roads: Array = []
## Per road, same order: {from_id, to_id, class, len, cost, ms, expanded, pass, box, stairs, bridges, bridge_cells, long_cells, fallback}.
var edges: Array = []
## Vector2i(from_id, to_id) of every edge that has no road at all (not even the old corridor).
var failed: Array[Vector2i] = []
## node id -> Array[Vector3i(x, z, side)]: door cell + outward side (DIRS index) of every road end.
var doors := {}
var bounds := Rect2()
var dbg := DebugScript.new()
## Edges routed so far / to route in the build running now (read by the loading screen from another thread; display only).
static var progress_done := 0
static var progress_total := 0

var _rooms := {}
var _h := PackedInt32Array()
var _land := PackedByteArray()
var _water := PackedByteArray()
var _fp := PackedInt32Array()      # node id + 2 of the footprint the cell is in, 0 = none
var _ring := PackedInt32Array()    # node id + 2 of the footprint whose ring (FOREIGN_RING_CELLS) the cell is in, 0 = none
var _extra := PackedFloat32Array() # per cell terrain term (forest, rock)
var _used := PackedByteArray()     # 0 = no path, 1 = a road, 2 = a trail uses the cell
var _door_uses := {}               # Vector2i door cell -> paths that leave by it
var _zone := PackedInt32Array()    # entry zone id per cell (terrain meta "entry_zones"), empty = none
var _wall := PackedInt32Array()    # castle outer wall per cell (terrain meta "wall_cells"): 0 free, -1 barrier, id + 2 = opening of elite id
var _wall_owners := {}             # elite ids that own an opening
var _entry_uses := {}              # cell index -> earlier paths that stepped into its zone at that cell
var _board := false
var _relaxed := false              # dice board: a detour re-route with the plain costs (no lane cost, no reuse penalty)
var _reuse_mult := Cfg.REUSE_MULT  # dice board (map.is_board()): Cfg.BOARD_REUSE_MULT, roads keep apart instead of merging


## `t` = OverworldTerrain.Terrain (island mode, after OverworldFlatten), `map` = RunMap, `layout` = OverworldLayout of the sites
## (rooms + the old roads, kept as the fallback). Changes nothing; call apply_to(layout) to swap the layout's roads.
static func route(t: Object, map: RefCounted, layout: RefCounted, p_seed: int) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/world/overworld_paths.gd") as GDScript).new()
	r.seed_used = p_seed
	r.dbg.stage_begin("paths")
	r._run(t, map, layout)
	r.dbg.stage_end("paths")
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r


## Replaces layout.roads / doors / bounds / failed with this result. node_pos, rooms, door_candidates and traits stay.
func apply_to(layout: RefCounted) -> void:
	layout.roads = roads
	layout.doors = doors
	layout.bounds = bounds
	layout.failed = failed


# --- public read API ------------------------------------------------------------------------------------------------------

## Edges routed by A* (not the fallback corridor).
func routed_count() -> int:
	var n := 0
	for e in edges:
		if not bool(e["fallback"]):
			n += 1
	return n


## One line per edge: class, length, cost, what the path crosses, which pass found it, search size and time.
func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var total_ms := 0.0
	for e in edges:
		total_ms += float(e["ms"])
		out.append("path %d -> %d %s len %d cost %.1f stairs %d bridges %d (%d cells) long %d, pass %d %s, %d expanded, %.2f ms%s" % [
				e["from_id"], e["to_id"], CLASS_NAMES[int(e["class"])], e["len"], e["cost"], e["stairs"], e["bridges"], e["bridge_cells"],
				e["long_cells"], e["pass"], e["box"], e["expanded"], e["ms"], "  FALLBACK (old corridor)" if bool(e["fallback"]) else ""])
	out.append("paths: %d edges, %d routed by A*, %d failed, A* %.1f ms total" % [edges.size(), routed_count(), failed.size(), total_ms])
	return out


func content_hash() -> String:
	var flat: Array = []
	for r in roads:
		flat.append([r["from_id"], r["to_id"], r["class"], r["cells"], r["kinds"], r["rises"], r["fallback"]])
	flat.append(failed)
	return DebugScript.hash_variant(flat)


## Rule violations re-checked from the terrain arrays and the layout. Empty = all rules hold. Fallback roads are reported, not checked.
func check(t: Object, map: RefCounted) -> Array[String]:
	var bad: Array[String] = []
	for r in roads:
		var a: int = r["from_id"]
		var b: int = r["to_id"]
		var tag := "%d -> %d: " % [a, b]
		if bool(r["fallback"]):
			bad.append(tag + "no A* path, old corridor kept")
			continue
		var cells: Array[Vector2i] = r["cells"]
		var kinds: PackedByteArray = r["kinds"]
		var cls := _class_for(map, a, b)
		if int(r["class"]) != cls:
			bad.append(tag + "class %s, expected %s" % [CLASS_NAMES[int(r["class"])], CLASS_NAMES[cls]])
		var ra: Rect2i = _rooms[a]
		var rb: Rect2i = _rooms[b]
		if cells.size() < 3 or not ra.has_point(cells[0]) or not rb.has_point(cells[cells.size() - 1]):
			bad.append(tag + "does not run door to door")
			continue
		for i in cells.size():
			var c: Vector2i = cells[i]
			var ix := c.x - x0
			var iz := c.y - z0
			if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
				bad.append(tag + "cell (%d,%d) outside the grid" % [c.x, c.y])
				continue
			var ci := iz * nx + ix
			if i > 0:
				var d := c - cells[i - 1]
				if absi(d.x) + absi(d.y) != 1:
					bad.append(tag + "step %d is not one orthogonal cell" % i)
			var f := _fp[ci]
			if f != 0 and not ((i == 0 and f == a + 2) or (i == cells.size() - 1 and f == b + 2)):
				bad.append(tag + "cell (%d,%d) inside the footprint of node %d" % [c.x, c.y, f - 2])
			if _land[ci] == 0 and _water[ci] == 0:
				bad.append(tag + "cell (%d,%d) is not land" % [c.x, c.y])
			if _water[ci] == 1 and kinds[i] != KIND_BRIDGE:
				bad.append(tag + "water cell (%d,%d) without a bridge" % [c.x, c.y])
			if _water[ci] == 0 and kinds[i] == KIND_BRIDGE:
				bad.append(tag + "dry cell (%d,%d) marked bridge" % [c.x, c.y])
		# Bridge runs: straight, <= the relaxed span, dry banks of similar height.
		var b0 := 1
		while b0 < cells.size():
			if kinds[b0] != KIND_BRIDGE:
				b0 += 1
				continue
			var b1 := b0
			while b1 + 1 < cells.size() and kinds[b1 + 1] == KIND_BRIDGE:
				b1 += 1
			var dir := cells[b0] - cells[b0 - 1]
			if b1 + 1 >= cells.size() or cells[b1 + 1] - cells[b1] != dir:
				bad.append(tag + "bridge at step %d is not straight / has no far bank" % b0)
			for bk in range(b0 + 1, b1 + 1):
				if cells[bk] - cells[bk - 1] != dir:
					bad.append(tag + "bridge at step %d turns" % b0)
					break
			if b1 - b0 + 1 > Cfg.MAX_BRIDGE_SPAN_RELAXED:
				bad.append(tag + "bridge span %d > %d" % [b1 - b0 + 1, Cfg.MAX_BRIDGE_SPAN_RELAXED])
			if b1 + 1 < cells.size():
				var h0 := _h[(cells[b0 - 1].y - z0) * nx + (cells[b0 - 1].x - x0)]
				var h1 := _h[(cells[b1 + 1].y - z0) * nx + (cells[b1 + 1].x - x0)]
				if absi(h1 - h0) > Cfg.BRIDGE_MAX_DH:
					bad.append(tag + "bridge banks differ by %d voxels" % absi(h1 - h0))
			b0 = b1 + 1
		var rises: PackedInt32Array = r["rises"]
		for i2 in cells.size():
			var ar := absi(rises[i2])
			if ar > Cfg.TUNNEL_MAX_RISE or (ar > Cfg.MAX_STAIR_RISE and kinds[i2] != KIND_LONG):
				bad.append(tag + "rise %d at step %d" % [ar, i2])
	return bad


# --- build ----------------------------------------------------------------------------------------------------------------

@warning_ignore("integer_division")
func _run(t: Object, map: RefCounted, layout: RefCounted) -> void:
	nx = t.nx
	nz = t.nz
	x0 = t.x0
	z0 = t.z0
	var total := nx * nz
	_h = t.heights_vox
	_land = t.land
	_water = t.water
	_rooms = layout.rooms
	_reuse_mult = Cfg.BOARD_REUSE_MULT if map.has_method("is_board") else Cfg.REUSE_MULT
	_board = map.has_method("is_board")
	if t.has_meta("entry_zones") and (t.get_meta("entry_zones") as PackedInt32Array).size() == total:
		_zone = t.get_meta("entry_zones")
	if t.has_meta("wall_cells") and (t.get_meta("wall_cells") as PackedInt32Array).size() == total:
		_wall = t.get_meta("wall_cells")
		for i in total:
			if _wall[i] >= 2:
				_wall_owners[_wall[i] - 2] = true
	var ids: Array = _rooms.keys()
	ids.sort()
	_fp.resize(total)
	_ring.resize(total)
	_used.resize(total)
	_extra.resize(total)
	for id in ids:
		var id_i: int = id
		var r: Rect2i = _rooms[id_i]
		for z in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz:
					_fp[iz * nx + ix] = id_i + 2
	for id in ids:
		var id_i: int = id
		var g: Rect2i = (_rooms[id_i] as Rect2i).grow(Cfg.FOREIGN_RING_CELLS)
		for z in range(g.position.y, g.end.y):
			for x in range(g.position.x, g.end.x):
				var ix := x - x0
				var iz := z - z0
				if ix >= 0 and iz >= 0 and ix < nx and iz < nz and _fp[iz * nx + ix] == 0 and _ring[iz * nx + ix] == 0:
					_ring[iz * nx + ix] = id_i + 2
	var biomes: PackedByteArray = t.biomes
	var kinds: PackedByteArray = t.region_kinds
	for i in total:
		var e := 0.0
		if biomes.size() == total:
			if biomes[i] == Style.FOREST:
				e += Cfg.FOREST_COST
			elif biomes[i] == Style.ROCK:
				e += Cfg.ROCK_COST
		if kinds.size() == total and kinds[i] == Style.REGION_DEEP_FOREST:
			e += Cfg.DEEP_FOREST_EXTRA
		_extra[i] = e
	# Edges: every RunMap edge plus START -> each layer-0 node, roads before trails, short before long, then by ids.
	var list: Array[Dictionary] = []
	for n in map.nodes:
		var from_id: int = n.id
		for nid in n.next_ids:
			var to_id: int = nid
			list.append({"a": from_id, "b": to_id})
	for nid in map.layers[0]:
		var to_id0: int = nid
		list.append({"a": START_ID, "b": to_id0})
	for e in list:
		var ca := _centre(_rooms[e["a"]])
		var cb := _centre(_rooms[e["b"]])
		e["cls"] = _class_for(map, e["a"], e["b"])
		e["len"] = absi(ca.x - cb.x) + absi(ca.y - cb.y)
	list.sort_custom(func(p: Dictionary, q: Dictionary) -> bool:
		if p["cls"] != q["cls"]:
			return p["cls"] < q["cls"]
		if p["len"] != q["len"]:
			return p["len"] < q["len"]
		if p["a"] != q["a"]:
			return p["a"] < q["a"]
		return p["b"] < q["b"])
	var old := {}
	for r in layout.roads:
		old[Vector2i(r["from_id"], r["to_id"])] = r
	progress_total = list.size()
	progress_done = 0
	for e in list:
		progress_done += 1
		var a: int = e["a"]
		var b: int = e["b"]
		var cls: int = e["cls"]
		var t0 := Time.get_ticks_usec()
		var res := _route_edge(a, b, cls)
		# Dice board: keeping roads apart can send one on a huge detour. Past BOARD_DETOUR_MAX x the straight distance (+ BOARD_DETOUR_PAD)
		# it is routed again with the plain costs (may run beside / share an earlier road) and the shorter one is kept: a max road length.
		if _board and not res.is_empty():
			var straight := _centre(_rooms[a]) - _centre(_rooms[b])
			var limit := float(absi(straight.x) + absi(straight.y)) * Cfg.BOARD_DETOUR_MAX + Cfg.BOARD_DETOUR_PAD
			if float((res["path"] as Array).size()) > limit:
				var keep := _reuse_mult
				_reuse_mult = 1.0
				_relaxed = true
				var res2 := _route_edge(a, b, cls)
				_reuse_mult = keep
				_relaxed = false
				if not res2.is_empty() and (res2["path"] as Array).size() < (res["path"] as Array).size():
					res = res2
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		var road := {}
		var fallback := false
		if not res.is_empty():
			var path: Array[Vector2i] = res["path"]
			road = _make_road(a, b, cls, path, float(res["cost"]), false)
			_mark_used(path, cls)
			_mark_entries(path)
		else:
			var key := Vector2i(a, b)
			if old.has(key):
				var oc: Array[Vector2i] = (old[key] as Dictionary)["cells"]
				road = _make_road(a, b, cls, oc, 0.0, true)
				fallback = true
				push_warning("OverworldPaths: no A* path for edge %d -> %d, old corridor kept" % [a, b])
			else:
				failed.append(Vector2i(a, b))
				push_warning("OverworldPaths: no path and no corridor for edge %d -> %d" % [a, b])
		if road.is_empty():
			continue
		roads.append(road)
		var kinds_r: PackedByteArray = road["kinds"]
		var st := 0
		var br := 0
		var brc := 0
		var lg := 0
		for i in kinds_r.size():
			if kinds_r[i] == KIND_STAIR:
				st += 1
			elif kinds_r[i] == KIND_LONG:
				lg += 1
			elif kinds_r[i] == KIND_BRIDGE:
				brc += 1
				if i == 0 or kinds_r[i - 1] != KIND_BRIDGE:
					br += 1
		edges.append({"from_id": a, "to_id": b, "class": cls, "len": (road["cells"] as Array).size(), "cost": road["cost"], "ms": ms,
				"expanded": int(res.get("expanded", 0)), "pass": int(res.get("pass", -1)), "box": String(res.get("box", "-")),
				"stairs": st, "bridges": br, "bridge_cells": brc, "long_cells": lg, "fallback": fallback})
	_collect_doors()
	_compute_bounds()


## Path of one edge, {} when no pass finds one. {path, cost, expanded, pass, box}.
func _route_edge(a: int, b: int, cls: int) -> Dictionary:
	var ra: Rect2i = _rooms[a]
	var rb: Rect2i = _rooms[b]
	var grid := Rect2i(x0, z0, nx, nz)
	var local := ra.merge(rb).grow(Cfg.BOX_PAD).intersection(grid)
	var passes: Array[Vector2i] = [
		Vector2i(Cfg.MAX_STAIR_RISE, Cfg.MAX_BRIDGE_SPAN),
		Vector2i(Cfg.TUNNEL_MAX_RISE, Cfg.MAX_BRIDGE_SPAN),
		Vector2i(Cfg.TUNNEL_MAX_RISE, Cfg.MAX_BRIDGE_SPAN_RELAXED),
	]
	var expanded := 0
	for pi in passes.size():
		for bi in 2:
			if bi == 1 and local == grid:
				continue
			var res := _search(a, b, passes[pi].x, passes[pi].y, local if bi == 0 else grid)
			expanded += int(res.get("expanded", 0))
			if res.has("path"):
				res["expanded"] = expanded
				res["pass"] = pi
				res["box"] = "local" if bi == 0 else "grid"
				return res
	return {}


## A* from every door cell of `a` to every door cell of `b`, inside `box` (world cells). {} = no path, else {path, cost, expanded}.
@warning_ignore("integer_division")
func _search(a_id: int, b_id: int, rise_max: int, span_max: int, box: Rect2i) -> Dictionary:
	var ra: Rect2i = _rooms[a_id]
	var rb: Rect2i = _rooms[b_id]
	var bx0 := box.position.x - x0
	var bz0 := box.position.y - z0
	var bx1 := box.end.x - 1 - x0
	var bz1 := box.end.y - 1 - z0
	var rbx0 := rb.position.x - x0
	var rbx1 := rb.end.x - 1 - x0
	var rbz0 := rb.position.y - z0
	var rbz1 := rb.end.y - 1 - z0
	var hmin := Cfg.STEP_COST * minf(1.0, _reuse_mult)
	var states := nx * nz * 4
	var g := PackedFloat32Array()
	g.resize(states)
	g.fill(INF)
	var parent := PackedInt32Array()
	parent.resize(states)
	var closed := PackedByteArray()
	closed.resize(states)
	# Goals: door cells of b with the entry directions they accept (a door on side s is entered moving in direction s ^ 1).
	var goal := {}
	for side in 4:
		for c in _edge_cells(rb, side):
			var ci := (c.y - z0) * nx + (c.x - x0)
			goal[ci] = int(goal.get(ci, 0)) | (1 << (side ^ 1))
	var heap := _Heap.new()
	for side in 4:
		for c in _edge_cells(ra, side):
			var e := c + DIRS[side]
			var ex := e.x - x0
			var ez := e.y - z0
			if ex < bx0 or ex > bx1 or ez < bz0 or ez > bz1:
				continue
			var ei := ez * nx + ex
			var ci := (c.y - z0) * nx + (c.x - x0)
			if not _walk(ei) or absi(_h[ei] - _h[ci]) > rise_max:
				continue
			if not _wall.is_empty() and not _wall_step_ok(ci, ei, a_id, b_id):
				continue
			var key := ei * 4 + side
			var g0 := Cfg.DOOR_REUSE_COST * float(int(_door_uses.get(c, 0)))
			g[key] = g0
			parent[key] = -1
			var dx0 := maxi(maxi(rbx0 - ex, ex - rbx1), 0)
			var dz0 := maxi(maxi(rbz0 - ez, ez - rbz1), 0)
			heap.push(g0 + float(dx0 + dz0) * hmin, key)
	# Per-step lookups hoisted out of the loop: rise cost by |dh| (every |dh| the loop prices is <= rise_max) and the DIRS components.
	var rise_tab := PackedFloat64Array()
	rise_tab.resize(rise_max + 1)
	for a in rise_max + 1:
		rise_tab[a] = _rise_cost(a)
	var ddx := PackedInt32Array([DIRS[0].x, DIRS[1].x, DIRS[2].x, DIRS[3].x])
	var ddz := PackedInt32Array([DIRS[0].y, DIRS[1].y, DIRS[2].y, DIRS[3].y])
	var goal_key := -1
	var expanded := 0
	while not heap.is_empty():
		var key := heap.pop()
		if closed[key] == 1:
			continue
		closed[key] = 1
		expanded += 1
		var pd := key & 3
		var idx := key >> 2
		if _fp[idx] == b_id + 2 and ((int(goal.get(idx, 0)) >> pd) & 1) == 1:
			goal_key = key
			break
		var ix := idx % nx
		var iz := idx / nx
		var cur_g: float = g[key]
		var cur_h := _h[idx]
		for d in 4:
			if d == (pd ^ 1):
				continue
			var jx := ix + ddx[d]
			var jz := iz + ddz[d]
			if jx < bx0 or jx > bx1 or jz < bz0 or jz > bz1:
				continue
			var j := jz * nx + jx
			var add := 0.0
			if _fp[j] != 0:
				# Only a door of the goal footprint, entered the right way.
				if _fp[j] != b_id + 2 or ((int(goal.get(j, 0)) >> d) & 1) == 0:
					continue
				var ar0 := absi(_h[j] - cur_h)
				if ar0 > rise_max:
					continue
				add = Cfg.STEP_COST + rise_tab[ar0]
			elif _water[j] == 1:
				# Bridge: straight over 1..span_max water cells onto dry land.
				var span := 0
				var kx := jx
				var kz := jz
				while kx >= bx0 and kx <= bx1 and kz >= bz0 and kz <= bz1 and _water[kz * nx + kx] == 1:
					span += 1
					if span > span_max:
						break
					kx += ddx[d]
					kz += ddz[d]
				if span > span_max or kx < bx0 or kx > bx1 or kz < bz0 or kz > bz1:
					continue
				var l := kz * nx + kx
				if not _walk(l) or absi(_h[l] - cur_h) > Cfg.BRIDGE_MAX_DH:
					continue
				j = l
				add = Cfg.BRIDGE_BASE_COST + float(span) * Cfg.BRIDGE_CELL_COST
				if _used[l] == 0:
					add += _extra[l]
			elif _land[j] == 0 or _h[j] < 0:
				continue
			else:
				var ar := absi(_h[j] - cur_h)
				if ar > rise_max:
					continue
				if _used[j] != 0:
					add = (Cfg.STEP_COST + rise_tab[ar]) * _reuse_mult
				else:
					add = Cfg.STEP_COST + rise_tab[ar] + _extra[j]
					# Dice board: a free cell beside another road costs extra, so two roads keep a lane of ground between them
					# instead of running side by side (they still cross, square on, where they must).
					if _board and not _relaxed and _beside_road(j):
						add += Cfg.BOARD_NEAR_COST
					var ro := _ring[j]
					if ro != 0 and ro - 2 != a_id and ro - 2 != b_id:
						add += Cfg.FOREIGN_RING_COST
			if d != pd:
				add += Cfg.TURN_COST
			# Entry zones: a way in that earlier paths already use costs more, so later paths spread over the other ways in.
			if not _zone.is_empty() and _zone[j] != 0 and _zone[j] != _zone[idx]:
				add += Cfg.ENTRY_REUSE_COST * float(_entries_near(j))
			# Castle outer wall: never through the wall, only through the opening of this path's own Layer 1 elite.
			if not _wall.is_empty() and not _wall_step_ok(idx, j, a_id, b_id):
				continue
			var nkey := j * 4 + d
			var ng := cur_g + add
			if closed[nkey] == 1 or g[nkey] <= ng:
				continue
			g[nkey] = ng
			parent[nkey] = key
			var hx := j % nx
			var hz := j / nx
			var dxh := maxi(maxi(rbx0 - hx, hx - rbx1), 0)
			var dzh := maxi(maxi(rbz0 - hz, hz - rbz1), 0)
			heap.push(ng + float(dxh + dzh) * hmin, nkey)
	if goal_key < 0:
		return {"expanded": expanded}
	var seq: Array[int] = []
	var k := goal_key
	while k != -1:
		seq.append(k)
		k = parent[k]
	seq.reverse()
	var cells: Array[Vector2i] = []
	var root: int = seq[0]
	var ri := root >> 2
	var root_cell := Vector2i(ri % nx + x0, ri / nx + z0)
	cells.append(root_cell - DIRS[root & 3])
	cells.append(root_cell)
	for s in range(1, seq.size()):
		var si: int = seq[s] >> 2
		var c := Vector2i(si % nx + x0, si / nx + z0)
		var prev: Vector2i = cells[cells.size() - 1]
		var step := c - prev
		var dist := absi(step.x) + absi(step.y)
		if dist > 1:
			# A bridge move: the water cells in between.
			var u := Vector2i(signi(step.x), signi(step.y))
			for m in range(1, dist):
				cells.append(prev + u * m)
		cells.append(c)
	return {"path": cells, "cost": float(g[goal_key]), "expanded": expanded}


## Castle outer wall (terrain meta "wall_cells": 0 outside, 1 inside, -1 barrier, id + 2 opening of elite id, inside): a barrier cell is never
## entered; a step from i to j between outside and inside only through an opening (on the inside end) whose owner elite is one end of the
## path, or any opening when neither end owns one (a castle elite placed off the castle). Bridge moves are steps too (no jumping the ring).
func _wall_step_ok(i: int, j: int, a_id: int, b_id: int) -> bool:
	var vj := _wall[j]
	if vj < 0:
		return false
	var vi := _wall[i]
	if (vi == 0) == (vj == 0):
		return true
	var v := vj if vi == 0 else vi
	if v < 2:
		return false
	var owner := v - 2
	if owner == a_id or owner == b_id:
		return true
	return not _wall_owners.has(a_id) and not _wall_owners.has(b_id)


## Earlier zone entries within ENTRY_SPREAD_CELLS of cell index `j`, same zone.
func _entries_near(j: int) -> int:
	if _entry_uses.is_empty():
		return 0
	var r := Cfg.ENTRY_SPREAD_CELLS
	var jx := j % nx
	var jz := j / nx
	var n := 0
	for dz in range(-r, r + 1):
		for dx in range(-r + absi(dz), r - absi(dz) + 1):
			var x := jx + dx
			var z := jz + dz
			if x < 0 or z < 0 or x >= nx or z >= nz:
				continue
			var k := z * nx + x
			if _zone[k] == _zone[j]:
				n += int(_entry_uses.get(k, 0))
	return n


## Records every step of `cells` (world cells) from outside an entry zone into it.
func _mark_entries(cells: Array[Vector2i]) -> void:
	if _zone.is_empty():
		return
	for i in range(1, cells.size()):
		var p := cells[i - 1] - Vector2i(x0, z0)
		var q := cells[i] - Vector2i(x0, z0)
		for pair in [[p, q], [q, p]]:
			var o: Vector2i = pair[0]
			var c: Vector2i = pair[1]
			if c.x < 0 or c.y < 0 or c.x >= nx or c.y >= nz or o.x < 0 or o.y < 0 or o.x >= nx or o.y >= nz:
				continue
			var ci := c.y * nx + c.x
			if _zone[ci] != 0 and _zone[ci] != _zone[o.y * nx + o.x]:
				_entry_uses[ci] = int(_entry_uses.get(ci, 0)) + 1


func _rise_cost(a: int) -> float:
	if a == 0:
		return 0.0
	if a <= Cfg.RISE_SMALL_MAX:
		return float(a) * Cfg.RISE_SMALL_COST
	if a <= Cfg.MAX_STAIR_RISE:
		return float(Cfg.RISE_SMALL_MAX) * Cfg.RISE_SMALL_COST + float(a - Cfg.RISE_SMALL_MAX) * Cfg.RISE_LARGE_COST + Cfg.RISE_LARGE_BASE
	return Cfg.TUNNEL_BASE_COST + float(a) * Cfg.TUNNEL_COST


## Dry land, not in any footprint.
func _walk(i: int) -> bool:
	return _land[i] == 1 and _water[i] == 0 and _h[i] >= 0 and _fp[i] == 0


## Footprint edge cells on `side` (the cells a door can be; the exit is the cell one step further in DIRS[side]).
static func _edge_cells(r: Rect2i, side: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var ex := r.end.x - 1
	var ez := r.end.y - 1
	match side:
		0:
			for z in range(r.position.y, ez + 1):
				cells.append(Vector2i(ex, z))
		1:
			for z in range(r.position.y, ez + 1):
				cells.append(Vector2i(r.position.x, z))
		2:
			for x in range(r.position.x, ex + 1):
				cells.append(Vector2i(x, ez))
		_:
			for x in range(r.position.x, ex + 1):
				cells.append(Vector2i(x, r.position.y))
	return cells


@warning_ignore("integer_division")
static func _centre(r: Rect2i) -> Vector2i:
	return r.position + r.size / 2


func _class_for(map: RefCounted, a: int, b: int) -> int:
	# Wide roads are gone: every edge is a 1-cell trail (CLASS_ROAD stays defined but is never assigned).
	return CLASS_TRAIL


func _is_story(map: RefCounted, id: int) -> bool:
	if id == START_ID:
		return true
	var ty: int = map.nodes[id].type
	return ty == RunMapScript.NodeType.CAMPFIRE or ty == RunMapScript.NodeType.SHOP or ty == RunMapScript.NodeType.BOSS


func _beside_road(j: int) -> bool:
	var x := j % nx
	return (x > 0 and _used[j - 1] != 0) or (x < nx - 1 and _used[j + 1] != 0) or (j >= nx and _used[j - nx] != 0) 			or (j + nx < _used.size() and _used[j + nx] != 0)


func _idx(c: Vector2i) -> int:
	var ix := c.x - x0
	var iz := c.y - z0
	if ix < 0 or iz < 0 or ix >= nx or iz >= nz:
		return -1
	return iz * nx + ix


func _make_road(a: int, b: int, cls: int, cells: Array[Vector2i], cost: float, fallback: bool) -> Dictionary:
	var kinds := PackedByteArray()
	kinds.resize(cells.size())
	var rises := PackedInt32Array()
	rises.resize(cells.size())
	var prev := -1
	for i in cells.size():
		var ci := _idx(cells[i])
		if ci < 0:
			prev = -1
			continue
		if i > 0 and _water[ci] == 1:
			kinds[i] = KIND_BRIDGE
			continue
		if prev >= 0 and i > 0:
			var dh := _h[ci] - _h[prev]
			rises[i] = dh
			var ad := absi(dh)
			kinds[i] = KIND_FLAT if ad == 0 else (KIND_STAIR if ad <= Cfg.MAX_STAIR_RISE else KIND_LONG)
		prev = ci
	var pts := PackedVector2Array()
	for c in cells:
		pts.append(Vector2(c))
	return {"from_id": a, "to_id": b, "cells": cells, "points": pts, "class": cls, "kinds": kinds, "rises": rises, "cost": cost, "fallback": fallback}


func _mark_used(cells: Array[Vector2i], cls: int) -> void:
	var mark := 1 if cls == CLASS_ROAD else 2
	for i in cells.size():
		var ci := _idx(cells[i])
		if ci < 0 or _fp[ci] != 0:
			continue
		if _used[ci] == 0 or mark < int(_used[ci]):
			_used[ci] = mark
	_door_uses[cells[0]] = int(_door_uses.get(cells[0], 0)) + 1
	_door_uses[cells[cells.size() - 1]] = int(_door_uses.get(cells[cells.size() - 1], 0)) + 1


## doors: for every road end the door cell and its outward side (towards the first / last path cell).
func _collect_doors() -> void:
	doors.clear()
	for r in roads:
		var cells: Array[Vector2i] = r["cells"]
		if cells.size() < 2:
			continue
		_add_door(int(r["from_id"]), cells[0], cells[1] - cells[0])
		_add_door(int(r["to_id"]), cells[cells.size() - 1], cells[cells.size() - 2] - cells[cells.size() - 1])


func _add_door(id: int, cell: Vector2i, outward: Vector2i) -> void:
	var side := DIRS.find(outward)
	if side < 0:
		return
	var key := Vector3i(cell.x, cell.y, side)
	var list: Array = doors.get(id, [])
	if not list.has(key):
		list.append(key)
	doors[id] = list


## Rect2 over every room cell centre and every path cell (the OverworldLayout.bounds convention).
func _compute_bounds() -> void:
	var first := true
	var b := Rect2()
	var ids: Array = _rooms.keys()
	ids.sort()
	for id in ids:
		var r: Rect2i = _rooms[id]
		var rr := Rect2(Vector2(r.position), Vector2(r.size - Vector2i.ONE))
		b = rr if first else b.merge(rr)
		first = false
	for r in roads:
		for p: Vector2 in r["points"]:
			b = b.expand(p)
	bounds = b


## Min-heap of int keys by (priority, insertion order): equal priorities pop in push order.
## Binary min-heap on (f, insertion order). Comparisons inlined and sifts move a hole instead of swapping (GDScript calls are the A* hot
## spot); the pop order is the same as a swap-based heap, so routes and hashes do not change.
class _Heap extends RefCounted:
	var _f := PackedFloat64Array()
	var _s := PackedInt32Array()
	var _k := PackedInt32Array()
	var _n := 0
	var _seq := 0
	func is_empty() -> bool:
		return _n == 0
	func push(f: float, key: int) -> void:
		if _n == _k.size():
			var cap := maxi(1024, _n * 2)
			_f.resize(cap)
			_s.resize(cap)
			_k.resize(cap)
		var s := _seq
		_seq += 1
		var i := _n
		_n += 1
		while i > 0:
			var p := (i - 1) >> 1
			var pf := _f[p]
			if not (f < pf or (f == pf and s < _s[p])):
				break
			_f[i] = pf
			_s[i] = _s[p]
			_k[i] = _k[p]
			i = p
		_f[i] = f
		_s[i] = s
		_k[i] = key
	func pop() -> int:
		var top := _k[0]
		_n -= 1
		var n := _n
		if n == 0:
			return top
		# The last element sinks from the root.
		var f := _f[n]
		var s := _s[n]
		var key := _k[n]
		var i := 0
		while true:
			var l := 2 * i + 1
			if l >= n:
				break
			var m := l
			var mf := _f[l]
			var ms := _s[l]
			var r := l + 1
			if r < n:
				var rf := _f[r]
				if rf < mf or (rf == mf and _s[r] < ms):
					m = r
					mf = rf
					ms = _s[r]
			if not (mf < f or (mf == f and ms < s)):
				break
			_f[i] = mf
			_s[i] = ms
			_k[i] = _k[m]
			i = m
		_f[i] = f
		_s[i] = s
		_k[i] = key
		return top
