extends RefCounted
## Fog + roads F2: segment points (SMW-style dots) along the existing roads. Pure logic, no nodes, no class_name (use preload / load), no random
## numbers: the points come from the path geometry only, so the same seed gives the same points. Roads are read, never changed.
## Input: the routed roads (layout.roads after OverworldPaths.apply_to: {from_id, to_id, cells (door to door, ordered), kinds}), the room
## footprints (world cells), y_of = Callable(Vector2i edge, int cell index) -> float world y of the path surface at that cell, and forced =
## Dictionary world cell -> kind (castle gates / wall openings) that always get a point.
## Per edge: cells inside the end footprints are trimmed; the cell polyline is simplified (Ramer-Douglas-Peucker, Cfg.SEG_SIMPLIFY_EPS) so a
## staircase jog on a diagonal is one straight run; arc length = the position projected on that simplified run. Fixed points: both ends (END),
## every simplified vertex turning >= Cfg.SEG_TURN_MIN_DEG (TURN; two closer than SEG_MIN_GAP merge at the sharper), stair bottom / top
## (STAIR), bridge start / end (BRIDGE), forced cells (GATE), cells where two edges split (FORK), points an earlier edge already put on a shared
## cell. Between two fixed points n = round(L / SEG_SPACING) - 1 SPACE points at equal arc spacing (snapped to the nearest cell), none within
## SEG_MIN_GAP of a fixed point, none on a cell an earlier edge owns. A cell holds at most one point id, shared by every edge through it.
const Cfg = preload("res://data/world/overworld_fog_cfg.gd")
const PathsScript = preload("res://scripts/world/overworld_paths.gd")

const END := 0
const TURN := 1
const STAIR := 2
const BRIDGE := 3
const GATE := 4
const FORK := 5
const SPACE := 6
const KIND_NAMES: Array[String] = ["END", "TURN", "STAIR", "BRIDGE", "GATE", "FORK", "SPACE"]
const _RANK: Array[int] = [0, 2, 1, 1, 1, 1, 3]   # lower wins when two edges put different kinds on one cell

var point_cell: Array[Vector2i] = []
var point_y := PackedFloat32Array()
var point_kind := PackedByteArray()
var point_stair := PackedByteArray()   # 1 = the point is on a stair cell (narrow marker, sits on one step)
var edge_points := {}                  # Vector2i(from_id, to_id) -> PackedInt32Array point ids, source to target
var edge_cells := {}                   # Vector2i -> Array[Vector2i] the trimmed path cells
var segment_cells := {}                # Vector2i -> Array: k -> Array[Vector2i] cells from point k to point k + 1 (both included)
var simplified := {}                   # Vector2i -> Array[Vector2i] simplified polyline vertices (debug)
var turn_cells := {}                   # Vector2i -> Array[Vector2i] every simplified vertex turning >= SEG_TURN_MIN_DEG (validator)
var build_ms := 0.0
var _id_of := {}                       # world cell -> point id
var _owned := {}                       # world cell -> true: cell of an edge processed earlier


static func build(roads: Array, rooms: Dictionary, y_of: Callable, forced: Dictionary = {}) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var r = (load("res://scripts/world/overworld_road_segments.gd") as GDScript).new()
	r._run(roads, rooms, y_of, forced)
	r.build_ms = (Time.get_ticks_usec() - t0) / 1000.0
	return r


# --- public read API ------------------------------------------------------------------------------------------------------

func point_count() -> int:
	return point_cell.size()


## Point id on a world cell, -1 = none.
func point_at(cell: Vector2i) -> int:
	return int(_id_of.get(cell, -1))


func is_fixed(id: int) -> bool:
	return point_kind[id] != SPACE


## World position of the point's surface centre.
func point_pos(id: int) -> Vector3:
	var c := point_cell[id]
	return Vector3(float(c.x), point_y[id], float(c.y))


func content_hash() -> String:
	var keys: Array = edge_points.keys()
	keys.sort()
	var flat: Array = [point_cell, point_kind]
	for k in keys:
		flat.append([k, edge_points[k]])
	return str(hash(var_to_str(flat)))


func explain_all() -> PackedStringArray:
	var out := PackedStringArray()
	var counts := PackedInt32Array()
	counts.resize(KIND_NAMES.size())
	for k in point_kind:
		counts[k] += 1
	var parts := PackedStringArray()
	for i in KIND_NAMES.size():
		parts.append("%s %d" % [KIND_NAMES[i], counts[i]])
	out.append("road segments: %d points over %d edges (%s), %.1f ms" % [point_count(), edge_points.size(), ", ".join(parts), build_ms])
	return out


## Validator (F7, data side): ordering, ends next to the footprints, a point within 1 cell of every turn, gaps on a run, crowding.
## Returns one line per miss.
func check(rooms: Dictionary) -> Array[String]:
	var bad: Array[String] = []
	var keys: Array = edge_points.keys()
	keys.sort()
	var shares := {}   # point id -> number of edges listing it
	for key: Vector2i in keys:
		for id in (edge_points[key] as PackedInt32Array):
			shares[id] = int(shares.get(id, 0)) + 1
	for key: Vector2i in keys:
		var tag := "segments %d -> %d: " % [key.x, key.y]
		var ids: PackedInt32Array = edge_points[key]
		var cells: Array[Vector2i] = edge_cells[key]
		var at := {}
		for i in cells.size():
			if not at.has(cells[i]):
				at[cells[i]] = i
		var last := -1
		for id in ids:
			var i: int = at.get(point_cell[id], -1)
			if i < 0:
				bad.append(tag + "point %d off the path" % id)
			elif i < last:
				bad.append(tag + "point %d out of order" % id)
			last = maxi(last, i)
		if ids.size() < 2:
			bad.append(tag + "fewer than 2 points")
			continue
		for pair in [[ids[0], key.x], [ids[ids.size() - 1], key.y]]:
			var r: Rect2i = rooms.get(pair[1], Rect2i())
			if r.size.x > 0 and not r.grow(1).has_point(point_cell[pair[0]]):
				bad.append(tag + "end point %d not next to room %d" % [pair[0], pair[1]])
		for t: Vector2i in turn_cells.get(key, []):
			var near := false
			for id in ids:
				if absi(point_cell[id].x - t.x) + absi(point_cell[id].y - t.y) <= 1 or (point_cell[id] - t).length() <= Cfg.SEG_MIN_GAP:
					near = true
					break
			if not near:
				bad.append(tag + "turn at %s without a point" % t)
		for k in range(ids.size() - 1):
			var seg: Array = (segment_cells[key] as Array)[k]
			var gap := float(seg.size() - 1)
			if gap > Cfg.SEG_SPACING * 1.5 * 1.42:   # cell count of a diagonal run is up to sqrt(2) x its length
				var d := Vector2(point_cell[ids[k]]).distance_to(Vector2(point_cell[ids[k + 1]]))
				if d > Cfg.SEG_SPACING * 1.5:
					bad.append(tag + "gap %.1f between points %d and %d" % [d, ids[k], ids[k + 1]])
			if point_kind[ids[k]] == SPACE or point_kind[ids[k + 1]] == SPACE:
				# A SPACE point shared with an earlier edge is fixed for this one (one shared point): it may sit near this edge's own fixed point.
				var shared := (shares.get(ids[k], 0) as int) > 1 or (shares.get(ids[k + 1], 0) as int) > 1
				if gap < Cfg.SEG_MIN_GAP - 0.01 and not shared:
					bad.append(tag + "points %d and %d closer than SEG_MIN_GAP" % [ids[k], ids[k + 1]])
	return bad


## y_of for build(): the higher of the two centre path voxels of cell i (a stud on a stair sits on its step); bridge decks are in the profile.
## Roads without a voxel profile (fallback corridors) read `ground` (Callable(Vector2 cell) -> float).
static func surface_y(path_plan: RefCounted, key: Vector2i, i: int, cells: Array, ground: Callable) -> float:
	if path_plan != null and path_plan.has_road(key.x, key.y):
		var h: PackedInt32Array = (path_plan.profiles[key] as Dictionary)["h"]
		var cv: int = path_plan.cell_vox
		@warning_ignore("integer_division")
		var k := i * cv + cv / 2
		return float(maxi(h[clampi(k - 1, 0, h.size() - 1)], h[clampi(k, 0, h.size() - 1)])) * OverworldVoxel.VOXEL_SIZE
	return float(ground.call(Vector2(cells[i]))) if ground.is_valid() else 0.0


## forced for build(): world cells of the castle's ward / summit openings, ward gates and outer wall openings (GATE). {} without a castle.
@warning_ignore("integer_division")
static func castle_forced(castle: RefCounted, x0: int, z0: int) -> Dictionary:
	var out := {}
	if castle == null:
		return out
	var off := Vector2i(x0, z0)
	for o: Dictionary in castle.openings:
		var c: Variant = o["cell"]
		if c is Vector2i:
			out[(c as Vector2i) + off] = GATE
		elif c is int:
			out[Vector2i(int(c) % castle.nx, int(c) / castle.nx) + off] = GATE
	var wards: Array = castle.wards.duplicate()
	if castle.summit != null:
		wards.append(castle.summit)
	for w in wards:
		if w.gate.x >= 0:
			out[Vector2i(w.gate.x / castle.cell_vox, w.gate.y / castle.cell_vox) + off] = GATE
	if castle.wall != null and castle.wall.ok:
		for o: Dictionary in castle.wall.openings:
			if int(o["elite"]) < 0:
				continue
			for c: Vector2i in o["cells"]:
				out[c + off] = GATE
	return out


# --- build ----------------------------------------------------------------------------------------------------------------

func _run(roads: Array, rooms: Dictionary, y_of: Callable, forced: Dictionary) -> void:
	var recs: Array = []
	var on_cell := {}   # world cell -> Array[Vector2i] edges through it, in road order
	for road in roads:
		var key := Vector2i(int(road["from_id"]), int(road["to_id"]))
		var cells: Array[Vector2i] = road["cells"]
		if cells.size() < 2:
			continue
		var a := 0
		var b := cells.size() - 1
		var ra: Rect2i = rooms.get(key.x, Rect2i())
		var rb: Rect2i = rooms.get(key.y, Rect2i())
		while a < b - 1 and ra.has_point(cells[a]):
			a += 1
		while b > a + 1 and rb.has_point(cells[b]):
			b -= 1
		var sub: Array[Vector2i] = []
		for i in range(a, b + 1):
			sub.append(cells[i])
		var kinds := PackedByteArray()
		var all_kinds: PackedByteArray = road.get("kinds", PackedByteArray())
		if all_kinds.size() == cells.size():
			kinds = all_kinds.slice(a, b + 1)
		recs.append({"key": key, "cells": sub, "off": a, "kinds": kinds})
		var seen := {}
		for c in sub:
			if seen.has(c):
				continue
			seen[c] = true
			if not on_cell.has(c):
				on_cell[c] = []
			(on_cell[c] as Array).append(key)
	for rec in recs:
		_edge(rec, on_cell, y_of, forced)


func _edge(rec: Dictionary, on_cell: Dictionary, y_of: Callable, forced: Dictionary) -> void:
	var key: Vector2i = rec["key"]
	var cells: Array[Vector2i] = rec["cells"]
	var kinds: PackedByteArray = rec["kinds"]
	var off: int = rec["off"]
	var n := cells.size()
	var pts := PackedVector2Array()
	for c in cells:
		pts.append(Vector2(c))
	var keep := _rdp(pts, Cfg.SEG_SIMPLIFY_EPS)
	# Arc length: each cell projected on the simplified run it belongs to (a staircase diagonal measures its straight length).
	var s := PackedFloat32Array()
	s.resize(n)
	var acc := 0.0
	for v in range(keep.size() - 1):
		var ia := keep[v]
		var ib := keep[v + 1]
		var la := pts[ia].distance_to(pts[ib])
		var dir := (pts[ib] - pts[ia]) / la if la > 0.0001 else Vector2.ZERO
		for i in range(ia, ib + 1):
			s[i] = acc + clampf((pts[i] - pts[ia]).dot(dir), 0.0, la)
		acc += la
	for i in range(1, n):
		s[i] = maxf(s[i], s[i - 1])
	var simp: Array[Vector2i] = []
	for i in keep:
		simp.append(cells[i])
	simplified[key] = simp
	# Turns (merged when closer than SEG_MIN_GAP, the sharper one stays).
	var turns: Array[int] = []
	var angle := {}
	var tcells: Array[Vector2i] = []
	for v in range(1, keep.size() - 1):
		var d0 := (pts[keep[v]] - pts[keep[v - 1]]).normalized()
		var d1 := (pts[keep[v + 1]] - pts[keep[v]]).normalized()
		var ang := absf(rad_to_deg(d0.angle_to(d1)))
		if ang < Cfg.SEG_TURN_MIN_DEG:
			continue
		tcells.append(cells[keep[v]])
		var i := keep[v]
		angle[i] = ang
		if not turns.is_empty() and s[i] - s[turns[turns.size() - 1]] < Cfg.SEG_MIN_GAP:
			if ang > float(angle[turns[turns.size() - 1]]):
				turns[turns.size() - 1] = i
		else:
			turns.append(i)
	turn_cells[key] = tcells
	var fixed := {0: END, n - 1: END}
	for i in turns:
		_force(fixed, i, TURN)
	# Stairs (bottom and top of every run of stair steps) and bridges (first and last deck cell); kinds[i] = the step INTO cell i.
	if kinds.size() == n:
		var i := 1
		while i < n:
			var k := kinds[i]
			var stair := k == PathsScript.KIND_STAIR or k == PathsScript.KIND_LONG
			if not stair and k != PathsScript.KIND_BRIDGE:
				i += 1
				continue
			var j := i
			while j + 1 < n and kinds[j + 1] == k:
				j += 1
			if stair:
				_force(fixed, i - 1, STAIR)
				_force(fixed, j, STAIR)
			else:
				_force(fixed, i, BRIDGE)
				_force(fixed, j, BRIDGE)
			i = j + 1
	for i in n:
		if forced.has(cells[i]):
			_force(fixed, i, int(forced[cells[i]]))
	# Forks: where the set of edges on the cell changes, the side with more edges gets the point.
	for i in range(n - 1):
		var sa: Array = on_cell[cells[i]]
		var sb: Array = on_cell[cells[i + 1]]
		if sa == sb:
			continue
		if sa.size() >= 2 and sa.size() > sb.size():
			_force(fixed, i, FORK)
		elif sb.size() >= 2 and sb.size() > sa.size():
			_force(fixed, i + 1, FORK)
	# Points an earlier edge put on a shared cell are fixed here too (one shared point).
	for i in n:
		if _id_of.has(cells[i]) and not fixed.has(i):
			fixed[i] = point_kind[int(_id_of[cells[i]])]
	var fk: Array = fixed.keys()
	fk.sort()
	var all := fixed.duplicate()
	for f in range(fk.size() - 1):
		var ia: int = fk[f]
		var ib: int = fk[f + 1]
		var la := s[ib] - s[ia]
		var cnt := maxi(0, roundi(la / Cfg.SEG_SPACING) - 1)
		var j := ia
		for q in range(1, cnt + 1):
			var target := s[ia] + la * float(q) / float(cnt + 1)
			while j < ib and absf(s[j + 1] - target) < absf(s[j] - target):
				j += 1
			if j <= ia or j >= ib or all.has(j) or _owned.has(cells[j]):
				continue
			if s[j] - s[ia] < Cfg.SEG_MIN_GAP or s[ib] - s[j] < Cfg.SEG_MIN_GAP:
				continue
			all[j] = SPACE
	var idx: Array = all.keys()
	idx.sort()
	var ids := PackedInt32Array()
	var at: Array[int] = []
	for i: int in idx:
		var on_stair := kinds.size() == n and (_is_stair(kinds[i]) or (i + 1 < n and _is_stair(kinds[i + 1])))
		var id := _point(cells[i], int(all[i]), float(y_of.call(key, off + i)), on_stair)
		if not ids.is_empty() and ids[ids.size() - 1] == id:
			continue
		ids.append(id)
		at.append(i)
	var segs: Array = []
	for k in range(ids.size() - 1):
		var seg: Array[Vector2i] = []
		for i in range(at[k], at[k + 1] + 1):
			seg.append(cells[i])
		segs.append(seg)
	edge_points[key] = ids
	edge_cells[key] = cells
	segment_cells[key] = segs
	for c in cells:
		_owned[c] = true


static func _is_stair(k: int) -> bool:
	return k == PathsScript.KIND_STAIR or k == PathsScript.KIND_LONG


## Fixed point at index i: END is never overwritten, a forced kind beats TURN.
static func _force(fixed: Dictionary, i: int, kind: int) -> void:
	if fixed.has(i) and _RANK[int(fixed[i])] <= _RANK[kind]:
		return
	fixed[i] = kind


func _point(cell: Vector2i, kind: int, y: float, on_stair: bool) -> int:
	if _id_of.has(cell):
		var id: int = _id_of[cell]
		if _RANK[kind] < _RANK[point_kind[id]]:
			point_kind[id] = kind
		return id
	var nid := point_cell.size()
	_id_of[cell] = nid
	point_cell.append(cell)
	point_y.append(y)
	point_kind.append(kind)
	point_stair.append(1 if on_stair else 0)
	return nid


## Indices kept by Ramer-Douglas-Peucker (first and last always), ascending.
static func _rdp(p: PackedVector2Array, eps: float) -> PackedInt32Array:
	var n := p.size()
	var keep := PackedByteArray()
	keep.resize(n)
	keep[0] = 1
	keep[n - 1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, n - 1)]
	while not stack.is_empty():
		var r: Vector2i = stack.pop_back()
		if r.y <= r.x + 1:
			continue
		var best := -1
		var bd := 0.0
		for i in range(r.x + 1, r.y):
			var d := _seg_dist(p[i], p[r.x], p[r.y])
			if d > bd:
				bd = d
				best = i
		if bd > eps:
			keep[best] = 1
			stack.append(Vector2i(r.x, best))
			stack.append(Vector2i(best, r.y))
	var out := PackedInt32Array()
	for i in n:
		if keep[i] == 1:
			out.append(i)
	return out


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.000001:
		return p.distance_to(a)
	return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))
